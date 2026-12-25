// InferAddressSpaces (`infer-address-spaces`): port of llvm/lib/Transforms/Scalar/InferAddressSpaces.cpp
// (InferAddressSpacesPass::run, InferAddressSpacesImpl::run, collectIntToPtrPointerOperand,
// getIntToPtrPointerOperand, isNoopPtrIntCastPair, isAddressExpression, getPointerOperands,
// appendsFlatAddressExpressionToPostorderStack, collectRewritableIntrinsicOperands, collectFlatAddressExpressions,
// inferAddressSpaces, updateAddressSpace, joinAddressSpaces, isSafeToCastConstAddrSpace,
// rewriteWithNewAddressSpaces, cloneValueWithNewAddressSpace, cloneInstructionWithNewAddressSpace,
// cloneConstantExprWithNewAddressSpace, clonePtrMaskWithNewAddressSpace, operandWithNewAddressSpaceOrCreatePoison,
// performPointerReplacement, replaceIfSimplePointerUse, handleMemIntrinsicPtrUse, rewriteIntrinsicOperands), with
// the TargetTransformInfoImpl.h defaults (computeKnownBitsAddrSpaceCast) and X86TargetMachine::isNoopAddrSpaceCast,
// and the constant part of llvm/lib/Transforms/Utils/ValueMapper.cpp's Mapper::mapValue (a constant whose operands
// change is rebuilt; ConstantExpr::getWithOperands from llvm/lib/IR/Constants.cpp).
//
// Target hooks (X86TTIImpl and NoTTIImpl): getFlatAddressSpace is -1, so the pass does nothing unless
// -assume-default-is-flat-addrspace makes address space 0 flat. getAssumedAddrSpace is -1 (an argument is never an
// address expression), getPredicatedAddrSpace is (nullptr, -1) (PredicatedAS stays empty, so the assumption cache
// and the phi-operand cast placement of phiNodeOperandWithNewAddressSpace are never used),
// getAddrSpaceCastPreservedPtrMask is zero (so getIntToPtrPointerOperand never finds a pointer and PtrIntCastPairs
// stays empty), collectFlatAddressOperands is false, rewriteIntrinsicWithAddressSpace is nullptr, hasVolatileVariant
// is false. isNoopAddrSpaceCast: X86TargetMachine's (its own data layout gives every address space below 256 the
// same pointer size, so: both below 256), false without a target.
//
// The maps keyed by pointers (Visited, InferredAddrSpace, ValueWithNewAddrSpace) are only looked up, never iterated;
// they are stamped per-value tables here. The worklist is a SetVector (insertion order, popped from the back).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_iids;
import datalayout;
import apint;
import constfold;
import knownbits;
import vt;
import domcond;
import sroa;
import autoupgrade;
import local;
import cfgutil;
import memintr;
import value_mapper;

let IAS_UNINIT: i64 = 4294967295;   // UninitializedAddressSpace (unsigned max)

fn ias_not_ported(what: const u8[:]) { fatal(str("infer-address-spaces: ", what, " is not ported yet")); }

// Per-value state of one run; a field is valid when its stamp equals ias_epoch.
struct IasSlot { vis: i32, inf_st: i32, inf: i64, wl: i32, nv_st: i32, nv: i32, cv: i32 }
var ias_slots: IasSlot[>..];
var ias_epoch: i32 = 0;
var ias_fas: i64 = 0;          // FlatAddrSpace
var ias_fn: i32 = -1;          // F
var ias_nmapped: i64 = 0;      // ValueWithNewAddrSpace.size()

struct IasSE { v: i32, explored: bool }
var ias_stack: IasSE[>..<];    // PostorderStack
var ias_post: i32[>..<];       // Postorder
var ias_wl: i32[>..<];         // Worklist (SetVector)
struct IasPU { user: i32, opno: i32 }
var ias_poison_uses: IasPU[>..<];
var ias_dead: i32[>..<];       // DeadInstructions
var ias_cwl: i32[>..<];        // the constant-replacement WorkList
var ias_cstk: i32[>..<];       // operand scratch for the recursive constant functions
var ias_ops: i32[>..<];        // operand scratch for cloneInstructionWithNewAddressSpace

fn ias_has_slot(v: i32) -> bool { v >= 0 && v < ias_slots.len }
fn ias_visited(v: i32) -> bool { ias_has_slot(v) && ias_slots[v].vis == ias_epoch }
// Visited.insert(V).second
fn ias_visit(v: i32) -> bool {
    if !ias_has_slot(v) { fatal("internal: infer-address-spaces: a value created during the pass was visited"); }
    if ias_slots[v].vis == ias_epoch { return false; }
    ias_slots[v].vis = ias_epoch;
    return true;
}
fn ias_has_inferred(v: i32) -> bool { ias_has_slot(v) && ias_slots[v].inf_st == ias_epoch }
fn ias_inferred(v: i32) -> i64 { if ias_has_inferred(v) { ias_slots[v].inf } else { IAS_UNINIT } }
fn ias_set_inferred(v: i32, a: i64) { ias_slots[v].inf_st = ias_epoch; ias_slots[v].inf = a; }
fn ias_in_wl(v: i32) -> bool { ias_has_slot(v) && ias_slots[v].wl == ias_epoch }
// ValueWithNewAddrSpace.lookup(V): -1 if none
fn ias_new_of(v: i32) -> i32 {
    if !ias_has_slot(v) || ias_slots[v].nv_st != ias_epoch { return -1; }
    let r = ias_slots[v].nv;
    if r >= 0 && is_dead(r) { return -1; }   // WeakTrackingVH
    return r;
}
fn ias_set_new(v: i32, nv: i32) {
    if ias_slots[v].nv_st != ias_epoch { ias_nmapped++; }
    ias_slots[v].nv_st = ias_epoch;
    ias_slots[v].nv = nv;
}

// ---------------------------------------------------------------------------------------------
// Types and target hooks

fn ias_is_ptr_ty(t: i32) -> bool { ty_kind(ty_scalar(t)) == TK_PTR }
fn ias_ty_as(t: i32) -> i64 { types[ty_scalar(t)].n }
fn ias_as(v: i32) -> i64 { let t: i32 = vals[v].ty; return ias_ty_as(t); }
// getPtrOrVecOfPtrsWithNewAS
fn ias_with_new_as(t: i32, a: i64) -> i32 {
    let p = ty_ptr(a);
    if ty_is_vector(t) { return ty_vector(p, types[t].cnt, types[t].kind == TK_SVEC); }
    return p;
}
fn ias_is_operator(v: i32) -> bool { let k = vals[v].kind; k == VK_INST || k == VK_CEXPR }
fn ias_opc(v: i32) -> i64 {
    let k = vals[v].kind;
    if k == VK_INST { return iop(v); }
    if k == VK_CEXPR { return cexpr_op(v); }
    return -1;
}
// TTI->isNoopAddrSpaceCast
var ias_x86: bool = false;   // the module triple names an x86 target (an empty triple: NoTTIImpl)
fn ias_is_noop_ascast(from: i64, to: i64) -> bool {
    if !ias_x86 { return false; }
    return from < 256 && to < 256;
}
fn ias_ptr_bits(a: i64) -> i64 { dl_ptr(a).bits }

// CastInst::isNoopCast for ptrtoint / inttoptr: the integer is as wide as the pointer
fn ias_is_noop_int_ptr_cast(ptr_ty: i32, int_ty: i32) -> bool {
    return ias_ptr_bits(ias_ty_as(ptr_ty)) == ty_bits(ty_scalar(int_ty));
}

// isNoopPtrIntCastPair
fn ias_is_noop_ptr_int_cast_pair(i2p: i32) -> bool {
    let p2i = op(i2p, 0);
    if !ias_is_operator(p2i) || ias_opc(p2i) != OP_PTRTOINT { return false; }
    let p2i_src = op(p2i, 0);
    let p2i_as = ias_as(p2i_src);
    let i2p_as = ias_as(i2p);
    let i2p_ty: i32 = vals[i2p].ty;
    let i2p_src_ty: i32 = vals[p2i].ty;
    let p2i_src_ty: i32 = vals[p2i_src].ty;
    return ias_is_noop_int_ptr_cast(i2p_ty, i2p_src_ty) && ias_is_noop_int_ptr_cast(p2i_src_ty, i2p_src_ty) &&
        (p2i_as == i2p_as || ias_is_noop_ascast(p2i_as, i2p_as));
}

// isAddressExpression (arguments: getAssumedAddrSpace is -1; isSafeToCastIntToPtrAddrSpace is false)
fn ias_is_address_expression(v: i32) -> bool {
    if !ias_is_operator(v) { return false; }
    let o = ias_opc(v);
    if o == OP_PHI { return true; }
    if o == OP_BITCAST || o == OP_ADDRSPACECAST || o == OP_GEP { return true; }
    if o == OP_SELECT { let t: i32 = vals[v].ty; return ias_is_ptr_ty(t); }
    if o == OP_CALL { return inst_iid(v) == IID_ptrmask; }
    if o == OP_INTTOPTR { return ias_is_noop_ptr_int_cast_pair(v); }
    return false;
}

// getPointerOperands, pushed onto ias_cstk; returns the count
fn ias_push_pointer_operands(v: i32) -> i64 {
    let o = ias_opc(v);
    if o == OP_PHI { for k in nops(v) { ias_cstk.push(op(v, k)); } return nops(v); }
    if o == OP_BITCAST || o == OP_ADDRSPACECAST || o == OP_GEP { ias_cstk.push(op(v, 0)); return 1; }
    if o == OP_SELECT { ias_cstk.push(op(v, 1)); ias_cstk.push(op(v, 2)); return 2; }
    if o == OP_CALL { ias_cstk.push(cb_arg(v, 0)); return 1; }
    if o == OP_INTTOPTR {
        if !ias_is_noop_ptr_int_cast_pair(v) { fatal("internal: infer-address-spaces: unsafe inttoptr address expression"); }
        ias_cstk.push(op(op(v, 0), 0));
        return 1;
    }
    fatal("internal: infer-address-spaces: unexpected instruction type");
    return 0;
}

// ---------------------------------------------------------------------------------------------
// Collecting the flat address expressions

fn ias_push_stack(v: i32) {
    // a bitcast constant expression of a non-pointer type: LLVM asserts (and reads garbage in a release build)
    let t: i32 = vals[v].ty;
    if !ias_is_ptr_ty(t) { ias_not_ported("a non-pointer bitcast constant expression inside an address expression"); }
    ias_stack.push(IasSE { v: v, explored: false });
}

// appendsFlatAddressExpressionToPostorderStack
fn ias_append(v: i32) {
    if vals[v].kind == VK_CEXPR {
        if ias_is_address_expression(v) && ias_visit(v) { ias_push_stack(v); }
        return;
    }
    if ias_as(v) == ias_fas && ias_is_address_expression(v) {
        if ias_visit(v) {
            ias_push_stack(v);
            if ias_is_operator(v) {
                for k in nops(v) {
                    let o = op(v, k);
                    if o >= 0 && vals[o].kind == VK_CEXPR && ias_is_address_expression(o) && ias_visit(o) { ias_push_stack(o); }
                }
            }
        }
    }
}

// collectRewritableIntrinsicOperands
fn ias_collect_intrinsic_operands(ii: i32) {
    let id = call_iid(ii);
    if id == IID_ptrmask || id == IID_objectsize { ias_append(cb_arg(ii, 0)); }
    else if id == IID_is_constant {
        let p = cb_arg(ii, 0);
        let t: i32 = vals[p].ty;
        if ias_is_ptr_ty(t) { ias_append(p); }
    }
    else if id == IID_masked_load || id == IID_masked_gather || id == IID_prefetch { ias_append(cb_arg(ii, 0)); }
    else if id == IID_masked_store || id == IID_masked_scatter { ias_append(cb_arg(ii, 1)); }
    else if id == IID_fake_use {
        // II->operands(): the arguments and the callee
        for k in nops(ii) {
            let o = op(ii, k);
            let t: i32 = vals[o].ty;
            if ias_is_ptr_ty(t) { ias_append(o); }
        }
    }
    else if id == IID_lifetime_start || id == IID_lifetime_end { ias_append(cb_arg(ii, 0)); }
    // default: TTI->collectFlatAddressOperands is false
}

// collectFlatAddressExpressions (into ias_post)
fn ias_collect_flat_address_expressions(fv: i32) {
    ias_stack.clear();
    ias_post.clear();
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let o = iop(i);
            if o == OP_GEP { ias_append(op(i, 0)); }
            else if o == OP_LOAD { ias_append(op(i, 0)); }
            else if o == OP_STORE { ias_append(op(i, 1)); }
            else if o == OP_ATOMICRMW { ias_append(op(i, 0)); }
            else if o == OP_CMPXCHG { ias_append(op(i, 0)); }
            else if mi_is_mem_intrinsic(i) {
                ias_append(mi_raw_dest(i));
                if mi_is_mem_transfer(i) { ias_append(mi_raw_source(i)); }
            }
            else if is_intrinsic_inst(i) { ias_collect_intrinsic_operands(i); }
            else if o == OP_ICMP {
                let t: i32 = vals[op(i, 0)].ty;
                if ias_is_ptr_ty(t) { ias_append(op(i, 0)); ias_append(op(i, 1)); }
            }
            else if o == OP_ADDRSPACECAST { ias_append(op(i, 0)); }
            else if o == OP_INTTOPTR {
                if ias_is_noop_ptr_int_cast_pair(i) { ias_append(op(op(i, 0), 0)); }
                // else isSafeToCastIntToPtrAddrSpace: PtrIntCastPairs is empty
            }
            else if o == OP_RET {
                if nops(i) > 0 {
                    let rv = op(i, 0);
                    let t: i32 = vals[rv].ty;
                    if ias_is_ptr_ty(t) { ias_append(rv); }
                }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    while ias_stack.len > 0 {
        let top = ias_stack.len - 1;
        let tv = ias_stack[top].v;
        if ias_stack[top].explored {
            if ias_as(tv) == ias_fas { ias_post.push(tv); }
            ias_stack.pop();
            continue;
        }
        ias_stack[top].explored = true;
        // getAssumedAddrSpace(TopVal) is always -1
        let mark = ias_cstk.len;
        let n = ias_push_pointer_operands(tv);
        for k in n { ias_append(ias_cstk[mark + k]); }
        ias_cstk.resize(mark);
    }
}

// ---------------------------------------------------------------------------------------------
// The data-flow analysis

// joinAddressSpaces
fn ias_join(a: i64, b: i64) -> i64 {
    if a == ias_fas || b == ias_fas { return ias_fas; }
    if a == IAS_UNINIT { return b; }
    if b == IAS_UNINIT { return a; }
    return if a == b { a } else { ias_fas };
}

// isSafeToCastConstAddrSpace
recursive fn ias_is_safe_to_cast_const(c: i32, new_as: i64) -> bool {
    let src = ias_as(c);
    let k = vals[c].kind;
    if src == new_as || k == VK_UNDEF || k == VK_POISON { return true; }
    if src != ias_fas && new_as != ias_fas { return false; }
    if k == VK_CNULL || k == VK_AGGZERO { return true; }
    if k == VK_CEXPR {
        let o = cexpr_op(c);
        if o == OP_ADDRSPACECAST { return ias_is_safe_to_cast_const(op(c, 0), new_as); }
        if o == OP_INTTOPTR && ias_as(c) == ias_fas { return true; }
    }
    return false;
}

// updateAddressSpace (getAssumedAddrSpace is -1; getPredicatedAddrSpace finds nothing)
fn ias_update_address_space(v: i32) -> bool {
    var new_as = IAS_UNINIT;
    let mark = ias_cstk.len;
    let n = ias_push_pointer_operands(v);
    var nconst: i64 = 0;
    for k in n {
        let p = ias_cstk[mark + k];
        var oas: i64 = 0;
        if !ias_has_inferred(p) {
            oas = ias_as(p);
            if is_constant(p) && oas == ias_fas {
                // defer joining the address space of constant pointer operands
                ias_cstk[mark + nconst] = p;
                nconst++;
                continue;
            }
        } else {
            oas = ias_slots[p].inf;
        }
        new_as = ias_join(new_as, oas);
        if new_as == ias_fas { break; }
    }
    if new_as != ias_fas && new_as != IAS_UNINIT {
        for k in nconst {
            if !ias_is_safe_to_cast_const(ias_cstk[mark + k], new_as) { new_as = ias_fas; break; }
        }
    }
    // operator(flat const, flat const, ...) -> flat
    if new_as == IAS_UNINIT && n == nconst { new_as = ias_fas; }
    ias_cstk.resize(mark);
    let old = ias_inferred(v);
    if old == new_as { return false; }
    ias_set_inferred(v, new_as);
    return true;
}

// inferAddressSpaces
fn ias_infer() {
    ias_wl.clear();
    for v in ias_post {
        if !ias_in_wl(v) { ias_slots[v].wl = ias_epoch; ias_wl.push(v); }
    }
    for v in ias_post { ias_set_inferred(v, IAS_UNINIT); }
    while ias_wl.len > 0 {
        let v = ias_wl.pop();
        ias_slots[v].wl = 0;
        if !ias_update_address_space(v) { continue; }
        var u = vals[v].first_use;
        while u >= 0 {
            let user = uses[u].user;
            u = uses[u].next;
            if ias_in_wl(user) { continue; }
            if !ias_has_inferred(user) { continue; }
            if ias_slots[user].inf == ias_fas { continue; }
            ias_slots[user].wl = ias_epoch;
            ias_wl.push(user);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Cloning in the new address space

// operandWithNewAddressSpaceOrCreatePoison (PredicatedAS is empty)
fn ias_operand_with_new_as(user: i32, opno: i64, new_as: i64) -> i32 {
    let o = op(user, opno);
    let ot: i32 = vals[o].ty;
    let npt = ias_with_new_as(ot, new_as);
    if is_constant(o) { return ce_cast(OP_ADDRSPACECAST, o, npt); }
    let nv = ias_new_of(o);
    if nv >= 0 { return nv; }
    ias_poison_uses.push(IasPU { user: user, opno: opno as i32 });
    return c_poison(npt);
}

// TargetTransformInfoImplBase::computeKnownBitsAddrSpaceCast(ToAS, PtrOp): (FromPtrBits, ToPtrBits)
recursive fn ias_kb_ascast(to_as: i64, p: i32) -> KB, KB {
    let from_as = ias_as(p);
    if dl_is_nonintegral_as(from_as) { return kb_unknown(ias_ptr_bits(from_as)), kb_unknown(ias_ptr_bits(to_as)); }
    var from_bits = kb_unknown(1);
    if vals[p].kind == VK_INST && iop(p) == OP_ADDRSPACECAST {
        let a, b = ias_kb_ascast(ias_as(p), op(p, 0));
        from_bits = b;
    } else {
        // computeKnownBits(&PtrOp, DL, nullptr)
        let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
        kb_cxt = -1; sq_no_dt = true; sq_no_ac = true;
        from_bits = kb_compute_all(p, 0);
        kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
    }
    // computeKnownBitsAddrSpaceCast(FromAS, ToAS, FromPtrBits)
    let to_w = ias_ptr_bits(to_as);
    let to_bits = kb_anyext_or_trunc(from_bits, to_w);
    return from_bits, to_bits;
}

// clonePtrMaskWithNewAddressSpace
fn ias_clone_ptrmask(i: i32, new_as: i64) -> i32 {
    let ptr = cb_arg(i, 0);
    let old_as = ias_as(ptr);
    var mask = cb_arg(i, 1);
    var mask_ty: i32 = vals[mask].ty;
    var old_bits = kb_unknown(ias_ptr_bits(old_as));
    var new_bits = kb_unknown(ias_ptr_bits(new_as));
    if !ias_is_noop_ascast(old_as, new_as) {
        let a, b = ias_kb_ascast(new_as, ptr);
        old_bits = a;
        new_bits = b;
    }
    if kb_bw(old_bits) > kb_bw(new_bits) {
        let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
        kb_cxt = i; sq_no_dt = true; sq_no_ac = true;
        let mask_bits = kb_compute_all(mask, 0);
        kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
        if kb_bw(mask_bits) != kb_bw(old_bits) {
            ias_not_ported("ptrmask with a mask narrower than the pointer (KnownBits width mismatch)");
        }
        old_bits.o = ap_or(old_bits.o, ap_not(old_bits.z));
        let cleared = kb_add_sub(false, false, false, old_bits, kb_and(old_bits, mask_bits));
        if kb_max_active_bits(cleared) > kb_max_active_bits(new_bits) {
            // leave the ptrmask as-is and insert an addrspacecast after it (getInsertionPointAfterDef: head bit)
            let it: i32 = vals[i].ty;
            let c = create_inst(OP_ADDRSPACECAST, ias_with_new_as(it, new_as), [i]);
            let nx = inst_next(i);
            if nx < 0 { fatal("internal: infer-address-spaces: no insertion point after a ptrmask"); }
            inst_insert_at(c, inst_parent(i), nx, true);
            let dl = inst_get_md(i, MDK_DBG);
            if dl >= 0 { inst_set_md(c, MDK_DBG, dl); }
            return c;
        }
    }
    irb_set_prefix("");
    irb_set_before(i);
    let nw = kb_bw(new_bits);
    if nw < ty_bits(ty_scalar(mask_ty)) {
        let it = ty_int(nw);
        mask_ty = if ty_is_vector(mask_ty) { ty_vector(it, types[mask_ty].cnt, types[mask_ty].kind == TK_SVEC) } else { it };
        mask = irb_cast(OP_TRUNC, mask, mask_ty, "", false);
    }
    let np = ias_operand_with_new_as(i, 0, new_as);
    let npt: i32 = vals[np].ty;
    return irb_intrinsic_call(IID_ptrmask, [npt, mask_ty], [np, mask], []);
}

// Instruction::copyMetadata(SrcInst): the debug location, then every other attachment
fn ias_copy_metadata(dst: i32, src: i32) {
    let dl = inst_get_md(src, MDK_DBG);
    if dl >= 0 { inst_set_md(dst, MDK_DBG, dl); }
    let si = inst_of(src);
    let mark = ias_cstk.len;
    for k in insts[si].nmd { ias_cstk.push(md_att[insts[si].md + 2 * k]); ias_cstk.push(md_att[insts[si].md + 2 * k + 1]); }
    var k = mark;
    while k < ias_cstk.len {
        if ias_cstk[k] != MDK_DBG { inst_set_md(dst, ias_cstk[k], ias_cstk[k + 1]); }
        k += 2;
    }
    ias_cstk.resize(mark);
}

// cloneInstructionWithNewAddressSpace: the clone (not inserted unless it already has a parent)
fn ias_clone_instruction(i: i32, new_as: i64) -> i32 {
    let it: i32 = vals[i].ty;
    let npt = ias_with_new_as(it, new_as);
    let o = iop(i);
    if o == OP_ADDRSPACECAST {
        let src = op(i, 0);
        if ias_as(src) != new_as { fatal("internal: infer-address-spaces: addrspacecast source is not in the inferred address space"); }
        return src;
    }
    if is_intrinsic_inst(i) {
        if call_iid(i) != IID_ptrmask { fatal("internal: infer-address-spaces: unexpected intrinsic address expression"); }
        return ias_clone_ptrmask(i, new_as);
    }
    // getAssumedAddrSpace(I) is -1
    let n = nops(i);
    let mark = ias_ops.len;
    for k in n {
        let ot: i32 = vals[op(i, k)].ty;
        if !ias_is_ptr_ty(ot) { ias_ops.push(-1); }
        else { let x = ias_operand_with_new_as(i, k, new_as); ias_ops.push(x); }
    }
    var r: i32 = -1;
    if o == OP_BITCAST {
        r = create_inst(OP_BITCAST, npt, [ias_ops[mark]]);
    } else if o == OP_PHI {
        let p = new_inst(OP_PHI, npt, n);
        vals[p].nops = 0;
        for k in n { phi_add_incoming(p, ias_ops[mark + k], phi_block(i, k)); }
        r = p;
    } else if o == OP_GEP {
        let g = new_inst(OP_GEP, npt, n);
        set_op(g, 0, ias_ops[mark]);
        for k in 1..n { set_op(g, k, op(i, k)); }
        insts[inst_of(g)].ty2 = insts[inst_of(i)].ty2;
        // setIsInBounds(GEP->isInBounds()): inbounds = inbounds | nusw; other flags dropped
        if (insts[inst_of(i)].flags & GEP_INBOUNDS) != 0 { insts[inst_of(g)].flags = GEP_INBOUNDS | GEP_NUSW; }
        r = g;
    } else if o == OP_SELECT {
        // SelectInst::Create(C, S1, S2, "", nullptr, MDFrom = I)
        let s1: i32 = vals[ias_ops[mark + 1]].ty;
        let s = create_inst(OP_SELECT, s1, [op(i, 0), ias_ops[mark + 1], ias_ops[mark + 2]]);
        ias_copy_metadata(s, i);
        r = s;
    } else if o == OP_INTTOPTR {
        if !ias_is_noop_ptr_int_cast_pair(i) { fatal("internal: infer-address-spaces: unsafe inttoptr address expression"); }
        let src = op(op(i, 0), 0);
        let st: i32 = vals[src].ty;
        if st == npt { r = src; } else { r = create_inst(OP_ADDRSPACECAST, npt, [src]); }
    } else {
        fatal("internal: infer-address-spaces: unexpected opcode");
    }
    ias_ops.resize(mark);
    return r;
}

// ConstantExpr::getWithOperands(Ops = ias_cstk[mark..mark + n], Ty, OnlyIfReduced = false)
recursive fn ias_ce_with_operands(ce: i32, mark: i64, n: i64, ty: i32) -> i32 {
    var same = vals[ce].ty == ty;
    if same { for k in n { if ias_cstk[mark + k] != op(ce, k) { same = false; break; } } }
    if same { return ce; }
    let o = cexpr_op(ce);
    let c = csts[vals[ce].sub];
    if is_cast_op(o) { return ce_cast(o, ias_cstk[mark], ty); }
    if o == OP_GEP { return ce_gep(c.ty2, ias_cstk[mark], ias_cstk[mark + 1..mark + n], c.flags, c.inr); }
    if o == OP_EXTRACTELEMENT { return ce_extractelement(ias_cstk[mark], ias_cstk[mark + 1]); }
    if o == OP_INSERTELEMENT { return ce_insertelement(ias_cstk[mark], ias_cstk[mark + 1], ias_cstk[mark + 2]); }
    if o == OP_SHUFFLEVECTOR { return ce_shufflevector(ias_cstk[mark], ias_cstk[mark + 1], ints[c.aux..c.aux + c.naux]); }
    if n == 2 { return ce_binop(o, ias_cstk[mark], ias_cstk[mark + 1], c.flags); }
    ias_not_ported("rebuilding a constant expression of this opcode");
    return -1;
}

// cloneConstantExprWithNewAddressSpace: -1 for nullptr
recursive fn ias_clone_constant_expr(ce: i32, new_as: i64) -> i32 {
    let cty: i32 = vals[ce].ty;
    let tt = if ias_is_ptr_ty(cty) { ias_with_new_as(cty, new_as) } else { cty };
    let o = cexpr_op(ce);
    if o == OP_ADDRSPACECAST { return op(ce, 0); }
    if o == OP_BITCAST {
        let nv = ias_new_of(op(ce, 0));
        if nv >= 0 { return ce_cast(OP_BITCAST, nv, tt); }
        if !ias_is_ptr_ty(cty) { ias_not_ported("an addrspacecast of a non-pointer bitcast constant expression"); }
        return ce_cast(OP_ADDRSPACECAST, ce, tt);
    }
    if o == OP_INTTOPTR {
        if ias_is_noop_ptr_int_cast_pair(ce) { return op(op(ce, 0), 0); }
        // assert(isSafeToCastIntToPtrAddrSpace(CE)) in LLVM; reached only through the operand recursion
        return ce_cast(OP_ADDRSPACECAST, ce, tt);
    }
    var is_new = false;
    let n = nops(ce);
    let mark = ias_cstk.len;
    for k in n {
        let x = op(ce, k);
        let nv = ias_new_of(x);
        if nv >= 0 { is_new = true; ias_cstk.push(nv); continue; }
        if vals[x].kind == VK_CEXPR {
            let c = ias_clone_constant_expr(x, new_as);
            if c >= 0 { is_new = true; ias_cstk.push(c); continue; }
        }
        ias_cstk.push(x);
    }
    var r: i32 = -1;
    if is_new { r = ias_ce_with_operands(ce, mark, n, tt); }
    ias_cstk.resize(mark);
    return r;
}

// cloneValueWithNewAddressSpace
fn ias_clone_value(v: i32, new_as: i64) -> i32 {
    if vals[v].kind == VK_ARG { fatal("internal: infer-address-spaces: an argument address expression (no assumed address space)"); }
    if vals[v].kind == VK_INST {
        let nv = ias_clone_instruction(v, new_as);
        if nv >= 0 && vals[nv].kind == VK_INST && inst_parent(nv) < 0 {
            inst_insert_before(nv, v);
            take_name_ias(nv, v);
            let dl = inst_get_md(v, MDK_DBG);
            if dl >= 0 { inst_set_md(nv, MDK_DBG, dl); } else { inst_erase_md(nv, MDK_DBG); }
        }
        return nv;
    }
    return ias_clone_constant_expr(v, new_as);
}

// Value::takeName
fn take_name_ias(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var nm: u8[>..] = [];
    nm.append(val_name(src));
    set_name(src, "");
    set_name(dst, nm);
}

// ---------------------------------------------------------------------------------------------
// Rewriting the uses

// User::replaceUsesOfWith
fn ias_replace_uses_of_with(u: i32, from: i32, to: i32) {
    if from == to { return; }
    for k in nops(u) { if op(u, k) == from { set_op(u, k, to); } }
}

// setCalledFunction(NewDecl)
fn ias_set_called_function(ci: i32, f: i32) {
    set_op(ci, nops(ci) - 1, f);
    insts[inst_of(ci)].ty2 = globs[glob_of(f)].vty;
}

// rewriteIntrinsicOperands
fn ias_rewrite_intrinsic_operands(ii: i32, old_v: i32, new_v0: i32) -> bool {
    var new_v = new_v0;
    let id = call_iid(ii);
    cur_module = globs[glob_of(inst_func(ii))].module;
    let nt: i32 = vals[new_v].ty;
    if id == IID_objectsize || id == IID_masked_load || id == IID_masked_gather {
        let rt: i32 = vals[ii].ty;
        let d = au_get_declaration(id, [rt, nt]);
        set_op(ii, 0, new_v);
        ias_set_called_function(ii, d);
        return true;
    }
    if id == IID_ptrmask { return false; }
    if id == IID_masked_store || id == IID_masked_scatter {
        let vt0: i32 = vals[op(ii, 0)].ty;
        let d = au_get_declaration(id, [vt0, nt]);
        set_op(ii, 1, new_v);
        ias_set_called_function(ii, d);
        return true;
    }
    if id == IID_prefetch || id == IID_is_constant {
        let d = au_get_declaration(id, [nt]);
        set_op(ii, 0, new_v);
        ias_set_called_function(ii, d);
        return true;
    }
    if id == IID_fake_use { ias_replace_uses_of_with(ii, old_v, new_v); return true; }
    if id == IID_lifetime_start || id == IID_lifetime_end {
        // always force lifetime markers to work directly on the alloca
        new_v = strip_ptr_casts(new_v);
        let st: i32 = vals[new_v].ty;
        let d = au_get_declaration(id, [st]);
        set_op(ii, 0, new_v);
        ias_set_called_function(ii, d);
        return true;
    }
    return false;   // TTI->rewriteIntrinsicWithAddressSpace: nullptr
}

// setAAMetadata(MI->getAAMetadata())
fn ias_copy_aa_metadata(dst: i32, src: i32) {
    let kinds: i32[5] = [MDK_TBAA, MDK_TBAA_STRUCT, MDK_ALIAS_SCOPE, MDK_NOALIAS, MDK_NOALIAS_ADDRSPACE];
    for k in kinds { let m = inst_get_md(src, k); if m >= 0 { inst_set_md(dst, k, m); } else { inst_erase_md(dst, k); } }
}

// handleMemIntrinsicPtrUse
fn ias_handle_mem_intrinsic(mi: i32, old_v: i32, new_v: i32) -> bool {
    irb_set_prefix("");
    irb_set_before(mi);
    cur_module = globs[glob_of(inst_func(mi))].module;
    var nc: i32 = -1;
    if mi_is_memset(mi) {
        // CreateMemSet: a plain memset (also for memset.inline), not volatile
        nc = irb_memset(new_v, mi_value(mi), mi_length(mi), mi_dest_align(mi) as i64, false);
    } else if mi_is_mem_transfer(mi) {
        var src = mi_raw_source(mi);
        var dst = mi_raw_dest(mi);
        if src == old_v { src = new_v; }
        if dst == old_v { dst = new_v; }
        let id = inst_iid(mi);
        let iid: i64 = if id == IID_memmove { IID_memmove } else if id == IID_memcpy_inline { IID_memcpy_inline } else { IID_memcpy };
        let size = mi_length(mi);
        let dt: i32 = vals[dst].ty;
        let stt: i32 = vals[src].ty;
        let szt: i32 = vals[size].ty;
        let a1 = align_attr_set(mi_dest_align(mi) as i64);
        let a2 = align_attr_set(mi_source_align(mi) as i64);
        let fv = c_false();
        nc = irb_intrinsic_call(iid, [dt, stt, szt], [dst, src, size, fv], [a1, a2]);
    } else {
        fatal("internal: infer-address-spaces: unhandled MemIntrinsic");
    }
    ias_copy_aa_metadata(nc, mi);
    inst_erase_from_parent(mi);
    return true;
}

// performPointerReplacement
fn ias_perform_pointer_replacement(v: i32, new_v: i32, u: i32) {
    let cur = uses[u].user;
    // replaceIfSimplePointerUse (hasVolatileVariant is false)
    if vals[cur].kind == VK_INST {
        let o = iop(cur);
        var pidx: i64 = -1;
        if o == OP_LOAD || o == OP_ATOMICRMW || o == OP_CMPXCHG { pidx = 0; }
        else if o == OP_STORE { pidx = 1; }
        if pidx >= 0 && !inst_is_volatile(cur) && op(cur, pidx) == v { set_op(cur, pidx, new_v); return; }
    }
    if cur == new_v { return; }
    if vals[cur].kind != VK_INST || inst_func(cur) != ias_fn { return; }
    if mi_is_mem_intrinsic(cur) {
        if !mi_is_volatile(cur) && ias_handle_mem_intrinsic(cur, v, new_v) { return; }
    }
    if is_intrinsic_inst(cur) {
        if ias_rewrite_intrinsic_operands(cur, v, new_v) { return; }
    }
    if iop(cur) == OP_ICMP {
        let new_as = ias_as(new_v);
        let src_idx = (u - vals[cur].ops) as i64;
        let other_idx: i64 = if src_idx == 0 { 1 } else { 0 };
        let other = op(cur, other_idx);
        let onv = ias_new_of(other);
        if onv >= 0 && ias_as(onv) == new_as {
            set_op(cur, other_idx, onv);
            set_op(cur, src_idx, new_v);
            return;
        }
        if is_constant(other) && ias_is_safe_to_cast_const(other, new_as) {
            set_op(cur, src_idx, new_v);
            let nt: i32 = vals[new_v].ty;
            set_op(cur, other_idx, ce_cast(OP_ADDRSPACECAST, other, nt));
            return;
        }
    }
    if iop(cur) == OP_ADDRSPACECAST {
        if ias_as(cur) == ias_as(new_v) {
            rauw(cur, new_v);
            ias_dead.push(cur);
            return;
        }
    }
    let vt0: i32 = vals[v].ty;
    if vals[v].kind == VK_INST || vals[new_v].kind == VK_INST {
        // don't create a copy of the original addrspacecast (`U == V` is always true)
        if vals[v].kind == VK_INST && iop(v) == OP_ADDRSPACECAST { return; }
        let after = if vals[new_v].kind == VK_INST { new_v } else { v };
        var pos = inst_next(after);
        while pos >= 0 && iop(pos) == OP_PHI { pos = inst_next(pos); }
        let c = create_inst(OP_ADDRSPACECAST, vt0, [new_v]);
        inst_insert_at(c, inst_parent(after), pos, false);
        ias_replace_uses_of_with(cur, v, c);
    } else {
        ias_replace_uses_of_with(cur, v, ce_cast(OP_ADDRSPACECAST, new_v, vt0));
    }
}

// Mapper::mapValue for a constant under VMap = {from: to} (RF_NoModuleLevelChanges): the constant with its
// operands mapped, rebuilt when one of them changes
recursive fn ias_map_const(c: i32, from: i32, to: i32) -> i32 {
    if c == from { return to; }
    if !is_constant(c) { return c; }
    let k = vals[c].kind;
    if k <= VK_GVAR || k == VK_BLOCKADDR || k == VK_DSOLOCAL || k == VK_NOCFI { return c; }
    let n = nops(c);
    if n == 0 { return c; }
    let mark = ias_cstk.len;
    var changed = false;
    for j in n {
        let x = op(c, j);
        let m = ias_map_const(x, from, to);
        if m != x { changed = true; }
        ias_cstk.push(m);
    }
    var r = c;
    if changed {
        if k == VK_CEXPR { let ct: i32 = vals[c].ty; r = ias_ce_with_operands(c, mark, n, ct); }
        else if k == VK_CARRAY || k == VK_CSTRUCT || k == VK_CVECTOR { let ct: i32 = vals[c].ty; r = c_aggregate(ct, ias_cstk[mark..mark + n]); }
        else { ias_not_ported("remapping a constant of this kind whose operands change"); }
    }
    ias_cstk.resize(mark);
    return r;
}

// VMapper.remapInstruction(I) with VMap = {from: to}
fn ias_remap_instruction(i: i32, from: i32, to: i32) {
    for k in nops(i) {
        let o = op(i, k);
        if o < 0 { continue; }
        let m = ias_map_const(o, from, to);
        if m != o { set_op(i, k, m); }
    }
    // the rest of Mapper::remapInstruction: every mapped operand is set again (relinking its use), metadata,
    // callee_type, atoms
    let mk = vmm_mark();
    let vm = vmm_new();
    vmm_set(vm, from, to);
    remap_instruction(i, vm, RF_NO_MODULE_LEVEL_CHANGES | RF_IGNORE_MISSING_LOCALS);
    vmm_release(mk);
}

// The `if (Constant *C = dyn_cast<Constant>(V))` part of rewriteWithNewAddressSpaces: returns the new V
fn ias_replace_constant(c: i32, nv: i32) -> i32 {
    let ct: i32 = vals[c].ty;
    let rep = ce_cast(OP_ADDRSPACECAST, nv, ct);
    if c == rep { return c; }
    ias_cwl.clear();
    // make_early_inc_range(C->users())
    var u = vals[c].first_use;
    while u >= 0 {
        let user = uses[u].user;
        let nx = uses[u].next;
        if vals[user].kind == VK_INST {
            if inst_func(user) == ias_fn { ias_replace_uses_of_with(user, c, rep); }
        } else {
            var w = vals[user].first_use;
            while w >= 0 { ias_cwl.push(uses[w].user); w = uses[w].next; }
        }
        u = nx;
    }
    if ias_cwl.len > 0 {
        // DenseSet<User *> Visited{WorkList}: a fresh stamp in the slot's cv field
        ias_epoch_cv++;
        for x in ias_cwl { ias_cv_mark(x); }
        while ias_cwl.len > 0 {
            let x = ias_cwl.pop();
            if vals[x].kind == VK_INST {
                if inst_func(x) == ias_fn { ias_remap_instruction(x, c, rep); }
                continue;
            }
            var w = vals[x].first_use;
            while w >= 0 {
                let u2 = uses[w].user;
                w = uses[w].next;
                if ias_cv_mark(u2) { ias_cwl.push(u2); }
            }
        }
    }
    return rep;
}
var ias_epoch_cv: i32 = 0;
// Visited.insert(U).second for the constant-replacement walk (users may be values created during the pass)
fn ias_cv_mark(x: i32) -> bool {
    while ias_slots.len <= x { ias_slots.push(IasSlot { vis: 0, inf_st: 0, inf: 0, wl: 0, nv_st: 0, nv: -1, cv: 0 }); }
    if ias_slots[x].cv == ias_epoch_cv { return false; }
    ias_slots[x].cv = ias_epoch_cv;
    return true;
}

// rewriteWithNewAddressSpaces
fn ias_rewrite() -> bool {
    ias_poison_uses.clear();
    ias_nmapped = 0;
    for v in ias_post {
        let nas = ias_inferred(v);
        if nas == IAS_UNINIT { continue; }
        if ias_as(v) != nas {
            let nv = ias_clone_value(v, nas);
            if nv >= 0 { ias_set_new(v, nv); }
        }
    }
    if ias_nmapped == 0 { return false; }
    // fix the poison uses generated by cloneInstructionWithNewAddressSpace
    for pu in ias_poison_uses {
        let nv = ias_new_of(pu.user);
        if nv < 0 { continue; }
        let opno = pu.opno as i64;
        if vals[op(nv, opno)].kind != VK_POISON { fatal("internal: infer-address-spaces: the placeholder is not poison"); }
        let nop = ias_new_of(op(pu.user, opno));
        if nop < 0 { fatal("internal: infer-address-spaces: poison replacements in ValueWithNewAddrSpace shouldn't be null"); }
        set_op(nv, opno, nop);
    }
    ias_dead.clear();
    for k in ias_post.len {
        var v = ias_post[k];
        let nv = ias_new_of(v);
        if nv < 0 { continue; }
        if is_constant(v) { v = ias_replace_constant(v, nv); }
        var u = vals[v].first_use;
        while u >= 0 {
            let cu = u;
            let user = uses[u].user;
            u = uses[u].next;
            while u >= 0 && uses[u].user == user { u = uses[u].next; }   // skipToNextUser
            ias_perform_pointer_replacement(v, nv, cu);
        }
        if vals[v].first_use < 0 && vals[v].kind == VK_INST { ias_dead.push(v); }
    }
    for d in ias_dead { if !is_dead(d) { cu_recursively_delete_dead(d); } }
    return true;
}

// InferAddressSpacesPass::run
fn infer_address_spaces_run(fv: i32) -> u32 {
    ias_fas = IAS_UNINIT;
    if flag_bool("assume-default-is-flat-addrspace", false) { ias_fas = 0; }
    // TTI->getFlatAddressSpace(): -1 on x86 and without a target
    if ias_fas == IAS_UNINIT { return PA_ALL; }
    // TargetIRAnalysis: only "is this X86TTIImpl" matters here (tti.goose's set-up of the X86 subtarget is not
    // needed, and fails for triples whose cost model is not ported)
    let t = modules[globs[glob_of(fv)].module].triple;
    ias_x86 = false;
    if t >= 0 && sbytes(t).len > 0 {
        let s = sbytes(t);
        ias_x86 = starts_with(s, "x86_64") || starts_with(s, "amd64") || starts_with(s, "i386") || starts_with(s, "i686") ||
            starts_with(s, "i586") || starts_with(s, "i486") || starts_with(s, "x86");
        if !ias_x86 { fatal(str("TargetTransformInfo for target triple '", s, "' is not supported")); }
    }
    ias_fn = fv;
    ias_epoch++;
    while ias_slots.len < vals.len { ias_slots.push(IasSlot { vis: 0, inf_st: 0, inf: 0, wl: 0, nv_st: 0, nv: -1, cv: 0 }); }
    ias_collect_flat_address_expressions(fv);
    ias_infer();
    let changed = ias_rewrite();
    ias_fn = -1;
    if !changed { return PA_ALL; }
    return PA_CFG;   // CFGAnalyses and DominatorTreeAnalysis
}
