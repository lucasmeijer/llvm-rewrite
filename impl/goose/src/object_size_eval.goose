// ObjectSizeOffsetEvaluator: port of llvm/lib/Analysis/MemoryBuiltins.cpp (ObjectSizeOffsetEvaluator::compute,
// compute_, visitAllocaInst, visitCallBase, visitExtractElementInst, visitExtractValueInst, visitGEPOperator,
// visitIntToPtrInst, visitLoadInst, visitPHINode, visitSelectInst, visitInstruction; getAllocationSize) with
// IRBuilderBase::CreateAllocationSize / CreateTypeSize / CreateVScale (llvm/lib/IR/IRBuilder.cpp) and
// llvm::emitGEPOffset (llvm/lib/Analysis/Local.cpp). The static ObjectSizeOffsetVisitor it trusts first is
// memorybuiltins.goose's os_compute.
//
// Also the IRBuilder<TargetFolder, Inserter> both the evaluator and bounds-checking use (tfb_*;
// llvm/include/llvm/Analysis/TargetFolder.h): one global insertion state (tfb), saved and restored by value
// (InsertPointGuard). The inserter either records the new instruction (the evaluator's IRBuilderCallbackInserter
// filling InsertedInstructions) or attaches `!nosanitize !{}` (BoundsChecking's NoSanitizeInserter).
//
// The cache (CacheMap of WeakTrackingVH pairs): ose_c_* entries keyed by the stripped pointer; a folded
// size/offset phi is RAUW'd, and the cached results that refer to it are updated (the value handles follow
// RAUW). The per-function evaluator state is reset by ose_begin.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import gen_tli;
import apint;
import datalayout;
import pm;
import local;
import cfold;
import constfold;
import autoupgrade;
import memorybuiltins;
import ic;
import ic_builder;
import ic_common;

fn ose_not_ported(what: const u8[:]) { fatal(str("ObjectSizeOffsetEvaluator: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// IRBuilder<TargetFolder, ...>

struct TFB { bb: i32, pos: i32, head: bool, dl: i32, nosan: bool, record: bool }
var tfb = TFB { bb: -1, pos: -1, head: false, dl: -1, nosan: false, record: false };
var tfb_nosan_md: i32 = -1;

// SetInsertPoint(I): before I, the debug location of I
fn tfb_set_before(i: i32) { tfb.bb = inst_parent(i); tfb.pos = i; tfb.head = false; tfb.dl = inst_get_md(i, MDK_DBG); }
// SetInsertPoint(BB, It) with It = getFirstInsertionPt() (head bit); the debug location only if It != end()
fn tfb_set_at_head(bb: i32, it: i32) {
    tfb.bb = bb; tfb.pos = it; tfb.head = it >= 0;
    if it >= 0 { tfb.dl = inst_get_md(it, MDK_DBG); }
}
// SetInsertPoint(BB): the end of BB (the debug location stays)
fn tfb_set_end(bb: i32) { tfb.bb = bb; tfb.pos = -1; tfb.head = false; }

// IRBuilderBase::Insert(I, Name): InsertHelper (insertInto, setName, the inserter's extra), SetInstDebugLocation
fn tfb_insert(iv: i32, name: const u8[:]) -> i32 {
    if tfb.bb < 0 { ose_not_ported("an IRBuilder insertion without an insertion point"); }
    inst_insert_at(iv, tfb.bb, tfb.pos, tfb.head);
    if name.len > 0 && vals[iv].ty != T_VOID { set_name(iv, name); }
    if tfb.dl >= 0 { inst_set_md(iv, MDK_DBG, tfb.dl); }
    if tfb.nosan {
        if tfb_nosan_md < 0 { tfb_nosan_md = md_get(MK_TUPLE, -1, [], false); }
        inst_set_md(iv, MDK_NOSANITIZE, tfb_nosan_md);
    }
    if tfb.record { ose_inserted.push(iv); }
    return iv;
}

fn tfb_flags(nuw: bool, nsw: bool) -> u8 { var f: u8 = 0; if nuw { f |= FL_NUW; } if nsw { f |= FL_NSW; } return f; }

// CreateBinOp / CreateAdd / CreateSub / CreateMul / CreateAnd / CreateOr (TargetFolder::FoldBinOp /
// FoldNoWrapBinOp: only when both operands are constants)
fn tfb_binop(o: i64, a: i32, b: i32, fl: u8, name: const u8[:]) -> i32 {
    if vals[a].ty != vals[b].ty { ose_not_ported("a binary operator on operands of different types (an address space cast with a different index width)"); }
    let f = ic::tf_binop(o, a, b, fl);
    if f >= 0 { return f; }
    let iv = create_inst(o, vals[a].ty, [a, b]);
    insts[inst_of(iv)].flags = fl;
    return tfb_insert(iv, name);
}
fn tfb_add(a: i32, b: i32, name: const u8[:]) -> i32 { tfb_binop(OP_ADD, a, b, 0, name) }
fn tfb_sub(a: i32, b: i32) -> i32 { tfb_binop(OP_SUB, a, b, 0, "") }
fn tfb_mul(a: i32, b: i32, fl: u8, name: const u8[:]) -> i32 { tfb_binop(OP_MUL, a, b, fl, name) }
fn tfb_and(a: i32, b: i32) -> i32 { tfb_binop(OP_AND, a, b, 0, "") }
fn tfb_or(a: i32, b: i32) -> i32 { tfb_binop(OP_OR, a, b, 0, "") }

// CreateICmp(P, LHS, RHS) (TargetFolder::FoldCmp = ConstantFoldCompareInstOperands)
fn tfb_icmp(p: i64, a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_fold_cmp_operands(p, a, b, -1);
        if f >= 0 { return f; }
    }
    var rt: i32 = T_I1;
    if ty_is_vector(vals[a].ty) { rt = ty_vector(T_I1, types[vals[a].ty].cnt, types[vals[a].ty].kind == TK_SVEC); }
    let iv = create_inst(OP_ICMP, rt, [a, b]);
    insts[inst_of(iv)].pred = p as u8;
    return tfb_insert(iv, "");
}

// CreateCast(Op, V, DestTy, Name) (TargetFolder::FoldCast = ConstantFoldCastOperand)
fn tfb_cast(o: i64, v: i32, ty: i32, name: const u8[:]) -> i32 {
    if vals[v].ty == ty { return v; }
    if is_constant(v) {
        let f = cf_fold_cast_operand(o, v, ty);
        if f >= 0 { return f; }
    }
    return tfb_insert(create_inst(o, ty, [v]), name);
}
fn tfb_zext_or_trunc(v: i32, ty: i32) -> i32 {
    let vb = ty_scalar_bits(vals[v].ty);
    let db = ty_scalar_bits(ty);
    if vb < db { return tfb_cast(OP_ZEXT, v, ty, ""); }
    if vb > db { return tfb_cast(OP_TRUNC, v, ty, ""); }
    return v;
}
// CreateIntCast(V, DestTy, isSigned, Name)
fn tfb_int_cast(v: i32, ty: i32, signed: bool, name: const u8[:]) -> i32 {
    let o = if ty_scalar_bits(vals[v].ty) > ty_scalar_bits(ty) { OP_TRUNC } else if signed { OP_SEXT } else { OP_ZEXT };
    return tfb_cast(o, v, ty, name);
}

// CreateSelect(C, True, False) without MDFrom (TargetFolder::FoldSelect = ConstantFoldSelectInstruction)
fn tfb_select(c: i32, t: i32, f: i32) -> i32 {
    if is_constant(c) && is_constant(t) && is_constant(f) {
        let r = cf_select(c, t, f);
        if r >= 0 { return r; }
    }
    return tfb_insert(create_inst(OP_SELECT, vals[t].ty, [c, t, f]), "");
}

// CreatePHI(Ty, NumReservedValues)
fn tfb_phi(t: i32, reserve: i64) -> i32 {
    let pn = new_inst(OP_PHI, t, reserve);
    vals[pn].nops = 0;
    return tfb_insert(pn, "");
}

// CreateIntrinsicWithoutFolding(ID, OverloadTypes, Args) / CreateIntrinsic for intrinsics ConstantFoldScalarCall
// does not fold (vscale without operands, allow.ubsan.check)
fn tfb_intrinsic(id: i64, ov: const i32[:], argsv: const i32[:]) -> i32 {
    let f = au_get_declaration(id, ov);
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    return tfb_insert(iv, "");
}

// CreateTypeSize(Ty, Size): a constant, or CreateVScaleMultiple (vscale, times the minimum with nuw)
fn tfb_type_size(ty: i32, min: i64, scalable: bool) -> i32 {
    if !scalable || min == 0 { return c_int_ty(ty, min as u64); }
    let none: i32[0] = [];
    let vs = tfb_intrinsic(IID_vscale as i64, [ty], none[..]);
    if min == 1 { return vs; }
    return tfb_mul(vs, c_int_ty(ty, min as u64), FL_NUW, "");
}

// ---------------------------------------------------------------------------------------------
// The evaluator

// SizeOffsetValue: -1 = unknown (nullptr)
struct SOV { size: i32, off: i32 }
fn sov_unknown() -> SOV { SOV { size: -1, off: -1 } }
fn sov_both(s: SOV) -> bool { s.size >= 0 && s.off >= 0 }
fn sov_any(s: SOV) -> bool { s.size >= 0 || s.off >= 0 }

var ose_c_key: i32[>..<];     // CacheMap entries (key -1: erased)
var ose_c_size: i32[>..<];
var ose_c_off: i32[>..<];
var ose_slot: i32[>..<];      // value id -> entry + 1 (0: not cached)
var ose_seen: i32[>..<];      // SeenVals of the current compute()
var ose_seen_at: i32[>..<];   // value id -> stamp
var ose_stamp: i32 = 0;
var ose_inserted: i32[>..<];  // InsertedInstructions (-1: removed)
var ose_int_ty: i32 = -1;     // IntTy
var ose_zero: i32 = -1;       // Zero

// a new ObjectSizeOffsetEvaluator (per function)
fn ose_begin() {
    for k in ose_c_key { if k >= 0 && k < ose_slot.len { ose_slot[k] = 0; } }
    ose_c_key.clear();
    ose_c_size.clear();
    ose_c_off.clear();
    ose_seen.clear();
    ose_inserted.clear();
    ose_stamp++;
}

fn ose_cache_get(v: i32) -> i64 {
    if v >= ose_slot.len { return -1; }
    return (ose_slot[v] as i64) - 1;
}
fn ose_cache_set(v: i32, r: SOV) {
    let e = ose_cache_get(v);
    if e >= 0 { ose_c_size[e] = r.size; ose_c_off[e] = r.off; return; }
    while ose_slot.len <= v { ose_slot.push(0); }
    ose_c_key.push(v);
    ose_c_size.push(r.size);
    ose_c_off.push(r.off);
    ose_slot[v] = ose_c_key.len as i32;
}
fn ose_cache_erase(v: i32) {
    let e = ose_cache_get(v);
    if e < 0 { return; }
    ose_c_key[e] = -1;
    ose_slot[v] = 0;
}
// SeenVals.insert(V).second
fn ose_seen_insert(v: i32) -> bool {
    while ose_seen_at.len <= v { ose_seen_at.push(0); }
    if ose_seen_at[v] == ose_stamp { return false; }
    ose_seen_at[v] = ose_stamp;
    ose_seen.push(v);
    return true;
}
fn ose_inserted_erase(i: i32) {
    for &x in ose_inserted { if x == i { x = -1; } }
}
// I->replaceAllUsesWith(V): the cached WeakTrackingVHs follow
fn ose_rauw(i: i32, nv: i32) {
    rauw(i, nv);
    for e in ose_c_key.len {
        if ose_c_key[e] < 0 { continue; }
        if ose_c_size[e] == i { ose_c_size[e] = nv; }
        if ose_c_off[e] == i { ose_c_off[e] = nv; }
    }
}

// ObjectSizeOffsetEvaluator::compute(V)
fn ose_compute(v: i32) -> SOV {
    let it = ic::dl_index_type(vals[v].ty);
    if ty_is_vector(it) { ose_not_ported("a vector of pointers"); }
    ose_int_ty = it;
    ose_zero = c_int_ty(it, 0);
    let saved = tfb;
    tfb = TFB { bb: -1, pos: -1, head: false, dl: -1, nosan: false, record: true };
    let r = ose_compute_(v);
    tfb = saved;
    if !sov_both(r) {
        // erase everything computed in this iteration from the cache (non-computable results stay)
        for s in ose_seen {
            let e = ose_cache_get(s);
            if e >= 0 && (ose_c_size[e] >= 0 || ose_c_off[e] >= 0) { ose_cache_erase(s); }
        }
        // erase the instructions inserted during the traversal
        for i in ose_inserted {
            if i < 0 { continue; }
            if vals[i].first_use >= 0 { rauw(i, c_poison(vals[i].ty)); }
        }
        for i in ose_inserted {
            if i < 0 { continue; }
            inst_erase_from_parent(i);
        }
    }
    ose_seen.clear();
    ose_stamp++;
    ose_inserted.clear();
    return r;
}

// ObjectSizeOffsetEvaluator::compute_(V)
recursive fn ose_compute_(v0: i32) -> SOV {
    // only trust ObjectSizeOffsetVisitor in exact mode
    os_mode = OSM_EXACT_UNDERLYING;
    os_round_to_align = true;
    os_null_unknown = false;
    os_use_aa = false;
    let ok, size, off = os_compute(v0);
    if ok { return SOV { size: c_int_ap(ty_int(size.w as i64), size), off: c_int_ap(ty_int(off.w as i64), off) }; }
    let v = strip_ptr_casts(v0);
    let e = ose_cache_get(v);
    if e >= 0 { return SOV { size: ose_c_size[e], off: ose_c_off[e] }; }
    // InsertPointGuard; generate code immediately before the instruction being processed
    let saved = tfb;
    if is_inst(v) { tfb_set_before(v); }
    var r = sov_unknown();
    if !ose_seen_insert(v) {
        r = sov_unknown();
    } else if opcode_of(v) == OP_GEP {
        r = ose_visit_gep(v);
    } else if is_inst(v) {
        r = ose_visit(v);
    }
    // (arguments, inttoptr constant expressions, aliases, globals and anything else: unknown)
    ose_cache_set(v, r);
    tfb = saved;
    return r;
}

// InstVisitor dispatch
recursive fn ose_visit(i: i32) -> SOV {
    let o = iop(i);
    if o == OP_ALLOCA { return ose_visit_alloca(i); }
    if is_callbase(i) { return ose_visit_call(i); }
    if o == OP_PHI { return ose_visit_phi(i); }
    if o == OP_SELECT { return ose_visit_select(i); }
    // extractelement, extractvalue, inttoptr, load and every other instruction
    return sov_unknown();
}

// visitAllocaInst: CreateAllocationSize(IndexTy, &I)
fn ose_visit_alloca(i: i32) -> SOV {
    let at = insts[inst_of(i)].ty2;
    if !cf_ty_is_sized(at) { return sov_unknown(); }
    let it = ty_int(dl_ptr(ptr_as(vals[i].ty)).idx);
    if it != ose_int_ty { ose_not_ported("an alloca whose index type differs from the pointer's"); }
    var size = tfb_type_size(it, dl_alloc_size(at), dl_ty_scalable(at));
    let n = op(i, 0);
    let is_array = !(vals[n].kind == VK_CINT && ap_is_one(ci_ap(n)));
    if is_array { size = tfb_mul(tfb_zext_or_trunc(n, it), size, 0, ""); }
    return SOV { size: size, off: ose_zero };
}

// getAllocationSize(CB, TLI): (found, AllocTy, FstParam, SndParam)
fn ose_allocation_size(cb: i32) -> bool, i64, i64, i64 {
    let f = mb_called_function(cb);
    if f >= 0 {
        let k = mb_alloc_data_for_function(f, MB_ANY);
        if k >= 0 { return true, TLI_ALLOC_DATA[k + 1] as i64, TLI_ALLOC_DATA[k + 3] as i64, TLI_ALLOC_DATA[k + 4] as i64; }
    }
    var a = aset_find(alist_fn(insts[inst_of(cb)].attrs), AK_AllocSize);
    if a < 0 && called_function(cb) >= 0 { a = aset_find(alist_fn(globs[glob_of(called_function(cb))].attrs), AK_AllocSize); }
    if a < 0 { return false, 0, -1, -1; }
    // allocsize(ElemSizeArg, NumElemsArg): packed as (Elem << 32) | Num, Num = 0xFFFFFFFF when absent
    let packed = attrs[a].i1;
    let lo = (packed & 0xFFFFFFFF) as i64;
    return true, MB_MALLOC, (packed >> 32) as i64, if lo == 0xFFFFFFFF { -1 } else { lo };
}

// visitCallBase
fn ose_visit_call(cb: i32) -> SOV {
    let found, at, fst, snd = ose_allocation_size(cb);
    if !found { return sov_unknown(); }
    // strdup-like functions: not evaluated (TODO in LLVM)
    if at == MB_STRDUP { return sov_unknown(); }
    let a1 = tfb_zext_or_trunc(cb_arg(cb, fst), ose_int_ty);
    if snd < 0 { return SOV { size: a1, off: ose_zero }; }
    let a2 = tfb_zext_or_trunc(cb_arg(cb, snd), ose_int_ty);
    return SOV { size: tfb_mul(a1, a2, 0, ""), off: ose_zero };
}

// visitGEPOperator
recursive fn ose_visit_gep(g: i32) -> SOV {
    let pd = ose_compute_(op(g, 0));
    if !sov_both(pd) { return sov_unknown(); }
    let off = ose_emit_gep_offset(g);
    return SOV { size: pd.size, off: tfb_add(pd.off, off, "") };
}

// llvm::emitGEPOffset(Builder, DL, GEP, NoAssumptions = true): no nuw / nsw
fn ose_emit_gep_offset(g: i32) -> i32 {
    let iit = ic::dl_index_type(vals[g].ty);
    if ty_is_vector(iit) { ose_not_ported("emitGEPOffset of a vector GEP"); }
    var res: i32 = -1;
    var gname: u8[>..] = [];
    gname.append(val_name(g));
    var t = gep_src_ty(g);
    for k in 1..nops(g) {
        let o = op(g, k);
        var stride: i64 = 0;
        var is_struct = false;
        var scalable = false;
        if k == 1 { stride = dl_alloc_size(t); scalable = dl_ty_scalable(t); }
        else if ty_is_struct(t) { is_struct = true; }
        else { let et = ty_elem(t); stride = dl_gep_stride(t, et); scalable = dl_ty_scalable(et); }
        if is_constant(o) {
            if is_null_value(o) {
                if k > 1 { if is_struct { t = ty_field(t, 0); } else { t = ty_elem(t); } }
                continue;
            }
            if is_struct {
                let fi = ap_zext64(ic::icc_unique_int_c(o)) as i64;
                let sz = dl_struct_offset(t, fi);
                t = ty_field(t, fi);
                if sz == 0 { continue; }
                res = ose_gep_add_offset(res, c_int_ty(iit, sz as u64), gname);
                continue;
            }
        }
        if is_struct { ose_not_ported("emitGEPOffset with a non-constant struct index"); }
        if k > 1 { t = ty_elem(t); }
        var x = o;
        if ty_is_vector(vals[x].ty) { ose_not_ported("emitGEPOffset with a vector index"); }
        if vals[x].ty != iit {
            var nm: u8[>..] = [];
            nm.append(val_name(x)); nm.append(".c");
            x = tfb_int_cast(x, iit, true, nm);
        }
        if stride != 1 || scalable {
            let sc = tfb_type_size(iit, stride, scalable);
            var nm: u8[>..] = [];
            nm.append(gname); nm.append(".idx");
            x = tfb_mul(x, sc, 0, nm);
        }
        res = ose_gep_add_offset(res, x, gname);
    }
    return if res >= 0 { res } else { c_null(iit) };
}
fn ose_gep_add_offset(res: i32, off: i32, gname: const u8[:]) -> i32 {
    if res < 0 { return off; }
    var nm: u8[>..] = [];
    nm.append(gname); nm.append(".offs");
    return tfb_add(res, off, nm);
}

// BasicBlock::getFirstInsertionPt (-1 = end())
fn ose_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// visitPHINode: a size phi and an offset phi
recursive fn ose_visit_phi(p: i32) -> SOV {
    let n = phi_nincoming(p);
    if n == 0 { ose_not_ported("a phi without incoming values"); }
    let sp = tfb_phi(ose_int_ty, n);
    let opn = tfb_phi(ose_int_ty, n);
    // insert right away in the cache to handle recursive phis
    ose_cache_set(p, SOV { size: sp, off: opn });
    for k in n {
        let ib = phi_block(p, k);
        tfb_set_at_head(ib, ose_first_insertion_pt(ib));
        let ed = ose_compute_(phi_value(p, k));
        if !sov_both(ed) {
            ose_rauw(opn, c_poison(ose_int_ty));
            inst_erase_from_parent(opn);
            ose_inserted_erase(opn);
            ose_rauw(sp, c_poison(ose_int_ty));
            inst_erase_from_parent(sp);
            ose_inserted_erase(sp);
            return sov_unknown();
        }
        phi_add_incoming(sp, ed.size, ib);
        phi_add_incoming(opn, ed.off, ib);
    }
    var size = sp;
    var off = opn;
    let ts = phi_has_constant_value(sp);
    if ts >= 0 {
        size = ts;
        ose_rauw(sp, ts);
        inst_erase_from_parent(sp);
        ose_inserted_erase(sp);
    }
    let to = phi_has_constant_value(opn);
    if to >= 0 {
        off = to;
        ose_rauw(opn, to);
        inst_erase_from_parent(opn);
        ose_inserted_erase(opn);
    }
    return SOV { size: size, off: off };
}

// visitSelectInst
recursive fn ose_visit_select(i: i32) -> SOV {
    let ts = ose_compute_(op(i, 1));
    let fs = ose_compute_(op(i, 2));
    if !sov_both(ts) || !sov_both(fs) { return sov_unknown(); }
    if ts.size == fs.size && ts.off == fs.off { return ts; }
    let c = op(i, 0);
    let size = tfb_select(c, ts.size, fs.size);
    let off = tfb_select(c, ts.off, fs.off);
    return SOV { size: size, off: off };
}
