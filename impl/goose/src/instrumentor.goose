// instrumentor: port of llvm/lib/Transforms/IPO/Instrumentor.cpp (InstrumentorImpl: shouldInstrumentTarget /
// Function / GlobalVariable, instrumentInstruction, instrumentFunction, instrumentModule, instrument;
// InstrumentorPass::run; tryToCast, getSubTypeID, createValuePack, readValuePack; IRTCallDescription
// createLLVMSignature / createLLVMCall; InstrumentationConfig::getBasePointerInfo / getGlobalString; the
// getters and setters of every opportunity, GlobalVarIO::setAddress) with InstrumentorIRBuilderTy
// (llvm/include/llvm/Transforms/IPO/InstrumentorUtils.h: getAlloca / returnAllocas / eraseLater, the insertion
// callback that records the epoch of every instruction the builder inserts) and evaluateFilter
// (llvm/lib/Transforms/IPO/InstrumentorUtils.cpp). The configuration, the JSON files and the runtime stubs are
// instrumentor_cfg.goose; the filter language, Regex and demangle instrumentor_util.goose.
//
// The IR builder is sroa.goose's irb_* (IRBuilder<ConstantFolder>); with irb_track set, irb_insert records every
// instruction it inserts in irb_tracked, which inm_sync stamps with the current epoch (NewInsts).
// Not ported (fail loudly): named sync scopes other than singlethread / system, alloca array sizes wider than
// i64, base pointer info that is disabled or cannot be placed (LLVM dereferences a null type there), replacing a
// value used by a constant.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_iids;
import gen_attrs;
import datalayout;
import dinfo;
import mem2reg;
import sroa;
import vt;
import gvn;
import ipo_globals;
import ipo_args;
import build_libcalls;
import intrinsics;
import ltt;
import instsimplify;
import instrumentor_json;
import instrumentor_util;
import instrumentor_cfg;

// ---------------------------------------------------------------------------------------------
// InstrumentorIRBuilderTy state

var inm_epoch: i64 = 0;
var inm_ni: i32[>..<];             // NewInsts: the epoch per value id, -1 = absent
var inm_erasable: i32[>..<];       // ErasableInstructions
// AllocaMap: the available allocas, (function, alloc size) per entry; a key's list is its subsequence
var inm_av_fn: i32[>..<];
var inm_av_size: i64[>..<];
var inm_av_ai: i32[>..<];
// UsedAllocas
var inm_used_ai: i32[>..<];
var inm_used_fn: i32[>..<];
var inm_used_size: i64[>..<];
// getIdFromEpoch's static EpochIdMap / GlobalId (process-wide)
var inm_eid_epoch: i64[>..<];
var inm_eid_id: i64[>..<];
var inm_global_id: i64 = 0;

// InstrumentationCaches: one frame per InstrumentationCaches object; entries keyed by (epoch, IO name, arg name)
var inm_cache_frame_next: i32 = 0;
var inm_ce_frame: i32[>..<];
var inm_ce_epoch: i64[>..<];
var inm_ce_io: u8[>..<];
var inm_ce_arg: i32[>..<];
var inm_ce_ind: bool[>..<];
var inm_ce_val: i32[>..<];

// InstrumentationConfig caches (kept across configurations)
var inm_gs_key: i32[>..<];         // GlobalStringsMap
var inm_gs_val: i32[>..<];
var inm_cg_key: i32[>..<];         // ConstantGlobalsCache
var inm_cg_val: i32[>..<];
var inm_uo: i32[>..<];             // UnderlyingObjsMap by value id
var inm_bpi_obj: i32[>..<];        // BasePointerInfoMap
var inm_bpi_fn: i32[>..<];
var inm_bpi_val: i32[>..<];

// InstrumentorImpl
var inm_pre_io: i32[70] = [-1; 70];     // InstChoicesPRE by opcode
var inm_post_io: i32[70] = [-1; 70];
var inm_fn_rx: i32 = -1;           // ParsedFunctionRegex (start state; -1 = invalid)
var inm_fn_rx_pat: u8[>..];
var inm_pstack: i32[>..<];         // the CallParams of the createLLVMCall calls in progress
var inm_filter_active: bool = false;

fn inm_sync() {
    while inm_ni.len < vals.len { inm_ni.push(-1); }
    for iv in irb_tracked { inm_ni[iv] = inm_epoch as i32; }
    irb_tracked.clear();
}
fn inm_ni_set(iv: i32) { inm_sync(); inm_ni[iv] = inm_epoch as i32; }
// NewInsts.lookup(I): 0 when absent
fn inm_ni_lookup(iv: i32) -> i64 { inm_sync(); if inm_ni[iv] < 0 { 0 } else { inm_ni[iv] as i64 } }
fn inm_ni_contains(iv: i32) -> bool { inm_sync(); inm_ni[iv] >= 0 }
fn inm_next_epoch() { inm_sync(); inm_epoch++; }

fn inm_id_from_epoch(e: i64) -> i64 {
    for k in inm_eid_epoch.len { if inm_eid_epoch[k] == e { return inm_eid_id[k]; } }
    inm_global_id++;
    inm_eid_epoch.push(e);
    inm_eid_id.push(inm_global_id);
    return inm_global_id;
}

fn inm_new_frame() -> i32 { inm_cache_frame_next++; return inm_cache_frame_next; }
// the slot of (frame, epoch, io, arg) in the direct (ind = false) or indirect cache; -1 if absent
fn inm_cache_find(fr: i32, io: i32, arg: i32, ind: bool) -> i64 {
    let kind = inm_ios[io].kind;
    var k = inm_ce_frame.len - 1;
    while k >= 0 && inm_ce_epoch[k] == inm_epoch {
        if inm_ce_frame[k] == fr && inm_ce_io[k] == kind && inm_ce_arg[k] == arg && inm_ce_ind[k] == ind { return k; }
        k--;
    }
    return -1;
}
fn inm_cache_get(fr: i32, io: i32, arg: i32, ind: bool) -> i32 {
    let k = inm_cache_find(fr, io, arg, ind);
    return if k < 0 { -1 } else { inm_ce_val[k] };
}
fn inm_cache_set(fr: i32, io: i32, arg: i32, ind: bool, v: i32) {
    let k = inm_cache_find(fr, io, arg, ind);
    if k >= 0 { inm_ce_val[k] = v; return; }
    if inm_ce_epoch.len > 0 && inm_ce_epoch[inm_ce_epoch.len - 1] != inm_epoch {
        // entries of older epochs are never looked up again
        inm_ce_frame.clear(); inm_ce_epoch.clear(); inm_ce_io.clear(); inm_ce_arg.clear(); inm_ce_ind.clear(); inm_ce_val.clear();
    }
    inm_ce_frame.push(fr); inm_ce_epoch.push(inm_epoch); inm_ce_io.push(inm_ios[io].kind); inm_ce_arg.push(arg);
    inm_ce_ind.push(ind); inm_ce_val.push(v);
}

// ---------------------------------------------------------------------------------------------
// IRBuilder helpers

struct InmIp { bb: i32, pos: i32, head: bool, dl: i32 }
fn inm_save_ip() -> InmIp { InmIp { bb: irb_bb, pos: irb_pos, head: irb_head, dl: irb_dl } }
fn inm_restore_ip(ip: InmIp) { irb_bb = ip.bb; irb_pos = ip.pos; irb_head = ip.head; irb_dl = ip.dl; }
fn inm_fn() -> i32 { block_func(irb_bb) }
// ensureDbgLoc
fn inm_ensure_dbg_loc() {
    if irb_dl >= 0 { return; }
    let sp = dinfo_func_subprogram(inm_fn());
    if sp >= 0 { irb_dl = di_location_get(0, 0, sp, -1, false); }
}
// SetInsertPoint(I)
fn inm_set_before(i: i32) { irb_set_before(i); }
// BasicBlock::getFirstNonPHIOrDbgOrAlloca (-1 = end)
fn inm_first_non_phi_or_dbg_or_alloca(bb: i32) -> i32 {
    var i = first_non_phi(bb);
    if i < 0 { return -1; }
    if inst_is_eh_pad(i) { i = inst_next(i); }
    if bb == func_entry(block_func(bb)) {
        while i >= 0 && (iop(i) == OP_ALLOCA || inst_iid(i) == IID_pseudoprobe as i32) {
            if iop(i) == OP_ALLOCA && !is_static_alloca(i) { break; }
            i = inst_next(i);
        }
    }
    return i;
}
// SetInsertPointPastAllocas(F): the debug location stays
fn inm_set_past_allocas(f: i32) {
    let e = func_entry(f);
    irb_bb = e;
    irb_pos = inm_first_non_phi_or_dbg_or_alloca(e);
    irb_head = false;
}
// SetInsertPoint(BasicBlock::iterator IP) on getFirstNonPHIOrDbgOrAlloca()
fn inm_set_at_iter(bb: i32, pos: i32) {
    if pos < 0 { fatal("instrumentor: an insertion point at the end of a block (LLVM dereferences end())"); }
    irb_set_at(bb, pos, false);
}
fn inm_abi_align(t: i32) -> i64 { dl_align(t, true) }
fn inm_ci(t: i32, v: i64) -> i32 { c_int(t, v) }
fn inm_inst_align(i: i32) -> i64 { let a = insts[inst_of(i)].align; if a == 0 { 1 } else { (1 as i64) << (a - 1) as i64 } }

// Type::getTypeID
fn inm_type_id(t: i32) -> i64 {
    let k = ty_kind(t);
    if k == TK_HALF { return 0; } if k == TK_BFLOAT { return 1; } if k == TK_FLOAT { return 2; }
    if k == TK_DOUBLE { return 3; } if k == TK_X86_FP80 { return 4; } if k == TK_FP128 { return 5; }
    if k == TK_PPC_FP128 { return 6; } if k == TK_VOID { return 7; } if k == TK_LABEL { return 8; }
    if k == TK_METADATA { return 9; } if k == TK_X86_AMX { return 10; } if k == TK_TOKEN { return 11; }
    if k == TK_INT { return 12; } if k == TK_BYTE { return 13; } if k == TK_FUNC { return 14; }
    if k == TK_PTR { return 15; } if k == TK_STRUCT { return 16; } if k == TK_ARRAY { return 17; }
    if k == TK_FVEC { return 18; } if k == TK_SVEC { return 19; }
    return 21;
}
// getSubTypeID
fn inm_sub_type_id(op_ty: i32, req: i32) -> i32 {
    let k = ty_kind(op_ty);
    if k == TK_ARRAY || k == TK_FVEC || k == TK_SVEC { return inm_ci(req, inm_type_id(ty_elem(op_ty))); }
    return inm_ci(req, -1);
}
fn inm_is_agg_or_vec(t: i32) -> bool { let k = ty_kind(t); k == TK_STRUCT || k == TK_ARRAY || k == TK_FVEC || k == TK_SVEC }
fn inm_is_fp(t: i32) -> bool { ty_is_fp(t) }
fn inm_int_cast(v: i32, t: i32) -> i32 {
    // CreateIntCast(V, DestTy, isSigned = false)
    let vb = ty_bits(vals[v].ty);
    let tb = ty_bits(t);
    if vb == tb { return irb_cast(OP_BITCAST, v, t, "", false); }
    return irb_cast(if vb > tb { OP_TRUNC } else { OP_ZEXT }, v, t, "", false);
}
// tryToCast(IRB, V, Ty, DL, AllowTruncate)
recursive fn inm_try_to_cast(v: i32, t: i32, allow_trunc: bool) -> i32 {
    if v < 0 { fatal("internal: instrumentor: tryToCast of a null value"); }
    let vt = vals[v].ty as i32;
    if vt == t { return v; }
    if inm_is_agg_or_vec(vt) { return v; }
    let req = dl_size_bits(t);
    let val = dl_size_bits(vt);
    let should_trunc = req < val;
    if should_trunc && !allow_trunc { return v; }
    if should_trunc {
        var iv = v;
        if inm_is_fp(vt) { iv = irb_cast(OP_BITCAST, v, ty_int(val), "", false); }
        return inm_try_to_cast(inm_int_cast(iv, ty_int(req)), t, allow_trunc);
    }
    if ty_kind(vt) == TK_PTR && ty_kind(t) == TK_PTR { return irb_ptr_cast(v, t, ""); }
    if ty_is_int(vt) && ty_is_int(t) { return inm_int_cast(v, t); }
    if inm_is_fp(vt) && (ty_is_int(t) || ty_kind(t) == TK_PTR) {
        return inm_try_to_cast(irb_cast(OP_BITCAST, v, ty_int(val), "", false), t, allow_trunc);
    }
    if ty_is_int(vt) && inm_is_fp(t) {
        if val == req { return irb_cast(OP_BITCAST, v, t, "", false); }
        return inm_try_to_cast(inm_int_cast(v, ty_int(req)), t, allow_trunc);
    }
    // CreateBitOrPointerCast
    if ty_kind(vt) == TK_PTR && ty_is_int(t) { return irb_cast(OP_PTRTOINT, v, t, "", false); }
    if ty_is_int(vt) && ty_kind(t) == TK_PTR { return irb_cast(OP_INTTOPTR, v, t, "", false); }
    return irb_cast(OP_BITCAST, v, t, "", false);
}
// forceCast
fn inm_force_cast(v: i32, t: i32) -> i32 {
    if vals[v].ty == T_VOID { return if t == T_VOID { v } else { c_null(t) }; }
    return inm_try_to_cast(v, t, false);
}

// InstrumentorIRBuilderTy::getAlloca(Fn, Ty, MatchType = false)
fn inm_get_alloca(f: i32, t: i32) -> i32 {
    let size = dl_alloc_size(t);
    var first: i64 = -1;
    var last: i64 = -1;
    for k in inm_av_ai.len {
        if inm_av_fn[k] == f && inm_av_size[k] == size { if first < 0 { first = k; } last = k; }
    }
    var ai: i32 = -1;
    if first >= 0 {
        ai = inm_av_ai[first];
        inm_av_ai[first] = inm_av_ai[last];
        remove_at(inm_av_fn, last); remove_at(inm_av_size, last); remove_at(inm_av_ai, last);
    } else {
        // new AllocaInst(Ty, AllocaAS, "", Fn->getEntryBlock().begin()): not through the builder
        ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
        insts[inst_of(ai)].ty2 = t;
        insts[inst_of(ai)].as_ = dl_alloca_addr_space as i32;
        sr_set_inst_align(ai, dl_align(t, false));
        let e = func_entry(f);
        inst_insert_before_head(ai, block_first(e));
    }
    inm_used_ai.push(ai); inm_used_fn.push(f); inm_used_size.push(size);
    return ai;
}
fn inm_return_allocas() {
    for k in inm_used_ai.len { inm_av_fn.push(inm_used_fn[k]); inm_av_size.push(inm_used_size[k]); inm_av_ai.push(inm_used_ai[k]); }
    inm_used_ai.clear(); inm_used_fn.clear(); inm_used_size.clear();
}

// IRBuilder::CreateGlobalString(S, Name, AddressSpace, M)
fn inm_create_global_string(s: const u8[:], name: const u8[:], as_: i64) -> i32 {
    var els: i32[>..<] = [];
    for b in s { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let init = c_aggregate(ty_array(T_I8, els.len), els);
    let gv = ig_new_gvar(cur_module, vals[init].ty, true, LK_PRIVATE, init, 0, as_);
    let g = glob_of(gv);
    globs[g].unnamed = 2;
    // setAlignment(DL.getPrefTypeAlign(Int8Ty))
    globs[g].align = (log2_exact(dl_align(T_I8, false)) + 1) as u8;
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}
// InstrumentationConfig::getGlobalString
fn inm_global_string(s: const u8[:]) -> i32 {
    let key = intern(s);
    for k in inm_gs_key.len { if inm_gs_key[k] == key { return inm_gs_val[k]; } }
    var v = inm_create_global_string(s, str(inm_rt_prefix(), ".str"), dl_globals_as);
    if vals[v].ty != ty_ptr(0) { v = c_expr(OP_ADDRSPACECAST, ty_ptr(0), [v], 0, 0, -1, -1); }
    inm_gs_key.push(key);
    inm_gs_val.push(v);
    return v;
}

// ---------------------------------------------------------------------------------------------
// Getters

let NUMERIC_FLAG_NO_SIGNED_WRAP: i64 = 1;
let NUMERIC_FLAG_NO_UNSIGNED_WRAP: i64 = 2;
let NUMERIC_FLAG_HAS_NO_NANS: i64 = 4;
let NUMERIC_FLAG_HAS_NO_INFS: i64 = 8;
let NUMERIC_FLAG_HAS_NO_SIGNED_ZEROS: i64 = 16;
let NUMERIC_FLAG_IS_DISJOINT: i64 = 32;
let NUMERIC_FLAG_IS_EXACT: i64 = 64;
let COMPARE_FLAG_SAMESIGN: i64 = 1;
let COMPARE_FLAG_HAS_NO_NANS: i64 = 2;
let COMPARE_FLAG_HAS_NO_INFS: i64 = 4;
let COMPARE_FLAG_HAS_NO_SIGNED_ZEROS: i64 = 8;

fn inm_numeric_flags(i: i32) -> i64 {
    var f: i64 = 0;
    let o = iop(i);
    let fl = insts[inst_of(i)].flags;
    let fmf = insts[inst_of(i)].fmf;
    if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SHL {
        if (fl & FL_NSW) != 0 { f |= NUMERIC_FLAG_NO_SIGNED_WRAP; }
        if (fl & FL_NUW) != 0 { f |= NUMERIC_FLAG_NO_UNSIGNED_WRAP; }
    } else if o == OP_FADD || o == OP_FSUB || o == OP_FMUL || o == OP_FDIV || o == OP_FNEG {
        if (fmf & FMF_NNAN) != 0 { f |= NUMERIC_FLAG_HAS_NO_NANS; }
        if (fmf & FMF_NINF) != 0 { f |= NUMERIC_FLAG_HAS_NO_INFS; }
        if (fmf & FMF_NSZ) != 0 { f |= NUMERIC_FLAG_HAS_NO_SIGNED_ZEROS; }
    } else if o == OP_ASHR || o == OP_LSHR || o == OP_SDIV || o == OP_UDIV {
        if (fl & FL_EXACT) != 0 { f |= NUMERIC_FLAG_IS_EXACT; }
    }
    if o == OP_OR && (fl & FL_DISJOINT) != 0 { f |= NUMERIC_FLAG_IS_DISJOINT; }
    return f;
}
fn inm_compare_flags(i: i32) -> i64 {
    var f: i64 = 0;
    if iop(i) == OP_ICMP {
        if (insts[inst_of(i)].flags & FL_SAMESIGN) != 0 { f |= COMPARE_FLAG_SAMESIGN; }
    } else {
        let fmf = insts[inst_of(i)].fmf;
        if (fmf & FMF_NNAN) != 0 { f |= COMPARE_FLAG_HAS_NO_NANS; }
        if (fmf & FMF_NINF) != 0 { f |= COMPARE_FLAG_HAS_NO_INFS; }
        if (fmf & FMF_NSZ) != 0 { f |= COMPARE_FLAG_HAS_NO_SIGNED_ZEROS; }
    }
    return f;
}
fn inm_mem_ptr(v: i32) -> i32 { if iop(v) == OP_STORE { op(v, 1) } else { op(v, 0) } }
fn inm_mem_type(v: i32) -> i32 { if iop(v) == OP_STORE { vals[op(v, 0)].ty as i32 } else { vals[v].ty as i32 } }

// createValuePack(Fn.args())
fn inm_create_value_pack(f: i32) -> i32 {
    let fnc = inm_fn();
    var cvals: i32[>..<] = [];
    var tys: i32[>..<] = [];
    var vv: i32[>..<] = [];
    var vidx: i64[>..<] = [];
    for k in func_nargs(f) {
        let v = func_arg(f, k);
        let vt = vals[v].ty as i32;
        if !ty_is_sized(vt) { continue; }
        let vsize = dl_alloc_size(vt);
        cvals.push(inm_ci(T_I32, vsize)); tys.push(T_I32);
        cvals.push(inm_ci(T_I32, inm_type_id(vt))); tys.push(T_I32);
        let mis = vsize % 8;
        if mis != 0 {
            let at = ty_array(T_I8, 8 - mis);
            tys.push(at);
            cvals.push(c_null(at));
        }
        tys.push(vt);
        if is_constant(v) { cvals.push(v); continue; }
        vv.push(v);
        vidx.push(cvals.len);
        cvals.push(c_null(vt));
    }
    if tys.len == 0 { return c_null(ty_ptr(0)); }
    let at = ints.len as i32;
    for t in tys { ints.push(t); }
    let sty = ty_struct_run(at, tys.len, true);
    let init = c_aggregate(sty, cvals);
    var gv: i32 = -1;
    for k in inm_cg_key.len { if inm_cg_key[k] == init { gv = inm_cg_val[k]; } }
    if gv < 0 {
        gv = ig_new_gvar(cur_module, sty, false, LK_INTERNAL, init, 0, dl_globals_as);
        module_append_global(gv);
        set_name(gv, str(inm_rt_prefix(), "value_pack"));
        inm_cg_key.push(init);
        inm_cg_val.push(gv);
    }
    let ai = inm_get_alloca(fnc, sty);
    let ga = globs[glob_of(gv)].align;
    let galign: i64 = if ga == 0 { 0 } else { (1 as i64) << (ga - 1) as i64 };
    irb_memcpy(ai, inm_inst_align(ai), gv, galign, c_int(T_I64, dl_alloc_size(sty)), false);
    for k in vv.len {
        // CreateStructGEP(STy, AI, Idx)
        let p = irb_gep(sty, ai, [c_int(T_I32, 0), c_int(T_I32, vidx[k])], GEP_INBOUNDS | GEP_NUSW | GEP_NUW, "", false);
        irb_store(vv[k], p, inm_abi_align(vals[vv[k]].ty as i32), false);
    }
    return ai;
}

// The GetterCB of argument a of io for value v
recursive fn inm_get(io: i32, a: i32, v: i32) -> i32 {
    let t = inm_args[a].ty;
    let g = inm_args[a].get;
    if g == INMG_ID_PRE { return inm_ci(t, inm_id_from_epoch(inm_epoch)); }
    if g == INMG_ID_POST { return inm_ci(t, 0 - inm_id_from_epoch(inm_epoch)); }
    if g == INMG_VALUE { return inm_force_cast(v, t); }
    if g == INMG_FN_ADDRESS { if globs[glob_of(v)].intrinsic != 0 || starts_with(val_name(v), "llvm.") { return c_null(t); } return v; }
    if g == INMG_FN_NAME {
        if inm_bco_b[INMB_DEMANGLE] { let d = inm_demangle(val_name(v)); return inm_global_string(sbytes(d)); }
        return inm_global_string(val_name(v));
    }
    if g == INMG_FN_NUM_ARGS { return inm_ci(t, func_nargs(v)); }
    if g == INMG_FN_ARGS { return inm_create_value_pack(v); }
    if g == INMG_FN_IS_MAIN { return inm_ci(t, if val_name(v) == "main" { 1 } else { 0 }); }
    if g == INMG_ALLOCA_SIZE {
        let at = insts[inst_of(v)].ty2;
        var size: i32 = -1;
        if dl_ty_scalable(at) {
            let np = c_null(vals[v].ty as i32);
            let gp = irb_gep(at, np, [c_int(T_I32, 1)], 0, "", false);
            size = irb_cast(OP_PTRTOINT, gp, t, "", false);
        } else {
            size = inm_ci(t, dl_alloc_size(at));
        }
        let asz = op(v, 0);
        let is_array = !(is_cint(asz) && cint_lo(asz) == 1 && cint_hi(asz) == 0);
        if is_array {
            if ty_bits(vals[asz].ty) > ty_bits(t) { inm_unsupported("an alloca array size wider than i64 (LLVM's CreateZExtOrBitCast makes an invalid zext)"); }
            let z = if ty_bits(vals[asz].ty) == ty_bits(t) { irb_cast(OP_BITCAST, asz, t, "", false) } else { irb_cast(OP_ZEXT, asz, t, "", false) };
            size = irb_binop(OP_MUL, size, z, "", false);
        }
        return size;
    }
    if g == INMG_ALLOCA_ALIGN { return inm_ci(t, inm_inst_align(v)); }
    if g == INMG_MEM_PTR { return inm_mem_ptr(v); }
    if g == INMG_MEM_PTR_AS { return inm_ci(t, ptr_as(vals[inm_mem_ptr(v)].ty as i32)); }
    if g == INMG_MEM_BPI { return inm_base_pointer_info(inm_mem_ptr(v)); }
    if g == INMG_STORE_VALUE { return op(v, 0); }
    if g == INMG_LOAD_VALUE { return v; }
    if g == INMG_MEM_VALUE_SIZE { return inm_ci(t, dl_store_size(inm_mem_type(v))); }
    if g == INMG_MEM_ALIGN { return inm_ci(t, inm_inst_align(v)); }
    if g == INMG_MEM_TYPE_ID { return inm_ci(t, inm_type_id(inm_mem_type(v))); }
    if g == INMG_MEM_SUB_TYPE_ID { return inm_sub_type_id(inm_mem_type(v), t); }
    if g == INMG_MEM_ORDERING { return inm_ci(t, insts[inst_of(v)].ord as i64); }
    if g == INMG_MEM_SYNC_SCOPE {
        // SyncScope::ID: SingleThread = 0, System = 1; named scopes get ids in the order the context saw them
        let ss = insts[inst_of(v)].ss;
        if ss < 0 { return inm_ci(t, 1); }
        if sbytes(ss) == "singlethread" { return inm_ci(t, 0); }
        inm_unsupported("the sync_scope_id of a named sync scope");
    }
    if g == INMG_MEM_VOLATILE { return inm_ci(t, if (insts[inst_of(v)].bits & 1) != 0 { 1 } else { 0 }); }
    if g == INMG_BP_KIND {
        let k = vals[v].kind;
        if k == VK_ARG { return inm_ci(t, 0); }
        if k == VK_FUNC || k == VK_GVAR || k == VK_ALIAS || k == VK_IFUNC { return inm_ci(t, 1); }
        if k == VK_INST { return inm_ci(t, 2); }
        return inm_ci(t, 3);
    }
    if g == INMG_MOD_NAME {
        let mid = modules[cur_module].module_id;
        return inm_global_string(if mid < 0 { "" } else { sbytes(mid) });
    }
    if g == INMG_MOD_TRIPLE {
        let tr = modules[cur_module].triple;
        return inm_global_string(if tr < 0 { "" } else { sbytes(tr) });
    }
    if g == INMG_GV_ADDRESS {
        if globs[glob_of(v)].addrspace != 0 { return c_expr(OP_ADDRSPACECAST, ty_ptr(0), [v], 0, 0, -1, -1); }
        return v;
    }
    if g == INMG_GV_AS { return inm_ci(t, globs[glob_of(v)].addrspace as i64); }
    if g == INMG_GV_DECL_SIZE { return inm_ci(t, dl_alloc_size(globs[glob_of(v)].vty)); }
    if g == INMG_GV_ALIGN {
        let ga = globs[glob_of(v)].align;
        return inm_ci(t, if ga == 0 { 0 } else { (1 as i64) << (ga - 1) as i64 });
    }
    if g == INMG_GV_NAME { return inm_global_string(val_name(v)); }
    if g == INMG_GV_INIT { if ig_has_init(v) { return ig_init(v); } return c_null(t); }
    if g == INMG_GV_IS_CONST { return inm_ci(t, if globs[glob_of(v)].is_const != 0 { 1 } else { 0 }); }
    if g == INMG_GV_IS_DEF { return inm_ci(t, if ig_has_init(v) { 1 } else { 0 }); }
    if g == INMG_CAST_INPUT || g == INMG_LEFT { return op(v, 0); }
    if g == INMG_CAST_IN_TYPE_ID || g == INMG_CMP_OP_TYPE_ID { return inm_ci(t, inm_type_id(vals[op(v, 0)].ty as i32)); }
    if g == INMG_CAST_IN_SUB_TYPE_ID { return inm_sub_type_id(vals[op(v, 0)].ty as i32, t); }
    if g == INMG_CAST_IN_SIZE || g == INMG_CMP_OP_SIZE { return inm_ci(t, dl_store_size(vals[op(v, 0)].ty as i32)); }
    if g == INMG_CAST_RES_TYPE_ID || g == INMG_TYPE_ID { return inm_ci(t, inm_type_id(vals[v].ty as i32)); }
    if g == INMG_CAST_RES_SUB_TYPE_ID || g == INMG_SUB_TYPE_ID { return inm_sub_type_id(vals[v].ty as i32, t); }
    if g == INMG_CAST_RES_SIZE || g == INMG_TYPE_SIZE { return inm_ci(t, dl_store_size(vals[v].ty as i32)); }
    if g == INMG_OPCODE { return inm_ci(t, iop(v)); }
    if g == INMG_RIGHT { if nops(v) > 1 { return op(v, 1); } return c_poison(t); }
    if g == INMG_NUM_FLAGS { return inm_ci(t, inm_numeric_flags(v)); }
    if g == INMG_CMP_PREDICATE { return inm_ci(t, insts[inst_of(v)].pred as i64); }
    if g == INMG_CMP_FLAGS { return inm_ci(t, inm_compare_flags(v)); }
    fatal("internal: instrumentor: unknown getter");
    return -1;
}

// ---------------------------------------------------------------------------------------------
// Setters

fn inm_is_lifetime_or_droppable(u: i32, check_lifetime: bool) -> bool {
    if !is_inst(u) || iop(u) != OP_CALL { return false; }
    let id = call_iid(u);
    if check_lifetime && (id == IID_lifetime_start as i32 || id == IID_lifetime_end as i32) { return true; }
    return id == IID_assume as i32 || id == IID_pseudoprobe as i32;
}
// V.replaceUsesWithIf(New, ...): users of the current epoch are skipped (and, if strict, lifetime markers and
// droppable users)
fn inm_replace_uses(v: i32, nv: i32, strict: bool) {
    var us: i32[>..<] = [];
    var u = first_use(v);
    while u >= 0 { us.push(u); u = use_next(u); }
    for x in us {
        let user = use_user(x);
        if !is_inst(user) { inm_unsupported("replacing a value used by a constant (LLVM casts the user to an Instruction)"); }
        if inm_ni_lookup(user) == inm_epoch { continue; }
        if strict && inm_is_lifetime_or_droppable(user, true) { continue; }
        use_set(x, nv);
    }
}
// InstrumentationOpportunity::replaceValue
fn inm_replace_value(v: i32, nv: i32) -> i32 {
    if vals[v].ty == T_VOID { return v; }
    var casted = nv;
    if is_inst(nv) {
        let ip = inm_save_ip();
        let nx = inst_next(nv);
        if nx < 0 { fatal("internal: instrumentor: replaceValue after a terminator"); }
        inm_set_before(nx);
        inm_ensure_dbg_loc();
        casted = inm_try_to_cast(nv, vals[v].ty as i32, true);
        inm_restore_ip(ip);
    }
    inm_replace_uses(v, casted, true);
    return v;
}
// readValuePack(Fn.args(), Pack) with FunctionIO::setArguments' callback
fn inm_set_arguments(f: i32, pack: i32) -> i32 {
    var offset: i64 = 0;
    for k in func_nargs(f) {
        let a = func_arg(f, k);
        let at = vals[a].ty as i32;
        if !ty_is_sized(at) { continue; }
        offset += 8;
        let vsize = dl_alloc_size(at);
        offset += align_to(vsize, 8) - vsize;
        let p = irb_gep(T_I8, pack, [c_int(T_I32, offset)], GEP_INBOUNDS | GEP_NUSW, "", false);
        let nv = irb_load(at, p, inm_abi_align(at), false, "", false);
        inm_replace_uses(a, nv, false);
        offset += vsize;
    }
    return f;
}

// GlobalVarIO::setAddress
fn inm_gv_set_address(gv: i32, nv: i32) -> i32 {
    let shadow_name = str(inm_rt_prefix(), "shadow.", val_name(gv));
    var shadow: i32 = -1;
    if !ig_has_init(gv) {
        shadow = ig_new_gvar(cur_module, vals[gv].ty as i32, false, LK_WEAK_ODR, gv, globs[glob_of(gv)].tls, dl_globals_as);
    } else {
        shadow = ig_new_gvar(cur_module, vals[nv].ty as i32, false, globs[glob_of(gv)].linkage as i64, c_poison(vals[nv].ty as i32), 0, dl_globals_as);
    }
    ig_insert_global_before(shadow, gv);
    set_name(shadow, shadow_name);
    if ig_has_init(gv) { irb_store(nv, shadow, inm_abi_align(vals[nv].ty as i32), false); }
    var wl: i32[>..<] = [];
    var u = first_use(gv);
    while u >= 0 { wl.push(u); u = use_next(u); }
    var done: i32[>..<] = [];
    var c2i_k: i32[>..<] = [];     // ConstToInstMap
    var c2i_v: i32[>..<] = [];
    var rl_f: i32[>..<] = [];      // ReloadMap
    var rl_v: i32[>..<] = [];
    var work_i: i32[>..<] = [];
    var work_u: i32[>..<] = [];
    while wl.len > 0 {
        let x = wl.pop();
        var seen = false;
        for d in done { if d == x { seen = true; } }
        if seen { continue; }
        done.push(x);
        // MakeInstForConst(*U)
        let cv = uses[x].val;
        var have = false;
        for k in c2i_k.len { if c2i_k[k] == cv { have = true; if c2i_v[k] < 0 && cv != gv && vals[cv].kind == VK_CEXPR { c2i_v[k] = lt_ce_as_instruction(cv); } } }
        if !have { c2i_k.push(cv); c2i_v.push(if cv != gv && vals[cv].kind == VK_CEXPR { lt_ce_as_instruction(cv) } else { -1 }); }
        let user = use_user(x);
        if !is_inst(user) {
            var uu = first_use(user);
            while uu >= 0 { wl.push(uu); uu = use_next(uu); }
            continue;
        }
        if inm_ni_lookup(user) == inm_epoch { continue; }
        if iop(user) == OP_LANDINGPAD { continue; }
        if inst_iid(user) == IID_eh_typeid_for as i32 { continue; }
        if inst_parent(user) < 0 { continue; }
        // InsertConsts(UserI, UserU)
        let fnc = inst_func(user);
        var have_rl = false;
        for f in rl_f { if f == fnc { have_rl = true; } }
        if !have_rl {
            let e = func_entry(fnc);
            let pt = inm_first_non_phi_or_dbg_or_alloca(e);
            let ld = create_inst(OP_LOAD, vals[gv].ty as i32, [shadow]);
            sr_set_inst_align(ld, inm_abi_align(vals[gv].ty as i32));
            if pt < 0 { block_append_inst(e, ld); } else { inst_insert_before(ld, pt); }
            set_name(ld, str(val_name(gv), ".shadow_load"));
            inm_ni_set(ld);
            rl_f.push(fnc);
            rl_v.push(ld);
        }
        work_i.clear();
        work_u.clear();
        work_i.push(user);
        work_u.push(x);
        while work_i.len > 0 {
            let wi = work_i.pop();
            let wu = work_u.pop();
            let val = uses[wu].val;
            if val == gv {
                let wf = inst_func(wi);
                for k in rl_f.len { if rl_f[k] == wf { use_set(wu, rl_v[k]); } }
                continue;
            }
            var ci: i32 = -1;
            var found = false;
            for k in c2i_k.len { if c2i_k[k] == val { ci = c2i_v[k]; found = true; } }
            if !found { c2i_k.push(val); c2i_v.push(-1); }   // operator[] inserts
            if ci >= 0 {
                let cl = inst_clone(ci);
                inm_ni_set(cl);
                if iop(wi) == OP_PHI {
                    let opno = (wu - vals[wi].ops) as i64;
                    let bb = phi_block(wi, opno);
                    inst_insert_before(cl, block_terminator(bb));
                } else {
                    inst_insert_before(cl, wi);
                }
                use_set(wu, cl);
                for k in nops(cl) { work_i.push(cl); work_u.push(vals[cl].ops + k as i32); }
            }
        }
    }
    // deleteValue of the instructions made from constants
    for k in c2i_v.len { let t = c2i_v[k]; if t >= 0 { drop_all_refs(t); val_set_dead(t); } }
    return gv;
}

// The SetterCB of argument a for value v and the new value nv
fn inm_set(a: i32, v: i32, nv: i32) -> i32 {
    let s = inm_args[a].set;
    if s == INMS_NONE { fatal(str("instrumentor: the argument '", sbytes(inm_args[a].name), "' is replaceable but has no setter (LLVM calls a null std::function)")); }
    if s == INMS_REPLACE_VALUE { return inm_replace_value(v, nv); }
    if s == INMS_FN_ARGS { return inm_set_arguments(v, nv); }
    if s == INMS_ALLOCA_SIZE {
        // AllocaIO::setSize
        let nai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [nv]);
        insts[inst_of(nai)].ty2 = T_I8;
        insts[inst_of(nai)].as_ = dl_alloca_addr_space as i32;
        insts[inst_of(nai)].align = insts[inst_of(v)].align;
        irb_insert(nai, "", false);
        rauw(v, nai);
        inm_erasable.push(v);
        return nai;
    }
    if s == INMS_STORE_PTR { set_op(v, 1, nv); return v; }
    if s == INMS_LOAD_PTR { set_op(v, 0, nv); return v; }
    if s == INMS_BP_NOOP { return nv; }
    return inm_gv_set_address(v, nv);
}

// ---------------------------------------------------------------------------------------------
// IRTCallDescription

// createLLVMSignature: (function type, return type)
fn inm_llvm_signature(io: i32, nrep: i64, force: bool) -> i32 {
    var ps: i32[>..<] = [];
    var ret: i32 = -1;
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let ai = a0 + k as i32;
        let a = inm_args[ai];
        if !a.enabled { continue; }
        if !force || !inm_is_pot_indirect(ai, nrep) {
            ps.push(a.ty);
            if ret < 0 && nrep == 1 && (a.flags & INMF_REPLACABLE) != 0 { ret = a.ty; }
            continue;
        }
        ps.push(ty_ptr(0));
        if (a.flags & INMF_INDIRECT_HAS_SIZE) == 0 { ps.push(T_I32); }
    }
    if ret < 0 { ret = T_VOID; }
    return ty_func_of(ret, ps, false);
}

// createLLVMCall(V, ...): (the call or -1, the new V)
recursive fn inm_llvm_call(io: i32, v0: i32, fr: i32) -> i32, i32 {
    var v = v0;
    let nrep, might, req = inm_call_desc(io);
    let ipguard = inm_save_ip();
    let ipbb = irb_bb;
    let ippos = irb_pos;
    var force = req;
    let pb = inm_pstack.len;
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let ai = a0 + k as i32;
        let a = inm_args[ai];
        if !a.enabled { continue; }
        var p = inm_cache_get(fr, io, a.name, false);
        if p < 0 || a.no_cache { p = inm_get(io, ai, v); }
        let pt = vals[p].ty as i32;
        if pt == T_VOID {
            p = c_null(a.ty);
        } else if inm_is_agg_or_vec(pt) || dl_size_bits(pt) > dl_size_bits(a.ty) {
            if !inm_is_pot_indirect(ai, nrep) {
                inm_cache_set(fr, io, a.name, false, p);
                inm_warn(str("indirection needed for ", sbytes(a.name), " in ", inm_io_name(io), ", but not indicated. Instrumentation is skipped"));
                inm_restore_ip(ipguard);
                inm_pstack.resize(pb, -1);
                return -1, v;
            }
            force = true;
        } else {
            p = inm_try_to_cast(p, a.ty, false);
        }
        inm_cache_set(fr, io, a.name, false, p);
        inm_pstack.push(p);
    }
    if force {
        let fnc = inm_fn();
        var off: i64 = 0;
        for k in inm_ios[io].nargs as i64 {
            let ai = a0 + k as i32;
            let a = inm_args[ai];
            if !a.enabled { continue; }
            if !inm_is_pot_indirect(ai, nrep) { off++; continue; }
            let cpi = off;
            off++;
            if (a.flags & INMF_INDIRECT_HAS_SIZE) == 0 {
                inm_pstack.push(-1);
                var j = inm_pstack.len - 1;
                while j > pb + off { inm_pstack[j] = inm_pstack[j - 1]; j--; }
                inm_pstack[pb + off] = c_int(T_I32, dl_store_size(vals[inm_pstack[pb + cpi]].ty as i32));
                off++;
            }
            let cached = inm_cache_get(fr, io, a.name, true);
            if cached >= 0 { inm_pstack[pb + cpi] = cached; continue; }
            let al = inm_get_alloca(fnc, vals[inm_pstack[pb + cpi]].ty as i32);
            irb_store(inm_pstack[pb + cpi], al, inm_abi_align(vals[inm_pstack[pb + cpi]].ty as i32), false);
            inm_pstack[pb + cpi] = al;
            inm_cache_set(fr, io, a.name, true, al);
        }
    }
    if !force {
        if ippos < 0 { fatal("instrumentor: an instrumentation call at the end of a block (LLVM dereferences end())"); }
        irb_set_at(ipbb, ippos, false);
    }
    inm_ensure_dbg_loc();
    let fty = inm_llvm_signature(io, nrep, force);
    let name = str(inm_rt_prefix(), if inm_loc_is_pre(inm_ios[io].loc) { "pre_" } else { "post_" }, inm_io_name(io), if force { "_ind" } else { "" });
    let callee = module_get_or_insert_function(name, fty, 0);
    var opsv: i32[>..<] = [];
    for k in inm_pstack.len - pb { opsv.push(inm_pstack[pb + k]); }
    inm_pstack.resize(pb, -1);
    opsv.push(callee);
    let ci = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(ci)].ty2 = fty;
    let wr: i32[1] = [attr_enum(AK_WillReturn)];
    let sets: i32[1] = [aset_get(wr[..])];
    insts[inst_of(ci)].attrs = alist_get(sets[..]);
    irb_insert(ci, "", false);
    for k in inm_ios[io].nargs as i64 {
        let ai = a0 + k as i32;
        let a = inm_args[ai];
        if !a.enabled || !inm_is_replacable(ai) { continue; }
        let custom = (a.flags & INMF_REPLACABLE_CUSTOM) != 0;
        var nv = ci;
        if ty_fn_ret(fty) == T_VOID || custom { nv = inm_cache_get(fr, io, a.name, false); }
        if force && !custom && inm_is_pot_indirect(ai, nrep) {
            let q = inm_cache_get(fr, io, a.name, true);
            nv = irb_load(vals[v].ty as i32, q, inm_abi_align(vals[v].ty as i32), false, "", false);
        }
        v = inm_set(ai, v, nv);
    }
    inm_restore_ip(ipguard);
    return ci, v;
}

// evaluateFilter
recursive fn inm_evaluate_filter(io: i32, v: i32, changed: bool&) -> bool {
    let f = inm_ios[io].filter;
    if f < 0 || strs[f].len == 0 { return true; }
    if inm_filter_active { inm_unsupported("a filter on base_pointer_info evaluated inside another opportunity's filter"); }
    inm_filter_active = true;
    inm_fp_clear();
    let a0 = inm_ios[io].arg0;
    for k in inm_ios[io].nargs as i64 {
        let ai = a0 + k as i32;
        let a = inm_args[ai];
        if !a.enabled { continue; }
        let av = inm_get(io, ai, v);
        if av < 0 { continue; }
        changed = true;
        let at = vals[av].ty as i32;
        if is_cint(av) && !ty_is_vector(at) {
            if ty_bits(at) > 64 { inm_unsupported("a filter on a constant wider than 64 bits"); }
            inm_fp_add(a.name, FPK_INT, cint_sext(av), -1, -1, 0);
        } else if (a.flags & INMF_STRING) != 0 && is_constant(av) {
            if vals[av].kind == VK_GVAR && globs[glob_of(av)].is_const != 0 && ig_has_init(av) {
                let ok, s = inm_c_string(ig_init(av));
                if ok { inm_fp_add(a.name, FPK_STRING, 0, s, -1, 0); }
            }
        } else if ty_kind(at) == TK_PTR {
            inm_fp_add(a.name, FPK_POINTER, 0, -1, av, 0);
        } else {
            let dk = if ty_is_int(a.ty) { FPK_INT } else if (a.flags & INMF_STRING) != 0 { FPK_STRING } else if ty_kind(a.ty) == TK_PTR { FPK_POINTER } else { 3 };
            inm_fp_add(a.name, FPK_DYNAMIC, 0, -1, -1, dk);
        }
    }
    inm_filter_active = false;
    let ok, r = inm_filter_evaluate(sbytes(f));
    if !ok {
        inm_error(str("malformed filter expression for instrumentation opportunity '", inm_io_name(io), "': ", inm_fe_err, "\nFilter: ", sbytes(f)));
        return false;
    }
    return r;
}
// ConstantDataArray::isCString / getAsCString: (ok, string id)
fn inm_c_string(c: i32) -> bool, i32 {
    let t = vals[c].ty as i32;
    if ty_kind(t) != TK_ARRAY || ty_elem(t) != T_I8 { return false, -1; }
    let n = ty_count(t);
    if vals[c].kind == VK_AGGZERO { if n == 1 { return true, intern(""); } return false, -1; }
    if vals[c].kind != VK_CDARRAY { return false, -1; }
    var b: u8[>..] = [];
    for k in n { b.push(cint_lo(op(c, k)) as u8); }
    if b[n - 1] != 0 { return false, -1; }
    for k in n - 1 { if b[k] == 0 { return false, -1; } }
    return true, intern(b[..n - 1]);
}
// InstrumentationOpportunity::instrument: (the call or -1, the new V)
recursive fn inm_instrument(io: i32, v: i32, changed: bool&, fr: i32) -> i32, i32 {
    if !inm_evaluate_filter(io, v, changed) { return -1, v; }
    changed = true;
    return inm_llvm_call(io, v, fr);
}

// InstrumentationConfig::getBasePointerInfo
recursive fn inm_base_pointer_info(v: i32) -> i32 {
    let fnc = inm_fn();
    while inm_uo.len < vals.len { inm_uo.push(-1); }
    if inm_uo[v] < 0 { inm_uo[v] = get_underlying_object_aggressive(v); }
    let obj = inm_uo[v];
    for k in inm_bpi_obj.len { if inm_bpi_obj[k] == obj && inm_bpi_fn[k] == fnc { return inm_bpi_val[k]; } }
    let bpio = inm_choice(INML_SPECIAL, "base_pointer_info");
    if bpio < 0 || !inm_ios[bpio].enabled {
        inm_warn("Base pointer info disabled but required, passing nullptr.");
        inm_unsupported("base pointer info that is disabled but required (LLVM makes a null value of a null type)");
    }
    let ip = inm_save_ip();
    if is_inst(obj) {
        let o = iop(obj);
        if o == OP_CALLBR {
            inm_warn("Base pointer info could not be placed, passing nullptr.");
            inm_unsupported("base pointer info that cannot be placed (LLVM makes a null value of a null type)");
        }
        if o == OP_PHI || o == OP_INVOKE {
            let bb = if o == OP_PHI { inst_parent(obj) } else { invoke_normal_dest(obj) };
            var pt = first_non_phi(bb);
            var head = true;
            if pt >= 0 && inst_is_eh_pad(pt) { pt = inst_next(pt); head = false; }
            if pt < 0 { inm_unsupported("base pointer info that cannot be placed (LLVM makes a null value of a null type)"); }
            irb_set_at(bb, pt, head);
        } else {
            irb_set_at(inst_parent(obj), inst_next(obj), true);
        }
    } else if is_constant(obj) || is_arg(obj) {
        inm_set_past_allocas(fnc);
    } else {
        fatal("instrumentor: unexpected base pointer");
    }
    inm_ensure_dbg_loc();
    var changed = false;
    let fr = inm_new_frame();
    let bpi, nv = inm_instrument(bpio, obj, changed, fr);
    inm_return_allocas();
    inm_restore_ip(ip);
    if bpi < 0 { inm_unsupported("base pointer info without a call (LLVM makes a null value of a null type)"); }
    inm_bpi_obj.push(obj); inm_bpi_fn.push(fnc); inm_bpi_val.push(bpi);
    return bpi;
}

// ---------------------------------------------------------------------------------------------
// InstrumentorImpl

// getAllOpcodes
fn inm_io_opcodes(kind: u8, out: i64[>..<]&) {
    out.clear();
    if kind == INMK_ALLOCA { out.push(OP_ALLOCA); }
    else if kind == INMK_UNREACHABLE { out.push(OP_UNREACHABLE); }
    else if kind == INMK_LOAD { out.push(OP_LOAD); }
    else if kind == INMK_STORE { out.push(OP_STORE); }
    else if kind == INMK_CAST {
        let ops: i64[13] = [OP_PTRTOINT, OP_INTTOPTR, OP_TRUNC, OP_ZEXT, OP_SEXT, OP_FPTOUI, OP_FPTOSI, OP_UITOFP,
            OP_SITOFP, OP_FPTRUNC, OP_FPEXT, OP_ADDRSPACECAST, OP_BITCAST];
        for o in ops { out.push(o); }
    } else if kind == INMK_NUMERIC {
        let ops: i64[19] = [OP_ADD, OP_FADD, OP_SUB, OP_FSUB, OP_MUL, OP_FMUL, OP_UDIV, OP_FDIV, OP_SDIV, OP_UREM,
            OP_SREM, OP_FREM, OP_SHL, OP_LSHR, OP_ASHR, OP_AND, OP_OR, OP_XOR, OP_FNEG];
        for o in ops { out.push(o); }
    } else if kind == INMK_COMPARE { out.push(OP_ICMP); out.push(OP_FCMP); }
}

// createRegex(Str, Name): the start state, -1 when empty or invalid (an error is reported)
fn inm_create_regex(s: const u8[:], name: const u8[:]) -> i32 {
    if s.len == 0 { return -1; }
    let st = inm_rx_compile(s);
    if st < 0 { inm_error(str("failed to parse ", name, " regex: ", inm_rx_error_text(inm_rx_err))); return -1; }
    return st;
}
fn inm_should_instrument_target() -> bool {
    let tr = if modules[cur_module].triple < 0 { "" } else { sbytes(modules[cur_module].triple) };
    let gpu = starts_with(tr, "amdgcn") || starts_with(tr, "r600") || starts_with(tr, "nvptx");
    var matches = true;
    let rx = inm_create_regex(inm_bco_str(INMB_TARGET_REGEX), "target");
    if rx >= 0 { matches = inm_rx_match(rx, tr); }
    return ((gpu && inm_bco_b[INMB_GPU_ENABLED]) || (!gpu && inm_bco_b[INMB_HOST_ENABLED])) && matches;
}
fn inm_should_instrument_function(f: i32) -> bool {
    if func_is_decl(f) { return false; }
    var matches = true;
    if inm_fn_rx >= 0 {
        // the function regex is compiled again: inm_rx_* holds one program at a time
        let st = inm_rx_compile(inm_fn_rx_pat);
        matches = inm_rx_match(st, val_name(f));
    }
    return (matches && !starts_with(val_name(f), inm_rt_prefix())) || aset_find_str(alist_fn(func_attrs(f)), "instrument") >= 0;
}

fn inm_instrument_instruction(i: i32, fr: i32) -> bool {
    var changed = false;
    if inm_ni_contains(i) { return changed; }
    inm_next_epoch();
    var ip = i;
    let o = iop(i);
    let pre = inm_pre_io[o];
    if pre >= 0 {
        inm_set_before(i);
        inm_ensure_dbg_loc();
        let ci, nv = inm_instrument(pre, ip, changed, fr);
        ip = nv;
    }
    let post = inm_post_io[o];
    if post >= 0 {
        inm_set_before(inst_next(i));
        inm_ensure_dbg_loc();
        let ci, nv = inm_instrument(post, ip, changed, fr);
        ip = nv;
    }
    inm_return_allocas();
    return changed;
}

fn inm_instrument_function(f: i32) -> bool {
    var changed = false;
    if !inm_should_instrument_function(f) { return changed; }
    let fr = inm_new_frame();
    var rpo: i32[>..<] = [];
    gvn_rpo(f, rpo);
    var finals: i32[>..<] = [];
    for bb in rpo {
        var i = block_first(bb);
        while i >= 0 {
            if inm_instrument_instruction(i, fr) { changed = true; }
            i = inst_next(i);
        }
        let t = block_terminator(bb);
        if term_nsucc(t) == 0 { finals.push(t); }
    }
    for io in inm_choices {
        if inm_ios[io].loc != INML_FUNCTION_PRE || !inm_ios[io].enabled { continue; }
        inm_next_epoch();
        let e = func_entry(f);
        inm_set_at_iter(e, inm_first_non_phi_or_dbg_or_alloca(e));
        inm_ensure_dbg_loc();
        let ci, nv = inm_instrument(io, f, changed, fr);
        inm_return_allocas();
    }
    for io in inm_choices {
        if inm_ios[io].loc != INML_FUNCTION_POST || !inm_ios[io].enabled { continue; }
        inm_next_epoch();
        for t in finals {
            inm_set_before(t);
            inm_ensure_dbg_loc();
            let ci, nv = inm_instrument(io, f, changed, fr);
            inm_return_allocas();
        }
    }
    return changed;
}

// appendToGlobalCtors / appendToGlobalDtors(M, F, Priority)
fn inm_append_to_global_array(name: const u8[:], f: i32, prio: i64) {
    let m = cur_module;
    var cur: i32[>..<] = [];
    var elt: i32 = -1;
    let old = ig_module_gvar(m, name, true);
    let pt = ty_ptr(0);
    if old >= 0 {
        elt = ty_elem(globs[glob_of(old)].vty);
        if ig_has_init(old) {
            let ia = ig_init(old);
            if vals[ia].kind == VK_AGGZERO { inm_unsupported("a zeroinitializer global ctor / dtor list"); }
            for k in nops(ia) { cur.push(op(ia, k)); }
        }
        ig_erase_global(old, false);
    } else {
        let at = ints.len as i32;
        ints.push(T_I32); ints.push(ty_ptr(ptr_as(vals[f].ty as i32))); ints.push(pt);
        elt = ty_struct_run(at, 3, false);
    }
    var cs: i32[>..<] = [c_int(T_I32, prio), f, c_null(pt)];
    cs.resize(types[elt].cnt, -1);
    cur.push(c_aggregate(elt, cs));
    let aty = ty_array(elt, cur.len);
    let init = c_aggregate(aty, cur);
    let gv = ig_new_gvar(m, aty, false, LK_APPENDING, init, 0, dl_globals_as);
    module_append_global(gv);
    set_name(gv, name);
}
// CreateYtor(Ctor)
fn inm_create_ytor(ctor: bool) -> i32 {
    let f = ig_new_function(cur_module, ty_func_of(T_VOID, [], false), LK_PRIVATE, dl_prog_as);
    module_append_global(f);
    set_name(f, str(inm_rt_prefix(), if ctor { "ctor" } else { "dtor" }));
    func_update_iid(f);
    let bb = create_block_after(f, -1, "entry");
    globs[glob_of(f)].is_decl = 0;
    // SetInsertPoint(EntryBB, EntryBB->begin()): the debug location stays
    irb_bb = bb; irb_pos = -1; irb_head = false;
    inm_ensure_dbg_loc();
    irb_insert(create_inst(OP_RET, T_VOID, []), "", false);
    inm_append_to_global_array(if ctor { "llvm.global_ctors" } else { "llvm.global_dtors" }, f, 1000);
    return f;
}

fn inm_instrument_module() -> bool {
    var gvs: i32[>..<] = [];
    var g = modules[cur_module].first_gvar;
    while g >= 0 {
        let sec = globs[glob_of(g)].section;
        let nm = val_name(g);
        if !((sec >= 0 && sbytes(sec) == "llvm.metadata") || nm == "llvm.global_dtors" || nm == "llvm.global_ctors") { gvs.push(g); }
        g = globs[glob_of(g)].next;
    }
    let fr = inm_new_frame();
    var ctor: i32 = -1;
    var dtor: i32 = -1;
    var changed = false;
    for pass in 2 {
        let locs: u8[2] = if pass == 0 { [INML_MODULE_PRE, INML_MODULE_POST] } else { [INML_GLOBAL_PRE, INML_GLOBAL_POST] };
        for loc in locs {
            let is_pre = inm_loc_is_pre(loc);
            for io in inm_choices {
                if inm_ios[io].loc != loc || !inm_ios[io].enabled { continue; }
                if is_pre && ctor < 0 { ctor = inm_create_ytor(true); changed = true; }
                if !is_pre && dtor < 0 { dtor = inm_create_ytor(false); changed = true; }
                let y = if is_pre { ctor } else { dtor };
                if pass == 0 {
                    inm_set_past_allocas(y);
                    inm_ensure_dbg_loc();
                    inm_next_epoch();
                    let ci, nv = inm_instrument(io, y, changed, fr);
                    inm_return_allocas();
                    continue;
                }
                for gv in gvs {
                    let nm = val_name(gv);
                    if starts_with(nm, "llvm.") || starts_with(nm, inm_rt_prefix()) { continue; }
                    if is_pre { inm_set_before(block_terminator(func_entry(y))); } else { inm_set_past_allocas(y); }
                    inm_ensure_dbg_loc();
                    inm_next_epoch();
                    let ci, nv = inm_instrument(io, gv, changed, fr);
                    inm_return_allocas();
                }
            }
        }
    }
    return changed;
}

// InstrumentorImpl::instrument
fn inm_impl_instrument() -> bool {
    var changed = false;
    if !inm_should_instrument_target() { return changed; }
    inm_fn_rx_pat.clear();
    inm_fn_rx_pat.append(inm_bco_str(INMB_FUNCTION_REGEX));
    inm_fn_rx = inm_create_regex(inm_fn_rx_pat, "function");
    var ops: i64[>..<] = [];
    for io in inm_choices {
        if !inm_ios[io].enabled { continue; }
        let l = inm_ios[io].loc;
        if l != INML_INST_PRE && l != INML_INST_POST { continue; }
        inm_io_opcodes(inm_ios[io].kind, ops);
        for o in ops { if l == INML_INST_PRE { inm_pre_io[o] = io; } else { inm_post_io[o] = io; } }
    }
    if inm_instrument_module() { changed = true; }
    var fs: i32[>..<] = [];
    var f = modules[cur_module].first_func;
    while f >= 0 { fs.push(f); f = globs[glob_of(f)].next; }
    for fv in fs { if inm_instrument_function(fv) { changed = true; } }
    return changed;
}

// -instrumentor-read-config-files (a static cl::list: what readConfigPathsFile appends stays for later runs)
var inm_config_files: i32[>..<];
var inm_config_files_init = false;

// InstrumentorPass::run
fn instrumentor_run(m: i32) -> u32 {
    if !inm_config_files_init {
        inm_config_files_init = true;
        for fl in cl_flags {
            if sbytes(fl.name) != "instrumentor-read-config-files" { continue; }
            each_split(sbytes(fl.value), ',') { inm_config_files.push(intern(it)); };
        }
    }
    // a fresh InstrumentationConfig and InstrumentorIRBuilderTy per run
    inm_epoch = 0;
    inm_ni.clear();
    inm_gs_key.clear(); inm_gs_val.clear(); inm_cg_key.clear(); inm_cg_val.clear(); inm_uo.clear();
    inm_bpi_obj.clear(); inm_bpi_fn.clear(); inm_bpi_val.clear();
    inm_ce_frame.clear(); inm_ce_epoch.clear(); inm_ce_io.clear(); inm_ce_arg.clear(); inm_ce_ind.clear(); inm_ce_val.clear();
    irb_track = true;
    irb_tracked.clear();
    let saved_prefixed = irb_prefixed;
    irb_prefixed = false;
    irb_bb = -1; irb_pos = -1; irb_head = false; irb_dl = -1;
    var changed = false;
    inm_read_config_paths_file(flag_str("instrumentor-read-config-paths-file"), inm_config_files);
    let multiple = inm_config_files.len > 1;
    var idx: i64 = 0;
    loop {
        let cf = if inm_config_files.len > 0 { sbytes(inm_config_files[idx]) } else { "" };
        for k in 70 { inm_pre_io[k] = -1; inm_post_io[k] = -1; }
        inm_fn_rx = -1;
        inm_config_init();
        if inm_read_config_from_json(cf) {
            let out = flag_str("instrumentor-write-config-file");
            if multiple { inm_write_config_to_json(str(out, ".", idx)); } else { inm_write_config_to_json(out); }
            inm_print_runtime_stub(inm_bco_str(INMB_RUNTIME_STUBS_FILE));
            if inm_impl_instrument() { changed = true; }
        }
        idx++;
        if idx >= inm_config_files.len { break; }
    }
    // ~InstrumentorIRBuilderTy
    for e in inm_erasable {
        if vals[e].ty != T_VOID { rauw(e, c_poison(vals[e].ty as i32)); }
        inst_erase_from_parent(e);
    }
    inm_erasable.clear();
    inm_av_fn.clear(); inm_av_size.clear(); inm_av_ai.clear();
    inm_ni.clear();
    irb_track = false;
    irb_tracked.clear();
    irb_prefixed = saved_prefixed;
    if !changed { return PA_ALL; }
    return PA_NONE;
}
