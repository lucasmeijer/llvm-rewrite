// instrprof: port of llvm/lib/Transforms/Instrumentation/InstrProfiling.cpp (InstrProfilingLoweringPass::run,
// InstrLowerer: lower, lowerIntrinsics, lowerIncrement, lowerCover, lowerTimestamp, lowerValueProfileInst,
// lowerMCDCTestVectorBitmapUpdate, lowerCoverageData, getCounterAddress, getBitmapAddress, getOrCreateBiasVar,
// getOrCreateRegionCounters / createRegionCounters, getOrCreateRegionBitmaps / createRegionBitmaps,
// setupProfileSection, maybeSetComdat, createDataVariable, emitVNodes, emitNameData, emitRegistration,
// emitRuntimeHook, emitUses, emitInitialization; getVarName, shouldRecordFunctionAddr, shouldUsePublicSymbol,
// getFuncAddrForProfData, needsRuntimeRegistrationOfSectionRange, containsProfilingIntrinsics) with the helpers of
// llvm/lib/ProfileData/InstrProf.cpp (getInstrProfSectionName, collectGlobalObjectNameStrings,
// getPGOFuncNameVarInitializer, needsComdatForCounter, isIRPGOFlagSet, canRenameComdatFunc,
// createProfileFileNameVar), setGlobalVariableLargeSection (llvm/lib/Transforms/Utils/Instrumentation.cpp) and the
// DIBuilder calls of -profile-correlate=debug-info (llvm/lib/IR/DIBuilder.cpp createGlobalVariableExpression,
// finalizeSubprogram, finalize). The name blob is zlib-compressed through hostzlib.c (the system libz.so.1, which
// LLVM's opt links too).
//
// Counter promotion is instrprof_promote.goose. Not ported (fail loudly): GPU
// profile targets, vtable value profiling (-enable-vtable-value-profiling), -profile-correlate=binary.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_iids;
import gen_attrs;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import analyses;
import sroa;
import simplifycfg;
import ipoutil;
import ipo_globals;
import ipo_args;
import build_libcalls;
import ltt;
import wpd;
import md5;
import dinfo;
import debugify;
import jmc;
import loop_unroll;
import inline_function;
import code_extractor;
import sccp;
import globalopt;
import autoupgrade;
import instrprof_promote;
import pgo_icp;

extern fn goose_zlib_bound(n: i64) -> i64;
extern fn goose_zlib_compress(src: const u8[:], dst: u8[:], level: i32) -> i64;

fn ipl_fail(what: const u8[:]) { fatal(str("opt: instrprof: ", what, " is not implemented yet in the Goose opt")); }

// InstrProfSectKind (InstrProfData.inc order)
let IPSK_DATA = 0;
let IPSK_CNTS = 1;
let IPSK_UCNTS = 2;
let IPSK_BITMAP = 3;
let IPSK_NAME = 4;
let IPSK_VNAME = 5;
let IPSK_VALS = 6;
let IPSK_VNODES = 7;
let IPSK_VTAB = 8;
let IPSK_COVDATA = 11;
let IPSK_COVNAME = 12;
let IPL_SECT_COMMON: const u8[:][] = ["__llvm_prf_data", "__llvm_prf_cnts", "__llvm_prf_ucnts", "__llvm_prf_bits",
    "__llvm_prf_names", "__llvm_prf_vns", "__llvm_prf_vals", "__llvm_prf_vnds", "__llvm_prf_vtab", "__llvm_covmap",
    "__llvm_covfun", "__llvm_covdata", "__llvm_covnames", "__llvm_covinit"];
let IPL_SECT_COFF: const u8[:][] = [".lprfd$M", ".lprfc$M", ".lprfuc$M", ".lprfb$M", ".lprfn$M", ".lprfvn$M",
    ".lprfv$M", ".lprfnd$M", ".lprfvt$M", ".lcovmap$M", ".lcovfun$M", ".lcovd", ".lcovn", ".lcovd$M"];
let IPVK_LAST = 2;   // IndirectCallTarget, MemOPSize, VTableTarget

// ---------------------------------------------------------------------------------------------
// InstrLowerer state (one run at a time)

var ipl_m: i32 = 0;
var ipl_arch: i32 = 0;
var ipl_os: i32 = 0;
var ipl_vendor: i32 = 0;
var ipl_fmt: i32 = 0;
var ipl_data_ref_by_code = false;
var ipl_correlate: i64 = 0;   // -profile-correlate: 0 none, 1 debug-info, 2 binary
// ProfileDataMap: name variable -> row (parallel arrays)
var ipl_pd_row: i32[>..<];    // indexed by value id, -1 = none
var ipl_pd_ns0: i64[>..<];
var ipl_pd_ns1: i64[>..<];
var ipl_pd_ns2: i64[>..<];
var ipl_pd_cnts: i32[>..<];
var ipl_pd_data: i32[>..<];
var ipl_pd_bm: i32[>..<];
var ipl_pd_nbm: i64[>..<];
// FunctionToProfileBiasMap
var ipl_bias_fn: i32[>..<];
var ipl_bias_li: i32[>..<];
var ipl_compiler_used: i32[>..<];
var ipl_used: i32[>..<];
var ipl_ref_names: i32[>..<];
var ipl_names_var: i32 = -1;
var ipl_names_size: i64 = 0;
var ipl_data_ty: i32 = -1;

fn ipl_pd(name: i32) -> i64 {
    while ipl_pd_row.len <= name as i64 { ipl_pd_row.push(-1); }
    if ipl_pd_row[name] >= 0 { return ipl_pd_row[name] as i64; }
    let r = ipl_pd_cnts.len;
    ipl_pd_row[name] = r as i32;
    ipl_pd_ns0.push(0); ipl_pd_ns1.push(0); ipl_pd_ns2.push(0);
    ipl_pd_cnts.push(-1); ipl_pd_data.push(-1); ipl_pd_bm.push(-1); ipl_pd_nbm.push(0);
    return r;
}
fn ipl_pd_find(name: i32) -> i64 { if name as i64 < ipl_pd_row.len { ipl_pd_row[name] as i64 } else { -1 } }
fn ipl_ns(r: i64, k: i64) -> i64 { if k == 0 { ipl_pd_ns0[r] } else if k == 1 { ipl_pd_ns1[r] } else { ipl_pd_ns2[r] } }
fn ipl_set_ns(r: i64, k: i64, v: i64) { if k == 0 { ipl_pd_ns0[r] = v; } else if k == 1 { ipl_pd_ns1[r] = v; } else { ipl_pd_ns2[r] = v; } }

fn ipl_is_elf() -> bool { ipl_fmt == TOF_ELF }
fn ipl_is_coff() -> bool { ipl_fmt == TOF_COFF }
fn ipl_is_macho() -> bool { ipl_fmt == TOF_MachO }
fn ipl_is_xcoff() -> bool { ipl_fmt == TOF_XCOFF }
fn ipl_supports_comdat() -> bool { !(ipl_is_macho() || ipl_is_xcoff() || ipl_fmt == TOF_DXContainer) }
fn ipl_is_nvptx() -> bool { ipl_arch == TA_nvptx || ipl_arch == TA_nvptx64 }
fn ipl_is_gpu() -> bool {
    let a = ipl_arch;
    a == TA_spir || a == TA_spir64 || a == TA_spirv || a == TA_spirv32 || a == TA_spirv64 || ipl_is_nvptx() ||
        a == TA_amdgpu || a == TA_r600
}

// the intrinsic kinds (InstrProfInstBase subclasses)
fn ipl_is_prof_inst(i: i32) -> bool {
    let id = inst_iid(i);
    id == IID_instrprof_cover || id == IID_instrprof_increment || id == IID_instrprof_increment_step ||
        id == IID_instrprof_callsite || id == IID_instrprof_timestamp || id == IID_instrprof_value_profile ||
        id == IID_instrprof_mcdc_parameters || id == IID_instrprof_mcdc_tvbitmap_update
}
// InstrProfInstBase::getName
fn ipl_name(i: i32) -> i32 {
    let v = strip_pointer_casts(op(i, 0));
    if vals[v].kind != VK_GVAR { fatal("opt: instrprof: the name operand of an llvm.instrprof intrinsic is not a global variable"); }
    return v;
}
fn ipl_cu64(v: i32) -> u64 {
    if vals[v].kind != VK_CINT { fatal("opt: instrprof: an llvm.instrprof operand is not a constant integer"); }
    return cint_lo(v);
}
fn ipl_hash(i: i32) -> u64 { ipl_cu64(op(i, 1)) }
fn ipl_num_counters(i: i32) -> u64 { ipl_cu64(op(i, 2)) }
fn ipl_index(i: i32) -> u64 { ipl_cu64(op(i, 3)) }
// InstrProfIncrementInst::getStep
fn ipl_step(i: i32) -> i32 { if inst_iid(i) == IID_instrprof_increment_step { op(i, 4) } else { c_int(T_I64, 1) } }
// InstrProfMCDCBitmapInstBase::getNumBitmapBytes
fn ipl_num_bitmap_bytes(i: i32) -> u64 { (ipl_cu64(op(i, 2)) + 7) / 8 }
fn ipl_func_of(i: i32) -> i32 { block_func(inst_parent(i)) }

// getIntModuleFlagOrZero / enablesValueProfiling / profDataReferencedByCode
fn ipl_module_flag_or_zero(key: const u8[:]) -> i64 { let v = tli_module_flag_int(ipl_m, key); return if v < 0 { 0 } else { v }; }
fn ipl_prof_data_referenced_by_code() -> bool { ipl_irpgo_flag_set() || ipl_module_flag_or_zero("EnableValueProfiling") != 0 }

// isIRPGOFlagSet(M)
fn ipl_irpgo_flag_set() -> bool {
    let v = ig_module_gvar(ipl_m, "__llvm_profile_raw_version", true);
    if v < 0 || gv_has_local_linkage(v) { return false; }
    if !ig_has_init(v) { return true; }   // a declaration (CSPGO + LTO)
    let init = ig_init(v);
    if vals[init].kind != VK_CINT { return false; }
    return (cint_lo(init) & ((1 as u64) << 56)) != 0;   // VARIANT_MASK_IR_PROF
}
// needsComdatForCounter(GO, M)
fn ipl_needs_comdat_for_counter(g: i32) -> bool {
    if globs[glob_of(g)].comdat >= 0 { return true; }
    if !ipl_supports_comdat() { return false; }
    let l = gv_linkage(g);
    return l == LK_EXTERN_WEAK || l == LK_AVAILABLE_EXTERNALLY;
}
// canRenameComdatFunc(F, CheckAddressTaken = false)
fn ipl_can_rename_comdat_func(f: i32) -> bool {
    if val_name(f).len == 0 { return false; }
    if !ipl_needs_comdat_for_counter(f) { return false; }
    return gv_is_discardable_if_unused(f);
}

// getInstrProfSectionName(IPSK, OF, AddSegmentInfo = true)
fn ipl_section(k: i64) -> i32 {
    var s: u8[>..] = [];
    if ipl_is_macho() { s.append(if k >= 9 { "__LLVM_COV," } else { "__DATA," }); }
    if ipl_is_coff() { s.append(IPL_SECT_COFF[k]); } else { s.append(IPL_SECT_COMMON[k]); }
    if ipl_is_macho() && k == IPSK_DATA { s.append(",regular,live_support"); }
    return intern(s[..]);
}

// setGlobalVariableLargeSection(TT, GV): x86-64 ELF with a medium (3) or large (4) module code model
fn ipl_large_section(gv: i32) {
    if ipl_arch != TA_x86_64 || !ipl_is_elf() { return; }
    let cm = tli_module_flag_int(ipl_m, "Code Model");
    if cm != 3 && cm != 4 { return; }
    globs[glob_of(gv)].code_model = 5;   // CodeModel::Large
}

// getPGOFuncNameVarInitializer(NameVar)
fn ipl_name_var_init(gv: i32, out: u8[>..]&) {
    out.clear();
    if !ig_has_init(gv) { fatal(str("opt: instrprof: the PGO name variable ", val_name(gv), " has no initializer")); }
    let init = ig_init(gv);
    if vals[init].kind != VK_CDARRAY || ty_elem(vals[init].ty) != T_I8 {
        fatal(str("opt: instrprof: the PGO name variable ", val_name(gv), " is not a ConstantDataArray of i8"));
    }
    let n = nops(init);
    for k in n { out.push(cint_lo(op(init, k)) as u8); }
    // isCString: the last element is 0 and no other one is
    if n > 0 && out[n - 1] == 0 {
        var other = false;
        for k in n - 1 { if out[k] == 0 { other = true; } }
        if !other { out.pop(); }
    }
}

// ConstantDataArray::getString(Ctx, S, AddNull)
fn ipl_c_string(s: const u8[:], add_null: bool) -> i32 {
    let n = s.len + (if add_null { 1 } else { 0 });
    let ty = ty_array(T_I8, n);
    var es: i32[>..<] = [];
    for c in s { es.push(c_int(T_I8, c as i64)); }
    if add_null { es.push(c_int(T_I8, 0)); }
    return c_aggregate(ty, es);
}

// a new global variable appended to the module (new GlobalVariable(M, Ty, isConstant, Linkage, Init, Name))
fn ipl_new_gvar(ty: i32, is_const: bool, linkage: i64, init: i32, name: const u8[:]) -> i32 {
    // new GlobalVariable(M, ...): the DataLayout's default globals address space
    let gv = ig_new_gvar(ipl_m, ty, is_const, linkage, init, 0, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}
// Function::Create(Ty, Linkage, Name, M) (a declaration until a block is added)
fn ipl_new_function(fty: i32, linkage: i64, name: const u8[:]) -> i32 {
    let f = ig_new_function(ipl_m, fty, linkage, dl_prog_as);
    module_append_global(f);
    set_name(f, name);
    func_update_iid(f);
    return f;
}
fn ipl_add_body_block(f: i32) -> i32 {
    let bb = create_block_after(f, -1, "");
    globs[glob_of(f)].is_decl = 0;
    return bb;
}
fn ipl_comdat(name: const u8[:]) -> i32 { wpd_get_or_insert_comdat(ipl_m, name) }

// ---------------------------------------------------------------------------------------------
// IRBuilder<> pieces (sroa.goose's irb_* is the ConstantFolder builder)

fn ipl_irb_before(i: i32) { irb_set_before(i); irb_set_prefix(""); }
fn ipl_irb_end(bb: i32) { irb_set_end(bb); irb_dl = -1; irb_set_prefix(""); }
// CreateLoad(Ty, Ptr, Name): the ABI alignment of Ty
fn ipl_load(t: i32, p: i32, name: const u8[:]) -> i32 { irb_load(t, p, dl_align(t, true), false, name, name.len > 0) }
fn ipl_store(v: i32, p: i32) -> i32 { irb_store(v, p, dl_align(vals[v].ty, true), false) }
// CreateAtomicRMW(Op, Ptr, Val, MaybeAlign(), Monotonic): the store size of Val's type as the alignment
fn ipl_atomicrmw(rop: i64, p: i32, v: i32) -> i32 {
    let x = create_inst(OP_ATOMICRMW, vals[v].ty, [p, v]);
    let ii = inst_of(x);
    insts[ii].pred = rop as u8;
    insts[ii].ord = 2;   // monotonic
    sr_set_inst_align(x, pow2_ceil((ty_bits(vals[v].ty) + 7) / 8));
    return irb_insert(x, "", false);
}
fn ipl_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    let x = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(x)].pred = p as u8;
    return irb_insert(x, name, name.len > 0);
}
fn ipl_call(callee: i32, fty: i32, argsv: const i32[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(callee);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return irb_insert(c, "", false);
}
fn ipl_ret(v: i32) {
    if v < 0 { irb_insert(create_inst(OP_RET, T_VOID, []), "", false); }
    else { irb_insert(create_inst(OP_RET, T_VOID, [v]), "", false); }
}
// getExtAttrForI32Param(Signed = false)
fn ipl_ext_attr_i32() -> i64 {
    let a = ipl_arch;
    if a == TA_ppc64 || a == TA_ppc64le || a == TA_sparcv9 || a == TA_systemz { return AK_ZExt; }
    if a == TA_loongarch32 || a == TA_loongarch64 || a == TA_mips || a == TA_mipsel || a == TA_mips64 ||
       a == TA_mips64el || a == TA_riscv64 || a == TA_riscv64be { return AK_SExt; }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// Option checks

fn ipl_runtime_counter_relocation() -> bool {
    if ipl_is_macho() { return false; }
    if flag_given("runtime-counter-relocation") { return flag_bool("runtime-counter-relocation", false); }
    return ipl_os == TOS_Fuchsia;
}
// InstrProfOptions (the pass node's arg: bit 0 DoCounterPromotion, 1 UseBFIInPromotion, 2 Atomic, 3 Sampling,
// 4 IsCS, 5 InstrProfileOutput = -cs-profilegen-file (IsCS) / -profile-file); `instrprof` from text has none
var ipl_opts: i32 = 0;
fn ipl_opt(bit: i32) -> bool { (ipl_opts & bit) != 0 }
fn ipl_sampling_enabled() -> bool { if flag_given("sampled-instrumentation") { flag_bool("sampled-instrumentation", false) } else { ipl_opt(8) } }
fn ipl_counter_promotion_enabled() -> bool { if flag_given("do-counter-promotion") { flag_bool("do-counter-promotion", false) } else { ipl_opt(1) } }
fn ipl_is_atomic() -> bool { ipl_opt(4) || flag_bool("instrprof-atomic-counter-update-all", false) }
fn ipl_is_cs() -> bool { ipl_opt(16) }
fn ipl_vp_static_alloc() -> bool { flag_bool("vp-static-alloc", true) }

// needsRuntimeRegistrationOfSectionRange
fn ipl_needs_runtime_registration() -> bool {
    if ipl_is_nvptx() { return true; }
    if ipl_is_elf() || ipl_is_coff() || ipl_is_macho() || ipl_is_xcoff() || ipl_fmt == TOF_Wasm { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Lowering of the intrinsics

// getOrCreateBiasVar(VarName)
fn ipl_bias_var(name: const u8[:]) -> i32 {
    let b = ig_module_gvar(ipl_m, name, false);
    if b >= 0 { return b; }
    let nb = ipl_new_gvar(T_I64, false, LK_LINKONCE_ODR, c_null(T_I64), name);
    ig_set_visibility(nb, 1);
    if ipl_supports_comdat() { globs[glob_of(nb)].comdat = ipl_comdat(name); }
    return nb;
}
fn ipl_invariant_load(li: i32) { inst_set_md(li, MDK_INVARIANT_LOAD, md_get(MK_TUPLE, -1, [], false)); }

// getCounterAddress(I)
fn ipl_counter_address(i: i32) -> i32 {
    let counters = ipl_region_counters(i);
    ipl_irb_before(i);
    if inst_iid(i) == IID_instrprof_timestamp { globs[glob_of(counters)].align = 4; }   // Align(8)
    let addr = irb_gep(globs[glob_of(counters)].vty, counters, [c_int(T_I32, 0), c_int(T_I32, ipl_index(i) as! i64)],
                       GEP_INBOUNDS | GEP_NUSW, "", false);
    if !ipl_runtime_counter_relocation() { return addr; }
    let f = ipl_func_of(i);
    var bias_li: i32 = -1;
    for x, k in ipl_bias_fn { if x == f { bias_li = ipl_bias_li[k]; } }
    if bias_li < 0 {
        let bias = ipl_bias_var("__llvm_profile_counter_bias");
        ipl_irb_before(block_first(func_entry(f)));
        bias_li = ipl_load(T_I64, bias, "profc_bias");
        ipl_invariant_load(bias_li);
        ipl_bias_fn.push(f);
        ipl_bias_li.push(bias_li);
        ipl_irb_before(i);
    }
    let pi = irb_cast(OP_PTRTOINT, addr, T_I64, "", false);
    let add = irb_binop(OP_ADD, pi, bias_li, "", false);
    return irb_cast(OP_INTTOPTR, add, vals[addr].ty, "", false);
}

// getBitmapAddress(I)
fn ipl_bitmap_address(i: i32) -> i32 {
    let bitmaps = ipl_region_bitmaps(i);
    if !ipl_runtime_counter_relocation() { return bitmaps; }
    let f = ipl_func_of(i);
    let bias = ipl_bias_var("__llvm_profile_bitmap_bias");
    ipl_irb_before(block_first(func_entry(f)));
    let bias_li = ipl_load(T_I64, bias, "profbm_bias");
    ipl_invariant_load(bias_li);
    ipl_irb_before(i);
    return irb_gep(T_I8, bitmaps, [bias_li], 0, "profbm_addr", true);   // CreatePtrAdd
}

// lowerCover
fn ipl_lower_cover(ci: i32) {
    let addr = ipl_counter_address(ci);
    ipl_irb_before(ci);
    if flag_bool("conditional-counter-update", false) {
        let split_before = inst_next(ci);
        let ld = ipl_load(T_I8, addr, "pgocount");
        let cmp = ipl_icmp(33, ld, c_null(T_I8), "pgocount.ifnonzero");   // CreateIsNotNull
        let then_br = split_block_and_insert_if_then(cmp, split_before, false, -1);
        ipl_irb_before(then_br);
    }
    ipl_store(c_int(T_I8, 0), addr);
    inst_erase_from_parent(ci);
}

// lowerTimestamp
fn ipl_lower_timestamp(ti: i32) {
    if ipl_index(ti) != 0 { fatal("opt: instrprof: timestamp probes are always the first probe for a function"); }
    let addr = ipl_counter_address(ti);
    ipl_irb_before(ti);
    let fty = ty_func_of(T_VOID, [vals[addr].ty as i32], false);
    let callee = module_get_or_insert_function("__llvm_profile_set_timestamp", fty, 0);
    ipl_call(callee, fty, [addr]);
    inst_erase_from_parent(ti);
}

// lowerIncrement
fn ipl_lower_increment(inc: i32) {
    if ipl_is_gpu() { ipl_fail("lowering llvm.instrprof.increment for a GPU profile target"); }
    let addr = ipl_counter_address(inc);
    ipl_irb_before(inc);
    let step = ipl_step(inc);
    if (!ipl_counter_promotion_enabled() && ipl_is_atomic()) || (ipl_index(inc) == 0 && flag_bool("atomic-first-counter", false)) {
        ipl_atomicrmw(1, addr, step);   // add
    } else {
        let ld = ipl_load(vals[step].ty, addr, "pgocount");
        let cnt = irb_binop(OP_ADD, ld, ipl_step(inc), "", false);
        let st = ipl_store(cnt, addr);
        if ipl_counter_promotion_enabled() { ipl_pc_ld.push(ld); ipl_pc_st.push(st); }
    }
    inst_erase_from_parent(inc);
}

// getOrInsertValueProfilingCall(M, TLI, CallType)
fn ipl_value_profiling_call(memop: bool, fty: i32) -> i32 {
    let name = if memop { "__llvm_profile_instrument_memop" } else { "__llvm_profile_instrument_target" };
    let ex = symtab_lookup(modules[ipl_m].symtab, intern(name));
    let f = module_get_or_insert_function(name, fty, 0);
    let ak = ipl_ext_attr_i32();
    if ex < 0 && ak >= 0 { jmc_add_fn_param_attr(f, 2, ak); }
    return f;
}

// computeNumValueSiteCounts
fn ipl_compute_num_value_site_counts(ind: i32) {
    let kind = ipl_cu64(op(ind, 3)) as! i64;
    let index = ipl_cu64(op(ind, 4)) as! i64;
    if kind < 0 || kind > IPVK_LAST { fatal("opt: instrprof: an llvm.instrprof.value.profile value kind out of range"); }
    let r = ipl_pd(ipl_name(ind));
    // (uint32_t)(Index + 1)
    let v = (((index + 1) as! u64) & 0xFFFFFFFF) as i64;
    if v > ipl_ns(r, kind) { ipl_set_ns(r, kind, v); }
}

// lowerValueProfileInst
fn ipl_lower_value_profile(ind: i32) {
    if ipl_correlate != 0 { fatal("opt: instrprof: Value profiling is not yet supported with lightweight instrumentation"); }
    let r = ipl_pd_find(ipl_name(ind));
    if r < 0 || ipl_pd_data[r] < 0 { fatal("opt: instrprof: value profiling detected in function with no counter increment"); }
    let data_var = ipl_pd_data[r];
    let kind = ipl_cu64(op(ind, 3)) as! i64;
    var index = ipl_cu64(op(ind, 4)) as! i64;
    for k in kind { index += ipl_ns(r, k); }
    ipl_irb_before(ind);
    let is_memop = kind == 1;
    let pt = ty_ptr(0);
    let data_ptr = ce_pointer_bitcast_or_addrspacecast(data_var, pt);
    let fty = ty_func_of(T_VOID, [T_I64, pt, T_I32], false);
    let callee = ipl_value_profiling_call(is_memop, fty);
    // the call with the intrinsic's operand bundles (getOperandBundlesAsDefs)
    var opsv: i32[>..<] = [op(ind, 2), data_ptr, c_int(T_I32, ((index as! u64) & 0xFFFFFFFF) as i64)];
    var pairs: i32[>..<] = [];
    let nb = cb_nbundles(ind);
    for k in nb {
        let b0 = cb_bundle_begin(ind, k);
        let cnt = cb_bundle_count(ind, k);
        for j in cnt { opsv.push(op(ind, b0 + j)); }
        pairs.push(cb_bundle_tag(ind, k));
        pairs.push(cnt as i32);
    }
    opsv.push(callee);
    let c = create_inst(OP_CALL, T_VOID, opsv);
    insts[inst_of(c)].ty2 = fty;
    if nb > 0 { cb_set_bundles(c, 3, pairs, 0); }
    irb_insert(c, "", false);
    let ak = ipl_ext_attr_i32();
    if ak >= 0 { jmc_add_call_param_attr(c, 2, ak); }
    inst_erase_from_parent(ind);
}

// lowerCoverageData(CoverageNamesVar)
fn ipl_lower_coverage_data(cov: i32) {
    let names = if ig_has_init(cov) { ig_init(cov) } else { -1 };
    if names < 0 || vals[names].kind != VK_CARRAY { fatal("opt: instrprof: __llvm_coverage_names is not a ConstantArray"); }
    for k in nops(names) {
        let v = strip_pointer_casts(op(names, k));
        if vals[v].kind != VK_GVAR { fatal("opt: instrprof: Missing reference to function name"); }
        ig_set_linkage(v, LK_PRIVATE);
        ipl_ref_names.push(v);
    }
    ig_erase_global(cov, false);
}

// lowerMCDCTestVectorBitmapUpdate
fn ipl_lower_mcdc_tvbitmap_update(u: i32) {
    ipl_irb_before(u);
    let cond_addr = op(u, 3);
    let bitmap_addr = ipl_bitmap_address(u);
    ipl_irb_before(u);
    let temp_ld = ipl_load(T_I32, cond_addr, "mcdc.temp");
    let temp = irb_binop(OP_ADD, temp_ld, op(u, 2), "", false);
    let byte_off = irb_binop(OP_LSHR, temp, c_int(T_I32, 3), "", false);
    let byte_addr = irb_gep(T_I8, bitmap_addr, [byte_off], GEP_INBOUNDS | GEP_NUSW, "", false);   // CreateInBoundsPtrAdd
    let bit = irb_cast(OP_TRUNC, irb_binop(OP_AND, temp, c_int(T_I32, 7), "", false), T_I8, "", false);
    let shifted = irb_binop(OP_SHL, c_int(T_I8, 1), bit, "", false);
    let bits = ipl_load(T_I8, byte_addr, "mcdc.bits");
    if ipl_is_atomic() {
        let masked = irb_binop(OP_AND, bits, shifted, "", false);
        let should = ipl_icmp(33, masked, shifted, "");
        let w = md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, 1)), md_value(c_int(T_I32, 1048575))], false);
        let then_br = split_block_and_insert_if_then(should, u, false, w);
        ipl_irb_before(then_br);
        ipl_atomicrmw(5, byte_addr, shifted);   // or
    } else {
        let r = irb_binop(OP_OR, bits, shifted, "", false);
        ipl_store(r, byte_addr);
    }
    inst_erase_from_parent(u);
}

// ---------------------------------------------------------------------------------------------
// Counters, bitmaps and the profile data variable

// getVarName(Inc, Prefix, Renamed)
fn ipl_var_name(inc: i32, prefix: const u8[:], out: u8[>..]&) -> bool {
    let full = val_name(ipl_name(inc));
    let name = if full.len > 8 { full[8..] } else { full[full.len..] };   // substr(strlen("__profn_"))
    let f = ipl_func_of(inc);
    out.clear();
    out.append(prefix);
    out.append(name);
    if !flag_bool("hash-based-counter-split", true) || !ipl_irpgo_flag_set() || !ipl_can_rename_comdat_func(f) { return false; }
    let post = str(".", ipl_hash(inc));
    if ends_with(name, post[..]) { return true; }
    out.append(post[..]);
    return true;
}

// maybeSetComdat(GV, GO, CounterGroupName)
fn ipl_maybe_set_comdat(gv: i32, go: i32, group: const u8[:]) {
    let need = ipl_needs_comdat_for_counter(go);
    if !(need || ipl_is_elf()) { return; }
    var gname: u8[>..] = [];
    if ipl_is_coff() && ipl_data_ref_by_code { gname.append(val_name(gv)); } else { gname.append(group); }
    let c = ipl_comdat(gname[..]);
    if !need { comdats[c].kind = 3; }   // Comdat::NoDeduplicate
    globs[glob_of(gv)].comdat = c;
    if ipl_is_coff() && gv_linkage(gv) == LK_PRIVATE { ig_set_linkage(gv, LK_INTERNAL); }
}

// setupProfileSection(Inc, IPSK)
fn ipl_setup_profile_section(inc: i32, k: i64) -> i32 {
    let name_ptr = ipl_name(inc);
    let f = ipl_func_of(inc);
    var linkage = gv_linkage(name_ptr);
    var vis = globs[glob_of(name_ptr)].vis;
    if ipl_correlate == 1 && ipl_is_macho() && linkage == LK_PRIVATE { linkage = LK_INTERNAL; }
    if ipl_is_xcoff() { linkage = LK_PRIVATE; vis = 0; }
    var vn: u8[>..] = [];
    var ptr: i32 = -1;
    if k == IPSK_CNTS {
        ipl_var_name(inc, "__profc_", vn);
        // createRegionCounters
        let n = ipl_num_counters(inc) as! i64;
        if inst_iid(inc) == IID_instrprof_cover {
            let ty = ty_array(T_I8, n);
            var es: i32[>..<] = [];
            for j in n { es.push(c_int(T_I8, 255)); }
            ptr = ipl_new_gvar(ty, false, linkage, c_aggregate(ty, es), vn[..]);
            globs[glob_of(ptr)].align = 1;
        } else {
            let ty = ty_array(T_I64, n);
            ptr = ipl_new_gvar(ty, false, linkage, c_null(ty), vn[..]);
            globs[glob_of(ptr)].align = 4;   // Align(8)
        }
    } else {
        ipl_var_name(inc, "__profbm_", vn);
        // createRegionBitmaps
        let ty = ty_array(T_I8, ipl_num_bitmap_bytes(inc) as! i64);
        ptr = ipl_new_gvar(ty, false, linkage, c_null(ty), vn[..]);
        globs[glob_of(ptr)].align = 1;
    }
    ig_set_visibility(ptr, vis);
    globs[glob_of(ptr)].section = ipl_section(k);
    ig_set_linkage(ptr, linkage);
    if ipl_is_gpu() { ipl_fail("profile sections of a GPU profile target"); }
    ipl_maybe_set_comdat(ptr, f, vn[..]);
    return ptr;
}

// the DIBuilder part of getOrCreateRegionCounters / getOrCreateRegionBitmaps with -profile-correlate=debug-info
fn ipl_local_scope_sp(s0: i32) -> i32 {
    var s = s0;
    while s >= 0 && mds[s].kind == MK_DI {
        let k = di_kind(s);
        if k == DIK_SUBPROGRAM { return s; }
        if k != DIK_LEXICALBLOCK && k != DIK_LEXICALBLOCKFILE { return -1; }
        s = di_slot(s, "scope");
    }
    return -1;
}
// DISubprogram::getRawRetainedNodeScope(N) then dyn_cast<DILocalScope>(...)->getSubprogram()
fn ipl_retained_node_sp(n: i32) -> i32 {
    if n < 0 || mds[n].kind != MK_DI { return -1; }
    let k = di_kind(n);
    var sc: i32 = -1;
    if k == DIK_GLOBALVAREXPR {
        let v = di_slot(n, "var");
        if v >= 0 && mds[v].kind == MK_DI { sc = di_slot(v, "scope"); }
    } else if di_field_index(k, "scope") >= 0 {
        sc = di_slot(n, "scope");
    }
    if sc < 0 || mds[sc].kind != MK_DI { return -1; }
    let sk = di_kind(sc);
    if sk != DIK_SUBPROGRAM && sk != DIK_LEXICALBLOCK && sk != DIK_LEXICALBLOCKFILE { return -1; }
    return ipl_local_scope_sp(sc);
}
fn ipl_add_correlation_debug_info(gv: i32, sp: i32, type_name: const u8[:], annots: const i32[:]) {
    let cu = di_slot(sp, "unit");
    // createUnspecifiedType(Name)
    dbgify_slots_begin(DIK_BASICTYPE);
    dbgify_set_int(DIK_BASICTYPE, "tag", 0x3b);
    dbgify_set_str(DIK_BASICTYPE, "name", type_name);
    let dty = dbgify_node(DIK_BASICTYPE, false);
    // DIGlobalVariable::getDistinct(SP, Name, "", SP->getFile(), 0, Ty, IsLocalToUnit, true, ..., Annotations)
    dbgify_slots_begin(DIK_GLOBALVARIABLE);
    dbgify_set_str(DIK_GLOBALVARIABLE, "name", val_name(gv));
    dbgify_set(DIK_GLOBALVARIABLE, "scope", sp);
    dbgify_set(DIK_GLOBALVARIABLE, "file", di_slot(sp, "file"));
    dbgify_set(DIK_GLOBALVARIABLE, "type", dty);
    dbgify_set_int(DIK_GLOBALVARIABLE, "isLocal", if gv_has_local_linkage(gv) { 1 } else { 0 });
    dbgify_set_int(DIK_GLOBALVARIABLE, "isDefinition", 1);
    dbgify_set(DIK_GLOBALVARIABLE, "annotations", md_get(MK_TUPLE, -1, annots, false));
    let dgv = dbgify_node(DIK_GLOBALVARIABLE, true);
    let empty: i32[0] = [];
    let gve = md_get(MK_DI, DIK_GLOBALVAREXPR as i32, [dgv, md_get(MK_DIEXPR, -1, empty[..], false)], false);
    glob_add_md(gv, 0, gve);
    // finalizeSubprogram(SP): the old retained nodes and the tracked one (a SetVector), those of this subprogram
    var rn: i32[>..<] = [];
    let old = di_slot(sp, "retainedNodes");
    if old >= 0 {
        for k in mds[old].nops as i64 {
            let n = md_op(old, k);
            if ipl_retained_node_sp(n) == sp && position(rn, n) < 0 { rn.push(n); }
        }
    }
    if ipl_retained_node_sp(gve) == sp && position(rn, gve) < 0 { rn.push(gve); }
    let t = md_get(MK_TUPLE, -1, rn, false);
    md_ops[mds[sp].ops as i64 + di_field_index(DIK_SUBPROGRAM, "retainedNodes")] = t;
    // finalize()
    if cu >= 0 {
        jmc_retuple(cu, "enums", -1);
        jmc_retuple(cu, "retainedTypes", -1);
        jmc_retuple(cu, "globals", -1);
        jmc_retuple(cu, "imports", -1);
        if di_slot(cu, "macros") >= 0 { jmc_retuple(cu, "macros", -1); }
    }
}

// getOrCreateRegionBitmaps(Inc)
fn ipl_region_bitmaps(inc: i32) -> i32 {
    let name_ptr = ipl_name(inc);
    let r0 = ipl_pd(name_ptr);
    if ipl_pd_bm[r0] >= 0 { return ipl_pd_bm[r0]; }
    let bp = ipl_setup_profile_section(inc, IPSK_BITMAP);
    let r = ipl_pd(name_ptr);
    ipl_pd_bm[r] = bp;
    ipl_pd_nbm[r] = ipl_num_bitmap_bytes(inc) as! i64;
    if ipl_pd_nbm[r] != 0 && ipl_correlate == 1 {
        let sp = func_subprogram(ipl_func_of(inc));
        if sp >= 0 {
            var nm: u8[>..] = [];
            ipl_name_var_init(name_ptr, nm);
            let a0 = md_get(MK_TUPLE, -1, [md_string("Function Name"), md_string(nm[..])], false);
            let a1 = md_get(MK_TUPLE, -1, [md_string("Num Bitmap Bits"), md_value(op(inc, 2))], false);
            ipl_add_correlation_debug_info(bp, sp, "Profile Bitmap Type", [a0, a1]);
        }
        ipl_compiler_used.push(bp);
    }
    return bp;
}

// getOrCreateRegionCounters(Inc)
fn ipl_region_counters(inc: i32) -> i32 {
    let name_ptr = ipl_name(inc);
    let r0 = ipl_pd(name_ptr);
    if ipl_pd_cnts[r0] >= 0 { return ipl_pd_cnts[r0]; }
    let cp = ipl_setup_profile_section(inc, IPSK_CNTS);
    let r = ipl_pd(name_ptr);
    ipl_pd_cnts[r] = cp;
    if ipl_correlate == 1 {
        let sp = func_subprogram(ipl_func_of(inc));
        if sp >= 0 {
            var nm: u8[>..] = [];
            ipl_name_var_init(name_ptr, nm);
            let a0 = md_get(MK_TUPLE, -1, [md_string("Function Name"), md_string(nm[..])], false);
            let a1 = md_get(MK_TUPLE, -1, [md_string("CFG Hash"), md_value(op(inc, 1))], false);
            let a2 = md_get(MK_TUPLE, -1, [md_string("Num Counters"), md_value(op(inc, 2))], false);
            ipl_add_correlation_debug_info(cp, sp, "Profile Data Type", [a0, a1, a2]);
        }
        ipl_compiler_used.push(cp);
    }
    // getOrCreateUniformCounters: GPU targets only
    ipl_create_data_variable(inc);
    return cp;
}

// shouldRecordFunctionAddr(F)
fn ipl_should_record_function_addr(f: i32) -> bool {
    if !ipl_prof_data_referenced_by_code() { return false; }
    let l = gv_linkage(f);
    let linkonce = l == LK_LINKONCE_ANY || l == LK_LINKONCE_ODR;
    let avail = l == LK_AVAILABLE_EXTERNALLY;
    let local = l == LK_INTERNAL || l == LK_PRIVATE;
    if !linkonce && !local && !avail { return true; }
    if avail && aset_has(alist_fn(globs[glob_of(f)].attrs), AK_AlwaysInline) { return false; }
    if local && globs[glob_of(f)].comdat >= 0 { return false; }
    return sc_has_address_taken(f) || linkonce;
}
// shouldUsePublicSymbol(Fn)
fn ipl_should_use_public_symbol(f: i32) -> bool {
    if ig_is_declaration_for_linker(f) { return true; }
    if gv_has_local_linkage(f) { return true; }
    if ig_get_md(f, MDK_TYPE) >= 0 { return true; }
    if globs[glob_of(f)].comdat >= 0 && globs[glob_of(f)].vis == 1 { return true; }
    return false;
}
// getFuncAddrForProfData(Fn)
fn ipl_func_addr_for_prof_data(f: i32) -> i32 {
    if !ipl_should_record_function_addr(f) { return c_null(ty_ptr(0)); }
    if ipl_should_use_public_symbol(f) { return f; }
    // GlobalAlias::create(PrivateLinkage, Fn->getName() + ".local", Fn)
    let fg = glob_of(f);
    let ga = new_glob(VK_ALIAS, ty_ptr(globs[fg].addrspace as i64), -1, 1);
    let ag = glob_of(ga);
    globs[ag].module = ipl_m;
    globs[ag].vty = globs[fg].vty;
    globs[ag].addrspace = globs[fg].addrspace;
    ig_set_linkage(ga, LK_PRIVATE);
    set_op(ga, 0, f);
    module_append_global(ga);
    set_name(ga, str(val_name(f), ".local")[..]);
    if globs[fg].comdat >= 0 {
        ig_set_linkage(ga, gv_linkage(f));
        ig_set_visibility(ga, 1);
    }
    return ga;
}

// getProfileDataTy
fn ipl_profile_data_ty() -> i32 {
    if ipl_data_ty >= 0 { return ipl_data_ty; }
    let ip = ty_int(dl_ptr(0).bits);
    let pt = ty_ptr(0);
    let i16a = ty_array(ty_int(16), IPVK_LAST + 1);
    ipl_data_ty = ipl_struct_of([T_I64, T_I64, ip, ip, ip, pt, pt, T_I32, i16a, ty_int(16), T_I32]);
    return ipl_data_ty;
}

// createDataVariable(Inc)
fn ipl_create_data_variable(inc: i32) {
    if ipl_correlate == 1 { return; }
    let name_ptr = ipl_name(inc);
    let r = ipl_pd(name_ptr);
    if ipl_pd_data[r] >= 0 { return; }
    let f = ipl_func_of(inc);
    var linkage = gv_linkage(name_ptr);
    var vis = globs[glob_of(name_ptr)].vis;
    if ipl_is_xcoff() { linkage = LK_PRIVATE; vis = 0; }
    let need_comdat = ipl_needs_comdat_for_counter(f);
    var cnts_name: u8[>..] = [];
    ipl_var_name(inc, "__profc_", cnts_name);
    var data_name: u8[>..] = [];
    let renamed = ipl_var_name(inc, "__profd_", data_name);
    let pt = ty_ptr(0);
    var values_ptr = c_null(pt);
    var ns: i64 = 0;
    for k in IPVK_LAST + 1 { ns += ipl_ns(r, k); }
    if ns > 0 && ipl_vp_static_alloc() && !ipl_needs_runtime_registration() {
        let vty = ty_array(T_I64, ns);
        var vpn: u8[>..] = [];
        ipl_var_name(inc, "__profvp_", vpn);
        let vv = ipl_new_gvar(vty, false, linkage, c_null(vty), vpn[..]);
        ig_set_visibility(vv, vis);
        ipl_large_section(vv);
        globs[glob_of(vv)].section = ipl_section(IPSK_VALS);
        globs[glob_of(vv)].align = 4;   // Align(8)
        ipl_maybe_set_comdat(vv, f, cnts_name[..]);
        values_ptr = ce_pointer_bitcast_or_addrspacecast(vv, pt);
    }
    let num_counters = ipl_num_counters(inc);
    let counter_ptr = ipl_pd_cnts[r];
    let nbm = ipl_pd_nbm[r];
    let ip = ty_int(dl_ptr(0).bits);
    let i16a = ty_array(ty_int(16), IPVK_LAST + 1);
    let data_ty = ipl_profile_data_ty();
    let func_addr = ipl_func_addr_for_prof_data(f);
    var i16vals: i32[>..<] = [];
    for k in IPVK_LAST + 1 { i16vals.push(c_int(ty_int(16), ipl_ns(r, k) & 0xFFFF)); }
    if ipl_is_gpu() { ipl_fail("profile data of a GPU profile target"); }
    if ns == 0 && !(ipl_data_ref_by_code && need_comdat && !renamed) &&
       (ipl_is_elf() || (!ipl_data_ref_by_code && ipl_is_coff())) {
        linkage = LK_PRIVATE;
        vis = 0;
    }
    let data = ipl_new_gvar(data_ty, false, linkage, -1, data_name[..]);
    let bitmap_ptr = ipl_pd_bm[r];
    var rel_counter: i32 = -1;
    var rel_bitmap = c_int(ip, 0);
    let rel_uniform = c_int(ip, 0);
    var sect = IPSK_DATA;
    if ipl_correlate == 2 {
        sect = IPSK_COVDATA;
        rel_counter = ce_cast(OP_PTRTOINT, counter_ptr, ip);
        if bitmap_ptr >= 0 { rel_bitmap = ce_cast(OP_PTRTOINT, bitmap_ptr, ip); }
    } else if ipl_is_nvptx() {
        rel_counter = ce_cast(OP_PTRTOINT, counter_ptr, ip);
    } else {
        rel_counter = ce_binop(OP_SUB, ce_cast(OP_PTRTOINT, counter_ptr, ip), ce_cast(OP_PTRTOINT, data, ip), 0);
        if bitmap_ptr >= 0 {
            rel_bitmap = ce_binop(OP_SUB, ce_cast(OP_PTRTOINT, bitmap_ptr, ip), ce_cast(OP_PTRTOINT, data, ip), 0);
        }
    }
    var nm: u8[>..] = [];
    ipl_name_var_init(name_ptr, nm);
    let name_ref = md5_hash_u64(nm[..]);
    let fields: i32[11] = [
        c_int(T_I64, name_ref as! i64),
        c_int(T_I64, ipl_hash(inc) as! i64),
        rel_counter,
        rel_uniform,
        rel_bitmap,
        func_addr,
        values_ptr,
        c_int(T_I32, (num_counters & 0xFFFFFFFF) as! i64),
        c_aggregate(i16a, i16vals),
        c_int(ty_int(16), 0),
        c_int(T_I32, nbm & 0xFFFFFFFF)];
    ig_set_initializer(data, c_aggregate(data_ty, fields[..]));
    ig_set_visibility(data, vis);
    globs[glob_of(data)].section = ipl_section(sect);
    globs[glob_of(data)].align = 4;   // INSTR_PROF_DATA_ALIGNMENT 8
    ipl_maybe_set_comdat(data, f, cnts_name[..]);
    let r2 = ipl_pd(name_ptr);
    ipl_pd_data[r2] = data;
    ipl_compiler_used.push(data);
    ig_set_linkage(name_ptr, LK_PRIVATE);
    ipl_ref_names.push(name_ptr);
}

// ---------------------------------------------------------------------------------------------
// Module-level data and runtime plumbing

// emitVNodes
fn ipl_emit_vnodes() {
    if !ipl_vp_static_alloc() { return; }
    if ipl_needs_runtime_registration() { return; }
    var total: i64 = 0;
    for r in ipl_pd_cnts.len { for k in IPVK_LAST + 1 { total += ipl_ns(r, k); } }
    if total == 0 { return; }
    var per: f64 = 1.0;
    if flag_given("vp-counters-per-site") {
        let v, ok = parse_flt(flag_str("vp-counters-per-site"));
        if !ok { fatal(str("opt: for the --vp-counters-per-site option: '", flag_str("vp-counters-per-site"), "' value invalid for floating point argument!")); }
        per = v;
    }
    var n = ((total as f64) * per) as u64;
    if n < 10 {
        let d = ((n & 0xFFFFFFFF) as! u32 as! i32) as i64 * 2;   // (int)NumCounters * 2
        n = (if d > 10 { d } else { 10 }) as! u64;
    }
    let node_ty = ipl_struct_of([T_I64, T_I64, ty_ptr(0)]);
    let nodes_ty = ty_array(node_ty, n as! i64);
    let v = ipl_new_gvar(nodes_ty, false, LK_PRIVATE, c_null(nodes_ty), "__llvm_prf_vnodes");
    ipl_large_section(v);
    globs[glob_of(v)].section = ipl_section(IPSK_VNODES);
    globs[glob_of(v)].align = (log2_exact(dl_align(nodes_ty, true)) + 1) as u8;
    ipl_used.push(v);
}

fn ipl_uleb(out: u8[>..]&, v0: u64) {
    var v = v0;
    loop {
        var b = (v & 0x7f) as u8;
        v = v >> 7;
        if v != 0 { b = b | 0x80; }
        out.push(b);
        if v == 0 { break; }
    }
}

// emitNameData (collectPGOFuncNameStrings / collectGlobalObjectNameStrings)
fn ipl_emit_name_data() {
    if ipl_ref_names.len == 0 { return; }
    var un: u8[>..] = [];
    var nm: u8[>..] = [];
    for g, k in ipl_ref_names {
        if k > 0 { un.push(1); }   // getInstrProfNameSeparator()
        ipl_name_var_init(g, nm);
        un.append(nm[..]);
    }
    var res: u8[>..] = [];
    ipl_uleb(res, un.len as! u64);
    if flag_bool("enable-name-compression", true) {
        let bound = goose_zlib_bound(un.len);
        if bound < 0 { fatal("opt: instrprof: libz.so.1 could not be loaded (the name data is zlib-compressed, as LLVM's opt does)"); }
        var buf: u8[>..] = [];
        buf.resize(bound, 0);
        let clen = goose_zlib_compress(un[..], buf[..], 9);   // BestSizeCompression
        if clen < 0 { fatal(str("opt: instrprof: zlib compress2 failed (", clen, ")")); }
        ipl_uleb(res, clen as! u64);
        res.append(buf[..clen]);
    } else {
        ipl_uleb(res, 0);
        res.append(un[..]);
    }
    let val = ipl_c_string(res[..], false);
    if ipl_is_gpu() { ipl_fail("name data of a GPU profile target"); }
    let nv = ipl_new_gvar(vals[val].ty, true, LK_PRIVATE, val, "__llvm_prf_nm");
    ipl_names_var = nv;
    ipl_names_size = res.len;
    ipl_large_section(nv);
    globs[glob_of(nv)].section = ipl_section(if ipl_correlate == 2 { IPSK_COVNAME } else { IPSK_NAME });
    globs[glob_of(nv)].align = 1;
    ipl_used.push(nv);
    for g in ipl_ref_names { ig_erase_global(g, false); }
}

// emitRegistration
fn ipl_emit_registration() {
    if !ipl_needs_runtime_registration() { return; }
    let pt = ty_ptr(0);
    let empty: i32[0] = [];
    let reg_ty = ty_func_of(T_VOID, empty[..], false);
    let reg_f = ipl_new_function(reg_ty, LK_INTERNAL, "__llvm_profile_register_functions");
    globs[glob_of(reg_f)].unnamed = 2;
    let rt_ty = ty_func_of(T_VOID, [pt], false);
    let rt = ipl_new_function(rt_ty, LK_EXTERNAL, "__llvm_profile_register_function");
    ipl_irb_end(ipl_add_body_block(reg_f));
    for d in ipl_compiler_used {
        if vals[d].kind != VK_FUNC { ipl_call(rt, rt_ty, [ce_pointer_bitcast_or_addrspacecast(d, pt)]); }
    }
    for d in ipl_used {
        if d != ipl_names_var && vals[d].kind != VK_FUNC { ipl_call(rt, rt_ty, [ce_pointer_bitcast_or_addrspacecast(d, pt)]); }
    }
    if ipl_names_var >= 0 {
        let nr_ty = ty_func_of(T_VOID, [pt, T_I64], false);
        let nr = ipl_new_function(nr_ty, LK_EXTERNAL, "__llvm_profile_register_names_function");
        ipl_call(nr, nr_ty, [ce_pointer_bitcast_or_addrspacecast(ipl_names_var, pt), c_int(T_I64, ipl_names_size)]);
    }
    ipl_ret(-1);
}

// emitRuntimeHook
fn ipl_emit_runtime_hook() -> bool {
    if ipl_is_gpu() { return false; }
    if ipl_os == TOS_Linux || ipl_os == TOS_AIX { return false; }
    if ig_module_gvar(ipl_m, "__llvm_profile_runtime", false) >= 0 { return false; }
    let v = ipl_new_gvar(T_I32, false, LK_EXTERNAL, -1, "__llvm_profile_runtime");
    ig_set_visibility(v, 1);
    let is_ps = ipl_arch == TA_x86_64 && ipl_vendor == TV_SCEI && (ipl_os == TOS_PS4 || ipl_os == TOS_PS5);
    if ipl_is_elf() && !is_ps {
        ipl_compiler_used.push(v);
    } else {
        let empty: i32[0] = [];
        let uty = ty_func_of(T_I32, empty[..], false);
        let user = ipl_new_function(uty, LK_LINKONCE_ODR, "__llvm_profile_runtime_user");
        ce_add_fn_attr(user, AK_NoInline);
        ig_set_visibility(user, 1);
        if ipl_supports_comdat() { globs[glob_of(user)].comdat = ipl_comdat(val_name(user)); }
        fn_set_entry_count(user, 0);
        ipl_irb_end(ipl_add_body_block(user));
        let ld = ipl_load(T_I32, v, "");
        ipl_ret(ld);
        ipl_compiler_used.push(user);
    }
    return true;
}

// emitUses
fn ipl_emit_uses() {
    if ipl_is_elf() || ipl_is_macho() || (ipl_is_coff() && !ipl_data_ref_by_code) {
        lt_append_to_used(ipl_m, "llvm.compiler.used", ipl_compiler_used);
    } else {
        lt_append_to_used(ipl_m, "llvm.used", ipl_compiler_used);
    }
    lt_append_to_used(ipl_m, "llvm.used", ipl_used);
}

// emitInitialization (createProfileFileNameVar with Options.InstrProfileOutput = "": nothing)
fn ipl_emit_initialization() {
    // createProfileFileNameVar(M, Options.InstrProfileOutput), not for the context-sensitive lowering
    if !ipl_is_cs() && ipl_opt(32) { ipl_create_profile_file_name_var(flag_str("profile-file")); }
    let reg_f = ig_module_function(ipl_m, "__llvm_profile_register_functions");
    if reg_f < 0 { return; }
    let empty: i32[0] = [];
    let fty = ty_func_of(T_VOID, empty[..], false);
    let f = ipl_new_function(fty, LK_INTERNAL, "__llvm_profile_init");
    globs[glob_of(f)].unnamed = 2;
    ce_add_fn_attr(f, AK_NoInline);
    ipl_irb_end(ipl_add_body_block(f));
    ipl_call(reg_f, globs[glob_of(reg_f)].vty, empty[..]);
    ipl_ret(-1);
    lt_append_to_global_ctors(ipl_m, f, 0);
}

// containsProfilingIntrinsics
fn ipl_contains_profiling_intrinsics() -> bool {
    let names: const u8[:][5] = ["llvm.instrprof.cover", "llvm.instrprof.increment", "llvm.instrprof.increment.step",
                                 "llvm.instrprof.timestamp", "llvm.instrprof.value.profile"];
    for n in names {
        let f = ig_module_function(ipl_m, n);
        if f >= 0 && !ig_use_empty(f) { return true; }
    }
    return false;
}

// lowerIntrinsics(F)
var ipl_pc_ld: i32[>..<];   // PromotionCandidates
var ipl_pc_st: i32[>..<];
fn ipl_lower_intrinsics(f: i32) -> bool {
    var made = false;
    ipl_pc_ld.clear(); ipl_pc_st.clear();
    var list: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if ipl_is_prof_inst(i) { list.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    for i in list {
        ipl_do_sampling(i);
        let id = inst_iid(i);
        if id == IID_instrprof_increment || id == IID_instrprof_increment_step { ipl_lower_increment(i); made = true; }
        else if id == IID_instrprof_timestamp { ipl_lower_timestamp(i); made = true; }
        else if id == IID_instrprof_cover { ipl_lower_cover(i); made = true; }
        else if id == IID_instrprof_value_profile { ipl_lower_value_profile(i); made = true; }
        else if id == IID_instrprof_mcdc_parameters { inst_erase_from_parent(i); made = true; }
        else if id == IID_instrprof_mcdc_tvbitmap_update { ipl_lower_mcdc_tvbitmap_update(i); made = true; }
    }
    if !made { return false; }
    // promoteCounterLoadStores(F) (instrprof_promote.goose)
    if ipl_counter_promotion_enabled() {
        var lds: i32[>..<] = [];
        var sts: i32[>..<] = [];
        for x in ipl_pc_ld { lds.push(x); }
        for x in ipl_pc_st { sts.push(x); }
        ipp_promote_counter_load_stores(f, lds[..], sts[..], ipl_is_atomic());
    }
    return made;
}

// InstrLowerer::lower
fn ipl_lower(m: i32) -> bool {
    ipl_m = m;
    let t = triple_parse(tli_triple_str(m));
    ipl_arch = t.arch; ipl_os = t.os; ipl_vendor = t.vendor; ipl_fmt = t.fmt;
    ipl_pd_row.clear(); ipl_pd_ns0.clear(); ipl_pd_ns1.clear(); ipl_pd_ns2.clear();
    ipl_pd_cnts.clear(); ipl_pd_data.clear(); ipl_pd_bm.clear(); ipl_pd_nbm.clear();
    ipl_bias_fn.clear(); ipl_bias_li.clear();
    ipl_compiler_used.clear(); ipl_used.clear(); ipl_ref_names.clear();
    ipl_names_var = -1; ipl_names_size = 0; ipl_data_ty = -1;
    ipp_total_promoted = 0;
    let pc = flag_str("profile-correlate");
    if pc == "" { ipl_correlate = 0; }
    else if pc == "debug-info" { ipl_correlate = 1; }
    else if pc == "binary" { ipl_correlate = 2; }
    else { fatal(str("opt: for the --profile-correlate option: Cannot find option named '", pc, "'!")); }
    if ipl_correlate == 2 { ipl_fail("-profile-correlate=binary"); }
    if flag_bool("enable-vtable-value-profiling", false) { ipl_fail("vtable value profiling (-enable-vtable-value-profiling)"); }
    ipl_data_ref_by_code = ipl_prof_data_referenced_by_code();
    var made = false;
    let needs_hook = ipl_os != TOS_Fuchsia;   // needsRuntimeHookUnconditionally
    if needs_hook { made = ipl_emit_runtime_hook(); }
    if !ipl_is_cs() && ipl_sampling_enabled() { ipl_create_sampling_var(m); }
    let contains = ipl_contains_profiling_intrinsics();
    let cov = ig_module_gvar(m, "__llvm_coverage_names", true);
    if !contains && cov < 0 { return made; }
    var f = modules[m].first_func;
    while f >= 0 {
        var first: i32 = -1;
        var bb = func_first_block(f);
        while bb >= 0 {
            var i = block_first(bb);
            while i >= 0 {
                let id = inst_iid(i);
                if id == IID_instrprof_value_profile { ipl_compute_num_value_site_counts(i); }
                else {
                    if first < 0 && (id == IID_instrprof_increment || id == IID_instrprof_increment_step || id == IID_instrprof_cover) { first = i; }
                    if id == IID_instrprof_mcdc_parameters { ipl_region_bitmaps(i); }
                }
                i = inst_next(i);
            }
            bb = block_next(bb);
        }
        if first >= 0 { ipl_region_counters(first); }
        f = globs[glob_of(f)].next;
    }
    f = modules[m].first_func;
    while f >= 0 {
        if ipl_lower_intrinsics(f) { made = true; }
        f = globs[glob_of(f)].next;
    }
    if cov >= 0 { ipl_lower_coverage_data(cov); made = true; }
    if !made { return false; }
    ipl_emit_vnodes();
    ipl_emit_name_data();
    if !needs_hook && contains { ipl_emit_runtime_hook(); }
    ipl_emit_registration();
    ipl_emit_uses();
    ipl_emit_initialization();
    return true;
}

// createProfileFileNameVar(M, InstrProfileOutput)
fn ipl_create_profile_file_name_var(out: const u8[:]) {
    if out.len == 0 { return; }
    let init = ipl_c_string(out, true);
    let gv = ipl_new_gvar(vals[init].ty, true, LK_WEAK_ANY, init, "__llvm_profile_filename");
    ig_set_visibility(gv, 1);
    if ipl_supports_comdat() {
        ig_set_linkage(gv, LK_EXTERNAL);
        globs[glob_of(gv)].comdat = ipl_comdat("__llvm_profile_filename");
    }
}

fn instrprof_run_opts(m: i32, opts: i32) -> u32 {
    ipl_opts = opts;
    let pa = instrprof_run(m);
    ipl_opts = 0;
    return pa;
}
// InstrProfilingLoweringPass::run
fn instrprof_run(m: i32) -> u32 {
    let saved_dtu = cu_dtu;
    cu_dtu = false;
    let changed = ipl_lower(m);
    cu_dtu = saved_dtu;
    return if changed { PA_NONE } else { PA_ALL };
}

// StructType::get(Ctx, Elts) (literal, not packed)
fn ipl_struct_of(es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    return ty_struct_run(at, es.len, false);
}

// ---------------------------------------------------------------------------------------------
// Sampling (-sampled-instrumentation): getSampledInstrumentationConfig, createProfileSamplingVar, doSampling

// (BurstDuration, Period, UseShort, IsSimpleSampling, IsFastSampling)
fn ipl_sampling_config() -> i64, i64, bool, bool, bool {
    let burst = flag_int("sampled-instr-burst-duration", 200);
    let period = flag_int("sampled-instr-period", 65536);
    if burst > period { fatal_report("SampledBurstDuration must be less than or equal to SampledPeriod"); }
    if period == 0 || burst == 0 { fatal_report("SampledPeriod and SampledBurstDuration must be greater than 0"); }
    let simple = burst == 1;
    let fast = !simple && period == 65536;
    let use_short = period <= 65535 || fast;
    return burst, period, use_short, simple, fast;
}
fn fatal_report(msg: const u8[:]) { write_stderr(str("LLVM ERROR: ", msg, "\n")); exit(1); }

// createProfileSamplingVar(M)
fn ipl_create_sampling_var(m: i32) {
    let b, p, use_short, simple, fast = ipl_sampling_config();
    let ty = if use_short { ty_int(16) } else { T_I32 };
    let gv = ipl_new_gvar(ty, false, LK_WEAK_ANY, c_int(ty, 0), "__llvm_profile_sampling");
    ig_set_visibility(gv, 0);
    globs[glob_of(gv)].tls = 1;
    if ipl_supports_comdat() {
        ig_set_linkage(gv, LK_EXTERNAL);
        globs[glob_of(gv)].comdat = ipl_comdat("__llvm_profile_sampling");
    }
    lt_append_to_used(m, "llvm.compiler.used", [gv]);
}

// doSampling(I)
fn ipl_do_sampling(i: i32) {
    if !ipl_sampling_enabled() { return; }
    let burst, period, use_short, simple, fast = ipl_sampling_config();
    let ty = if use_short { ty_int(16) } else { T_I32 };
    let sv = ig_module_gvar(ipl_m, "__llvm_profile_sampling", true);
    if sv < 0 { fatal("opt: instrprof: SamplingVar not set properly"); }
    ipl_irb_before(i);
    let ld = irb_load(ty, sv, dl_align(ty, true), false, "", false);
    var incr: i32 = -1;
    var nv: i32 = -1;
    if simple {
        ipl_irb_before(i);
        nv = irb_binop(OP_ADD, ld, c_int(ty, 1), "", false);
        incr = ipl_store(nv, sv);
    } else {
        let cond = ipl_icmp(37, ld, c_int(ty, burst - 1), "");   // ICMP_ULE
        let bw = md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, burst)), md_value(c_int(T_I32, period - burst))], false);
        let then_term = split_block_and_insert_if_then(cond, i, false, bw);
        ipl_irb_before(i);
        nv = irb_binop(OP_ADD, ld, c_int(ty, 1), "", false);
        incr = ipl_store(nv, sv);
        inst_move_before(i, then_term);
    }
    if fast { return; }
    ipl_irb_before(incr);
    let pc = ipl_icmp(35, nv, c_int(ty, period), "");   // ICMP_UGE
    let bw2 = md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, 1)), md_value(c_int(T_I32, period - 1))], false);
    let thenb, elseb, tail = icp_split_if_then_else(pc, incr, bw2);
    let tt = block_terminator(thenb);
    if simple { inst_move_before(i, tt); }
    ipl_irb_before(tt);
    ipl_store(c_int(ty, 0), sv);
    inst_move_before(incr, block_terminator(elseb));
}
