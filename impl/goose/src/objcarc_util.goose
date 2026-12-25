// ObjC ARC utilities shared by the ObjCARC passes. Ports llvm/lib/Analysis/ObjCARCInstKind.cpp (GetFunctionClass,
// GetARCInstKind and the ARCInstKind predicates), llvm/include/llvm/Analysis/ObjCARCAnalysisUtils.h (ModuleHasARC,
// GetUnderlyingObjCPtr, GetRCIdentityRoot, IsNoopInstruction, IsPotentialRetainableObjPtr, GetCallSiteClass,
// IsObjCIdentifiedObject) with lib/Analysis/ObjCARCAnalysisUtils.cpp (IsPotentialRetainableObjPtr with AA),
// llvm/include/llvm/Analysis/ObjCARCInstKind.h (GetBasicARCInstKind), llvm/include/llvm/Analysis/ObjCARCUtil.h
// (hasAttachedCallOpBundle, getAttachedARCFunction), llvm/lib/Transforms/ObjCARC/ObjCARC.h (EraseInstruction,
// getEquivalentPHIs, getRVInstMarker), ARCRuntimeEntryPoints.h, ProvenanceAnalysis.cpp and DependencyAnalysis.cpp.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import autoupgrade;
import local;
import vt;
import memloc;
import aa;
import scev;
import cfgutil;

// ARCInstKind
let ARC_RETAIN = 0;
let ARC_RETAIN_RV = 1;
let ARC_UNSAFE_CLAIM_RV = 2;
let ARC_RETAIN_BLOCK = 3;
let ARC_RELEASE = 4;
let ARC_AUTORELEASE = 5;
let ARC_AUTORELEASE_RV = 6;
let ARC_AUTORELEASEPOOL_PUSH = 7;
let ARC_AUTORELEASEPOOL_POP = 8;
let ARC_NOOP_CAST = 9;
let ARC_FUSED_RETAIN_AUTORELEASE = 10;
let ARC_FUSED_RETAIN_AUTORELEASE_RV = 11;
let ARC_LOAD_WEAK_RETAINED = 12;
let ARC_STORE_WEAK = 13;
let ARC_INIT_WEAK = 14;
let ARC_LOAD_WEAK = 15;
let ARC_MOVE_WEAK = 16;
let ARC_COPY_WEAK = 17;
let ARC_DESTROY_WEAK = 18;
let ARC_STORE_STRONG = 19;
let ARC_INTRINSIC_USER = 20;
let ARC_CALL_OR_USER = 21;
let ARC_CALL = 22;
let ARC_USER = 23;
let ARC_NONE = 24;

fn arc_np(what: const u8[:]) { fatal(str("objc-arc: ", what, " is not ported yet")); }

// GetFunctionClass(F)
fn arc_function_class(f: i32) -> i64 {
    let id = func_iid(f) as i32;
    if id == IID_objc_autorelease { return ARC_AUTORELEASE; }
    if id == IID_objc_autoreleasePoolPop { return ARC_AUTORELEASEPOOL_POP; }
    if id == IID_objc_autoreleasePoolPush { return ARC_AUTORELEASEPOOL_PUSH; }
    if id == IID_objc_autoreleaseReturnValue { return ARC_AUTORELEASE_RV; }
    if id == IID_objc_copyWeak { return ARC_COPY_WEAK; }
    if id == IID_objc_destroyWeak { return ARC_DESTROY_WEAK; }
    if id == IID_objc_initWeak { return ARC_INIT_WEAK; }
    if id == IID_objc_loadWeak { return ARC_LOAD_WEAK; }
    if id == IID_objc_loadWeakRetained { return ARC_LOAD_WEAK_RETAINED; }
    if id == IID_objc_moveWeak { return ARC_MOVE_WEAK; }
    if id == IID_objc_release { return ARC_RELEASE; }
    if id == IID_objc_retain { return ARC_RETAIN; }
    if id == IID_objc_retainAutorelease { return ARC_FUSED_RETAIN_AUTORELEASE; }
    if id == IID_objc_retainAutoreleaseReturnValue { return ARC_FUSED_RETAIN_AUTORELEASE_RV; }
    if id == IID_objc_retainAutoreleasedReturnValue { return ARC_RETAIN_RV; }
    if id == IID_objc_retainBlock { return ARC_RETAIN_BLOCK; }
    if id == IID_objc_storeStrong { return ARC_STORE_STRONG; }
    if id == IID_objc_storeWeak { return ARC_STORE_WEAK; }
    if id == IID_objc_clang_arc_use { return ARC_INTRINSIC_USER; }
    if id == IID_objc_unsafeClaimAutoreleasedReturnValue { return ARC_UNSAFE_CLAIM_RV; }
    if id == IID_objc_retainedObject || id == IID_objc_unretainedObject || id == IID_objc_unretainedPointer { return ARC_NOOP_CAST; }
    if id == IID_objc_retain_autorelease { return ARC_FUSED_RETAIN_AUTORELEASE; }
    if id == IID_objc_sync_enter || id == IID_objc_sync_exit { return ARC_USER; }
    if id == IID_objc_clang_arc_noop_use || id == IID_objc_arc_annotation_topdown_bbstart ||
       id == IID_objc_arc_annotation_topdown_bbend || id == IID_objc_arc_annotation_bottomup_bbstart ||
       id == IID_objc_arc_annotation_bottomup_bbend {
        return ARC_NONE;
    }
    return ARC_CALL_OR_USER;
}

fn arc_is_inert_intrinsic(id: i32) -> bool {
    id == IID_returnaddress || id == IID_addressofreturnaddress || id == IID_frameaddress || id == IID_stacksave ||
    id == IID_stackrestore || id == IID_va_start || id == IID_va_copy || id == IID_va_end || id == IID_objectsize ||
    id == IID_prefetch || id == IID_stackprotector || id == IID_eh_return_i32 || id == IID_eh_return_i64 ||
    id == IID_eh_typeid_for || id == IID_eh_dwarf_cfa || id == IID_eh_sjlj_lsda || id == IID_eh_sjlj_functioncontext ||
    id == IID_init_trampoline || id == IID_adjust_trampoline || id == IID_lifetime_start || id == IID_lifetime_end ||
    id == IID_invariant_start || id == IID_invariant_end || id == IID_dbg_declare || id == IID_dbg_value ||
    id == IID_dbg_label
}
fn arc_is_use_only_intrinsic(id: i32) -> bool { id == IID_memcpy || id == IID_memmove || id == IID_memset }

// Argument::hasPassPointeeByValueCopyAttr / hasNestAttr / hasStructRetAttr
fn arc_arg_excluded(a: i32) -> bool {
    arg_has_attr(a, AK_ByVal) || arg_has_attr(a, AK_InAlloca) || arg_has_attr(a, AK_Preallocated) ||
    arg_has_attr(a, AK_Nest) || arg_has_attr(a, AK_StructRet)
}
// IsPotentialRetainableObjPtr(Op)
fn arc_is_potential_retainable(v: i32) -> bool {
    if is_constant(v) || is_inst_op(v, OP_ALLOCA) { return false; }
    if is_arg(v) && arc_arg_excluded(v) { return false; }
    return types[vals[v].ty].kind == TK_PTR;
}
// IsPotentialRetainableObjPtr(Op, AA)
fn arc_is_potential_retainable_aa(v: i32) -> bool {
    if !arc_is_potential_retainable(v) { return false; }
    let q = aq_push(CA_SIMPLE);
    var r = true;
    if aa_points_to_constant_memory(ml_before_or_after(v), q, false) { r = false; }
    else if is_inst_op(v, OP_LOAD) && aa_points_to_constant_memory(ml_before_or_after(op(v, 0)), q, false) { r = false; }
    aq_pop(q);
    return r;
}

// CallBase::onlyReadsMemory (memory effects with the callee's, and readonly / readnone)
fn arc_call_only_reads(c: i32) -> bool { me_only_reads(call_memory_effects(c)) }

// GetCallSiteClass(CB)
fn arc_call_site_class(c: i32) -> i64 {
    for k in cb_nargs(c) {
        if arc_is_potential_retainable(cb_arg(c, k)) { return if arc_call_only_reads(c) { ARC_USER } else { ARC_CALL_OR_USER }; }
    }
    return if arc_call_only_reads(c) { ARC_NONE } else { ARC_CALL };
}

// GetARCInstKind(V)
fn arc_inst_kind(v: i32) -> i64 {
    if !is_inst(v) { return ARC_NONE; }
    let o = iop(v);
    if o == OP_CALL {
        let f = called_function(v);
        if f >= 0 {
            let c = arc_function_class(f);
            if c != ARC_CALL_OR_USER { return c; }
            let id = func_iid(f) as i32;
            if arc_is_inert_intrinsic(id) { return ARC_NONE; }
            if arc_is_use_only_intrinsic(id) { return ARC_USER; }
        }
        return arc_call_site_class(v);
    }
    if o == OP_INVOKE { return arc_call_site_class(v); }
    if o == OP_BITCAST || o == OP_GEP || o == OP_SELECT || o == OP_PHI || o == OP_RET || o == OP_BR || o == OP_CONDBR ||
       o == OP_SWITCH || o == OP_INDIRECTBR || o == OP_ALLOCA || o == OP_VAARG || o == OP_ADD || o == OP_FADD ||
       o == OP_SUB || o == OP_FSUB || o == OP_MUL || o == OP_FMUL || o == OP_SDIV || o == OP_UDIV || o == OP_FDIV ||
       o == OP_SREM || o == OP_UREM || o == OP_FREM || o == OP_SHL || o == OP_LSHR || o == OP_ASHR || o == OP_AND ||
       o == OP_OR || o == OP_XOR || o == OP_SEXT || o == OP_ZEXT || o == OP_TRUNC || o == OP_INTTOPTR ||
       o == OP_FCMP || o == OP_FPTRUNC || o == OP_FPEXT || o == OP_FPTOUI || o == OP_FPTOSI || o == OP_UITOFP ||
       o == OP_SITOFP || o == OP_INSERTELEMENT || o == OP_EXTRACTELEMENT || o == OP_SHUFFLEVECTOR ||
       o == OP_EXTRACTVALUE {
        return ARC_NONE;
    }
    if o == OP_ICMP {
        if arc_is_potential_retainable(op(v, 1)) { return ARC_USER; }
        return ARC_NONE;
    }
    for k in nops(v) {
        let x = op(v, k);
        if x >= 0 && arc_is_potential_retainable(x) { return ARC_USER; }
    }
    return ARC_NONE;
}

// GetBasicARCInstKind(V)
fn arc_basic_kind(v: i32) -> i64 {
    if is_inst(v) && iop(v) == OP_CALL {
        let f = called_function(v);
        if f >= 0 { return arc_function_class(f); }
        return ARC_CALL_OR_USER;
    }
    return if is_inst(v) && iop(v) == OP_INVOKE { ARC_CALL_OR_USER } else { ARC_USER };
}

fn arc_is_retain(k: i64) -> bool { k == ARC_RETAIN || k == ARC_RETAIN_RV }
fn arc_is_forwarding(k: i64) -> bool {
    k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV || k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV ||
    k == ARC_NOOP_CAST
}
fn arc_is_noop_on_null(k: i64) -> bool {
    k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV || k == ARC_RELEASE || k == ARC_AUTORELEASE ||
    k == ARC_AUTORELEASE_RV || k == ARC_RETAIN_BLOCK
}
fn arc_can_interrupt_rv(k: i64) -> bool {
    k == ARC_AUTORELEASEPOOL_POP || k == ARC_CALL_OR_USER || k == ARC_CALL || k == ARC_AUTORELEASE ||
    k == ARC_AUTORELEASE_RV || k == ARC_FUSED_RETAIN_AUTORELEASE || k == ARC_FUSED_RETAIN_AUTORELEASE_RV
}
// CanDecrementRefCount(Kind)
fn arc_kind_can_decrement(k: i64) -> bool {
    !(k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV || k == ARC_NOOP_CAST ||
      k == ARC_FUSED_RETAIN_AUTORELEASE || k == ARC_FUSED_RETAIN_AUTORELEASE_RV || k == ARC_INTRINSIC_USER ||
      k == ARC_USER || k == ARC_NONE)
}

// GetRCIdentityRoot(V)
fn arcu_rc_identity_root(v0: i32) -> i32 {
    var v = v0;
    loop {
        v = strip_ptr_casts(v);
        if !arc_is_forwarding(arc_basic_kind(v)) { break; }
        v = cb_arg(v, 0);
    }
    return v;
}
// GetArgRCIdentityRoot(Inst)
fn arc_arg_rc_identity_root(i: i32) -> i32 { arcu_rc_identity_root(cb_arg(i, 0)) }
// IsNullOrUndef
fn arc_is_null_or_undef(v: i32) -> bool { let k = vals[v].kind; k == VK_CNULL || k == VK_UNDEF || k == VK_POISON }
// IsNoopInstruction
fn arc_is_noop_instruction(i: i32) -> bool {
    if iop(i) == OP_BITCAST { return true; }
    if iop(i) != OP_GEP { return false; }
    for k in 1..nops(i) { let x = op(i, k); if !(is_constant(x) && is_null_value(x)) { return false; } }
    return true;
}
// GetUnderlyingObjCPtr(V)
fn arc_underlying_objc_ptr(v0: i32) -> i32 {
    var v = v0;
    loop {
        v = get_underlying_object(v, 10);
        if !arc_is_forwarding(arc_basic_kind(v)) { break; }
        v = cb_arg(v, 0);
    }
    return v;
}

// IsObjCIdentifiedObject(V)
fn arc_is_objc_identified_object(v: i32) -> bool {
    if is_inst(v) && (iop(v) == OP_CALL || iop(v) == OP_INVOKE) { return true; }
    if is_arg(v) || is_constant(v) || is_inst_op(v, OP_ALLOCA) { return true; }
    if is_inst_op(v, OP_LOAD) {
        let p = arcu_rc_identity_root(op(v, 0));
        if vals[p].kind == VK_GVAR {
            let g = globs[glob_of(p)];
            if g.is_const != 0 { return true; }
            let nm = val_name(p);
            if nm.len > 0 && nm[0] == 1 && starts_with(nm[1..], "l_objc_msgSend_fixup_") { return true; }
            if g.section >= 0 {
                let s = sbytes(g.section);
                if find(s, "__message_refs") >= 0 || find(s, "__objc_classrefs") >= 0 || find(s, "__objc_superrefs") >= 0 ||
                   find(s, "__objc_methname") >= 0 || find(s, "__cstring") >= 0 {
                    return true;
                }
            }
        }
    }
    return false;
}

// ModuleHasARC(M)
let ARC_MODULE_IIDS: const i32[] = [
    IID_objc_retain, IID_objc_release, IID_objc_autorelease, IID_objc_retainAutoreleasedReturnValue,
    IID_objc_retainBlock, IID_objc_autoreleaseReturnValue, IID_objc_autoreleasePoolPush,
    IID_objc_loadWeakRetained, IID_objc_loadWeak, IID_objc_destroyWeak, IID_objc_initWeak, IID_objc_copyWeak,
    IID_objc_retainedObject, IID_objc_unretainedObject, IID_objc_unretainedPointer,
    IID_objc_clang_arc_noop_use, IID_objc_clang_arc_use,
];
fn arc_module_has_arc(m: i32) -> bool {
    var f = modules[m].first_func;
    while f >= 0 {
        let id = func_iid(f) as i32;
        for k in ARC_MODULE_IIDS { if k == id { return true; } }
        f = globs[glob_of(f)].next;
    }
    return false;
}

// hasAttachedCallOpBundle(CB): a "clang.arc.attachedcall" bundle on a call that returns something
fn arc_attached_call_bundle(c: i32) -> i64 {
    for b in cb_nbundles(c) { if sbytes(cb_bundle_tag(c, b)) == "clang.arc.attachedcall" { return b; } }
    return -1;
}
fn arc_has_attached_call(c: i32) -> bool {
    let rt = ty_fn_ret(insts[inst_of(c)].ty2);
    return rt != T_VOID && arc_attached_call_bundle(c) >= 0;
}
// getAttachedARCFunction(CB)
fn arcu_attached_function(c: i32) -> i32 {
    let b = arc_attached_call_bundle(c);
    if b < 0 { return -1; }
    return op(c, cb_bundle_begin(c, b));
}

// ARCRuntimeEntryPoints::get: the intrinsic's declaration (Intrinsic::getOrInsertDeclaration)
fn arc_entry_point(id: i32) -> i32 {
    let none: i32[0] = [];
    return au_get_declaration(id as i64, none[..]);
}

// getRVInstMarker(M): the "clang.arc.retainAutoreleasedReturnValueMarker" module flag string, -1 if none
fn arc_rv_inst_marker(m: i32) -> i32 {
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for k in nm.nops {
            let e = md_ops[nm.ops + k];
            if e < 0 || mds[e].kind != MK_TUPLE || mds[e].nops < 3 { continue; }
            let kk = md_op(e, 1);
            if kk < 0 || mds[kk].kind != MK_STRING || sbytes(mds[kk].extra) != "clang.arc.retainAutoreleasedReturnValueMarker" { continue; }
            let v = md_op(e, 2);
            return if v >= 0 && mds[v].kind == MK_STRING { v } else { -1 };
        }
    }
    return -1;
}

// EraseInstruction(CI)
fn arc_erase_instruction(ci: i32) {
    let old = cb_arg(ci, 0);
    let unused = vals[ci].first_use < 0;
    if !unused { rauw(ci, old); }
    inst_erase_from_parent(ci);
    if unused { cu_recursively_delete_dead(old); }
}

// getEquivalentPHIs(PN, PHIList)
fn arc_equivalent_phis(pn: i32, out: i32[>..<]&) {
    let bb = inst_parent(pn);
    var p = block_first(bb);
    while p >= 0 && iop(p) == OP_PHI {
        if p != pn {
            var all = true;
            for k in phi_nincoming(pn) {
                let b = phi_block(pn, k);
                let a = strip_ptr_casts(phi_value(pn, k));
                let x = strip_ptr_casts(phi_value(p, phi_block_index(p, b)));
                if a != x { all = false; break; }
            }
            if all { out.push(p); }
        }
        p = inst_next(p);
    }
}

// ---------------------------------------------------------------------------------------------
// ProvenanceAnalysis (cached per pass run: arc_pa_reset)

var arc_pa_cache = hm_new();       // (A, B) -> 1 + related
var arc_pa_uobj = hm_new();        // V -> 1 + GetUnderlyingObjCPtr(V)
fn arc_pa_reset() { hm_clear(arc_pa_cache); hm_clear(arc_pa_uobj); }

fn arc_pa_underlying(v: i32) -> i32 {
    let k = hm_find(arc_pa_uobj, v as u64);
    if k >= 0 { return (arc_pa_uobj.slots[k].val - 1) as i32; }
    let r = arc_underlying_objc_ptr(v);
    hm_put(arc_pa_uobj, v as u64, (r as i64) + 1);
    return r;
}

// IsStoredObjCPointer(P)
fn arc_is_stored_objc_pointer(p0: i32) -> bool {
    if !has_use_list(p0) { return true; }   // assume the worst for constant data
    var visited: i32[>..<] = [p0];
    var work: i32[>..<] = [p0];
    while work.len > 0 {
        let p = work.pop();
        var u = vals[p].first_use;
        while u >= 0 {
            let ur = uses[u].user;
            let no = u - vals[ur].ops;
            u = uses[u].next;
            if is_inst_op(ur, OP_STORE) { if no == 0 { return true; } continue; }
            if is_inst_op(ur, OP_CALL) { continue; }
            if is_inst_op(p, OP_PTRTOINT) { return true; }
            if position(visited, ur) < 0 { visited.push(ur); work.push(ur); }
        }
    }
    return false;
}

recursive fn arc_pa_related_select(a: i32, b: i32) -> bool {
    if is_inst_op(b, OP_SELECT) && op(a, 0) == op(b, 0) {
        return arc_pa_related(op(a, 1), op(b, 1)) || arc_pa_related(op(a, 2), op(b, 2));
    }
    return arc_pa_related(op(a, 1), b) || arc_pa_related(op(a, 2), b);
}
recursive fn arc_pa_related_phi(a: i32, b: i32) -> bool {
    if is_inst_op(b, OP_PHI) && inst_parent(b) == inst_parent(a) {
        for k in phi_nincoming(a) {
            if arc_pa_related(phi_value(a, k), phi_value(b, phi_block_index(b, phi_block(a, k)))) { return true; }
        }
        return false;
    }
    // UniqueSrc: each distinct incoming value once
    for k in phi_nincoming(a) {
        let v = phi_value(a, k);
        var dup = false;
        for j in k { if phi_value(a, j) == v { dup = true; break; } }
        if dup { continue; }
        if arc_pa_related(v, b) { return true; }
    }
    return false;
}
// relatedCheck(A, B)
recursive fn arc_pa_related_check(a: i32, b: i32) -> bool {
    let r = aa_alias_simple(ml_before_or_after(a), ml_before_or_after(b));
    if r.k == AR_NO { return false; }
    if r.k == AR_MUST || r.k == AR_PARTIAL { return true; }
    let ai = arc_is_objc_identified_object(a);
    let bi = arc_is_objc_identified_object(b);
    if ai {
        if is_inst_op(b, OP_LOAD) { return arc_is_stored_objc_pointer(a); }
        if bi {
            if is_inst_op(a, OP_LOAD) { return arc_is_stored_objc_pointer(b); }
            return false;
        }
    } else if bi {
        if is_inst_op(a, OP_LOAD) { return arc_is_stored_objc_pointer(b); }
    }
    if is_inst_op(a, OP_PHI) { return arc_pa_related_phi(a, b); }
    if is_inst_op(b, OP_PHI) { return arc_pa_related_phi(b, a); }
    if is_inst_op(a, OP_SELECT) { return arc_pa_related_select(a, b); }
    if is_inst_op(b, OP_SELECT) { return arc_pa_related_select(b, a); }
    return true;
}
// related(A, B)
recursive fn arc_pa_related(a0: i32, b0: i32) -> bool {
    let a = arc_pa_underlying(a0);
    let b = arc_pa_underlying(b0);
    if a == b { return true; }
    let key = ((a as u64) << 32) | ((b as u64) & 0xFFFFFFFF);
    let k = hm_find(arc_pa_cache, key);
    if k >= 0 { return arc_pa_cache.slots[k].val == 2; }
    // insert "related" first: a cycle through PHIs answers true
    hm_put(arc_pa_cache, key, 2);
    let r = arc_pa_related_check(a, b);
    hm_put(arc_pa_cache, key, if r { 2 } else { 1 });
    return r;
}

// ---------------------------------------------------------------------------------------------
// DependencyAnalysis

let ARC_DEP_NEEDS_POSITIVE_RETAIN_COUNT = 0;   // NeedsPositiveRetainCount
let ARC_DEP_AUTORELEASE_POOL_BOUNDARY = 1;    // AutoreleasePoolBoundary
let ARC_DEP_CAN_CHANGE_RETAIN_COUNT = 2;      // CanChangeRetainCount
let ARC_DEP_RETAIN_AUTORELEASE = 3;      // RetainAutoreleaseDep
let ARC_DEP_RETAIN_AUTORELEASE_RV = 4;   // RetainAutoreleaseRVDep

// CanAlterRefCount(Inst, Ptr, PA, Class)
fn arc_can_alter_ref_count(i: i32, ptr: i32, k: i64) -> bool {
    if k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV || k == ARC_INTRINSIC_USER || k == ARC_USER { return false; }
    let me = aa_call_me_simple(i);
    if me_only_reads(me) { return false; }
    if me_only_arg(me) {
        for a in cb_nargs(i) {
            let x = cb_arg(i, a);
            if arc_is_potential_retainable_aa(x) && arc_pa_related(ptr, x) { return true; }
        }
        return false;
    }
    return true;
}
// CanDecrementRefCount(Inst, Ptr, PA, Class)
fn arc_can_decrement_ref_count(i: i32, ptr: i32, k: i64) -> bool {
    if is_inst_op(i, OP_STORE) && insts[inst_of(i)].ord != 0 { return true; }
    if is_inst_op(i, OP_ATOMICRMW) || is_inst_op(i, OP_CMPXCHG) { return true; }
    if !arc_kind_can_decrement(k) { return false; }
    return arc_can_alter_ref_count(i, ptr, k);
}
// CanUse(Inst, Ptr, PA, Class)
fn arc_can_use(i: i32, ptr: i32, k: i64) -> bool {
    if k == ARC_CALL { return false; }
    if is_inst_op(i, OP_ICMP) {
        if !arc_is_potential_retainable_aa(op(i, 1)) { return false; }
    } else if is_callbase(i) {
        for a in cb_nargs(i) {
            let x = cb_arg(i, a);
            if arc_is_potential_retainable_aa(x) && arc_pa_related(ptr, x) { return true; }
        }
        return false;
    } else if is_inst_op(i, OP_STORE) {
        let o = arc_underlying_objc_ptr(op(i, 1));
        return arc_is_potential_retainable_aa(o) && arc_pa_related(o, ptr);
    }
    for n in nops(i) {
        let x = op(i, n);
        if x >= 0 && arc_is_potential_retainable_aa(x) && arc_pa_related(ptr, x) { return true; }
    }
    return false;
}

// Depends(Flavor, Inst, Arg, PA)
fn arc_depends(flavor: i64, i: i32, arg: i32) -> bool {
    if i == arg { return true; }
    if flavor == ARC_DEP_NEEDS_POSITIVE_RETAIN_COUNT {
        let c = arc_inst_kind(i);
        if c == ARC_AUTORELEASEPOOL_POP || c == ARC_AUTORELEASEPOOL_PUSH || c == ARC_NONE { return false; }
        return arc_can_use(i, arg, c);
    }
    if flavor == ARC_DEP_AUTORELEASE_POOL_BOUNDARY {
        let c = arc_inst_kind(i);
        return c == ARC_AUTORELEASEPOOL_POP || c == ARC_AUTORELEASEPOOL_PUSH;
    }
    if flavor == ARC_DEP_CAN_CHANGE_RETAIN_COUNT {
        let c = arc_inst_kind(i);
        if c == ARC_AUTORELEASEPOOL_POP { return true; }
        if c == ARC_AUTORELEASEPOOL_PUSH || c == ARC_NONE { return false; }
        return arc_can_alter_ref_count(i, arg, c);
    }
    let k = arc_basic_kind(i);
    if flavor == ARC_DEP_RETAIN_AUTORELEASE {
        if k == ARC_AUTORELEASEPOOL_POP || k == ARC_AUTORELEASEPOOL_PUSH { return true; }
        if k == ARC_RETAIN || k == ARC_RETAIN_RV { return arc_arg_rc_identity_root(i) == arg; }
        return false;
    }
    if k == ARC_RETAIN || k == ARC_RETAIN_RV { return arc_arg_rc_identity_root(i) == arg; }
    return arc_can_interrupt_rv(k);
}

// findDependencies + findSingleDependency(Flavor, Arg, StartBB, StartInst, PA): -1 if none or not unique
fn arc_find_single_dependency(flavor: i64, arg: i32, start_bb: i32, start: i32) -> i32 {
    var visited: i32[>..<] = [];
    var wbb: i32[>..<] = [start_bb];
    var wpos: i32[>..<] = [start];      // the instruction to look before (-1: the end of the block)
    var dep: i32[>..<] = [];
    while wbb.len > 0 {
        let bb = wbb.pop();
        let pos = wpos.pop();
        var i = if pos >= 0 { inst_prev(pos) } else { block_last(bb) };
        loop {
            if i < 0 {
                if pred_count(bb) == 0 { return -1; }
                each_pred(bb) { p =>
                    if position(visited, p) < 0 { visited.push(p); wbb.push(p); wpos.push(-1); }
                };
                break;
            }
            if arc_depends(flavor, i, arg) {
                if position(dep, i) < 0 { dep.push(i); }
                break;
            }
            i = inst_prev(i);
        }
    }
    for b in visited {
        if b == start_bb { continue; }
        for s in block_nsucc(b) {
            let x = block_succ(b, s);
            if x != start_bb && position(visited, x) < 0 { return -1; }
        }
    }
    if dep.len != 1 { return -1; }
    return dep[0];
}
