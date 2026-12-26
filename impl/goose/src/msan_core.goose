// msan: port of llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp, the core of MemorySanitizerVisitor: the
// per-function state, getShadowTy, getCleanShadow / getPoisonedShadow, convertShadowToScalar / convertToBool,
// CreateShadowCast / CreateAppToShadowCast, the shadow and origin address computations (getShadowPtrOffset,
// getShadowOriginPtrUserspace / Kernel), getShadow / getOrigin / setShadow / setOrigin, the argument shadows,
// insertCheckShadow(Of), paintOrigin / storeOrigin, materializeStores / materializeChecks / insertWarningFn,
// the Combiner and insertKmsanPrologue. The IRBuilder is sroa.goose's global irb_* state with the ConstantFolder;
// a nested IRBuilder is a save / restore of that state.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import datalayout;
import constfold;
import cfold;
import sroa;
import instsimplify;
import inline_function;
import ic_calls;
import ic_negator;
import asan_common;
import asan;
import msan;

// ---------------------------------------------------------------------------------------------
// The IRBuilder state (an IRBuilder<> on the stack in LLVM)

struct MsnIrb { bb: i32, pos: i32, head: bool, dl: i32 }

fn msn_irb_save() -> MsnIrb { MsnIrb { bb: irb_bb, pos: irb_pos, head: irb_head, dl: irb_dl } }
fn msn_irb_restore(s: MsnIrb) { irb_bb = s.bb; irb_pos = s.pos; irb_head = s.head; irb_dl = s.dl; }

// IRBuilder<> IRB(I)
fn msn_at(i: i32) {
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
}
// NextNodeIRBuilder(I): before the next instruction, with I's debug location
fn msn_at_next(i: i32) {
    let nx = inst_next(i);
    if nx < 0 { fatal("internal: msan: NextNodeIRBuilder at the end of a block"); }
    msn_at(nx);
    irb_dl = inst_get_md(i, 0);
}

fn msn_named(name: const u8[:]) -> bool { name.len > 0 }

// IRBuilder::Create* with the ConstantFolder
fn msn_binop(o: i64, a: i32, b: i32, name: const u8[:]) -> i32 { irb_binop(o, a, b, name, name.len > 0) }
fn msn_or(a: i32, b: i32) -> i32 { irb_binop(OP_OR, a, b, "", false) }
fn msn_and(a: i32, b: i32) -> i32 { irb_binop(OP_AND, a, b, "", false) }
fn msn_xor(a: i32, b: i32) -> i32 { irb_binop(OP_XOR, a, b, "", false) }
fn msn_not(v: i32) -> i32 { irb_binop(OP_XOR, v, c_all_ones(vals[v].ty), "", false) }
fn msn_cast(o: i64, v: i32, t: i32, name: const u8[:]) -> i32 { irb_cast(o, v, t, name, name.len > 0) }
fn msn_sext(v: i32, t: i32) -> i32 { irb_cast(OP_SEXT, v, t, "", false) }
fn msn_zext(v: i32, t: i32) -> i32 { irb_cast(OP_ZEXT, v, t, "", false) }
fn msn_trunc(v: i32, t: i32) -> i32 { irb_cast(OP_TRUNC, v, t, "", false) }
fn msn_bitcast(v: i32, t: i32) -> i32 { irb_cast(OP_BITCAST, v, t, "", false) }
fn msn_bitcast_named(v: i32, t: i32, name: const u8[:]) -> i32 { irb_cast(OP_BITCAST, v, t, name, name.len > 0) }
fn msn_icmp(p: i64, a: i32, b: i32, name: const u8[:]) -> i32 { asn_icmp(p, a, b, name) }
fn msn_icmp_ne(a: i32, b: i32) -> i32 { asn_icmp(MSN_NE, a, b, "") }

let MSN_EQ: i64 = 32;
let MSN_NE: i64 = 33;
let MSN_UGT: i64 = 34;
let MSN_UGE: i64 = 35;
let MSN_ULT: i64 = 36;
let MSN_ULE: i64 = 37;
let MSN_SGT: i64 = 38;
let MSN_SGE: i64 = 39;
let MSN_SLT: i64 = 40;
let MSN_SLE: i64 = 41;

// CreateIntCast(V, DestTy, isSigned, Name)
fn msn_int_cast(v: i32, t: i32, signed: bool, name: const u8[:]) -> i32 {
    let vt = vals[v].ty;
    if vt == t { return v; }
    let vb = ty_scalar_bits(vt);
    let tb = ty_scalar_bits(t);
    let o = if vb > tb { OP_TRUNC } else if vb < tb { if signed { OP_SEXT } else { OP_ZEXT } } else { OP_BITCAST };
    return irb_cast(o, v, t, name, name.len > 0);
}
// CreatePointerCast(V, DestTy, Name)
fn msn_pointer_cast(v: i32, t: i32, name: const u8[:]) -> i32 {
    let vt = vals[v].ty;
    if vt == t { return v; }
    let sp = types[ty_scalar(vt)].kind == TK_PTR;
    let dp = types[ty_scalar(t)].kind == TK_PTR;
    if sp && !dp { return irb_cast(OP_PTRTOINT, v, t, name, name.len > 0); }
    if !sp && dp { return irb_cast(OP_INTTOPTR, v, t, name, name.len > 0); }
    if sp && dp && types[ty_scalar(vt)].n != types[ty_scalar(t)].n { return irb_cast(OP_ADDRSPACECAST, v, t, name, name.len > 0); }
    return irb_cast(OP_BITCAST, v, t, name, name.len > 0);
}
// CreateSelect(C, T, F, Name)
fn msn_select(c: i32, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(c) && is_constant(a) && is_constant(b) {
        let r = cf_select(c, a, b);
        if r >= 0 { return r; }
    }
    let iv = create_inst(OP_SELECT, vals[a].ty, [c, a, b]);
    return irb_insert(iv, name, name.len > 0);
}
// CreateExtractValue / CreateInsertValue
fn msn_extractvalue(agg: i32, idxs: const i32[:]) -> i32 {
    if is_constant(agg) { let r = cf_extractvalue(agg, idxs); if r >= 0 { return r; } }
    var t: i32 = vals[agg].ty;
    for x in idxs { t = ty_index(t, x as i64); }
    let iv = create_inst(OP_EXTRACTVALUE, t, [agg]);
    let at = ints.len as i32;
    for x in idxs { ints.push(x); }
    insts[inst_of(iv)].aux = at;
    insts[inst_of(iv)].naux = idxs.len as i32;
    return irb_insert(iv, "", false);
}
fn msn_insertvalue(agg: i32, v: i32, idxs: const i32[:]) -> i32 {
    if is_constant(agg) && is_constant(v) { let r = cf_insertvalue(agg, v, idxs); if r >= 0 { return r; } }
    let iv = create_inst(OP_INSERTVALUE, vals[agg].ty, [agg, v]);
    let at = ints.len as i32;
    for x in idxs { ints.push(x); }
    insts[inst_of(iv)].aux = at;
    insts[inst_of(iv)].naux = idxs.len as i32;
    return irb_insert(iv, "", false);
}
// CreateExtractElement(V, Idx) / CreateInsertElement(V, E, Idx): constants fold to constant expressions
fn msn_extractelement(v: i32, idx: i32, name: const u8[:]) -> i32 {
    if is_constant(v) && is_constant(idx) { return ce_extractelement(v, idx); }
    let iv = create_inst(OP_EXTRACTELEMENT, types[vals[v].ty as i32].a, [v, idx]);
    return irb_insert(iv, name, name.len > 0);
}
fn msn_insertelement(v: i32, e: i32, idx: i32, name: const u8[:]) -> i32 {
    if is_constant(v) && is_constant(e) && is_constant(idx) { return ce_insertelement(v, e, idx); }
    let iv = create_inst(OP_INSERTELEMENT, vals[v].ty, [v, e, idx]);
    return irb_insert(iv, name, name.len > 0);
}
// CreateExtractElement(V, uint64_t Idx): an i64 index
fn msn_extract_at(v: i32, k: i64) -> i32 { msn_extractelement(v, c_int(T_I64, k), "") }
fn msn_insert_at(v: i32, e: i32, k: i64) -> i32 { msn_insertelement(v, e, c_int(T_I64, k), "") }
fn msn_shuffle(a: i32, b: i32, mask: const i32[:], name: const u8[:]) -> i32 { irb_shuffle(a, b, mask, name, name.len > 0) }
fn msn_load(t: i32, p: i32, align: i64, name: const u8[:]) -> i32 { irb_load(t, p, align, false, name, name.len > 0) }
fn msn_store(v: i32, p: i32, align: i64) -> i32 { irb_store(v, p, align, false) }
fn msn_abi_align(t: i32) -> i64 { dl_align(t, true) }
// CreatePtrAdd(Ptr, Offset, Name)
fn msn_ptr_add(p: i32, off: i32, name: const u8[:]) -> i32 { irb_gep(T_I8, p, [off], 0, name, name.len > 0) }
// CreateConstGEP1_32(Ty, Ptr, Idx)
fn msn_const_gep1_32(t: i32, p: i32, idx: i64) -> i32 { irb_gep(t, p, [c_int(T_I32, idx)], 0, "", false) }
fn msn_call(c: AsnCallee, argsv: const i32[:]) -> i32 { san_call(c.f, c.fty, argsv) }
fn msn_call_named(c: AsnCallee, argsv: const i32[:], name: const u8[:]) -> i32 {
    let ci = san_call(c.f, c.fty, argsv);
    if name.len > 0 && vals[ci].ty != T_VOID { set_name(ci, name); }
    return ci;
}
// IRBuilder::CreateIntrinsic(ID, OverloadTypes, Args)
fn msn_intrinsic(id: i64, ov: const i32[:], argsv: const i32[:], name: const u8[:]) -> i32 {
    let c = irb_intrinsic_call(id, ov, argsv, []);
    if name.len > 0 && vals[c].ty != T_VOID { set_name(c, name); }
    return c;
}
// CreateOrReduce / CreateAndReduce
fn msn_or_reduce(v: i32) -> i32 { irb_intrinsic_call(IID_vector_reduce_or as i64, [vals[v].ty as i32], [v], []) }
fn msn_and_reduce(v: i32) -> i32 { irb_intrinsic_call(IID_vector_reduce_and as i64, [vals[v].ty as i32], [v], []) }
fn msn_inst_align(i: i32) -> i64 { asn_inst_align(i) }

// ---------------------------------------------------------------------------------------------
// Per-function state (MemorySanitizerVisitor)

struct MsnCheck { shadow: i32, origin: i32, ins: i32 }

var msn_f: i32 = -1;
var msn_prologue_end: i32 = -1;
var msn_insert_checks: bool = false;
var msn_propagate: bool = false;
var msn_poison_stack: bool = false;
var msn_poison_undef: bool = false;
var msn_poison_undef_vectors: bool = false;
var msn_instructions: i32[>..<];
var msn_shadow_phis: i32[>..<];
var msn_checks: MsnCheck[>..<];
var msn_alloca_set: i32[>..<];
var msn_lifetime_ins: i32[>..<];        // LifetimeStartList: (the intrinsic, the alloca)
var msn_lifetime_ai: i32[>..<];
var msn_store_list: i32[>..<];
var msn_splittable: i64 = 0;
var msn_lazy_counted: bool = false;
var msn_lazy_loc: i32[>..<];             // LazyWarningDebugLocationCount: debug location -> count
var msn_lazy_cnt: i64[>..<];
var msn_metadata_alloca: i32 = -1;

// ShadowMap / OriginMap: value id -> shadow / origin (-1 = none); the keys for the reset
var msn_smap: i32[>..<];
var msn_omap: i32[>..<];
var msn_skeys: i32[>..<];
var msn_okeys: i32[>..<];

fn msn_maps_clear() {
    for k in msn_skeys { msn_smap[k] = -1; }
    for k in msn_okeys { msn_omap[k] = -1; }
    msn_skeys.clear();
    msn_okeys.clear();
}
fn msn_smap_get(v: i32) -> i32 { if (v as i64) < msn_smap.len { msn_smap[v] } else { -1 } }
fn msn_omap_get(v: i32) -> i32 { if (v as i64) < msn_omap.len { msn_omap[v] } else { -1 } }
fn msn_smap_put(v: i32, s: i32) {
    while msn_smap.len <= (v as i64) { msn_smap.push(-1); }
    if msn_smap[v] < 0 { msn_skeys.push(v); }
    msn_smap[v] = s;
}
fn msn_omap_put(v: i32, o: i32) {
    while msn_omap.len <= (v as i64) { msn_omap.push(-1); }
    if msn_omap[v] < 0 { msn_okeys.push(v); }
    msn_omap[v] = o;
}

// ---------------------------------------------------------------------------------------------
// Shadow types

// Type::isSized
recursive fn msn_is_sized(t: i32) -> bool {
    let k = types[t].kind;
    if k == TK_TARGETEXT { return types[target_layout_type(t)].kind != TK_VOID; }
    return ty_is_sized(t);
}
// isScalableNonVectorType (a scalable target extension type such as target("aarch64.svcount"))
fn msn_is_scalable_non_vector(t: i32) -> bool { !ty_is_vector(t) && dl_ty_scalable(t) }

var msn_scratch: i32[>..<];

// getShadowTy(OrigTy): -1 for an unsized type
recursive fn msn_shadow_ty(t: i32) -> i32 {
    if !msn_is_sized(t) { return -1; }
    let k = types[t].kind;
    if k == TK_INT { return t; }
    if k == TK_FVEC || k == TK_SVEC { return ty_vector(ty_int(dl_size_bits(types[t].a)), types[t].cnt, k == TK_SVEC); }
    if k == TK_ARRAY { return ty_array(msn_shadow_ty(types[t].a), types[t].cnt); }
    if k == TK_STRUCT {
        let mark = msn_scratch.len;
        for i in types[t].cnt { let e = msn_shadow_ty(ty_field(t, i)); msn_scratch.push(e); }
        let at = ints.len as i32;
        for j in mark..msn_scratch.len { ints.push(msn_scratch[j]); }
        msn_scratch.resize(mark, -1);
        return ty_struct_run(at, types[t].cnt, (types[t].flags & TF_PACKED) != 0);
    }
    if msn_is_scalable_non_vector(t) { return t; }
    return ty_int(dl_size_bits(t));
}
fn msn_shadow_ty_v(v: i32) -> i32 { msn_shadow_ty(vals[v].ty) }

// getCleanShadow(OrigTy) / getCleanShadow(V): -1 for an unsized type
fn msn_clean_shadow(t: i32) -> i32 {
    let st = msn_shadow_ty(t);
    if st < 0 { return -1; }
    return c_null(st);
}
fn msn_clean_shadow_v(v: i32) -> i32 { msn_clean_shadow(vals[v].ty) }

// getPoisonedShadow(ShadowTy)
recursive fn msn_poisoned_shadow(st: i32) -> i32 {
    let k = types[st].kind;
    if k == TK_INT || k == TK_FVEC || k == TK_SVEC { return c_all_ones(st); }
    if k == TK_ARRAY {
        let e = msn_poisoned_shadow(types[st].a);
        var els: i32[>..<] = [];
        for i in types[st].cnt { els.push(e); }
        return c_aggregate(st, els);
    }
    if k == TK_STRUCT {
        let mark = msn_scratch.len;
        for i in types[st].cnt { let e = msn_poisoned_shadow(ty_field(st, i)); msn_scratch.push(e); }
        var els: i32[>..<] = [];
        for j in mark..msn_scratch.len { els.push(msn_scratch[j]); }
        msn_scratch.resize(mark, -1);
        return c_aggregate(st, els);
    }
    fatal("internal: msan: unexpected shadow type");
    return -1;
}
// getPoisonedShadow(V)
fn msn_poisoned_shadow_v(v: i32) -> i32 {
    let st = msn_shadow_ty_v(v);
    if st < 0 { return -1; }
    return msn_poisoned_shadow(st);
}
fn msn_clean_origin() -> i32 { c_int(T_I32, 0) }

// ---------------------------------------------------------------------------------------------
// convertShadowToScalar / convertToBool

recursive fn msn_shadow_to_scalar(v: i32) -> i32 {
    let t = vals[v].ty;
    let k = types[t].kind;
    if k == TK_STRUCT {
        // collapseStructShadow
        let fv = c_int(T_I1, 0);
        var agg = fv;
        for idx in types[t].cnt {
            let item = msn_extractvalue(v, [idx as i32]);
            let b = msn_to_bool(item, "");
            if agg != fv { agg = msn_or(agg, b); } else { agg = b; }
        }
        return agg;
    }
    if k == TK_ARRAY {
        // collapseArrayShadow
        let n = types[t].cnt;
        if n == 0 { return c_int(T_I1, 0); }
        let first = msn_extractvalue(v, [0]);
        var agg = msn_shadow_to_scalar(first);
        for idx in 1..n {
            let item = msn_extractvalue(v, [idx as i32]);
            let inner = msn_shadow_to_scalar(item);
            agg = msn_or(agg, inner);
        }
        return agg;
    }
    if k == TK_SVEC { return msn_shadow_to_scalar(msn_or_reduce(v)); }
    if k == TK_FVEC { return msn_bitcast(v, ty_int(types[t].cnt * ty_scalar_bits(t))); }
    return v;
}
recursive fn msn_to_bool(v: i32, name: const u8[:]) -> i32 {
    let t = vals[v].ty;
    if types[t].kind != TK_INT { return msn_to_bool(msn_shadow_to_scalar(v), name); }
    if ty_bits(t) == 1 { return v; }
    return msn_icmp(MSN_NE, v, c_int(t, 0), name);
}

// VectorOrPrimitiveTypeSizeInBits
fn msn_vec_or_prim_bits(t: i32) -> i64 {
    if ty_is_vector(t) { return types[t].cnt * ty_scalar_bits(t); }
    return ty_scalar_bits(t);
}

// CreateShadowCast(IRB, V, dstTy, Signed)
fn msn_shadow_cast(v: i32, dst: i32, signed: bool) -> i32 {
    let src = vals[v].ty;
    if src == dst { return v; }
    let sb = msn_vec_or_prim_bits(src);
    let db = msn_vec_or_prim_bits(dst);
    if sb > 1 && db == 1 { return msn_icmp_ne(v, msn_clean_shadow_v(v)); }
    if ty_is_int(dst) && ty_is_int(src) { return msn_int_cast(v, dst, signed, ""); }
    if ty_is_vector(dst) && ty_is_vector(src) && types[dst].cnt == types[src].cnt && types[dst].kind == types[src].kind {
        return msn_int_cast(v, dst, signed, "");
    }
    let v1 = msn_bitcast(v, ty_int(sb));
    let v2 = msn_int_cast(v1, ty_int(db), signed, "");
    return msn_bitcast(v2, dst);
}

// CreateAppToShadowCast(IRB, V)
fn msn_app_to_shadow_cast(v: i32) -> i32 {
    let st = msn_shadow_ty_v(v);
    if vals[v].ty == st { return v; }
    if types[ty_scalar(vals[v].ty)].kind == TK_PTR { return msn_cast(OP_PTRTOINT, v, st, ""); }
    return msn_bitcast(v, st);
}

// IRBuilder::CreateTypeSize(IntptrTy, TS)
fn msn_type_size(t: i32, size: i64, scalable: bool) -> i32 {
    if !scalable { return c_int(t, size); }
    let none: i32[0] = [];
    let vs = irb_intrinsic_call(IID_vscale as i64, [t], none[..], []);
    if size == 1 { return vs; }
    let mul = create_inst(OP_MUL, t, [vs, c_int(t, size)]);
    insts[inst_of(mul)].flags = FL_NUW;
    return irb_insert(mul, "", false);
}
// DL.getTypeStoreSize(T): (bytes, scalable)
fn msn_store_size(t: i32) -> i64, bool { return dl_store_size(t), dl_ty_scalable(t); }
// DL.getTypeSizeInBits(T): (bits, scalable)
fn msn_size_bits(t: i32) -> i64, bool { return dl_size_bits(t), dl_ty_scalable(t); }

// TypeSizeToSizeIndex(TS)
fn msn_size_index(bits: i64, scalable: bool) -> i64 {
    if scalable { return MSN_NUM_ACCESS_SIZES; }
    if bits <= 8 { return 0; }
    let n = (bits + 7) / 8;
    var r: i64 = 0;
    while ((1 as i64) << (r as u64)) < n { r++; }
    return r;
}

// ---------------------------------------------------------------------------------------------
// Shadow and origin addresses

// ptrToIntPtrType / getPtrToShadowPtrType / constToIntPtr
fn msn_int_ptr_type(t: i32) -> i32 {
    if ty_is_vector(t) { return ty_vector(msn_intptr, types[t].cnt, types[t].kind == TK_SVEC); }
    return msn_intptr;
}
fn msn_shadow_ptr_type(t: i32) -> i32 {
    if ty_is_vector(t) { return ty_vector(msn_ptr_ty, types[t].cnt, types[t].kind == TK_SVEC); }
    return msn_ptr_ty;
}
fn msn_const_to_int_ptr(t: i32, c: u64) -> i32 {
    let e = c_int(msn_intptr, c as i64);
    if ty_is_vector(t) { return c_splat(t, e); }
    return e;
}

// getShadowPtrOffset(Addr, IRB)
fn msn_shadow_ptr_offset(addr: i32) -> i32 {
    let it = msn_int_ptr_type(vals[addr].ty);
    var off = msn_pointer_cast(addr, it, "");
    if msn_and_mask != 0 { off = msn_and(off, msn_const_to_int_ptr(it, ~msn_and_mask)); }
    if msn_xor_mask != 0 { off = msn_xor(off, msn_const_to_int_ptr(it, msn_xor_mask)); }
    return off;
}

// getShadowOriginPtrUserspace(Addr, IRB, ShadowTy, Alignment): align 0 = no alignment
fn msn_shadow_origin_ptr_user(addr: i32, align: i64) -> i32, i32 {
    let it = msn_int_ptr_type(vals[addr].ty);
    let soff = msn_shadow_ptr_offset(addr);
    var slong = soff;
    if msn_shadow_base != 0 { slong = irb_binop(OP_ADD, slong, msn_const_to_int_ptr(it, msn_shadow_base), "", false); }
    let sptr = msn_cast(OP_INTTOPTR, slong, msn_shadow_ptr_type(it), "");
    var optr: i32 = -1;
    if msn_track != 0 {
        var olong = soff;
        if msn_origin_base != 0 { olong = irb_binop(OP_ADD, olong, msn_const_to_int_ptr(it, msn_origin_base), "", false); }
        if align == 0 || align < MSN_MIN_ORIGIN_ALIGN {
            let mask = (MSN_MIN_ORIGIN_ALIGN - 1) as u64;
            olong = msn_and(olong, msn_const_to_int_ptr(it, ~mask));
        }
        optr = msn_cast(OP_INTTOPTR, olong, msn_shadow_ptr_type(it), "");
    }
    return sptr, optr;
}

// createMetadataCall(IRB, Callee, Args)
fn msn_metadata_call(c: AsnCallee, argsv: const i32[:]) -> i32 {
    if msn_tt.arch == TA_systemz { msn_fail("KMSAN metadata calls on SystemZ"); }
    return msn_call(c, argsv);
}

// getShadowOriginPtrKernelNoVec(Addr, IRB, ShadowTy, isStore)
fn msn_shadow_origin_ptr_kernel_novec(addr: i32, shadow_ty: i32, is_store: bool) -> i32, i32 {
    let size, sc = msn_store_size(shadow_ty);
    if sc { msn_fail("KMSAN accesses of scalable types (TypeSize to int)"); }
    let k = msn_kmsan_access_fn_index(size);
    let ac = msn_pointer_cast(addr, msn_ptr_ty, "");
    var sop: i32 = -1;
    if k >= 0 {
        sop = msn_metadata_call(if is_store { msn_md_store_fn[k] } else { msn_md_load_fn[k] }, [ac]);
    } else {
        let sv = c_int(msn_intptr, size);
        sop = msn_metadata_call(if is_store { msn_md_store_n_fn } else { msn_md_load_n_fn }, [ac, sv]);
    }
    var sptr = msn_extractvalue(sop, [0]);
    sptr = msn_pointer_cast(sptr, msn_ptr_ty, "");
    let optr = msn_extractvalue(sop, [1]);
    return sptr, optr;
}

// getShadowOriginPtrKernel(Addr, IRB, ShadowTy, isStore)
fn msn_shadow_origin_ptr_kernel(addr: i32, shadow_ty: i32, is_store: bool) -> i32, i32 {
    let vt = vals[addr].ty;
    if !ty_is_vector(vt) { return msn_shadow_origin_ptr_kernel_novec(addr, shadow_ty, is_store); }
    if types[vt].kind == TK_SVEC { msn_fail("KMSAN accesses through a scalable vector of pointers"); }
    let n = types[vt].cnt;
    let pv = ty_vector(msn_ptr_ty, n, false);
    var sptrs = c_null(pv);
    var optrs: i32 = -1;
    if msn_track != 0 { optrs = c_null(pv); }
    for i in n {
        let one = msn_extractelement(addr, c_int(T_I32, i), "");
        let sp, opp = msn_shadow_origin_ptr_kernel_novec(one, shadow_ty, is_store);
        sptrs = msn_insertelement(sptrs, sp, c_int(T_I32, i), "");
        if msn_track != 0 { optrs = msn_insertelement(optrs, opp, c_int(T_I32, i), ""); }
    }
    return sptrs, optrs;
}

// getShadowOriginPtr(Addr, IRB, ShadowTy, Alignment, isStore)
fn msn_shadow_origin_ptr(addr: i32, shadow_ty: i32, align: i64, is_store: bool) -> i32, i32 {
    if msn_kernel { return msn_shadow_origin_ptr_kernel(addr, shadow_ty, is_store); }
    return msn_shadow_origin_ptr_user(addr, align);
}

// getShadowPtrForArgument / getOriginPtrForArgument / getShadowPtrForRetval / getOriginPtrForRetval
fn msn_shadow_ptr_for_arg(off: i64) -> i32 { msn_ptr_add(msn_param_tls, c_int(msn_intptr, off), "_msarg") }
fn msn_origin_ptr_for_arg(off: i64) -> i32 {
    if msn_track == 0 { return -1; }
    return msn_ptr_add(msn_param_origin_tls, c_int(msn_intptr, off), "_msarg_o");
}
fn msn_shadow_ptr_for_retval() -> i32 { msn_pointer_cast(msn_retval_tls, msn_ptr_ty, "_msret") }
fn msn_origin_ptr_for_retval() -> i32 { msn_retval_origin_tls }

// ---------------------------------------------------------------------------------------------
// Shadow and origin maps

// setShadow(V, SV)
fn msn_set_shadow(v: i32, sv: i32) {
    if is_constant(v) { return; }   // handleBlendvIntrinsic may set the shadow of a folded constant: unused
    if msn_smap_get(v) >= 0 { fatal("internal: msan: values may only have one shadow"); }
    msn_smap_put(v, if msn_propagate { sv } else { msn_clean_shadow_v(v) });
}
// setOrigin(V, Origin)
fn msn_set_origin(v: i32, o: i32) {
    if msn_track == 0 || is_constant(v) { return; }
    if msn_omap_get(v) >= 0 { fatal("internal: msan: values may only have one origin"); }
    msn_omap_put(v, o);
}
fn msn_set_clean(i: i32) {
    msn_set_shadow(i, msn_clean_shadow_v(i));
    msn_set_origin(i, msn_clean_origin());
}

fn msn_has_nosanitize(v: i32) -> bool { is_inst(v) && inst_get_md(v, MDK_NOSANITIZE) >= 0 }

// getShadow(V)
fn msn_get_shadow(v: i32) -> i32 {
    if is_inst(v) {
        if !msn_propagate || msn_has_nosanitize(v) { return msn_clean_shadow_v(v); }
        let s = msn_smap_get(v);
        if s < 0 { fatal("internal: msan: no shadow for a value"); }
        return s;
    }
    let k = vals[v].kind;
    if k == VK_UNDEF || k == VK_POISON {
        return if msn_propagate && msn_poison_undef { msn_poisoned_shadow_v(v) } else { msn_clean_shadow_v(v) };
    }
    if is_arg(v) {
        let s = msn_smap_get(v);
        if s >= 0 { return s; }
        let saved = msn_irb_save();
        msn_at(msn_prologue_end);
        let r = msn_arg_shadow(v);
        msn_irb_restore(saved);
        msn_smap_put(v, r);
        return r;
    }
    let t = vals[v].ty;
    if types[t].kind == TK_FVEC && is_constant(v) && ic::contains_undef_or_poison_element(v) && msn_propagate && msn_poison_undef_vectors {
        var sv: i32[>..<] = [];
        for i in types[t].cnt {
            let e = c_aggregate_element(v, i);
            let ek = vals[e].kind;
            sv.push(if ek == VK_UNDEF || ek == VK_POISON { msn_poisoned_shadow_v(e) } else { msn_clean_shadow_v(e) });
        }
        return c_aggregate(msn_shadow_ty(t), sv);
    }
    return msn_clean_shadow_v(v);
}
fn msn_shadow_op(i: i32, k: i64) -> i32 { msn_get_shadow(op(i, k)) }

// getShadow(Argument) with EntryIRB(FnPrologueEnd)
fn msn_arg_shadow(v: i32) -> i32 {
    let f = msn_f;
    var arg_offset: i64 = 0;
    for ai in func_nargs(f) {
        let fa = func_arg(f, ai);
        let ft = vals[fa].ty;
        if !msn_is_sized(ft) || dl_ty_scalable(ft) {
            if fa == v {
                msn_set_origin(fa, msn_clean_origin());
                return msn_clean_shadow_v(v);
            }
            continue;
        }
        let bva = aset_find(fn_aset(f, 2 + ai), AK_ByVal);
        let byval = bva >= 0;
        let bty = if byval { attrs[bva].ty } else { -1 };
        let size = if byval { dl_alloc_size(bty) } else { dl_alloc_size(ft) };
        if fa == v {
            let overflow = arg_offset + size > MSN_PARAM_TLS_SIZE;
            if byval {
                let pa = aset_int_of(fn_aset(f, 2 + ai), AK_Alignment) as i64;
                let arg_align = if pa > 0 { pa } else { msn_abi_align(bty) };
                let cps, cpo = msn_shadow_origin_ptr(v, T_I8, arg_align, true);
                if !msn_propagate || overflow {
                    irb_memset(cps, c_int(T_I8, 0), c_int(T_I64, size), arg_align, false);
                } else {
                    let base = msn_shadow_ptr_for_arg(arg_offset);
                    let ca = min(arg_align, MSN_SHADOW_TLS_ALIGN);
                    irb_memcpy(cps, ca, base, ca, c_int(T_I64, size), false);
                    if msn_track != 0 {
                        let optr = msn_origin_ptr_for_arg(arg_offset);
                        let osz = align_to(size, MSN_MIN_ORIGIN_ALIGN);
                        irb_memcpy(cpo, MSN_MIN_ORIGIN_ALIGN, optr, MSN_MIN_ORIGIN_ALIGN, c_int(T_I64, osz), false);
                    }
                }
            }
            if !msn_propagate || overflow || byval || (msn_eager && aset_has(fn_aset(f, 2 + ai), AK_NoUndef)) {
                msn_set_origin(fa, msn_clean_origin());
                return msn_clean_shadow_v(v);
            }
            let base = msn_shadow_ptr_for_arg(arg_offset);
            let r = msn_load(msn_shadow_ty_v(fa), base, MSN_SHADOW_TLS_ALIGN, "");
            if msn_track != 0 {
                let optr = msn_origin_ptr_for_arg(arg_offset);
                msn_set_origin(fa, msn_load(T_I32, optr, msn_abi_align(T_I32), ""));
            }
            return r;
        }
        arg_offset += align_to(size, MSN_SHADOW_TLS_ALIGN);
    }
    fatal("internal: msan: could not find shadow for an argument");
    return -1;
}

// getOrigin(V)
fn msn_get_origin(v: i32) -> i32 {
    if msn_track == 0 { return -1; }
    if !msn_propagate || is_constant(v) || vals[v].kind == VK_INLINEASM { return msn_clean_origin(); }
    if msn_has_nosanitize(v) { return msn_clean_origin(); }
    let o = msn_omap_get(v);
    if o < 0 { fatal("internal: msan: missing origin"); }
    return o;
}
fn msn_origin_op(i: i32, k: i64) -> i32 { msn_get_origin(op(i, k)) }

// insertCheckShadow(Shadow, Origin, OrigIns)
fn msn_insert_check_shadow(shadow: i32, origin: i32, ins: i32) {
    if !msn_insert_checks { return; }
    if msn_is_scalable_non_vector(vals[shadow].ty) { return; }
    msn_checks.push(MsnCheck { shadow: shadow, origin: origin, ins: ins });
}
// insertCheckShadowOf(Val, OrigIns)
fn msn_insert_check_shadow_of(val: i32, ins: i32) {
    var shadow: i32 = -1;
    var origin: i32 = -1;
    if msn_cl_check_constant_shadow {
        shadow = msn_get_shadow(val);
        if shadow < 0 { return; }
        origin = msn_get_origin(val);
    } else {
        shadow = msn_get_shadow(val);
        if shadow < 0 || !is_inst(shadow) { return; }
        origin = msn_get_origin(val);
        if origin >= 0 && !is_inst(origin) { origin = -1; }
    }
    msn_insert_check_shadow(shadow, origin, ins);
}

// ---------------------------------------------------------------------------------------------
// Combiner<CombineShadow>: the IRBuilder is the current global one

struct MsnComb { shadow: i32, origin: i32, combine: bool }

fn msn_comb(combine: bool) -> MsnComb { MsnComb { shadow: -1, origin: -1, combine: combine } }
fn msn_comb_add_so(c: MsnComb&, op_shadow0: i32, op_origin: i32) {
    var op_shadow = op_shadow0;
    if c.combine {
        if c.shadow < 0 { c.shadow = op_shadow; }
        else {
            op_shadow = msn_shadow_cast(op_shadow, vals[c.shadow].ty, false);
            c.shadow = msn_binop(OP_OR, c.shadow, op_shadow, "_msprop");
        }
    }
    if msn_track != 0 {
        if c.origin < 0 { c.origin = op_origin; }
        else if !(is_constant(op_origin) && is_null_value(op_origin)) {
            let cond = msn_to_bool(op_shadow, "");
            c.origin = msn_select(cond, op_origin, c.origin, "");
        }
    }
}
fn msn_comb_add(c: MsnComb&, v: i32) {
    let s = msn_get_shadow(v);
    let o = if msn_track != 0 { msn_get_origin(v) } else { -1 };
    msn_comb_add_so(c, s, o);
}
fn msn_comb_done(c: MsnComb&, i: i32) {
    if c.combine {
        c.shadow = msn_shadow_cast(c.shadow, msn_shadow_ty_v(i), false);
        msn_set_shadow(i, c.shadow);
    }
    if msn_track != 0 { msn_set_origin(i, c.origin); }
}

// setOriginForNaryOp(I)
fn msn_set_origin_for_nary_op(i: i32) {
    if msn_track == 0 { return; }
    msn_at(i);
    var oc = msn_comb(false);
    for k in nops(i) { msn_comb_add(oc, op(i, k)); }
    msn_comb_done(oc, i);
}

// handleShadowOr(I)
fn msn_handle_shadow_or(i: i32) {
    msn_at(i);
    var sc = msn_comb(true);
    for k in msn_nops(i) { msn_comb_add(sc, op(i, k)); }
    msn_comb_done(sc, i);
}
// I.operands(): a call's operands include the callee (and bundle operands)
fn msn_nops(i: i32) -> i64 { nops(i) }

// ---------------------------------------------------------------------------------------------
// Origins in memory

// updateOrigin(V, IRB)
fn msn_update_origin(v: i32) -> i32 {
    if msn_track <= 1 { return v; }
    return msn_call(msn_chain_origin_fn, [v]);
}
// originToIntptr(IRB, Origin)
fn msn_origin_to_intptr(origin0: i32) -> i32 {
    if dl_store_size(msn_intptr) == MSN_ORIGIN_SIZE { return origin0; }
    let origin = msn_int_cast(origin0, msn_intptr, false, "");
    return msn_or(origin, irb_binop(OP_SHL, origin, c_int(msn_intptr, MSN_ORIGIN_SIZE * 8), "", false));
}

// paintOrigin(IRB, Origin, OriginPtr, TS, Alignment)
fn msn_paint_origin(origin: i32, origin_ptr: i32, size: i64, scalable: bool, alignment: i64) {
    let ip_align = msn_abi_align(msn_intptr);
    let ip_size = dl_store_size(msn_intptr);
    if scalable {
        let sz = msn_type_size(msn_intptr, size, true);
        let round_up = irb_binop(OP_ADD, sz, c_int(msn_intptr, MSN_ORIGIN_SIZE - 1), "", false);
        let end = irb_binop(OP_UDIV, round_up, c_int(msn_intptr, MSN_ORIGIN_SIZE), "", false);
        if irb_pos < 0 { fatal("internal: msan: paintOrigin at the end of a block"); }
        let dl = irb_dl;
        let pt, index = asn_split_simple_for_loop(end, irb_pos);
        msn_at(pt);
        irb_dl = dl;
        let gep = irb_gep(T_I32, origin_ptr, [index], 0, "", false);
        msn_store(origin, gep, MSN_MIN_ORIGIN_ALIGN);
        return;
    }
    var ofs: i64 = 0;
    var cur = alignment;
    if alignment >= ip_align && ip_size > MSN_ORIGIN_SIZE {
        let io = msn_origin_to_intptr(origin);
        let iop = msn_pointer_cast(origin_ptr, msn_ptr_ty, "");
        for i in size / ip_size {
            let p = if i > 0 { msn_const_gep1_32(msn_intptr, iop, i) } else { iop };
            msn_store(io, p, cur);
            ofs += ip_size / MSN_ORIGIN_SIZE;
            cur = ip_align;
        }
    }
    var i = ofs;
    while i < (size + MSN_ORIGIN_SIZE - 1) / MSN_ORIGIN_SIZE {
        let gep = if i > 0 { msn_const_gep1_32(T_I32, origin_ptr, i) } else { origin_ptr };
        msn_store(origin, gep, cur);
        cur = MSN_MIN_ORIGIN_ALIGN;
        i++;
    }
}

// isKnownNonZero(C, DL) for a constant shadow
fn msn_const_known_non_zero(c: i32) -> bool { is_known_non_zero(c, 0) }

// instrumentWithCalls(V)
fn msn_instrument_with_calls(v: i32) -> bool {
    if is_constant(v) { return false; }
    msn_splittable++;
    return msn_cl_call_threshold >= 0 && msn_splittable > msn_cl_call_threshold;
}

// storeOrigin(IRB, Addr, Shadow, Origin, OriginPtr, Alignment)
fn msn_store_origin(addr: i32, shadow: i32, origin: i32, origin_ptr: i32, alignment: i64) {
    let oa = max(MSN_MIN_ORIGIN_ALIGN, alignment);
    let ss, sc = msn_store_size(vals[shadow].ty);
    let conv = msn_shadow_to_scalar(shadow);
    if is_constant(conv) {
        if !msn_cl_check_constant_shadow || is_null_value(conv) { return; }
        if msn_const_known_non_zero(conv) {
            msn_paint_origin(msn_update_origin(origin), origin_ptr, ss, sc, oa);
            return;
        }
    }
    let bits, bsc = msn_size_bits(vals[conv].ty);
    let si = msn_size_index(bits, bsc);
    if msn_instrument_with_calls(conv) && si < MSN_NUM_ACCESS_SIZES && !msn_kernel {
        let conv2 = msn_zext(conv, ty_int(8 * ((1 as i64) << (si as u64))));
        let cb = msn_call(msn_maybe_store_origin_fn[si], [conv2, addr, origin]);
        gcv_add_call_param_attr(cb, 0, AK_ZExt);
        gcv_add_call_param_attr(cb, 2, AK_ZExt);
    } else {
        let cmp = msn_to_bool(conv, "_mscmp");
        if irb_pos < 0 { fatal("internal: msan: storeOrigin at the end of a block"); }
        let term = split_block_and_insert_if_then(cmp, irb_pos, false, msn_origin_weights);
        msn_at(term);
        msn_paint_origin(msn_update_origin(origin), origin_ptr, ss, sc, oa);
    }
}

// materializeStores
fn msn_materialize_stores() {
    for si in msn_store_list {
        msn_at(si);
        let val = op(si, 0);
        let addr = op(si, 1);
        let atomic = insts[inst_of(si)].ord != 0;
        let shadow = if atomic { msn_clean_shadow_v(val) } else { msn_get_shadow(val) };
        let alignment = msn_inst_align(si);
        let oa = max(MSN_MIN_ORIGIN_ALIGN, alignment);
        let sp, opp = msn_shadow_origin_ptr(addr, vals[shadow].ty, alignment, true);
        msn_store(shadow, sp, alignment);
        if atomic { insts[inst_of(si)].ord = msn_add_release_ordering(insts[inst_of(si)].ord); }
        if msn_track != 0 && !atomic { msn_store_origin(addr, shadow, msn_get_origin(val), opp, oa); }
    }
}

// addReleaseOrdering / addAcquireOrdering (NotAtomic 0, Unordered 1, Monotonic 2, Acquire 4, Release 5,
// AcquireRelease 6, SequentiallyConsistent 7)
fn msn_add_release_ordering(a: u8) -> u8 {
    if a == 0 { return 0; }
    if a == 1 || a == 2 || a == 5 { return 5; }
    if a == 4 || a == 6 { return 6; }
    if a == 7 { return 7; }
    return a;
}
fn msn_add_acquire_ordering(a: u8) -> u8 {
    if a == 0 { return 0; }
    if a == 1 || a == 2 || a == 4 { return 4; }
    if a == 5 || a == 6 { return 6; }
    if a == 7 { return 7; }
    return a;
}

// ---------------------------------------------------------------------------------------------
// Checks

// shouldDisambiguateWarningLocation(DebugLoc)
fn msn_lazy_count_get(loc: i32) -> i64 {
    for x, k in msn_lazy_loc { if x == loc { return msn_lazy_cnt[k]; } }
    msn_lazy_loc.push(loc);
    msn_lazy_cnt.push(0);
    return 0;
}
fn msn_should_disambiguate(loc: i32) -> bool {
    if msn_track < 2 { return false; }
    if msn_lazy_loc.len == 0 {
        for c in msn_checks {
            let d = inst_get_md(c.ins, 0);
            var found = false;
            for x, k in msn_lazy_loc { if x == d { msn_lazy_cnt[k] += 1; found = true; } }
            if !found { msn_lazy_loc.push(d); msn_lazy_cnt.push(1); }
        }
    }
    return msn_lazy_count_get(loc) >= msn_cl_disambiguate;
}

// insertWarningFn(IRB, Origin)
fn msn_insert_warning_fn(origin0: i32) {
    var origin = origin0;
    if origin < 0 { origin = c_int(T_I32, 0); }
    if msn_should_disambiguate(irb_dl) {
        if is_inst(origin) {
            let nd = inst_get_md(origin, 0);
            if nd >= 0 && nd != irb_dl {
                let saved = msn_irb_save();
                irb_dl = nd;
                origin = msn_update_origin(origin);
                msn_irb_restore(saved);
            }
        }
    }
    let none: i32[0] = [];
    let c = if msn_kernel || msn_track != 0 { msn_call(msn_warning_fn, [origin]) } else { msn_call(msn_warning_fn, none[..]) };
    cb_add_fn_attr_enum(c, AK_NoMerge);
}

// materializeOneCheck(IRB, ConvertedShadow, Origin)
fn msn_materialize_one_check(conv0: i32, origin: i32) {
    var conv = conv0;
    let bits, sc = msn_size_bits(vals[conv].ty);
    let si = msn_size_index(bits, sc);
    if msn_instrument_with_calls(conv) && !msn_kernel {
        conv = msn_shadow_to_scalar(conv);
        let conv2 = msn_zext(conv, ty_int(8 * ((1 as i64) << (si as u64))));
        let o = if msn_track != 0 && origin >= 0 { origin } else { c_int(T_I32, 0) };
        if si < MSN_NUM_ACCESS_SIZES {
            let cb = msn_call(msn_maybe_warning_fn[si], [conv2, o]);
            gcv_add_call_param_attr(cb, 0, AK_ZExt);
            gcv_add_call_param_attr(cb, 1, AK_ZExt);
        } else {
            // CreateAlloca(Ty, AddrSpace = 0u)
            let t2 = vals[conv2].ty;
            let ai = create_inst(OP_ALLOCA, ty_ptr(0), [c_int(T_I32, 1)]);
            insts[inst_of(ai)].ty2 = t2;
            asn_set_align(ai, dl_align(t2, false) as u64);
            irb_insert(ai, "", false);
            msn_store(conv2, ai, msn_abi_align(t2));
            let ssz = dl_alloc_size(t2);
            let cb = msn_call(msn_maybe_warning_var_size_fn, [ai, c_int(T_I64, ssz), o]);
            gcv_add_call_param_attr(cb, 1, AK_ZExt);
            gcv_add_call_param_attr(cb, 2, AK_ZExt);
        }
    } else {
        let cmp = msn_to_bool(conv, "_mscmp");
        if irb_pos < 0 { fatal("internal: msan: a check at the end of a block"); }
        let term = split_block_and_insert_if_then(cmp, irb_pos, !msn_recover, msn_cold_weights);
        msn_at(term);
        msn_insert_warning_fn(origin);
    }
}

// materializeInstructionChecks(InstructionChecks): the checks [b, e) of msn_checks
fn msn_materialize_instruction_checks(b: i64, e: i64) {
    let combine = msn_track == 0;
    let ins = msn_checks[b].ins;
    var shadow: i32 = -1;
    for j in b..e {
        msn_at(ins);
        var conv = msn_checks[j].shadow;
        let origin = msn_checks[j].origin;
        if is_constant(conv) {
            if !msn_cl_check_constant_shadow || is_null_value(conv) { continue; }
            if msn_const_known_non_zero(conv) {
                msn_insert_warning_fn(origin);
                if !msn_recover { return; }
                continue;
            }
        }
        if !combine {
            msn_materialize_one_check(conv, origin);
            continue;
        }
        if shadow < 0 { shadow = conv; continue; }
        shadow = msn_to_bool(shadow, "_mscmp");
        conv = msn_to_bool(conv, "_mscmp");
        shadow = msn_binop(OP_OR, shadow, conv, "_msor");
    }
    if shadow >= 0 {
        msn_at(ins);
        msn_materialize_one_check(shadow, -1);
    }
}

// materializeChecks
fn msn_materialize_checks() {
    var i: i64 = 0;
    let n = msn_checks.len;
    while i < n {
        let o = msn_checks[i].ins;
        var j = i + 1;
        while j < n && msn_checks[j].ins == o { j++; }
        msn_materialize_instruction_checks(i, j);
        i = j;
    }
}

// insertKmsanPrologue(IRB)
fn msn_insert_kmsan_prologue() {
    let none: i32[0] = [];
    let cs = msn_call(msn_get_context_state_fn, none[..]);
    let z = c_int(T_I32, 0);
    let t = msn_context_state_ty;
    msn_param_tls = irb_gep(t, cs, [z, c_int(T_I32, 0)], 0, "param_shadow", true);
    msn_retval_tls = irb_gep(t, cs, [z, c_int(T_I32, 1)], 0, "retval_shadow", true);
    msn_va_arg_tls = irb_gep(t, cs, [z, c_int(T_I32, 2)], 0, "va_arg_shadow", true);
    msn_va_arg_origin_tls = irb_gep(t, cs, [z, c_int(T_I32, 3)], 0, "va_arg_origin", true);
    msn_va_arg_overflow_size_tls = irb_gep(t, cs, [z, c_int(T_I32, 4)], 0, "va_arg_overflow_size", true);
    msn_param_origin_tls = irb_gep(t, cs, [z, c_int(T_I32, 5)], 0, "param_origin", true);
    msn_retval_origin_tls = irb_gep(t, cs, [z, c_int(T_I32, 6)], 0, "retval_origin", true);
    if msn_tt.arch == TA_systemz { msn_fail("KMSAN on SystemZ"); }
}
