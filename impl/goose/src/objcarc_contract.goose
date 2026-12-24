// ObjCARCContract: late ObjC ARC peepholes. Port of llvm/lib/Transforms/ObjCARC/ObjCARCContract.cpp
// (ObjCARCContract::init / run, optimizeRetainCall, contractAutorelease, findSafeStoreForStoreStrongContraction,
// findRetainForStoreStrongContraction, tryToContractReleaseIntoStoreStrong, tryToPeepholeInstruction,
// useClaimRuntimeCall) with BundledRetainClaimRVs (llvm/lib/Transforms/ObjCARC/ObjCARC.cpp: insertAfterInvokes,
// insertRVCall, the destructor) and createCallInstWithColors without funclets (scoped EH personalities fail
// loudly). The utilities are objcarc_util.goose.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import gen_iids;
import gen_attrs;
import analyses;
import domtree;
import datalayout;
import memloc;
import aa;
import local;
import cfgutil;
import breakcrit;
import sroa;
import ic;
import ic_combining;
import parser;
import objcarc_util;
import build_libcalls;
import constfold;

var occ_changed = false;
var occ_cfg_changed = false;
var occ_marker: i32 = -1;            // RVInstMarker (MDString), -1 none
var occ_rv_calls: i32[>..<];         // BundledRetainClaimRVs::RVCalls: the inserted calls ...
var occ_rv_annotated: i32[>..<];     // ... and their annotated calls
var occ_store_strongs: i32[>..<];    // StoreStrongCalls
var occ_iter: i32 = -1;              // the instruction iterator of run (the next instruction)

fn occ_np(what: const u8[:]) { fatal(str("objc-arc-contract: ", what, " is not ported yet")); }

// CallBase::setCalledFunction(F)
fn occ_set_called_function(c: i32, f: i32) {
    set_op(c, nops(c) - 1, f);
    insts[inst_of(c)].ty2 = globs[glob_of(f)].vty;
}

// createCallInstWithColors(Func, Args, "", InsertBefore, {}) : CallInst::Create before `before`
fn occ_create_call(f: i32, fty: i32, args: const i32[:], before: i32) -> i32 {
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(f);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    inst_insert_before(c, before);
    return c;
}

// BundledRetainClaimRVs::insertRVCall(InsertPt, AnnotatedCall)
fn occ_insert_rv_call(before: i32, annotated: i32) -> i32 {
    let f = arcu_attached_function(annotated);
    if f < 0 || vals[f].kind != VK_FUNC { fatal("internal: objc-arc-contract: the attached call isn't a Function"); }
    // CreateBitCast(AnnotatedCall, ParamTy): the same pointer type
    let pt = ty_fn_param(globs[glob_of(f)].vty, 0);
    if vals[annotated].ty != pt { occ_np("an attached call whose operand type differs"); }
    let a: i32[1] = [annotated];
    let c = occ_create_call(f, globs[glob_of(f)].vty, a[..], before);
    occ_rv_calls.push(c);
    occ_rv_annotated.push(annotated);
    return c;
}
fn occ_rv_contains(i: i32) -> bool { position(occ_rv_calls, i) >= 0 }

// BundledRetainClaimRVs::insertAfterInvokes(F, DT)
fn occ_insert_after_invokes(fv: i32) {
    var b = func_first_block(fv);
    while b >= 0 {
        let nb = block_next(b);
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_INVOKE && arc_has_attached_call(t) {
            var dest = term_succ(t, 0);
            if single_pred(dest) < 0 {
                dest = split_critical_edge(t, 0, ces_opts(true, false, false), "");
                occ_cfg_changed = true;
            }
            occ_insert_rv_call(occ_first_insertion_pt(dest), t);
            occ_changed = true;
        }
        b = nb;
    }
}
fn occ_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// optimizeRetainCall(F, Retain)
fn occ_optimize_retain_call(retain: i32) -> bool {
    let c = arc_arg_rc_identity_root(retain);
    if !is_callbase(c) || inst_parent(c) != inst_parent(retain) { return false; }
    var i = inst_next(c);
    while i >= 0 && arc_is_noop_instruction(i) { i = inst_next(i); }
    if i != retain { return false; }
    occ_changed = true;
    occ_set_called_function(retain, arc_entry_point(IID_objc_retainAutoreleasedReturnValue));
    return true;
}

// contractAutorelease(F, Autorelease, Class)
fn occ_contract_autorelease(ar: i32, k: i64) -> bool {
    let arg = arc_arg_rc_identity_root(ar);
    let dk = if k == ARC_AUTORELEASE_RV { ARC_DEP_RETAIN_AUTORELEASE_RV } else { ARC_DEP_RETAIN_AUTORELEASE };
    let r = arc_find_single_dependency(dk, arg, inst_parent(ar), ar);
    if r < 0 || iop(r) != OP_CALL || arc_basic_kind(r) != ARC_RETAIN || arc_arg_rc_identity_root(r) != arg { return false; }
    occ_changed = true;
    let id = if k == ARC_AUTORELEASE_RV { IID_objc_retainAutoreleaseReturnValue } else { IID_objc_retainAutorelease };
    occ_set_called_function(r, arc_entry_point(id as i32));
    if occ_iter == ar { occ_iter = inst_next(ar); }
    arc_erase_instruction(ar);
    return true;
}

// findSafeStoreForStoreStrongContraction(Load, Release, PA, AA)
fn occ_find_safe_store(ld: i32, rel: i32) -> i32 {
    var store: i32 = -1;
    var saw_release = false;
    let loc = ml_get(ld);
    let loc_ptr = strip_ptr_casts(op(ld, 0));
    var i = inst_next(ld);
    while i >= 0 {
        if store >= 0 && saw_release { break; }
        if i == rel { saw_release = true; i = inst_next(i); continue; }
        let k = arc_basic_kind(i);
        if store >= 0 {
            if !arc_can_use(i, ld, k) { i = inst_next(i); continue; }
            return -1;
        }
        if arc_is_retain(k) { i = inst_next(i); continue; }
        if !mr_is_mod(aa_inst_loc_mr_simple(i, loc)) { i = inst_next(i); continue; }
        if iop(i) != OP_STORE || insts[inst_of(i)].ord != 0 || (insts[inst_of(i)].bits & 1) != 0 { return -1; }
        store = i;
        if strip_ptr_casts(op(i, 1)) == loc_ptr { i = inst_next(i); continue; }
        return -1;
    }
    if store < 0 || !saw_release { return -1; }
    return store;
}

// findRetainForStoreStrongContraction(New, Store, Release, PA)
fn occ_find_retain(nv: i32, store: i32, rel: i32) -> i32 {
    var i = store;
    let begin = block_first(inst_parent(store));
    while i != begin && arc_basic_kind(i) != ARC_RETAIN {
        if arc_can_decrement_ref_count(i, nv, arc_inst_kind(i)) && i != rel { return -1; }
        i = inst_prev(i);
    }
    if arc_basic_kind(i) != ARC_RETAIN { return -1; }
    if arc_arg_rc_identity_root(i) != nv { return -1; }
    return i;
}

// tryToContractReleaseIntoStoreStrong(Release, Iter, BlockColors)
fn occ_contract_release_into_store_strong(rel: i32) {
    let ld = arc_arg_rc_identity_root(rel);
    if !is_inst_op(ld, OP_LOAD) || insts[inst_of(ld)].ord != 0 || (insts[inst_of(ld)].bits & 1) != 0 { return; }
    let bb = inst_parent(rel);
    if inst_parent(ld) != bb { return; }
    let store = occ_find_safe_store(ld, rel);
    if store < 0 { return; }
    let nv = arcu_rc_identity_root(op(store, 0));
    let retain = occ_find_retain(nv, store, rel);
    if retain < 0 { return; }
    occ_changed = true;
    let f = arc_entry_point(IID_objc_storeStrong);
    let args: i32[2] = [op(ld, 0), nv];
    let ss = occ_create_call(f, globs[glob_of(f)].vty, args[..], store);
    // setDoesNotThrow, setDebugLoc(Store->getDebugLoc())
    let nu: i32[1] = [attr_enum(AK_NoUnwind)];
    let sets: i32[1] = [aset_get(nu[..])];
    insts[inst_of(ss)].attrs = alist_get(sets[..]);
    let dl = inst_get_md(store, 0);
    if dl >= 0 { inst_set_md(ss, 0, dl); }
    occ_store_strongs.push(ss);
    if occ_iter == retain { occ_iter = inst_next(occ_iter); }
    if occ_iter == store { occ_iter = inst_next(occ_iter); }
    inst_erase_from_parent(store);
    inst_erase_from_parent(rel);
    arc_erase_instruction(retain);
    if vals[ld].first_use < 0 { inst_erase_from_parent(ld); }
}

// tryToPeepholeInstruction(F, Inst, Iter, TailOkForStoreStrongs, BlockColors): (handled, tail ok)
fn occ_peephole(i: i32, tail_ok0: bool) -> bool, bool {
    var tail_ok = tail_ok0;
    let k = arc_basic_kind(i);
    if k == ARC_FUSED_RETAIN_AUTORELEASE || k == ARC_FUSED_RETAIN_AUTORELEASE_RV { return false, tail_ok; }
    if k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV { return occ_contract_autorelease(i, k), tail_ok; }
    if k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_UNSAFE_CLAIM_RV {
        if k == ARC_RETAIN && !occ_optimize_retain_call(i) { return false, tail_ok; }
        if occ_rv_contains(i) { return true, tail_ok; }
        if occ_marker < 0 { return false, tail_ok; }
        // the nearest preceding non-noop instruction (through a single predecessor's terminator)
        let ip = inst_parent(i);
        var bbi = i;
        var found = true;
        loop {
            if bbi == block_first(ip) {
                let pred = single_pred(ip);
                if pred < 0 { found = false; break; }
                bbi = block_terminator(pred);
                break;
            }
            bbi = inst_prev(bbi);
            if !arc_is_noop_instruction(bbi) { break; }
        }
        if found && arcu_rc_identity_root(bbi) == arc_arg_rc_identity_root(i) {
            occ_changed = true;
            let fty = ty_func_of(T_VOID, [], false);
            let ia = get_inline_asm(T_PTR, mds[occ_marker].extra, intern(""), true, false, false, false);
            let none: i32[0] = [];
            occ_create_call(ia, fty, none[..], i);
        }
        return false, tail_ok;
    }
    if k == ARC_INIT_WEAK {
        let a1 = cb_arg(i, 1);
        if arc_is_null_or_undef(a1) {
            let nul = c_null(vals[i].ty);
            occ_changed = true;
            // new StoreInst(Null, CI->getArgOperand(0), CI): the ABI alignment of the stored type
            let st = create_inst(OP_STORE, T_VOID, [nul, cb_arg(i, 0)]);
            sr_set_inst_align(st, dl_align(vals[nul].ty, true));
            inst_insert_before(st, i);
            rauw(i, nul);
            inst_erase_from_parent(i);
        }
        return true, tail_ok;
    }
    if k == ARC_RELEASE { occ_contract_release_into_store_strong(i); return true, tail_ok; }
    if k == ARC_USER {
        if iop(i) == OP_ALLOCA { tail_ok = false; }
        return true, tail_ok;
    }
    if k == ARC_INTRINSIC_USER {
        occ_changed = true;
        inst_erase_from_parent(i);
        return true, tail_ok;
    }
    if iop(i) == OP_CALL && inst_iid(i) == IID_objc_clang_arc_noop_use {
        occ_changed = true;
        inst_erase_from_parent(i);
    }
    return true, tail_ok;
}

// the ReplaceArgUses lambda of run: dominated uses of Arg become uses of Inst
fn occ_replace_arg_uses(fv: i32, inst: i32, arg: i32) {
    if !is_inst(arg) && !is_arg(arg) { return; }
    var u = vals[arg].first_use;
    while u >= 0 {
        let user = uses[u].user;
        var nu = uses[u].next;
        let opno = (u - vals[user].ops) as i64;
        if !cu_can_replace_operand_with_variable(user, opno) { u = nu; continue; }
        // DT->isReachableFromEntry(U) && DT->dominates(Inst, U)
        let ubb = if iop(user) == OP_PHI { phi_block(user, opno) } else { inst_parent(user) };
        if !dt_has_node(DT_DOM, ubb) || !ic::dt_dominates_use(fv, inst, u) { u = nu; continue; }
        occ_changed = true;
        if vals[inst].ty != vals[arg].ty { occ_np("a replaced argument of another type (bitcast)"); }
        if iop(user) == OP_PHI {
            let inc = phi_block(user, opno);
            for k in phi_nincoming(user) {
                if phi_block(user, k) == inc {
                    let ku = vals[user].ops + (k as i32);
                    if nu >= 0 && nu == ku { nu = uses[nu].next; }
                    set_op(user, k, inst);
                }
            }
        } else {
            use_set(u, inst);
        }
        u = nu;
    }
}

// useClaimRuntimeCall(M): AArch64 Darwin only
fn occ_use_claim_rv() -> bool {
    if flag_given("arc-contract-use-objc-claim-rv") { return flag_bool("arc-contract-use-objc-claim-rv", false); }
    return false;
}

// ObjCARCContractLegacyPass::runOnFunction / ObjCARCContractPass::run: (changed, CFG changed)
fn objcarc_contract_run(fv: i32) -> bool, bool {
    let m = globs[glob_of(fv)].module;
    if !arc_module_has_arc(m) { return false, false; }
    if !flag_bool("enable-objc-arc-opts", true) { return false, false; }
    occ_marker = arc_rv_inst_marker(m);
    occ_changed = false;
    occ_cfg_changed = false;
    occ_rv_calls.clear();
    occ_rv_annotated.clear();
    occ_store_strongs.clear();
    arc_pa_reset();
    dt_get(fv, DT_DOM);
    aa_begin(fv);
    occ_insert_after_invokes(fv);
    if occ_cfg_changed { dt_invalidate(fv, DT_DOM); dt_get(fv, DT_DOM); }
    if globs[glob_of(fv)].has_personality != 0 {
        let p = ic::classify_eh_personality(fv);
        if p == ic::EHP_MSVC_CXX || p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH || p == ic::EHP_CORECLR ||
           p == ic::EHP_WASM_CXX {
            occ_np("funclet colors (a scoped EH personality)");
        }
    }
    // !F.isVarArg() && !F.callsFunctionThatReturnsTwice()
    var tail_ok = (types[globs[glob_of(fv)].vty].flags & TF_VARARG) == 0;
    var b0 = func_first_block(fv);
    while b0 >= 0 {
        var x = block_first(b0);
        while x >= 0 { if is_callbase(x) && call_has_fn_attr(x, AK_ReturnsTwice) { tail_ok = false; } x = inst_next(x); }
        b0 = block_next(b0);
    }
    // for (inst_iterator I = inst_begin(&F); I != E;) { Instruction *Inst = &*I++; ... }
    occ_iter = block_first(func_first_block(fv));
    while occ_iter >= 0 {
        let inst = occ_iter;
        occ_iter = occ_next_inst(inst);
        if iop(inst) == OP_CALL && arc_has_attached_call(inst) {
            occ_iter = occ_insert_rv_call(occ_iter, inst);
            occ_changed = true;
        }
        let handled, t2 = occ_peephole(inst, tail_ok);
        tail_ok = t2;
        if handled { continue; }
        var arg = cb_arg(inst, 0);
        loop {
            occ_replace_arg_uses(fv, inst, arg);
            if is_inst_op(arg, OP_BITCAST) { arg = op(arg, 0); continue; }
            if occ_is_zero_gep(arg) { arg = op(arg, 0); continue; }
            if vals[arg].kind == VK_ALIAS && !occ_alias_interposable(arg) { arg = op(arg, 0); continue; }
            if is_inst_op(arg, OP_PHI) {
                var phis: i32[>..<] = [];
                arc_equivalent_phis(arg, phis);
                for p in phis { occ_replace_arg_uses(fv, inst, p); }
            }
            break;
        }
    }
    // CallInst::setTailCall()
    if tail_ok { for c in occ_store_strongs { insts[inst_of(c)].pred = 1; } }
    occ_store_strongs.clear();
    // ~BundledRetainClaimRVs (ContractPass): the annotated calls become notail, the inserted calls go away
    let claim = occ_use_claim_rv();
    for k in occ_rv_calls.len {
        let cb = occ_rv_annotated[k];
        if iop(cb) == OP_CALL { insts[inst_of(cb)].pred = 3; }   // setTailCallKind(TCK_NoTail)
        if claim {
            // the first attachedcall bundle naming retainRV now names claimRV
            for bi in cb_nbundles(cb) {
                if sbytes(cb_bundle_tag(cb, bi)) != "clang.arc.attachedcall" { continue; }
                let at = cb_bundle_begin(cb, bi);
                if op(cb, at) == arc_entry_point(IID_objc_retainAutoreleasedReturnValue) {
                    set_op(cb, at, arc_entry_point(IID_objc_claimAutoreleasedReturnValue));
                    break;
                }
            }
        }
        arc_erase_instruction(occ_rv_calls[k]);
    }
    occ_rv_calls.clear();
    occ_rv_annotated.clear();
    return occ_changed, occ_cfg_changed;
}

// inst_iterator ++: the next instruction, crossing into the following blocks
fn occ_next_inst(i: i32) -> i32 {
    let n = inst_next(i);
    if n >= 0 { return n; }
    var b = block_next(inst_parent(i));
    while b >= 0 {
        let f = block_first(b);
        if f >= 0 { return f; }
        b = block_next(b);
    }
    return -1;
}
// GEPOperator::hasAllZeroIndices (an instruction or a constant expression)
fn occ_is_zero_gep(v: i32) -> bool {
    let gep = (is_inst(v) && iop(v) == OP_GEP) || (vals[v].kind == VK_CEXPR && cexpr_op(v) == OP_GEP);
    if !gep { return false; }
    for k in 1..nops(v) { let x = op(v, k); if !(is_constant(x) && is_null_value(x)) { return false; } }
    return true;
}
// GlobalValue::isInterposable: an interposable linkage, or semantic interposition of a non-dso_local value
fn occ_alias_interposable(a: i32) -> bool {
    let g = globs[glob_of(a)];
    let lk = g.linkage as i64;
    if lk == LK_WEAK_ANY || lk == LK_LINKONCE_ANY || lk == LK_COMMON || lk == LK_EXTERN_WEAK { return true; }
    return module_flag_int(g.module, "SemanticInterposition") > 0 && g.dso_local == 0;
}
