// nsan: port of llvm/lib/Transforms/Instrumentation/NumericalStabilitySanitizer.cpp (NumericalStabilitySanitizerPass::run,
// MappingConfig / ShadowTypeConfig (-nsan-shadow-type-mapping), ValueToShadowMap (getShadowConstant), NsanMemOpFn,
// the NumericalStabilitySanitizer constructor, createShadowArguments, shouldCheckArgs, populateShadowStack,
// emitCheckInternal, emitCheck, emitFCmpCheck, maybeCreateShadowPhi, handleLoad, handleTrunc, handleExt,
// KnownIntrinsic (kWidenedIntrinsics, kLibfuncIntrinsics), maybeHandleKnownCallBase, handleCallBase,
// createShadowValueWithOperandsAvailable, maybeCreateShadowValue, propagateFTStore, propagateNonFTStore,
// propagateShadowValues, moveFastMathFlags, sanitizeFunction, instrumentMemIntrinsic,
// maybeAddSuffixForNsanInterface and the -nsan-* / -check-functions-filter cl::opts).
// Fails loudly where LLVM would assert, crash or build IR that the verifier rejects: a shadow constant LLVM
// cannot build (a ConstantExpr element), a narrowing constant conversion that is not exact (rmTowardZero),
// an FT operand without a shadow that is not an instruction, a known call whose operand count differs from the
// widened signature (invokes and operand bundles), shadow casts in the wrong direction, runtime calls whose
// argument types do not match (the x86_fp80 fcmp failure call with a mapping where shadow(double) differs from
// shadow(long double)), non-FT stores of a zero-sized type, an existing non-variable named like the TLS globals,
// an invalid -check-functions-filter regex.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import gen_tli;
import datalayout;
import tli;
import constfold;
import cfold;
import sroa;
import simplifycfg;
import loopsimplify;
import analyses;
import ipoutil;
import ipo_globals;
import build_libcalls;
import sancov;
import tsan;
import intrinsics;
import autoupgrade;
import apfloat;
import fpu;
import profdata;
import inline_function;
import instrumentor_util;
import printer;

fn nsn_fail(what: const u8[:]) { fatal(str("opt: nsan: ", what, " is not supported by the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// cl::opts

var nsn_mapping: u8[>..];
var nsn_instrument_fcmp: bool = true;
var nsn_truncate_fcmp_eq: bool = true;
var nsn_check_loads: bool = false;
var nsn_check_stores: bool = true;
var nsn_check_ret: bool = true;
var nsn_propagate_non_ft_const: bool = false;
var nsn_filter: i32 = -1;          // the compiled -check-functions-filter (instrumentor_util regex), -1 = none

fn nsn_read_options() {
    nsn_mapping.clear();
    if flag_given("nsan-shadow-type-mapping") { nsn_mapping.append(flag_str("nsan-shadow-type-mapping")); }
    else { nsn_mapping.append("dqq"); }
    nsn_instrument_fcmp = flag_bool("nsan-instrument-fcmp", true);
    nsn_truncate_fcmp_eq = flag_bool("nsan-truncate-fcmp-eq", true);
    nsn_check_loads = flag_bool("nsan-check-loads", false);
    nsn_check_stores = flag_bool("nsan-check-stores", true);
    nsn_check_ret = flag_bool("nsan-check-ret", true);
    nsn_propagate_non_ft_const = flag_bool("nsan-propagate-non-ft-const-stores-as-ft", false);
}

// CheckFunctionsFilter->match(Name)
fn nsn_filter_match(name: const u8[:]) -> bool { inm_rx_match(nsn_filter, name) }

// ---------------------------------------------------------------------------------------------
// MappingConfig. FTValueType: 0 float, 1 double, 2 long double (x86_fp80).

let NSN_SHADOW_SCALE = 2;
let NSN_MAX_VECTOR_WIDTH = 8;
let NSN_MAX_NUM_ARGS = 128;
let NSN_MAX_SHADOW_TYPE_SIZE_BYTES = 16;

var nsn_shadow_ty: i32[>..<];      // per FTValueType
var nsn_shadow_id: u8[>..<];

// ftValueTypeFromType(FT): -1 if not a primitive FT
fn nsn_vt_of(t: i32) -> i64 {
    let k = types[t].kind;
    if k == TK_FLOAT { return 0; }
    if k == TK_DOUBLE { return 1; }
    if k == TK_X86_FP80 { return 2; }
    return -1;
}
// typeFromFTValueType(VT)
fn nsn_vt_type(vt: i64) -> i32 {
    if vt == 0 { return T_FLOAT; }
    if vt == 1 { return T_DOUBLE; }
    return ty_simple(TK_X86_FP80);
}
// typeNameFromFTValueType(VT)
fn nsn_vt_name(vt: i64) -> const u8[:] {
    if vt == 0 { return "float"; }
    if vt == 1 { return "double"; }
    return "longdouble";
}
// Type::getScalarSizeInBits for the FP types
fn nsn_fp_bits(t: i32) -> i64 {
    let k = types[t].kind;
    if k == TK_FLOAT { return 32; }
    if k == TK_DOUBLE { return 64; }
    if k == TK_X86_FP80 { return 80; }
    return 128;
}

// MappingConfig::MappingConfig
fn nsn_mapping_config() {
    if nsn_mapping.len != 3 { fatal(str("LLVM ERROR: Invalid nsan mapping: ", nsn_mapping)); }
    nsn_shadow_ty.clear();
    nsn_shadow_id.clear();
    var bits: i64[3] = [0, 0, 0];
    for vt in 3 {
        let id = nsn_mapping[vt];
        var t: i32 = -1;
        if id == 'd' { t = T_DOUBLE; }
        else if id == 'l' { t = ty_simple(TK_X86_FP80); }
        else if id == 'q' { t = ty_simple(TK_FP128); }
        else if id == 'e' { t = ty_simple(TK_PPC_FP128); }
        else { fatal(str("LLVM ERROR: nsan: invalid shadow type id '", nsn_mapping[vt..vt + 1], "'")); }
        let app = nsn_fp_bits(nsn_vt_type(vt));
        let sh = nsn_fp_bits(t);
        if sh > NSN_SHADOW_SCALE * app {
            fatal(str("LLVM ERROR: Invalid nsan mapping f", app, "->f", sh, ": The shadow type size should be at most ",
                      NSN_SHADOW_SCALE, " times the application type size"));
        }
        bits[vt] = sh;
        nsn_shadow_ty.push(t);
        nsn_shadow_id.push(id);
    }
    if bits[0] > bits[1] || bits[1] > bits[2] {
        fatal(str("LLVM ERROR: Invalid nsan mapping: { float->f", bits[0], "; double->f", bits[1], "; long double->f",
                  bits[2], " }"));
    }
}

// MappingConfig::getExtendedFPType(FT): -1 for a non-FT type (scalable vectors included)
fn nsn_ext_type(t: i32) -> i32 {
    let vt = nsn_vt_of(t);
    if vt >= 0 { return nsn_shadow_ty[vt]; }
    if types[t].kind == TK_FVEC {
        let evt = nsn_vt_of(types[t].a);
        if evt < 0 { return -1; }
        return ty_vector(nsn_shadow_ty[evt], types[t].cnt, false);
    }
    return -1;
}
fn nsn_is_ft(t: i32) -> bool { nsn_ext_type(t) >= 0 }

// getMemoryExtentsOrDie(FT): (value type, number of elements)
fn nsn_extents(t: i32) -> i64, i64 {
    let vt = nsn_vt_of(t);
    if vt >= 0 { return vt, 1; }
    if ty_is_vector(t) {
        let evt = nsn_vt_of(types[t].a);
        if evt >= 0 { return evt, types[t].cnt; }
    }
    fatal("internal: nsan: getMemoryExtentsOrDie on an invalid value type");
    return 0, 0;
}

// ---------------------------------------------------------------------------------------------
// ValueToShadowMap: value id -> shadow value id (-1 = none); nsn_keys records the set entries for the reset

var nsn_map: i32[>..<];
var nsn_keys: i32[>..<];

fn nsn_map_clear() {
    for k in nsn_keys { nsn_map[k] = -1; }
    nsn_keys.clear();
}
fn nsn_map_get(v: i32) -> i32 { if (v as i64) < nsn_map.len { nsn_map[v] } else { -1 } }
fn nsn_set_shadow(v: i32, s: i32) {
    while nsn_map.len <= (v as i64) { nsn_map.push(-1); }
    if nsn_map[v] >= 0 { fatal("internal: nsan: duplicate shadow"); }
    nsn_map[v] = s;
    nsn_keys.push(v);
}
// hasShadow(V)
fn nsn_has_shadow(v: i32) -> bool { is_constant(v) || nsn_map_get(v) >= 0 }

// extendConstantFP(CV, To): APFloat::convert with rmTowardZero. Extending is exact; a narrowing conversion
// (a long double shadowed as double) is supported when exact.
fn nsn_extend_fp(c: i32, to: i32) -> i32 {
    let from = types[vals[c].ty].kind as i64;
    let tk = types[to].kind as i64;
    let lo = cint_lo(c);
    let hi = cint_hi(c);
    let rlo, rhi = fp_convert(from, tk, lo, hi);
    if nsn_fp_bits(to) < nsn_fp_bits(vals[c].ty) {
        let p = fp_decompose(from, lo, hi);
        if p.cat != FC_NAN {
            let blo, bhi = fp_convert(tk, from, rlo, rhi);
            if blo != lo || bhi != hi { nsn_fail("a constant whose conversion to a narrower shadow type is inexact (rmTowardZero)"); }
        }
    }
    return c_fp(to, rlo, rhi);
}

// getShadowConstant for a scalar element
fn nsn_shadow_scalar_constant(c: i32) -> i32 {
    let k = vals[c].kind;
    if k == VK_UNDEF || k == VK_POISON { return c_undef(nsn_ext_type(vals[c].ty)); }
    if k == VK_CFP && !ty_is_vector(vals[c].ty) { return nsn_extend_fp(c, nsn_ext_type(vals[c].ty)); }
    nsn_fail("a shadow for a floating-point constant that is not a ConstantFP (getShadowConstant: unimplemented)");
    return -1;
}

// ValueToShadowMap::getShadowConstant(C)
fn nsn_shadow_constant(c: i32) -> i32 {
    let t = vals[c].ty;
    let k = vals[c].kind;
    let et = nsn_ext_type(t);
    if et < 0 { fatal("internal: nsan: a shadow constant of a non-FT type"); }
    if k == VK_UNDEF || k == VK_POISON { return c_undef(et); }
    if !ty_is_vector(t) { return nsn_shadow_scalar_constant(c); }
    if c_is_vector_cfp(c) {
        // ConstantFP::get(VectorTy, APFloat): a splat of the converted element
        let e = c_splat_value(c);
        if e < 0 || vals[e].kind != VK_CFP { fatal("internal: nsan: a vector ConstantFP without a splat value"); }
        return c_splat(et, nsn_extend_fp(e, types[et].a));
    }
    var elems: i32[>..<] = [];
    let n = types[t].cnt;
    for i in n {
        let e = c_aggregate_element(c, i);
        if e < 0 { nsn_fail("a vector constant whose elements cannot be enumerated (getAggregateElement)"); }
        elems.push(nsn_shadow_scalar_constant(e));
    }
    return c_aggregate(et, elems);
}

// getShadow(V)
fn nsn_get_shadow(v: i32) -> i32 {
    if is_constant(v) { return nsn_shadow_constant(v); }
    let s = nsn_map_get(v);
    if s < 0 { fatal("internal: nsan: a value without a shadow"); }
    return s;
}

// ---------------------------------------------------------------------------------------------
// The runtime (FunctionCallees: callee and requested function type)

var nsn_intptr: i32 = -1;
var nsn_store_f: i32[>..<];        // NsanGetShadowPtrForStore[VT]
var nsn_store_t: i32[>..<];
var nsn_load_f: i32[>..<];         // NsanGetShadowPtrForLoad[VT]
var nsn_load_t: i32[>..<];
var nsn_check_f: i32[>..<];        // NsanCheckValue[VT]
var nsn_check_t: i32[>..<];
var nsn_fcmp_f: i32[>..<];         // NsanFCmpFail[VT]
var nsn_fcmp_t: i32[>..<];
var nsn_copy_f: i32[>..<];         // NsanCopyFns: fallback, 4, 8, 16 bytes
var nsn_copy_t: i32[>..<];
var nsn_unk_f: i32[>..<];          // NsanSetUnknownFns: fallback, 4, 8, 16 bytes
var nsn_unk_t: i32[>..<];
var nsn_raw_type_f: i32 = -1;
var nsn_raw_type_t: i32 = -1;
var nsn_raw_f: i32 = -1;
var nsn_raw_t: i32 = -1;
var nsn_ret_tag: i32 = -1;
var nsn_ret_ty: i32 = -1;
var nsn_ret_ptr: i32 = -1;
var nsn_args_tag: i32 = -1;
var nsn_args_ty: i32 = -1;
var nsn_args_ptr: i32 = -1;

// createThreadLocalGV(Name, M, Ty): Module::getOrInsertGlobal with an external initial-exec TLS variable
fn nsn_tls_gv(m: i32, name: const u8[:], ty: i32) -> i32 {
    let v = symtab_lookup(modules[m].symtab, intern(name));
    if v >= 0 {
        if vals[v].kind != VK_GVAR { nsn_fail(str("a module with a non-variable named ", name)); }
        return v;
    }
    let gv = ig_new_gvar(m, ty, false, LK_EXTERNAL, -1, 3, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

// NsanMemOpFn(M, Sized, Fallback, NumArgs)
fn nsn_mem_op_fns(fs: i32[>..<]&, ts: i32[>..<]&, sized: const u8[:], fallback: const u8[:], nargs: i64, attr: i32) {
    fs.clear();
    ts.clear();
    let pt = ty_ptr(0);
    if nargs == 3 {
        let f, t = san_get_or_insert_fn(fallback, T_VOID, [pt, pt, nsn_intptr], attr);
        fs.push(f); ts.push(t);
    } else {
        let f, t = san_get_or_insert_fn(fallback, T_VOID, [pt, nsn_intptr], attr);
        fs.push(f); ts.push(t);
    }
    let sizes: const u8[:][3] = ["4", "8", "16"];
    for s in sizes {
        var nm: u8[>..] = [];
        nm.append(sized);
        nm.append(s);
        if nargs == 3 {
            let f, t = san_get_or_insert_fn(nm, T_VOID, [pt, pt], attr);
            fs.push(f); ts.push(t);
        } else {
            let f, t = san_get_or_insert_fn(nm, T_VOID, [pt], attr);
            fs.push(f); ts.push(t);
        }
    }
}
// NsanMemOpFn::getFunctionFor(MemOpSize): the index
fn nsn_mem_op_index(size: u64) -> i64 {
    if size == 4 { return 1; }
    if size == 8 { return 2; }
    if size == 16 { return 3; }
    return 0;
}

// NumericalStabilitySanitizer::NumericalStabilitySanitizer(M)
fn nsn_init(m: i32) {
    nsn_mapping_config();
    nsn_intptr = ty_int(dl_ptr(0).bits);
    let attr = alist_get([aset_get([attr_enum(AK_NoUnwind)])]);
    nsn_mem_op_fns(nsn_copy_f, nsn_copy_t, "__nsan_copy_", "__nsan_copy_values", 3, attr);
    nsn_mem_op_fns(nsn_unk_f, nsn_unk_t, "__nsan_set_value_unknown_", "__nsan_set_value_unknown", 2, attr);
    let pt = ty_ptr(0);
    nsn_store_f.clear(); nsn_store_t.clear(); nsn_load_f.clear(); nsn_load_t.clear();
    nsn_check_f.clear(); nsn_check_t.clear(); nsn_fcmp_f.clear(); nsn_fcmp_t.clear();
    for vt in 3 {
        let vtn = nsn_vt_name(vt);
        let vtt = nsn_vt_type(vt);
        let f1, t1 = san_get_or_insert_fn(str("__nsan_get_shadow_ptr_for_", vtn, "_store"), pt, [pt, nsn_intptr], attr);
        nsn_store_f.push(f1); nsn_store_t.push(t1);
        let f2, t2 = san_get_or_insert_fn(str("__nsan_get_shadow_ptr_for_", vtn, "_load"), pt, [pt, nsn_intptr], attr);
        nsn_load_f.push(f2); nsn_load_t.push(t2);
        let st = nsn_shadow_ty[vt];
        let id = nsn_mapping[vt..vt + 1];
        let f3, t3 = san_get_or_insert_fn(str("__nsan_internal_check_", vtn, "_", id), T_I32, [vtt, st, T_I32, nsn_intptr], attr);
        nsn_check_f.push(f3); nsn_check_t.push(t3);
        let f4, t4 = san_get_or_insert_fn(str("__nsan_fcmp_fail_", vtn, "_", id), T_VOID, [vtt, vtt, st, st, T_I32, T_I1, T_I1], attr);
        nsn_fcmp_f.push(f4); nsn_fcmp_t.push(t4);
    }
    let f5, t5 = san_get_or_insert_fn("__nsan_internal_get_raw_shadow_type_ptr", pt, [pt], attr);
    nsn_raw_type_f = f5; nsn_raw_type_t = t5;
    let f6, t6 = san_get_or_insert_fn("__nsan_internal_get_raw_shadow_ptr", pt, [pt], attr);
    nsn_raw_f = f6; nsn_raw_t = t6;
    nsn_ret_tag = nsn_tls_gv(m, "__nsan_shadow_ret_tag", nsn_intptr);
    nsn_ret_ty = ty_array(T_I8, NSN_MAX_VECTOR_WIDTH * NSN_MAX_SHADOW_TYPE_SIZE_BYTES);
    nsn_ret_ptr = nsn_tls_gv(m, "__nsan_shadow_ret_ptr", nsn_ret_ty);
    nsn_args_tag = nsn_tls_gv(m, "__nsan_shadow_args_tag", nsn_intptr);
    nsn_args_ty = ty_array(T_I8, NSN_MAX_VECTOR_WIDTH * NSN_MAX_NUM_ARGS * NSN_MAX_SHADOW_TYPE_SIZE_BYTES);
    nsn_args_ptr = nsn_tls_gv(m, "__nsan_shadow_args_ptr", nsn_args_ty);
    nsn_filter = -1;
    let fl = flag_str("check-functions-filter");
    if fl.len > 0 {
        nsn_filter = inm_rx_compile(fl);
        if nsn_filter < 0 { nsn_fail("an invalid -check-functions-filter regular expression"); }
    }
}

// ---------------------------------------------------------------------------------------------
// IRBuilder helpers (unnamed instructions, the ConstantFolder)

// IRBuilder<> B(I): before I with I's debug location
fn nsn_at(i: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
}
// IRBuilder<> B(BB): at the end of BB, no debug location
fn nsn_at_end(bb: i32) {
    irb_set_end(bb);
    irb_dl = -1;
    irb_set_prefix("");
    irb_prefixed = false;
}

// CreateCall(FunctionCallee, Args): the argument types must match (else the verifier rejects LLVM's output)
fn nsn_call(f: i32, t: i32, argsv: const i32[:]) -> i32 {
    if ty_fn_nparams(t) != argsv.len { fatal("internal: nsan: runtime call with a wrong number of arguments"); }
    for a, k in argsv {
        if vals[a].ty != ty_fn_param(t, k as i64) {
            nsn_fail("a runtime call whose argument type does not match (LLVM builds IR the verifier rejects)");
        }
    }
    return san_call(f, t, argsv);
}

// CreateFPExt / CreateFPTrunc (no-op for the same type, constants fold); fails loudly on a cast in the wrong
// direction, which LLVM would build and the verifier reject
fn nsn_fpcast(o: i64, v: i32, t: i32) -> i32 {
    let vt = vals[v].ty;
    if vt == t { return v; }
    let fb = dl_size_bits(ty_scalar(vt));
    let tb = dl_size_bits(ty_scalar(t));
    if (o == OP_FPEXT && fb >= tb) || (o == OP_FPTRUNC && fb <= tb) {
        nsn_fail("a shadow cast in the wrong direction (LLVM builds IR the verifier rejects)");
    }
    return irb_cast(o, v, t, "", false);
}
fn nsn_fpext(v: i32, t: i32) -> i32 { nsn_fpcast(OP_FPEXT, v, t) }
fn nsn_fptrunc(v: i32, t: i32) -> i32 { nsn_fpcast(OP_FPTRUNC, v, t) }

// CreateICmp / CreateFCmp with the ConstantFolder
fn nsn_cmp(o: i64, p: i64, a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_fold_cmp_operands(p, a, b, -1);
        if f >= 0 { return f; }
    }
    let at = vals[a].ty;
    let rt = if ty_is_vector(at) { ty_vector(T_I1, ty_count(at), types[at].kind == TK_SVEC) } else { T_I1 };
    let c = create_inst(o, rt, [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", false);
}
let NSN_ICMP_EQ: i64 = 32;
fn nsn_icmp_eq(a: i32, b: i32) -> i32 { nsn_cmp(OP_ICMP, NSN_ICMP_EQ, a, b) }

// CreateSelect(C, T, F) with the ConstantFolder (ConstantFoldSelectInstruction for a constant condition)
fn nsn_select(c: i32, a: i32, b: i32) -> i32 {
    if is_constant(c) && is_constant(a) && is_constant(b) {
        let r = cf_select(c, a, b);
        if r >= 0 { return r; }
    }
    let iv = create_inst(OP_SELECT, vals[a].ty, [c, a, b]);
    return irb_insert(iv, "", false);
}

// CreateLoad(Ty, Ptr) (ABI alignment) / CreateAlignedLoad(Ty, Ptr, Align(1), Vol)
fn nsn_load(t: i32, p: i32, align: i64, vol: bool) -> i32 { irb_load(t, p, align, vol, "", false) }
fn nsn_load_abi(t: i32, p: i32) -> i32 { irb_load(t, p, dl_align(t, true), false, "", false) }
fn nsn_store_abi(v: i32, p: i32) -> i32 { irb_store(v, p, dl_align(vals[v].ty, true), false) }

// CreateConstGEP2_64(Ty, Ptr, 0, Idx1)
fn nsn_gep2(ty: i32, p: i32, idx: i64) -> i32 {
    let z = c_int(T_I64, 0);
    let o = c_int(T_I64, idx);
    return irb_gep(ty, p, [z, o], 0, "", false);
}

// CreateExtractElement(V, uint64_t Idx)
fn nsn_extract(v: i32, i: i64) -> i32 {
    let idx = c_int(T_I64, i);
    if is_constant(v) { return ce_extractelement(v, idx); }
    let iv = create_inst(OP_EXTRACTELEMENT, types[vals[v].ty].a, [v, idx]);
    return irb_insert(iv, "", false);
}

// CreateCondBr(C, T, F, Weights) / CreateBr(D)
fn nsn_condbr(c: i32, t: i32, f: i32, weights: i32) -> i32 {
    let br = create_inst(OP_CONDBR, T_VOID, [c, t, f]);
    if weights >= 0 { inst_set_md(br, MDK_PROF, weights); }
    return irb_insert(br, "", false);
}
fn nsn_br(d: i32) -> i32 { irb_insert(create_inst(OP_BR, T_VOID, [d]), "", false) }

// ---------------------------------------------------------------------------------------------
// Shadow arguments and checks

// createShadowArguments(F, TLI, Map)
fn nsn_create_shadow_arguments(f: i32) {
    let n = func_nargs(f);
    var any = false;
    for k in n { if nsn_is_ft(vals[func_arg(f, k)].ty) { any = true; } }
    if !any { return; }
    let entry = func_entry(f);
    // IRBuilder<> Builder(&F.getEntryBlock(), F.getEntryBlock().getFirstNonPHIIt()) (the head bit is set)
    let ip = first_non_phi(entry);
    irb_set_at(entry, ip, true);
    if ip < 0 { irb_dl = -1; }
    irb_set_prefix("");
    irb_prefixed = false;
    let l = nsn_load_abi(nsn_intptr, nsn_args_tag);
    let fi = irb_cast(OP_PTRTOINT, f, nsn_intptr, "", false);
    let has = nsn_icmp_eq(l, fi);
    var off: i64 = 0;
    for k in n {
        let a = func_arg(f, k);
        let et = nsn_ext_type(vals[a].ty);
        if et < 0 { continue; }
        let p = nsn_gep2(nsn_args_ty, nsn_args_ptr, off);
        let sl = nsn_load(et, p, 1, false);
        let ext = nsn_fpext(a, et);
        let sh = nsn_select(has, sl, ext);
        nsn_set_shadow(a, sh);
        off += dl_store_size(et);
    }
    let z = c_int(nsn_intptr, 0);
    nsn_store_abi(z, nsn_args_tag);
}

// shouldCheckArgs(CI, TLI, CheckFunctionsFilter)
fn nsn_should_check_args(ci: i32) -> bool {
    let fnv = called_function(ci);
    if nsn_filter >= 0 {
        if fnv < 0 { return false; }
        return nsn_filter_match(val_name(fnv));
    }
    if fnv < 0 { return true; }
    if starts_with(val_name(fnv), "__nsan_") { return false; }
    let id = func_iid(fnv);
    let lf = tli_get_libfunc(fnv);
    if id == 0 && lf < 0 { return true; }
    if id == IID_fabs || lf == LF_fabsf || lf == LF_fabs || lf == LF_fabsl {
        var u = vals[ci].first_use;
        while u >= 0 {
            let usr = uses[u].user;
            if is_inst(usr) && (iop(usr) == OP_ICMP || iop(usr) == OP_FCMP) { return false; }
            u = uses[u].next;
        }
    }
    return true;
}

// CheckLoc: kind 1 ret, 2 arg, 3 load, 4 store, 5 insert; `x` is the argument index or the address
let NSN_LOC_RET: i64 = 1;
let NSN_LOC_ARG: i64 = 2;
let NSN_LOC_LOAD: i64 = 3;
let NSN_LOC_STORE: i64 = 4;
let NSN_LOC_INSERT: i64 = 5;

// CheckLoc::getValue(IntptrTy, Builder)
fn nsn_loc_value(kind: i64, x: i64) -> i32 {
    if kind == NSN_LOC_RET || kind == NSN_LOC_INSERT { return c_int(nsn_intptr, 0); }
    if kind == NSN_LOC_ARG { return c_int(nsn_intptr, x); }
    return irb_cast(OP_PTRTOINT, x as i32, nsn_intptr, "", false);
}

// emitCheckInternal(V, ShadowV, Builder, Loc) for a scalar
fn nsn_check_scalar(v: i32, sv: i32, kind: i64, x: i64) -> i32 {
    if is_constant(v) { return c_int(T_I32, 0); }
    let vt = nsn_vt_of(vals[v].ty);
    if vt < 0 { fatal("internal: nsan: emitCheckInternal on a non-FT scalar"); }
    let kc = c_int(T_I32, kind);
    let lv = nsn_loc_value(kind, x);
    return nsn_call(nsn_check_f[vt], nsn_check_t[vt], [v, sv, kc, lv]);
}

// emitCheckInternal(V, ShadowV, Builder, Loc)
fn nsn_check_internal(v: i32, sv: i32, kind: i64, x: i64) -> i32 {
    if is_constant(v) { return c_int(T_I32, 0); }
    let t = vals[v].ty;
    if nsn_vt_of(t) >= 0 { return nsn_check_scalar(v, sv, kind, x); }
    if types[t].kind == TK_FVEC {
        var r: i32 = -1;
        for i in types[t].cnt {
            let ev = nsn_extract(v, i);
            let esv = nsn_extract(sv, i);
            let c = nsn_check_scalar(ev, esv, kind, x);
            r = if r >= 0 { irb_binop(OP_OR, r, c, "", false) } else { c };
        }
        return r;
    }
    fatal("internal: nsan: emitCheckInternal on an unsupported type");
    return -1;
}

// emitCheck(V, ShadowV, Builder, Loc): the shadow to continue with
fn nsn_emit_check(v: i32, sv: i32, kind: i64, x: i64) -> i32 {
    if is_constant(v) { return sv; }
    if is_inst(v) && nsn_filter >= 0 {
        if !nsn_filter_match(val_name(block_func(inst_parent(v)))) { return sv; }
    }
    let r = nsn_check_internal(v, sv, kind, x);
    let one = c_int(T_I32, 1);
    let eq = nsn_icmp_eq(r, one);
    let ext = nsn_fpext(v, nsn_ext_type(vals[v].ty));
    return nsn_select(eq, ext, sv);
}

// populateShadowStack(CI, TLI, Map)
fn nsn_populate_shadow_stack(ci: i32) {
    if vals[cb_callee(ci)].kind == VK_INLINEASM { return; }
    let n = nops(ci);
    var any = false;
    for k in n { if nsn_is_ft(vals[op(ci, k)].ty) { any = true; } }
    if !any { return; }
    nsn_at(ci);
    var shadows: i32[>..<] = [];
    let check = nsn_should_check_args(ci);
    for k in n {
        let a = op(ci, k);
        if !nsn_is_ft(vals[a].ty) { continue; }
        let sh = nsn_get_shadow(a);
        shadows.push(if check { nsn_emit_check(a, sh, NSN_LOC_ARG, k) } else { sh });
    }
    let fnv = called_function(ci);
    if fnv >= 0 {
        if globs[glob_of(fnv)].intrinsic != 0 || tli_get_libfunc(fnv) >= 0 { return; }
    }
    nsn_store_abi(cb_callee(ci), nsn_args_tag);
    var off: i64 = 0;
    var id: i64 = 0;
    for k in n {
        let a = op(ci, k);
        let et = nsn_ext_type(vals[a].ty);
        if et < 0 { continue; }
        let p = nsn_gep2(nsn_args_ty, nsn_args_ptr, off);
        irb_store(shadows[id], p, 1, false);
        id++;
        off += dl_store_size(et);
    }
}

// emitFCmpCheck's EmitFailCall(L, R, ShadowL, ShadowR, Result, ShadowResult) (FailBuilder is current)
fn nsn_emit_fail_call(l0: i32, r0: i32, sl: i32, sr: i32, res: i32, sres: i32, pred: i64) {
    var l = l0;
    var r = r0;
    let k = types[vals[l].ty].kind;
    var vt: i64 = 0;
    if k == TK_FLOAT { vt = 0; }
    else if k == TK_DOUBLE { vt = 1; }
    else if k == TK_X86_FP80 {
        // TODO in LLVM: the double callee; R is truncated from the (already truncated) L
        vt = 1;
        l = nsn_fptrunc(l, T_DOUBLE);
        r = nsn_fptrunc(l, T_DOUBLE);
    } else {
        fatal("internal: nsan: fcmp failure call on an unsupported type");
    }
    let pc = c_int(T_I32, pred);
    nsn_call(nsn_fcmp_f[vt], nsn_fcmp_t[vt], [l, r, sl, sr, pc, res, sres]);
}

// FCmpInst::isEquality(Pred)
fn nsn_fcmp_is_equality(p: i64) -> bool { p == 1 || p == 6 || p == 9 || p == 14 }

// emitFCmpCheck(FCmp, Map)
fn nsn_emit_fcmp_check(fc: i32) {
    if !nsn_instrument_fcmp { return; }
    let f = block_func(inst_parent(fc));
    if nsn_filter >= 0 && !nsn_filter_match(val_name(f)) { return; }
    let lhs = op(fc, 0);
    if !nsn_is_ft(vals[lhs].ty) { return; }
    let rhs = op(fc, 1);
    let fcmp_bb = inst_parent(fc);
    let next_bb = split_block(fcmp_bb, inst_next(fc), "");
    scf_erase(block_terminator(fcmp_bb));
    let fail_bb = create_block_before(f, next_bb, "");
    let dl = inst_get_md(fc, 0);
    nsn_at_end(fcmp_bb);
    irb_dl = dl;
    var sl = nsn_get_shadow(lhs);
    var sr = nsn_get_shadow(rhs);
    let pred = insts[inst_of(fc)].pred as i64;
    if nsn_fcmp_is_equality(pred) && nsn_truncate_fcmp_eq {
        let ty = vals[sl].ty;
        sl = nsn_fpext(nsn_fptrunc(sl, vals[lhs].ty), ty);
        sr = nsn_fpext(nsn_fptrunc(sr, vals[rhs].ty), ty);
    }
    let sfc = nsn_cmp(OP_FCMP, pred, sl, sr);
    var m = nsn_icmp_eq(fc, sfc);
    if ty_is_vector(vals[m].ty) {
        // CreateAndReduce
        let mt: i32 = vals[m].ty;
        m = irb_intrinsic_call(IID_vector_reduce_and as i64, [mt], [m], []);
    }
    let ws: u64[2] = [(1 << 20) - 1, 1];
    nsn_condbr(m, next_bb, fail_bb, pd_create(ws[..], false));
    nsn_at_end(fail_bb);
    irb_dl = dl;
    let lt = vals[lhs].ty;
    if ty_is_vector(lt) {
        for i in types[lt].cnt {
            let el = nsn_extract(lhs, i);
            let er = nsn_extract(rhs, i);
            let esl = nsn_extract(sl, i);
            let esr = nsn_extract(sr, i);
            let ef = nsn_extract(fc, i);
            let esf = nsn_extract(sfc, i);
            nsn_emit_fail_call(el, er, esl, esr, ef, esf, pred);
        }
    } else {
        nsn_emit_fail_call(lhs, rhs, sl, sr, fc, sfc, pred);
    }
    nsn_br(next_bb);
}

// maybeCreateShadowPhi(Phi, TLI)
fn nsn_maybe_create_shadow_phi(phi: i32) -> i32 {
    let et = nsn_ext_type(vals[phi].ty);
    if et < 0 { return -1; }
    let sp = new_inst(OP_PHI, et, nops(phi));
    vals[sp].nops = 0;
    inst_insert_after(sp, phi);
    return sp;
}

// addrPointsToConstantData(Addr)
fn nsn_addr_points_to_constant_data(a0: i32) -> bool {
    var a = a0;
    if is_inst_op(a, OP_GEP) { a = op(a, 0); }
    if vals[a].kind == VK_GVAR { return globs[glob_of(a)].is_const != 0; }
    return false;
}

// handleLoad(Load, VT, ExtendedVT)
fn nsn_handle_load(ld: i32, vt: i32, et: i32) -> i32 {
    let dl = inst_get_md(ld, 0);
    let nx = inst_next(ld);
    nsn_at(nx);
    irb_dl = dl;
    if nsn_addr_points_to_constant_data(op(ld, 0)) { return nsn_fpext(ld, et); }
    let evt, nelts = nsn_extents(vt);
    let ne = c_int(nsn_intptr, nelts);
    let sp = nsn_call(nsn_load_f[evt], nsn_load_t[evt], [op(ld, 0), ne]);
    let load_bb = inst_parent(ld);
    let f = block_func(load_bb);
    let next_bb = split_block(load_bb, irb_pos, "");
    let shadow_load_bb = create_block_before(f, next_bb, "");
    let fext_bb = create_block_before(f, next_bb, "");
    scf_erase(block_terminator(load_bb));
    nsn_at_end(load_bb);
    irb_dl = dl;
    let nullp = c_null(vals[sp].ty);
    let isnull = nsn_icmp_eq(sp, nullp);
    nsn_condbr(isnull, fext_bb, shadow_load_bb, -1);
    nsn_at_end(shadow_load_bb);
    irb_dl = dl;
    var sl = nsn_load(et, sp, 1, inst_is_volatile(ld));
    if nsn_check_loads { sl = nsn_emit_check(ld, sl, NSN_LOC_LOAD, op(ld, 0) as i64); }
    nsn_br(next_bb);
    nsn_at_end(fext_bb);
    irb_dl = dl;
    let fx = nsn_fpext(ld, et);
    nsn_br(next_bb);
    nsn_at(block_first(next_bb));
    irb_dl = dl;
    let phi: i32 = irb_phi(et, 2, "");
    phi_add_incoming(phi, sl, shadow_load_bb);
    phi_add_incoming(phi, fx, fext_bb);
    return phi;
}

// handleTrunc / handleExt
fn nsn_handle_trunc_ext(i: i32, et: i32, is_trunc: bool) -> i32 {
    let src = op(i, 0);
    let est = nsn_ext_type(vals[src].ty);
    let source = if est >= 0 { nsn_get_shadow(src) } else { src };
    let st = if est >= 0 { est } else { vals[src].ty };
    if st == et { return source; }
    if is_trunc { return nsn_fptrunc(source, et); }
    return nsn_fpext(source, et);
}

// ---------------------------------------------------------------------------------------------
// KnownIntrinsic

// The arity class of a kWidenedIntrinsics base name: 1 unary, 2 binary, 3 ternary, 4 powi; 0 = not in the table
fn nsn_widen_class(base: const u8[:]) -> i64 {
    let unary: const u8[:][15] = ["sqrt", "sin", "cos", "exp", "exp2", "log", "log10", "log2", "fabs", "floor", "ceil",
                                  "trunc", "rint", "nearbyint", "round"];
    let binary: const u8[:][8] = ["pow", "minnum", "maxnum", "minimum", "maximum", "minimumnum", "maximumnum", "copysign"];
    for b in unary { if b == base { return 1; } }
    for b in binary { if b == base { return 2; } }
    if base == "fma" || base == "fmuladd" { return 3; }
    if base == "powi" { return 4; }
    return 0;
}

// KnownIntrinsic::widen(Name): the widened function type (MakeFnTy), -1 if not in the table
fn nsn_widen(name: const u8[:]) -> i32 {
    if !starts_with(name, "llvm.") { return -1; }
    let rest = name[5..];
    var dot: i64 = -1;
    for c, k in rest { if c == '.' { dot = k as i64; } }
    if dot <= 0 { return -1; }
    let base = rest[..dot];
    let sfx = rest[dot + 1..];
    if sfx != "f32" && sfx != "f64" && sfx != "f80" { return -1; }
    let cls = nsn_widen_class(base);
    if cls == 0 { return -1; }
    let w = if sfx == "f32" { T_DOUBLE } else { ty_simple(TK_X86_FP80) };
    var ps: i32[>..<] = [];
    ps.push(w);
    if cls == 4 { ps.push(T_I32); }
    if cls == 2 || cls == 3 { ps.push(w); }
    if cls == 3 { ps.push(w); }
    return ty_func_of(w, ps, false);
}

// KnownIntrinsic::get(LFunc) by the libfunc's standard name: the intrinsic name, "" if none
fn nsn_libfunc_intrinsic(lf: i32, out: u8[>..]&) {
    out.clear();
    let name = TLI_NAMES[lf];
    let same: const u8[:][17] = ["sqrt", "sin", "cos", "pow", "exp", "exp2", "log", "log10", "log2", "fabs", "copysign",
                                 "floor", "ceil", "trunc", "rint", "nearbyint", "round"];
    let lib: const u8[:][4] = ["fmax", "fmin", "fmaximum_num", "fminimum_num"];
    let intr: const u8[:][4] = ["maxnum", "minnum", "maximumnum", "minimumnum"];
    for k in 21 {
        let lb = if k < 17 { same[k] } else { lib[k - 17] };
        let ib = if k < 17 { same[k] } else { intr[k - 17] };
        var sfx: const u8[:] = "";
        if name == lb { sfx = ".f64"; }
        else if name.len == lb.len + 1 && starts_with(name, lb) && name[lb.len] == 'f' { sfx = ".f32"; }
        else if name.len == lb.len + 1 && starts_with(name, lb) && name[lb.len] == 'l' { sfx = ".f80"; }
        if sfx.len > 0 {
            out.append("llvm.");
            out.append(ib);
            out.append(sfx);
            return;
        }
    }
}

// maybeHandleKnownCallBase(Call, VT, ExtendedVT, TLI, Map, Builder): -1 if not a known call
fn nsn_maybe_handle_known_call(call: i32, et: i32) -> i32 {
    let fnv = called_function(call);
    if fnv < 0 { return -1; }
    var wid: i64 = 0;
    var wfty: i32 = -1;
    let id = func_iid(fnv);
    if id != 0 {
        wid = id;
        wfty = nsn_widen(val_name(fnv));
        if wfty < 0 { wfty = globs[glob_of(fnv)].vty; }
    } else {
        let lf = tli_get_libfunc(fnv);
        if lf < 0 { return -1; }
        var nm: u8[>..] = [];
        nsn_libfunc_intrinsic(lf, nm);
        if nm.len == 0 { return -1; }
        wid = intr_lookup(nm);
        wfty = nsn_widen(nm);
        if wid == 0 || wfty < 0 { fatal("internal: nsan: inconsistent KnownIntrinsic tables"); }
    }
    if !intr_signature_valid(wid, wfty) { nsn_fail("a call of an intrinsic whose signature is invalid"); }
    var ov: i32[>..<] = [];
    for t in otys { ov.push(t); }
    let nargs = nops(call) - 1;
    if nargs != ty_fn_nparams(wfty) {
        nsn_fail("a known call whose operand count differs from the intrinsic's parameters (invoke or operand bundles)");
    }
    var argsv: i32[>..<] = [];
    for k in nargs {
        let a = op(call, k);
        let at = vals[a].ty;
        let it = ty_fn_param(wfty, k);
        if at == it { argsv.push(a); continue; }
        let sat = nsn_ext_type(at);
        if sat < 0 { nsn_fail("a known call with a non-FT argument of a different type than the widened intrinsic's"); }
        let sh = nsn_get_shadow(a);
        if sat == it { argsv.push(sh); continue; }
        argsv.push(nsn_fptrunc(sh, it));
    }
    let ic = irb_intrinsic_call(wid, ov, argsv, []);
    if ty_fn_ret(wfty) == et { return ic; }
    return nsn_fpext(ic, et);
}

// handleCallBase(Call, VT, ExtendedVT, TLI, Map, Builder)
fn nsn_handle_call_base(call: i32, et: i32) -> i32 {
    let callee = cb_callee(call);
    if vals[callee].kind == VK_INLINEASM { return nsn_fpext(call, et); }
    let v = nsn_maybe_handle_known_call(call, et);
    if v >= 0 { return v; }
    let l = nsn_load_abi(nsn_intptr, nsn_ret_tag);
    let ci = irb_cast(OP_PTRTOINT, callee, nsn_intptr, "", false);
    let has = nsn_icmp_eq(l, ci);
    let p = nsn_gep2(nsn_ret_ty, nsn_ret_ptr, 0);
    let srv = nsn_load_abi(et, p);
    let ext = nsn_fpext(call, et);
    return nsn_select(has, srv, ext);
}

// ---------------------------------------------------------------------------------------------
// Shadow values

// createShadowValueWithOperandsAvailable(Inst, TLI, Map)
fn nsn_create_shadow_value(i: i32) -> i32 {
    let vt = vals[i].ty;
    let et = nsn_ext_type(vt);
    let o = iop(i);
    if o == OP_LOAD { return nsn_handle_load(i, vt, et); }
    if o == OP_CALL {
        irb_set_at(inst_parent(i), inst_next(i), false);
        irb_set_prefix("");
        irb_prefixed = false;
        irb_dl = inst_get_md(i, 0);
        return nsn_handle_call_base(i, et);
    }
    if o == OP_INVOKE {
        let invoke_bb = inst_parent(i);
        let next_bb = invoke_normal_dest(i);
        let nb = create_block_before(block_func(next_bb), next_bb, "");
        term_replace_successor_with(i, next_bb, nb);
        nsn_at_end(nb);
        irb_dl = inst_get_md(i, 0);
        let sh = nsn_handle_call_base(i, et);
        nsn_br(next_bb);
        block_replace_successors_phi_uses_with(nb, invoke_bb, nb);
        return sh;
    }
    let nx = inst_next(i);
    if nx < 0 { fatal(str("LLVM ERROR: Unimplemented support for ", opcode_name(o))); }
    nsn_at(nx);
    irb_dl = inst_get_md(i, 0);
    if o == OP_FPTRUNC { return nsn_handle_trunc_ext(i, et, true); }
    if o == OP_FPEXT { return nsn_handle_trunc_ext(i, et, false); }
    if o == OP_FNEG {
        let x = nsn_get_shadow(op(i, 0));
        if is_constant(x) { let r = cf_fold_unary(OP_FNEG, x); if r >= 0 { return r; } }
        return irb_insert(create_inst(OP_FNEG, vals[x].ty, [x]), "", false);
    }
    if o == OP_FADD || o == OP_FSUB || o == OP_FMUL || o == OP_FDIV || o == OP_FREM {
        let a = nsn_get_shadow(op(i, 0));
        let b = nsn_get_shadow(op(i, 1));
        return irb_binop(o, a, b, "", false);
    }
    if o == OP_UITOFP || o == OP_SITOFP { return irb_cast(o, op(i, 0), et, "", false); }
    if o == OP_SELECT {
        let a = nsn_get_shadow(op(i, 1));
        let b = nsn_get_shadow(op(i, 2));
        return nsn_select(op(i, 0), a, b);
    }
    if o == OP_FREEZE {
        let x = nsn_get_shadow(op(i, 0));
        return irb_insert(create_inst(OP_FREEZE, vals[x].ty, [x]), "", false);
    }
    if o == OP_EXTRACTELEMENT {
        let x = nsn_get_shadow(op(i, 0));
        let idx = op(i, 1);
        if is_constant(x) && is_constant(idx) { return ce_extractelement(x, idx); }
        return irb_insert(create_inst(OP_EXTRACTELEMENT, types[vals[x].ty].a, [x, idx]), "", false);
    }
    if o == OP_INSERTELEMENT {
        let x = nsn_get_shadow(op(i, 0));
        let e = nsn_get_shadow(op(i, 1));
        let idx = op(i, 2);
        if is_constant(x) && is_constant(e) && is_constant(idx) { return ce_insertelement(x, e, idx); }
        return irb_insert(create_inst(OP_INSERTELEMENT, vals[x].ty, [x, e, idx]), "", false);
    }
    if o == OP_SHUFFLEVECTOR {
        var mask: i32[>..<] = [];
        let n = insts[inst_of(i)].naux as i64;
        for k in n { mask.push(ints[insts[inst_of(i)].aux as i64 + k]); }
        let a = nsn_get_shadow(op(i, 0));
        let b = nsn_get_shadow(op(i, 1));
        return irb_shuffle(a, b, mask, "", false);
    }
    if o == OP_EXTRACTVALUE || o == OP_BITCAST { return nsn_fpext(i, et); }
    fatal(str("LLVM ERROR: Unimplemented support for ", opcode_name(o)));
    return -1;
}

var nsn_dfs: i32[>..<];

// maybeCreateShadowValue(Root, TLI, Map)
fn nsn_maybe_create_shadow_value(root: i32) {
    if !nsn_is_ft(vals[root].ty) { return; }
    if nsn_has_shadow(root) { return; }
    nsn_dfs.clear();
    nsn_dfs.push(root);
    while nsn_dfs.len > 0 {
        let i = nsn_dfs[nsn_dfs.len - 1];
        if nsn_has_shadow(i) { nsn_dfs.pop(); continue; }
        var missing = false;
        for k in nops(i) {
            let x = op(i, k);
            if x < 0 || !nsn_is_ft(vals[x].ty) { continue; }
            if nsn_has_shadow(x) { continue; }
            if !is_inst(x) { nsn_fail("an FT operand without a shadow that is not an instruction"); }
            missing = true;
            nsn_dfs.push(x);
        }
        if missing { continue; }
        let sh = nsn_create_shadow_value(i);
        nsn_set_shadow(i, sh);
        nsn_dfs.pop();
    }
}

// ---------------------------------------------------------------------------------------------
// Propagation

// propagateFTStore(Store, VT, ExtendedVT, Map)
fn nsn_propagate_ft_store(st: i32, vt: i32) {
    let v = op(st, 0);
    let p = op(st, 1);
    nsn_at(st);
    let evt, n = nsn_extents(vt);
    let nc = c_int(nsn_intptr, n);
    let sp = nsn_call(nsn_store_f[evt], nsn_store_t[evt], [p, nc]);
    var ss = nsn_get_shadow(v);
    if !func_has_fn_attr(block_func(inst_parent(st)), AK_OptimizeNone) && nsn_check_stores {
        ss = nsn_emit_check(v, ss, NSN_LOC_STORE, p as i64);
    }
    irb_store(ss, sp, 1, inst_is_volatile(st));
}

// propagateNonFTStore(Store, VT, Map)
fn nsn_propagate_non_ft_store(st: i32, vt: i32) {
    let p = op(st, 1);
    nsn_at(inst_next(st));
    irb_dl = inst_get_md(st, 0);
    let size = dl_store_size(vt);
    let vsize = c_int(nsn_intptr, size);
    let v = op(st, 0);
    if is_inst_op(v, OP_LOAD) {
        if size == 0 { nsn_fail("a store of a zero-sized value loaded from memory"); }
        let sty = ty_int(8 * size);
        let svy = ty_int(8 * NSN_SHADOW_SCALE * size);
        // IRBuilder<> LoadBuilder(Load->getNextNode()): that instruction's debug location
        let sbb = irb_bb; let spos = irb_pos; let sdl = irb_dl;
        nsn_at(inst_next(v));
        let src = op(v, 0);
        let c1 = nsn_call(nsn_raw_type_f, nsn_raw_type_t, [src]);
        let rst = nsn_load(sty, c1, 1, false);
        let c2 = nsn_call(nsn_raw_f, nsn_raw_t, [src]);
        let rsv = nsn_load(svy, c2, 1, false);
        irb_bb = sbb; irb_pos = spos; irb_head = false; irb_dl = sdl;
        let c3 = nsn_call(nsn_raw_type_f, nsn_raw_type_t, [p]);
        irb_store(rst, c3, 1, false);
        let c4 = nsn_call(nsn_raw_f, nsn_raw_t, [p]);
        irb_store(rsv, c4, 1, false);
        return;
    }
    let k = vals[v].kind;
    if nsn_propagate_non_ft_const && is_constant(v) {
        var bt: i32 = -1;
        if k == VK_CINT || k == VK_CDVECTOR {
            let bits = ty_bits(ty_scalar(vals[v].ty));
            if bits == 32 { bt = T_FLOAT; }
            else if bits == 64 { bt = T_DOUBLE; }
            else if bits == 80 { bt = ty_simple(TK_X86_FP80); }
            if bt >= 0 && ty_is_vector(vals[v].ty) { bt = ty_vector(bt, ty_count(vals[v].ty), types[vals[v].ty].kind == TK_SVEC); }
        }
        if bt >= 0 {
            let evt, n = nsn_extents(bt);
            let nc = c_int(nsn_intptr, n);
            let sp = nsn_call(nsn_store_f[evt], nsn_store_t[evt], [p, nc]);
            let ext = nsn_ext_type(bt);
            if ext < 0 { nsn_fail("a constant store bitcast to a scalable FT vector"); }
            let bc = irb_cast(OP_BITCAST, v, bt, "", false);
            let sh = nsn_fpext(bc, ext);
            irb_store(sh, sp, 1, inst_is_volatile(st));
            return;
        }
    }
    nsn_call(nsn_unk_f[0], nsn_unk_t[0], [p, vsize]);
}

// CreateIntCast(V, IntptrTy, isSigned = false)
fn nsn_int_cast(v: i32) -> i32 {
    let vb = ty_bits(vals[v].ty);
    let tb = ty_bits(nsn_intptr);
    if vb < tb { return irb_cast(OP_ZEXT, v, nsn_intptr, "", false); }
    if vb > tb { return irb_cast(OP_TRUNC, v, nsn_intptr, "", false); }
    return v;
}

// GetMemOpSize(V)
fn nsn_mem_op_size(v: i32) -> u64 {
    if vals[v].kind == VK_CINT && !ty_is_vector(vals[v].ty) && ty_bits(vals[v].ty) <= 64 { return cint_lo(v); }
    return 0;
}

// instrumentMemIntrinsic(MI)
fn nsn_instrument_mem_intrinsic(mi: i32, id: i32) {
    nsn_at(mi);
    let k = nsn_mem_op_index(nsn_mem_op_size(op(mi, 2)));
    if id == IID_memset || id == IID_memset_inline {
        if ty_fn_nparams(nsn_unk_t[k]) == 1 { nsn_call(nsn_unk_f[k], nsn_unk_t[k], [op(mi, 0)]); }
        else { let s = nsn_int_cast(op(mi, 2)); nsn_call(nsn_unk_f[k], nsn_unk_t[k], [op(mi, 0), s]); }
    } else {
        if ty_fn_nparams(nsn_copy_t[k]) == 2 { nsn_call(nsn_copy_f[k], nsn_copy_t[k], [op(mi, 0), op(mi, 1)]); }
        else { let s = nsn_int_cast(op(mi, 2)); nsn_call(nsn_copy_f[k], nsn_copy_t[k], [op(mi, 0), op(mi, 1), s]); }
    }
}

// maybeAddSuffixForNsanInterface(CI)
fn nsn_maybe_add_suffix(ci: i32) {
    let fnv = called_function(ci);
    if fnv < 0 { return; }
    if val_name(fnv) != "__nsan_dump_shadow_mem" { return; }
    if cb_nargs(ci) != 4 { nsn_fail("a call of __nsan_dump_shadow_mem without 4 arguments"); }
    let ids: i64 = ((nsn_shadow_id[2] as i64) << 16) | ((nsn_shadow_id[1] as i64) << 8) | (nsn_shadow_id[0] as i64);
    set_op(ci, 3, c_int(nsn_intptr, ids));
}

// propagateShadowValues(Inst, TLI, Map)
fn nsn_propagate(i: i32) {
    let o = iop(i);
    if o == OP_STORE {
        let vt = vals[op(i, 0)].ty;
        if nsn_is_ft(vt) { nsn_propagate_ft_store(i, vt); } else { nsn_propagate_non_ft_store(i, vt); }
        return;
    }
    if o == OP_FCMP { nsn_emit_fcmp_check(i); return; }
    if o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR {
        nsn_maybe_add_suffix(i);
        if o == OP_CALL { tsn_maybe_mark_nobuiltin(i); }
        if o == OP_CALL {
            let cf = called_function(i);
            if cf >= 0 {
                let id = func_iid(cf) as i32;
                if is_mem_intrinsic_id(id) { nsn_instrument_mem_intrinsic(i, id); return; }
            }
        }
        nsn_populate_shadow_stack(i);
        return;
    }
    if o == OP_RET {
        if !nsn_check_ret || nops(i) == 0 { return; }
        let rv = op(i, 0);
        if !nsn_is_ft(vals[rv].ty) { return; }
        var rs = nsn_get_shadow(rv);
        nsn_at(i);
        rs = nsn_emit_check(rv, rs, NSN_LOC_RET, 0);
        let f = block_func(inst_parent(i));
        let fa = irb_cast(OP_PTRTOINT, f, nsn_intptr, "", false);
        nsn_store_abi(fa, nsn_ret_tag);
        let p = nsn_gep2(nsn_ret_ty, nsn_ret_ptr, 0);
        nsn_store_abi(rs, p);
        return;
    }
    if o == OP_INSERTVALUE {
        let v = op(i, 1);
        if !nsn_is_ft(vals[v].ty) { return; }
        nsn_at(i);
        nsn_emit_check(v, nsn_get_shadow(v), NSN_LOC_INSERT, 0);
    }
}

// sanitizeFunction(F, TLI)
fn nsn_sanitize_function(f: i32) -> bool {
    if !func_has_fn_attr(f, AK_SanitizeNumericalStability) || func_is_decl(f) { return false; }
    if val_name(f) == "nsan.module_ctor" { return false; }
    var orig: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { orig.push(i); i = inst_next(i); }
        bb = block_next(bb);
    }
    // moveFastMathFlags
    var fmf: u8 = 0;
    if fn_str_is_true(f, "no-signed-zeros-fp-math") { fn_remove_str(f, "no-signed-zeros-fp-math"); fmf = FMF_NSZ; }
    if fmf != 0 { for i in orig { if is_fp_math_operator(i) { insts[inst_of(i)].fmf = insts[inst_of(i)].fmf | fmf; } } }
    nsn_map_clear();
    var phis: i32[>..<] = [];
    nsn_create_shadow_arguments(f);
    for i in orig {
        if iop(i) == OP_PHI {
            let sp = nsn_maybe_create_shadow_phi(i);
            if sp >= 0 { phis.push(i); nsn_set_shadow(i, sp); }
        }
    }
    for i in orig { nsn_maybe_create_shadow_value(i); }
    for i in orig { nsn_propagate(i); }
    for p in phis {
        let sp = nsn_get_shadow(p);
        for k in nops(p) { phi_add_incoming(sp, nsn_get_shadow(op(p, k)), op_aux(p, k)); }
    }
    let changed = nsn_keys.len > 0;
    irb_dl = -1;
    return changed;
}

// NumericalStabilitySanitizerPass::run(M, MAM)
fn nsan_run(m: i32) -> u32 {
    nsn_read_options();
    tsn_get_or_create_ctor(m, "nsan.module_ctor", "__nsan_init");
    nsn_init(m);
    var f = modules[m].first_func;
    while f >= 0 {
        tli_cur_fn = f;
        tli_init(m);
        nsn_sanitize_function(f);
        f = globs[glob_of(f)].next;
    }
    irb_dl = -1;
    return PA_NONE;
}
