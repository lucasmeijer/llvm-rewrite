// dfsan_visit: port of llvm/lib/Transforms/Instrumentation/DataFlowSanitizer.cpp, DFSanVisitor (the InstVisitor
// dispatch and every visit* method, visitWrappedCallBase with getCustomFunctionType / transformFunctionAttributes /
// addShadowArguments / addOriginArguments, the libatomic visitors) and the per-function body of runImpl
// (removeUnreachableBlocks, the reaches-function callbacks of the arguments, the depth-first visit, the PHI
// fixups and the -dfsan-debug-nonzero-labels post-pass).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import gen_tli;
import datalayout;
import constfold;
import sroa;
import tli;
import domtree;
import cfgutil;
import simplifycfg;
import coro_frame;
import gcov;
import ipo_args;
import ipo_globals;
import build_libcalls;
import asan_common;
import asan;
import asan_stack;
import msan;
import msan_core;
import msan_visit;
import autoupgrade;
import ic;
import dfsan;
import dfsan_fn;

// ---------------------------------------------------------------------------------------------
// The per-function part of runImpl

fn dfs_comes_before(a: i32, b: i32) -> bool {
    var i = inst_next(a);
    while i >= 0 { if i == b { return true; } i = inst_next(i); }
    return false;
}

fn dfs_instrument_function(f: i32, native: bool, fz: bool) {
    cu_remove_unreachable_blocks(f);
    dfs_function_init(f, native, fz);
    if dfs_cl_reaches_callbacks {
        for k in func_nargs(f) {
            let farg = func_arg(f, k);
            var next = block_first(func_entry(f));
            let fsh = dfs_get_shadow(farg);
            if dfs_is_zero_shadow(fsh) { continue; }
            if is_inst(fsh) { next = inst_next(fsh); }
            if dfs_track {
                let o = dfs_get_origin(farg);
                if is_inst(o) {
                    let on = inst_next(o);
                    if dfs_comes_before(next, on) { next = on; }
                }
            }
            dfs_at(next);
            dfs_add_reaches_function_callbacks(next, farg);
        }
    }
    var order: i32[>..<] = [];
    msn_depth_first(func_entry(f), order);
    for bb in order {
        var i = block_first(bb);
        loop {
            let nx = inst_next(i);
            let term = is_terminator(i);
            if dfs_mget(dfs_skipmap, i) < 0 { dfs_visit(i); }
            if term { break; }
            i = nx;
        }
    }
    for k in dfs_fix_phi.len {
        let p = dfs_fix_phi[k];
        let sp = dfs_fix_sphi[k];
        let opn = dfs_fix_ophi[k];
        for j in phi_nincoming(p) {
            let iv = phi_value(p, j);
            let s = dfs_get_shadow(iv);
            set_op(sp, j, s);
            if opn >= 0 { let o = dfs_get_origin(iv); set_op(opn, j, o); }
        }
    }
    if dfs_cl_debug_nonzero {
        var checks: i32[>..<] = [];
        for v in dfs_nonzero { checks.push(v); }
        for v in checks {
            var pos = if is_inst(v) { inst_next(v) } else { block_first(func_entry(f)) };
            while iop(pos) == OP_PHI || iop(pos) == OP_ALLOCA { pos = inst_next(pos); }
            let ps = dfs_collapse_at(v, pos);
            dfs_at(pos);
            let ne = msn_icmp(MSN_NE, ps, dfs_zero_shadow_c, "");
            let bi = split_block_and_insert_if_then(ne, pos, false, dfs_cold_weights);
            dfs_at(bi);
            let none: i32[0] = [];
            msn_call(dfs_nonzero_label_fn, none[..]);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// The visitor

fn dfs_visit_inst_operands(i: i32) {
    let sh = dfs_combine_operand_shadows(i);
    dfs_set_shadow(i, sh);
    dfs_visit_inst_operand_origins(i);
}
fn dfs_visit_inst_operand_origins(i: i32) {
    if !dfs_track { return; }
    let o = dfs_combine_operand_origins(i);
    dfs_set_origin(i, o);
}

fn dfs_visit(i: i32) {
    let o = iop(i);
    if o == OP_FNEG || (o >= OP_ADD && o <= OP_XOR) { dfs_visit_inst_operands(i); return; }
    if o == OP_BITCAST {
        let src = op(i, 0);
        if is_inst(src) && is_musttail(src) { return; }
        dfs_visit_inst_operands(i);
        return;
    }
    if o >= OP_TRUNC && o <= OP_ADDRSPACECAST { dfs_visit_inst_operands(i); return; }
    if o == OP_ICMP || o == OP_FCMP { dfs_visit_cmp(i); return; }
    if o == OP_LANDINGPAD { dfs_set_shadow(i, dfs_zero_shadow(i)); dfs_set_origin(i, dfs_zero_origin); return; }
    if o == OP_GEP { dfs_visit_gep(i); return; }
    if o == OP_LOAD { dfs_visit_load(i); return; }
    if o == OP_STORE { dfs_visit_store(i); return; }
    if o == OP_ATOMICRMW || o == OP_CMPXCHG {
        dfs_visit_cas_or_rmw(i);
        insts[inst_of(i)].ord = msn_add_release_ordering(insts[inst_of(i)].ord);
        return;
    }
    if o == OP_RET { dfs_visit_return(i); return; }
    if o == OP_PHI { dfs_visit_phi(i); return; }
    if o == OP_EXTRACTELEMENT || o == OP_INSERTELEMENT || o == OP_SHUFFLEVECTOR { dfs_visit_inst_operands(i); return; }
    if o == OP_EXTRACTVALUE || o == OP_INSERTVALUE { dfs_visit_agg(i); return; }
    if o == OP_ALLOCA { dfs_visit_alloca(i); return; }
    if o == OP_SELECT { dfs_visit_select(i); return; }
    if o == OP_CALL {
        let id = inst_iid(i) as i64;
        if id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove { dfs_visit_mem_transfer(i); return; }
        if id == IID_memset || id == IID_memset_inline { dfs_visit_memset(i); return; }
        dfs_visit_call_base(i);
        return;
    }
    if o == OP_INVOKE || o == OP_CALLBR { dfs_visit_call_base(i); return; }
    if o == OP_CONDBR || o == OP_SWITCH { dfs_add_conditional_callbacks(i, op(i, 0)); return; }
}

fn dfs_visit_cmp(i: i32) {
    dfs_visit_inst_operands(i);
    if dfs_cl_event_callbacks {
        let sh = dfs_get_shadow(i);
        dfs_at(i);
        let a: i32[1] = [sh];
        let c = msn_call(dfs_cmp_callback_fn, a[..]);
        gcv_add_call_param_attr(c, 0, AK_ZExt);
    }
}

// StripPointerGEPsAndCasts
fn dfs_strip_pointer_geps_and_casts(v0: i32) -> i32 {
    var v = v0;
    if types[vals[v].ty].kind != TK_PTR { return v; }
    var seen: i32[>..<] = [];
    seen.push(v);
    loop {
        let k = vals[v].kind;
        if (k == VK_INST && iop(v) == OP_GEP) || (k == VK_CEXPR && cexpr_op(v) == OP_GEP) {
            v = op(v, 0);
        } else if (k == VK_INST && iop(v) == OP_BITCAST) || (k == VK_CEXPR && cexpr_op(v) == OP_BITCAST) {
            v = op(v, 0);
            if types[vals[v].ty].kind != TK_PTR { return v; }
        } else if k == VK_ALIAS {
            v = op(v, 0);
        }
        var dup = false;
        for x in seen { if x == v { dup = true; } }
        if dup { break; }
        seen.push(v);
    }
    return v;
}

fn dfs_visit_gep(i: i32) {
    if dfs_cl_offset_on_gep || dfs_is_lookup_table_constant(dfs_strip_pointer_geps_and_casts(op(i, 0))) {
        dfs_visit_inst_operands(i);
        return;
    }
    let base = op(i, 0);
    dfs_set_shadow(i, dfs_get_shadow(base));
    if dfs_track { dfs_set_origin(i, dfs_get_origin(base)); }
}

fn dfs_visit_load(i: i32) {
    let size = dl_store_size(vals[i].ty);
    if size == 0 {
        dfs_set_shadow(i, dfs_zero_shadow(i));
        dfs_set_origin(i, dfs_zero_origin);
        return;
    }
    let atomic = insts[inst_of(i)].ord != 0;
    if atomic { insts[inst_of(i)].ord = msn_add_acquire_ordering(insts[inst_of(i)].ord); }
    let after = inst_next(i);
    let pos = if atomic { inst_next(i) } else { i };
    let ptr = op(i, 0);
    var shs: i32[>..<] = [];
    var ors: i32[>..<] = [];
    let ps0, origin = dfs_load_shadow_origin(ptr, size, asn_inst_align(i), pos);
    var ps = ps0;
    if dfs_track { shs.push(ps); ors.push(origin); }
    if dfs_cl_ptr_on_load || dfs_is_lookup_table_constant(dfs_strip_pointer_geps_and_casts(ptr)) {
        let psh = dfs_get_shadow(ptr);
        ps = dfs_combine_shadows(ps, psh, pos);
        if dfs_track { shs.push(psh); let po = dfs_get_origin(ptr); ors.push(po); }
    }
    if !dfs_is_zero_shadow(ps) { dfs_nonzero.push(ps); }
    let sh = dfs_expand(vals[i].ty, ps, pos);
    dfs_set_shadow(i, sh);
    if dfs_track { let co = dfs_combine_origins(shs, ors, pos, -1); dfs_set_origin(i, co); }
    if dfs_cl_event_callbacks {
        dfs_at(pos);
        let a: i32[2] = [ps, ptr];
        let c = msn_call(dfs_load_callback_fn, a[..]);
        gcv_add_call_param_attr(c, 0, AK_ZExt);
    }
    dfs_at(after);
    dfs_add_reaches_function_callbacks(i, i);
}

fn dfs_visit_store(i: i32) {
    let val = op(i, 0);
    let ptr = op(i, 1);
    let size = dl_store_size(vals[val].ty);
    if size == 0 { return; }
    let atomic = insts[inst_of(i)].ord != 0;
    if atomic { insts[inst_of(i)].ord = msn_add_release_ordering(insts[inst_of(i)].ord); }
    let track = dfs_track && !atomic;
    var shs: i32[>..<] = [];
    var ors: i32[>..<] = [];
    let sh = if atomic { dfs_zero_shadow(val) } else { dfs_get_shadow(val) };
    if track { shs.push(sh); let vo = dfs_get_origin(val); ors.push(vo); }
    var ps: i32 = -1;
    if dfs_cl_ptr_on_store {
        let psh = dfs_get_shadow(ptr);
        if track { shs.push(psh); let po = dfs_get_origin(ptr); ors.push(po); }
        ps = dfs_combine_shadows(sh, psh, i);
    } else {
        ps = dfs_collapse_at(sh, i);
    }
    var origin: i32 = -1;
    if track { origin = dfs_combine_origins(shs, ors, i, -1); }
    dfs_store_primitive_shadow_origin(ptr, size, asn_inst_align(i), ps, origin, i);
    if dfs_cl_event_callbacks {
        dfs_at(i);
        let a: i32[2] = [ps, ptr];
        let c = msn_call(dfs_store_callback_fn, a[..]);
        gcv_add_call_param_attr(c, 0, AK_ZExt);
    }
}

fn dfs_visit_cas_or_rmw(i: i32) {
    let val = op(i, 1);
    let size = dl_store_size(vals[val].ty);
    if size == 0 { return; }
    let salign = dfs_shadow_align(asn_inst_align(i));
    dfs_store_zero_primitive_shadow(op(i, 0), size, salign, i);
    dfs_set_shadow(i, dfs_zero_shadow(i));
    dfs_set_origin(i, dfs_zero_origin);
}

fn dfs_visit_agg(i: i32) {
    var idxs: i32[>..<] = [];
    let x = insts[inst_of(i)];
    for k in x.naux as i64 { idxs.push(ints[(x.aux as i64) + k]); }
    let agg_sh = dfs_get_shadow(op(i, 0));
    if !ty_is_aggregate(vals[agg_sh].ty) { dfs_fail("extractvalue / insertvalue of an unsized aggregate (its shadow is i8; LLVM's result is undefined behaviour)"); }
    if iop(i) == OP_EXTRACTVALUE {
        dfs_at(i);
        let r = msn_extractvalue(agg_sh, idxs);
        dfs_set_shadow(i, r);
    } else {
        let ins = dfs_get_shadow(op(i, 1));
        dfs_at(i);
        let r = msn_insertvalue(agg_sh, ins, idxs);
        dfs_set_shadow(i, r);
    }
    dfs_visit_inst_operand_origins(i);
}

fn dfs_visit_alloca(i: i32) {
    var all = true;
    var u = first_use(i);
    while u >= 0 {
        let us = uses[u].user;
        u = use_next(u);
        if is_inst(us) && iop(us) == OP_LOAD { continue; }
        if is_inst(us) && iop(us) == OP_STORE && op(us, 1) == i { continue; }
        all = false;
        break;
    }
    if all {
        dfs_at(i);
        let sa = asn_create_alloca(T_I8, -1, "");
        while dfs_asmap.len <= i as i64 { dfs_asmap.push(-1); }
        while dfs_aomap.len <= i as i64 { dfs_aomap.push(-1); }
        dfs_asmap[i] = sa;
        dfs_akeys.push(i);
        if dfs_track { let oa = asn_create_alloca(T_I32, -1, "_dfsa"); dfs_aomap[i] = oa; }
    }
    dfs_set_shadow(i, dfs_zero_shadow_c);
    dfs_set_origin(i, dfs_zero_origin);
}

// SelectInst::Create(C, T, F, "", InsertBefore): no folding, no debug location
fn dfs_new_select(c: i32, t: i32, f: i32, before: i32) -> i32 {
    let s = create_inst(OP_SELECT, vals[t].ty, [c, t, f]);
    inst_insert_before(s, before);
    return s;
}

fn dfs_visit_select(i: i32) {
    let cond = op(i, 0);
    let tv = op(i, 1);
    let fv = op(i, 2);
    let csh = dfs_get_shadow(cond);
    let tsh = dfs_get_shadow(tv);
    let fsh = dfs_get_shadow(fv);
    var sel: i32 = -1;
    var shs: i32[>..<] = [];
    var ors: i32[>..<] = [];
    var to: i32 = -1;
    var fo: i32 = -1;
    if dfs_track { to = dfs_get_origin(tv); fo = dfs_get_origin(fv); }
    dfs_add_conditional_callbacks(i, cond);
    if ty_is_vector(vals[cond].ty) {
        sel = dfs_combine_shadows_then_convert(vals[i].ty, tsh, fsh, i);
        if dfs_track { shs.push(tsh); shs.push(fsh); ors.push(to); ors.push(fo); }
    } else if tsh == fsh {
        sel = tsh;
        if dfs_track { shs.push(tsh); ors.push(to); }
    } else {
        sel = dfs_new_select(cond, tsh, fsh, i);
        if dfs_track { shs.push(sel); let os = dfs_new_select(cond, to, fo, i); ors.push(os); }
    }
    let r = if dfs_cl_track_select { dfs_combine_shadows_then_convert(vals[i].ty, csh, sel, i) } else { sel };
    dfs_set_shadow(i, r);
    if dfs_track {
        if dfs_cl_track_select { shs.push(csh); let co = dfs_get_origin(cond); ors.push(co); }
        let ro = dfs_combine_origins(shs, ors, i, -1);
        dfs_set_origin(i, ro);
    }
}

fn dfs_visit_memset(i: i32) {
    let vsh = dfs_get_shadow(cb_arg(i, 1));
    let vo = if dfs_track { dfs_get_origin(cb_arg(i, 1)) } else { dfs_zero_origin };
    dfs_at(i);
    let dest = strip_pointer_casts(cb_arg(i, 0));
    let len = asn_zext_or_trunc(cb_arg(i, 2), dfs_intptr);
    let a: i32[4] = [vsh, vo, dest, len];
    msn_call(dfs_set_label_fn, a[..]);
}

// MemIntrinsic::getDestAlign / getSourceAlign valueOrOne
fn dfs_param_align(c: i32, k: i64) -> i64 {
    let a = aset_find(alist_param(insts[inst_of(c)].attrs, k), AK_Alignment);
    if a < 0 { return 1; }
    return attrs[a].i1 as i64;
}
// setDestAlignment / setSourceAlignment
fn dfs_set_param_align(c: i32, k: i64, al: i64) {
    let i = inst_of(c);
    let l = insts[i].attrs;
    insts[i].attrs = alist_set_param(l, k, aset_with(alist_param(l, k), align_attr(al)));
}

fn dfs_visit_mem_transfer(i: i32) {
    dfs_at(i);
    if dfs_track {
        let n = msn_int_cast(cb_arg(i, 2), dfs_intptr, false, "");
        let a: i32[3] = [cb_arg(i, 0), cb_arg(i, 1), n];
        msn_call(dfs_mem_origin_transfer_fn, a[..]);
    }
    let dsh = dfs_shadow_address(strip_pointer_casts(cb_arg(i, 0)), i);
    let ssh = dfs_shadow_address(strip_pointer_casts(cb_arg(i, 1)), i);
    dfs_at(i);
    let len = cb_arg(i, 2);
    let lsh = msn_binop(OP_MUL, len, c_int(vals[len].ty, 1), "");
    let a2: i32[4] = [dsh, ssh, lsh, cb_arg(i, 3)];
    let mti = san_call(cb_callee(i), insts[inst_of(i)].ty2, a2[..]);
    dfs_set_param_align(mti, 0, dfs_shadow_align(dfs_param_align(i, 0)));
    dfs_set_param_align(mti, 1, dfs_shadow_align(dfs_param_align(i, 1)));
    if dfs_cl_event_callbacks {
        let l2 = asn_zext_or_trunc(len, dfs_intptr);
        let a3: i32[2] = [dsh, l2];
        msn_call(dfs_mem_transfer_callback_fn, a3[..]);
    }
}

// isAMustTailRetVal
fn dfs_is_musttail_ret_val(rv0: i32) -> bool {
    var rv = rv0;
    if is_inst(rv) && iop(rv) == OP_BITCAST { rv = op(rv, 0); }
    return is_inst(rv) && is_musttail(rv);
}

fn dfs_visit_return(i: i32) {
    if dfs_native || nops(i) == 0 { return; }
    let rv = op(i, 0);
    if dfs_is_musttail_ret_val(rv) { return; }
    let s = dfs_get_shadow(rv);
    let rt = ty_fn_ret(globs[glob_of(dfs_f)].vty);
    let size = dl_alloc_size(dfs_shadow_ty(rt));
    dfs_at(i);
    if size <= DFS_RETVAL_TLS_SIZE { msn_store(s, dfs_retval_tls_ptr(), DFS_SHADOW_TLS_ALIGN); }
    if dfs_track {
        let o = dfs_get_origin(rv);
        dfs_at(i);
        msn_store(o, dfs_retval_origin_tls, dl_align(T_I32, true));
    }
}

fn dfs_visit_phi(pn: i32) {
    let st = dfs_shadow_ty(vals[pn].ty);
    let n = phi_nincoming(pn);
    let sp = new_phi(st, n);
    inst_insert_before(sp, pn);
    let ps = c_poison(st);
    for k in n { phi_add_incoming(sp, ps, phi_block(pn, k)); }
    dfs_set_shadow(pn, sp);
    var opn: i32 = -1;
    if dfs_track {
        opn = new_phi(T_I32, n);
        inst_insert_before(opn, pn);
        let po = c_poison(T_I32);
        for k in n { phi_add_incoming(opn, po, phi_block(pn, k)); }
        dfs_set_origin(pn, opn);
    }
    dfs_fix_phi.push(pn);
    dfs_fix_sphi.push(sp);
    dfs_fix_ophi.push(opn);
}

// ---------------------------------------------------------------------------------------------
// Calls

// new AllocaInst(Ty, AllocaAS, Name, F->getEntryBlock().begin())
fn dfs_new_entry_alloca(ty: i32, name: const u8[:]) -> i32 {
    let as_ = dl_alloca_addr_space;
    let ai = create_inst(OP_ALLOCA, ty_ptr(as_), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = ty;
    insts[inst_of(ai)].as_ = as_ as i32;
    asn_set_align(ai, dl_align(ty, false) as u64);
    inst_insert_before_head(ai, block_first(func_entry(dfs_f)));
    set_name(ai, name);
    return ai;
}

// IRBuilder::CreateStructGEP(Ty, Ptr, Idx)
fn dfs_struct_gep(t: i32, p: i32, idx: i64) -> i32 {
    let z = c_int(T_I32, 0);
    let x = c_int(T_I32, idx);
    return irb_gep(t, p, [z, x], GEP_INBOUNDS | GEP_NUSW | GEP_NUW, "", false);
}

// addShadowArguments / addOriginArguments (origins = true)
fn dfs_add_extra_arguments(f: i32, cb: i32, out: i32[>..<]&, origins: bool) {
    let ft = globs[glob_of(f)].vty;
    let np = ty_fn_nparams(ft);
    let na = cb_nargs(cb);
    let et = if origins { T_I32 } else { T_I8 };
    for k in np {
        let a = cb_arg(cb, k);
        if origins { let o = dfs_get_origin(a); out.push(o); }
        else { let s = dfs_get_shadow(a); let c = dfs_collapse_at(s, cb); out.push(c); }
    }
    if ty_fn_vararg(ft) {
        let vty = ty_array(et, na - np);
        let va = dfs_new_entry_alloca(vty, if origins { "originva" } else { "labelva" });
        for k in np..na {
            let a = cb_arg(cb, k);
            dfs_at(cb);
            let p = dfs_struct_gep(vty, va, k - np);
            var v: i32 = -1;
            if origins { v = dfs_get_origin(a); } else { let s = dfs_get_shadow(a); v = dfs_collapse_at(s, cb); }
            dfs_at(cb);
            msn_store(v, p, dl_align(et, true));
        }
        dfs_at(cb);
        let p0 = dfs_struct_gep(vty, va, 0);
        out.push(p0);
    }
    if ty_fn_ret(ft) != T_VOID {
        if origins {
            if dfs_origin_ret < 0 { dfs_origin_ret = dfs_new_entry_alloca(T_I32, "originreturn"); }
            out.push(dfs_origin_ret);
        } else {
            if dfs_label_ret < 0 { dfs_label_ret = dfs_new_entry_alloca(T_I8, "labelreturn"); }
            out.push(dfs_label_ret);
        }
    }
}

// CallBase::setCalledFunction(F)
fn dfs_set_called_function(cb: i32, f: i32) {
    set_op(cb, nops(cb) - 1, f);
    insts[inst_of(cb)].ty2 = globs[glob_of(f)].vty;
}

// visitWrappedCallBase(F, CB): false when this is an invoke of a custom function
fn dfs_visit_wrapped_call_base(f: i32, cb: i32) -> bool {
    let ft = globs[glob_of(f)].vty;
    let np = ty_fn_nparams(ft);
    let na = cb_nargs(cb);
    var ok = na >= np && (ty_fn_vararg(ft) || na == np);
    if ok { for k in np { if vals[cb_arg(cb, k)].ty != ty_fn_param(ft, k) { ok = false; } } }
    if !ok { dfs_fail(str("a call of the wrapper of '", val_name(f), "' whose arguments do not fit its function type (LLVM reads past the call's arguments or makes invalid IR)")); }
    let wk = dfs_wrapper_kind(f);
    if wk == DFS_WK_WARNING || wk == DFS_WK_DISCARD {
        dfs_set_called_function(cb, f);
        dfs_at(cb);
        if wk == DFS_WK_WARNING {
            let s = dfs_global_string(val_name(f));
            let a: i32[1] = [s];
            msn_call(dfs_unimplemented_fn, a[..]);
        }
        dfs_build_extern_weak_check(f);
        dfs_set_shadow(cb, dfs_zero_shadow(cb));
        dfs_set_origin(cb, dfs_zero_origin);
        return true;
    }
    if wk == DFS_WK_FUNCTIONAL {
        dfs_set_called_function(cb, f);
        dfs_at(cb);
        dfs_build_extern_weak_check(f);
        dfs_visit_inst_operands(cb);
        return true;
    }
    // WK_Custom
    if iop(cb) != OP_CALL { return false; }
    let track = dfs_track;
    let rt = ty_fn_ret(ft);
    // getCustomFunctionType
    var ats: i32[>..<] = [];
    for k in np { ats.push(ty_fn_param(ft, k)); }
    for k in np { ats.push(T_I8); }
    if ty_fn_vararg(ft) { ats.push(T_PTR); }
    if rt != T_VOID { ats.push(T_PTR); }
    if track {
        for k in np { ats.push(T_I32); }
        if ty_fn_vararg(ft) { ats.push(T_PTR); }
        if rt != T_VOID { ats.push(T_PTR); }
    }
    let cft = ty_func_of(rt, ats, ty_fn_vararg(ft));
    var cname: u8[>..] = [];
    cname.append(if track { "__dfso_" } else { "__dfsw_" });
    cname.append(val_name(f));
    let ex = symtab_lookup(modules[dfs_m].symtab, intern(cname));
    if ex >= 0 && vals[ex].kind != VK_FUNC { dfs_fail(str("a custom wrapper name ", cname, " used by a non-function")); }
    let cf = module_get_or_insert_function(cname, cft, 0);
    ig_fn_copy_attributes_from(cf, f);
    if rt != T_VOID {
        let fs = fn_aset(cf, 0);
        if aset_has(fs, AK_Memory) { fn_set_aset(cf, 0, aset_without(fs, [AK_Memory])); }
    }
    var argv: i32[>..<] = [];
    for k in np { argv.push(cb_arg(cb, k)); }
    let shadow_start = argv.len;
    dfs_add_extra_arguments(f, cb, argv, false);
    let origin_start = argv.len;
    if track { dfs_add_extra_arguments(f, cb, argv, true); }
    for k in np..na { argv.push(cb_arg(cb, k)); }
    dfs_at(cb);
    let cci = san_call(cf, cft, argv);
    insts[inst_of(cci)].cc = insts[inst_of(cb)].cc;
    // transformFunctionAttributes(CustomFn, Ctx, CI->getAttributes())
    let cal = insts[inst_of(cb)].attrs;
    var sets: i32[>..<] = [];
    sets.push(alist_fn(cal));
    sets.push(alist_ret(cal));
    for k in ty_fn_nparams(cft) { sets.push(if k < np { alist_param(cal, k) } else { 0 }); }
    let nsets = if cal == 0 { 0 } else { alists[cal].n as i64 };
    for k in np..nsets { sets.push(alist_param(cal, k)); }
    insts[inst_of(cci)].attrs = alist_get(sets);
    for n in np {
        let an = shadow_start + n;
        if vals[cb_arg(cci, an)].ty == T_I8 { gcv_add_call_param_attr(cci, an, AK_ZExt); }
        if track {
            let on = origin_start + n;
            if vals[cb_arg(cci, on)].ty == T_I32 { gcv_add_call_param_attr(cci, on, AK_ZExt); }
        }
    }
    if rt != T_VOID {
        dfs_at(cb);
        let ll = msn_load(T_I8, dfs_label_ret, dl_align(T_I8, true), "");
        let sh = dfs_expand(rt, ll, cb);
        dfs_set_shadow(cci, sh);
        if track {
            dfs_at(cb);
            let ol = msn_load(T_I32, dfs_origin_ret, dl_align(T_I32, true), "");
            dfs_set_origin(cci, ol);
        }
    }
    rauw(cb, cci);
    inst_erase_from_parent(cb);
    return true;
}

fn dfs_visit_lib_atomic_load(cb: i32) {
    dfs_at(cb);
    let size = cb_arg(cb, 0);
    let src = cb_arg(cb, 1);
    let dst = cb_arg(cb, 2);
    let ord = cb_arg(cb, 3);
    let no = msn_extractelement(msn_ordering_table(true), ord, "");
    set_op(cb, 3, no);
    dfs_at(inst_next(cb));
    irb_dl = inst_get_md(cb, 0);
    let n = msn_int_cast(size, dfs_intptr, false, "");
    let a: i32[3] = [dst, src, n];
    msn_call(dfs_mem_shadow_origin_transfer_fn, a[..]);
}
fn dfs_visit_lib_atomic_store(cb: i32) {
    dfs_at(cb);
    let size = cb_arg(cb, 0);
    let src = cb_arg(cb, 1);
    let dst = cb_arg(cb, 2);
    let ord = cb_arg(cb, 3);
    let no = msn_extractelement(msn_ordering_table(false), ord, "");
    set_op(cb, 3, no);
    let n = msn_int_cast(size, dfs_intptr, false, "");
    let a: i32[3] = [dst, src, n];
    msn_call(dfs_mem_shadow_origin_transfer_fn, a[..]);
}
fn dfs_visit_lib_atomic_exchange(cb: i32) {
    dfs_at(cb);
    let size = cb_arg(cb, 0);
    let target = cb_arg(cb, 1);
    let src = cb_arg(cb, 2);
    let dst = cb_arg(cb, 3);
    let n1 = msn_int_cast(size, dfs_intptr, false, "");
    let a: i32[3] = [dst, target, n1];
    msn_call(dfs_mem_shadow_origin_transfer_fn, a[..]);
    let n2 = msn_int_cast(size, dfs_intptr, false, "");
    let b: i32[3] = [target, src, n2];
    msn_call(dfs_mem_shadow_origin_transfer_fn, b[..]);
}
fn dfs_visit_lib_atomic_compare_exchange(cb: i32) {
    let size = cb_arg(cb, 0);
    let target = cb_arg(cb, 1);
    let expected = cb_arg(cb, 2);
    let desired = cb_arg(cb, 3);
    dfs_at(inst_next(cb));
    irb_dl = inst_get_md(cb, 0);
    dfs_set_shadow(cb, dfs_zero_shadow(cb));
    let c8 = msn_int_cast(cb, T_I8, false, "");
    let n = msn_int_cast(size, dfs_intptr, false, "");
    let a: i32[5] = [c8, target, expected, desired, n];
    msn_call(dfs_mem_shadow_origin_cond_exchange_fn, a[..]);
}

fn dfs_visit_call_base(cb: i32) {
    let f = called_function(cb);
    if (f >= 0 && globs[glob_of(f)].intrinsic != 0) || vals[cb_callee(cb)].kind == VK_INLINEASM {
        dfs_visit_inst_operands(cb);
        return;
    }
    if f >= 0 && f == strip_pointer_casts(dfs_vararg_wrapper_fn.f) { return; }
    if f >= 0 && !call_is_nobuiltin(cb) {
        let lf = tli_get_libfunc(f);
        if lf == LF_atomic_load {
            if iop(cb) != OP_CALL { write_stderr("DFSAN -- cannot instrument invoke of libatomic load. Ignoring!\n"); }
            else { dfs_visit_lib_atomic_load(cb); return; }
        } else if lf == LF_atomic_store {
            dfs_visit_lib_atomic_store(cb);
            return;
        }
    }
    if f >= 0 && vals[f].name >= 0 && !ty_fn_vararg(globs[glob_of(f)].vty) {
        if val_name(f) == "__atomic_exchange" { dfs_visit_lib_atomic_exchange(cb); return; }
        if val_name(f) == "__atomic_compare_exchange" { dfs_visit_lib_atomic_compare_exchange(cb); return; }
    }
    let uw = dfs_unwrapped(cb_callee(cb));
    if uw >= 0 && dfs_visit_wrapped_call_base(uw, cb) { return; }

    let ft = insts[inst_of(cb)].ty2;
    var off: i64 = 0;
    for k in ty_fn_nparams(ft) {
        let a = cb_arg(cb, k);
        if dfs_track {
            let ash = dfs_get_shadow(a);
            if k < DFS_NUM_ARG_ORIGINS && !dfs_is_zero_shadow(ash) {
                let o = dfs_get_origin(a);
                dfs_at(cb);
                let p = dfs_arg_origin_tls_ptr(k);
                msn_store(o, p, dl_align(T_I32, true));
            }
        }
        let size = dl_alloc_size(dfs_shadow_ty(ty_fn_param(ft, k)));
        if off + size > DFS_ARG_TLS_SIZE { break; }
        let s = dfs_get_shadow(a);
        dfs_at(cb);
        let p = dfs_arg_tls_ptr(off);
        msn_store(s, p, DFS_SHADOW_TLS_ALIGN);
        off += align_to(size, DFS_SHADOW_TLS_ALIGN);
    }
    if vals[cb].ty == T_VOID { return; }
    var next: i32 = -1;
    if iop(cb) == OP_INVOKE {
        let nd = invoke_normal_dest(cb);
        if single_pred(nd) >= 0 {
            next = block_first(nd);
        } else {
            let nb = cf_split_edge(inst_parent(cb), nd);
            dt_recalculate(dfs_f, DT_DOM);
            next = block_first(nb);
        }
    } else if iop(cb) == OP_CALLBR {
        dfs_fail("the return value of a callbr");
    } else {
        next = inst_next(cb);
    }
    if iop(cb) == OP_CALL && is_musttail(cb) { return; }
    let st = dfs_shadow_ty(vals[cb].ty);
    let size = dl_alloc_size(st);
    if size > DFS_RETVAL_TLS_SIZE {
        dfs_set_shadow(cb, dfs_zero_shadow(cb));
    } else {
        dfs_at(next);
        let li = msn_load(st, dfs_retval_tls_ptr(), DFS_SHADOW_TLS_ALIGN, "_dfsret");
        dfs_mset(dfs_skipmap, dfs_skipkeys, li, 1);
        dfs_set_shadow(cb, li);
        dfs_nonzero.push(li);
    }
    if dfs_track {
        dfs_at(next);
        let li = msn_load(T_I32, dfs_retval_origin_tls, dl_align(T_I32, true), "_dfsret_o");
        dfs_mset(dfs_skipmap, dfs_skipkeys, li, 1);
        dfs_set_origin(cb, li);
    }
    dfs_at(next);
    dfs_add_reaches_function_callbacks(cb, cb);
}
