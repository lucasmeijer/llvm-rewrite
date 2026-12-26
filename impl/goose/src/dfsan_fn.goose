// dfsan_fn: port of llvm/lib/Transforms/Instrumentation/DataFlowSanitizer.cpp, DFSanFunction: the per-function
// maps, getShadow / getOrigin / setShadow / setOrigin, getShadowForTLSArgument, the TLS slots, the shadow and
// origin address computations (getShadowOffset, getShadowAddress, getShadowOriginAddress), expand / collapse of
// aggregate shadows, combineShadows (with CachedShadows and ShadowElements), combineOrigins, loadShadowOrigin
// (loadShadowFast, loadNextOrigin), storePrimitiveShadowOrigin (storeOrigin, paintOrigin, originToIntptr,
// storeZeroPrimitiveShadow) and the conditional / reaches-function callbacks. The visitor is dfsan_visit.goose.
// LLVM's local IRBuilders are the global irb_* state of sroa.goose: every function here that makes its own
// builder saves and restores the caller's (msn_irb_save / msn_irb_restore), so nested builders behave as in LLVM.
// The DominatorTree is recalculated after each CFG change during the visit (LLVM keeps it updated through
// SplitEdge and a DomTreeUpdater) and left stale during the -dfsan-debug-nonzero-labels post-pass, as LLVM does.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import datalayout;
import constfold;
import sroa;
import vt;
import domtree;
import simplifycfg;
import gcov;
import inline_function;
import asan_common;
import asan;
import msan;
import msan_core;
import autoupgrade;
import dfsan;
import dfsan_visit;

// ---------------------------------------------------------------------------------------------
// Per-function state (DFSanFunction)

var dfs_f: i32 = -1;
var dfs_native: bool = false;
var dfs_fz: bool = false;
var dfs_label_ret: i32 = -1;
var dfs_origin_ret: i32 = -1;
var dfs_num_origin_stores: i64 = 0;
var dfs_smap: i32[>..<];        // ValShadowMap
var dfs_skeys: i32[>..<];
var dfs_omap: i32[>..<];        // ValOriginMap
var dfs_okeys: i32[>..<];
var dfs_asmap: i32[>..<];       // AllocaShadowMap
var dfs_aomap: i32[>..<];       // AllocaOriginMap
var dfs_akeys: i32[>..<];
var dfs_ccmap: i32[>..<];       // CachedCollapsedShadows
var dfs_cckeys: i32[>..<];
var dfs_skipmap: i32[>..<];     // SkipInsts
var dfs_skipkeys: i32[>..<];
var dfs_fix_phi: i32[>..<];     // PHIFixups
var dfs_fix_sphi: i32[>..<];
var dfs_fix_ophi: i32[>..<];
var dfs_nonzero: i32[>..<];     // NonZeroChecks
// CachedShadows: (lo, hi) -> (block, shadow), chained from dfs_cs_head[lo]
var dfs_cs_head: i32[>..<];
var dfs_cs_hkeys: i32[>..<];
var dfs_cs_next: i32[>..<];
var dfs_cs_hi: i32[>..<];
var dfs_cs_block: i32[>..<];
var dfs_cs_shadow: i32[>..<];
// ShadowElements: value -> a run of dfs_se_pool
var dfs_semap: i32[>..<];
var dfs_sekeys: i32[>..<];
var dfs_se_at: i32[>..<];
var dfs_se_n: i32[>..<];
var dfs_se_pool: i32[>..<];
var dfs_idx: i32[>..<];          // expandFromPrimitiveShadowRecursive's Indices

fn dfs_mget(m: i32[>..<]&, k: i32) -> i32 { if (k as i64) < m.len { m[k] } else { -1 } }
fn dfs_mset(m: i32[>..<]&, keys: i32[>..<]&, k: i32, v: i32) {
    while m.len <= k as i64 { m.push(-1); }
    if m[k] < 0 { keys.push(k); }
    m[k] = v;
}
fn dfs_mclear(m: i32[>..<]&, keys: i32[>..<]&) {
    for k in keys { if (k as i64) < m.len { m[k] = -1; } }
    keys.clear();
}

fn dfs_function_init(f: i32, native: bool, fz: bool) {
    dfs_f = f;
    dfs_native = native;
    dfs_fz = fz;
    dfs_label_ret = -1;
    dfs_origin_ret = -1;
    dfs_num_origin_stores = 0;
    dfs_mclear(dfs_smap, dfs_skeys);
    dfs_mclear(dfs_omap, dfs_okeys);
    for k in dfs_akeys { if (k as i64) < dfs_asmap.len { dfs_asmap[k] = -1; } if (k as i64) < dfs_aomap.len { dfs_aomap[k] = -1; } }
    dfs_akeys.clear();
    dfs_mclear(dfs_ccmap, dfs_cckeys);
    dfs_mclear(dfs_skipmap, dfs_skipkeys);
    dfs_fix_phi.clear(); dfs_fix_sphi.clear(); dfs_fix_ophi.clear();
    dfs_nonzero.clear();
    dfs_mclear(dfs_cs_head, dfs_cs_hkeys);
    dfs_cs_next.clear(); dfs_cs_hi.clear(); dfs_cs_block.clear(); dfs_cs_shadow.clear();
    dfs_mclear(dfs_semap, dfs_sekeys);
    dfs_se_at.clear(); dfs_se_n.clear(); dfs_se_pool.clear();
    dt_recalculate(f, DT_DOM);
}

// IRBuilder<> IRB(Pos) / IRB(Pos->getParent(), Pos): before Pos, with Pos's debug location
fn dfs_at(pos: i32) {
    irb_set_before(pos);
    irb_set_prefix("");
    irb_prefixed = false;
}

fn dfs_ci(v: i64) -> i32 { c_int(dfs_intptr, v) }
// ConstantInt::get(IntptrTy, uint64_t C): zero-extended above 64 bits; below 64 bits a C that does not fit keeps
// its high bits in a release build (an unparsable constant): fail loudly
fn dfs_cu(v: u64) -> i32 {
    let w = types[dfs_intptr].n as i64;
    if w < 64 && (v >> (w as u64)) != 0 { dfs_fail(str("a shadow mapping constant that does not fit the ", w, "-bit pointer type")); }
    if w > 64 { return c_int_words(dfs_intptr, v, 0); }
    return c_int(dfs_intptr, v as i64);
}

// ---------------------------------------------------------------------------------------------
// TLS slots, getShadow / getOrigin

// getArgTLS: CreatePtrAdd(ArgTLS, ArgOffset, "_dfsarg")
fn dfs_arg_tls_ptr(off: i64) -> i32 { irb_gep(T_I8, dfs_arg_tls, [dfs_ci(off)], 0, "_dfsarg", true) }
// getRetvalTLS: CreatePointerCast(RetvalTLS, ptr, "_dfsret") = RetvalTLS
fn dfs_retval_tls_ptr() -> i32 { msn_pointer_cast(dfs_retval_tls, T_PTR, "_dfsret") }
// getArgOriginTLS: CreateConstInBoundsGEP2_64(ArgOriginTLSTy, ArgOriginTLS, 0, ArgNo, "_dfsarg_o")
fn dfs_arg_origin_tls_ptr(argno: i64) -> i32 {
    let z = c_int(T_I64, 0);
    let a = c_int(T_I64, argno);
    return irb_gep(dfs_arg_origin_tls_ty, dfs_arg_origin_tls, [z, a], GEP_INBOUNDS | GEP_NUSW, "_dfsarg_o", true);
}

fn dfs_get_origin(v: i32) -> i32 {
    let k = vals[v].kind;
    if k != VK_ARG && k != VK_INST { return dfs_zero_origin; }
    let o = dfs_mget(dfs_omap, v);
    if o >= 0 { return o; }
    var r = dfs_zero_origin;
    if k == VK_ARG {
        if dfs_native { return dfs_zero_origin; }
        let argno = args_no[vals[v].sub] as i64;
        if argno < DFS_NUM_ARG_ORIGINS {
            let sv = msn_irb_save();
            dfs_at(block_first(func_entry(dfs_f)));
            let p = dfs_arg_origin_tls_ptr(argno);
            r = msn_load(T_I32, p, dl_align(T_I32, true), "");
            msn_irb_restore(sv);
        }
    }
    dfs_mset(dfs_omap, dfs_okeys, v, r);
    return r;
}
fn dfs_set_origin(i: i32, o: i32) {
    if !dfs_track { return; }
    dfs_mset(dfs_omap, dfs_okeys, i, o);
}

// getShadowForTLSArgument
fn dfs_shadow_for_tls_argument(a: i32) -> i32 {
    var off: i64 = 0;
    for k in func_nargs(dfs_f) {
        let farg = func_arg(dfs_f, k);
        let t = vals[farg].ty;
        if !msn_is_sized(t) {
            if a == farg { break; }
            continue;
        }
        let st = dfs_shadow_ty(t);
        let size = dl_alloc_size(st);
        if a != farg {
            off += align_to(size, DFS_SHADOW_TLS_ALIGN);
            if off > DFS_ARG_TLS_SIZE { break; }
            continue;
        }
        if off + size > DFS_ARG_TLS_SIZE { break; }
        let sv = msn_irb_save();
        dfs_at(block_first(func_entry(dfs_f)));
        let p = dfs_arg_tls_ptr(off);
        let r = msn_load(st, p, DFS_SHADOW_TLS_ALIGN, "");
        msn_irb_restore(sv);
        return r;
    }
    return dfs_zero_shadow(a);
}

fn dfs_get_shadow(v: i32) -> i32 {
    let k = vals[v].kind;
    if k != VK_ARG && k != VK_INST { return dfs_zero_shadow(v); }
    if dfs_fz { return dfs_zero_shadow(v); }
    let s = dfs_mget(dfs_smap, v);
    if s >= 0 { return s; }
    var r: i32 = -1;
    if k == VK_ARG {
        if dfs_native { return dfs_zero_shadow(v); }
        r = dfs_shadow_for_tls_argument(v);
        dfs_mset(dfs_smap, dfs_skeys, v, r);
        dfs_nonzero.push(r);
    } else {
        r = dfs_zero_shadow(v);
        dfs_mset(dfs_smap, dfs_skeys, v, r);
    }
    return r;
}
fn dfs_set_shadow(i: i32, s: i32) { dfs_mset(dfs_smap, dfs_skeys, i, s); }

// ---------------------------------------------------------------------------------------------
// Shadow addresses

// getShadowOffset(Addr, IRB)
fn dfs_shadow_offset(addr: i32) -> i32 {
    var o = msn_pointer_cast(addr, dfs_intptr, "");
    if dfs_and_mask != 0 { o = msn_and(o, dfs_cu(~dfs_and_mask)); }
    if dfs_xor_mask != 0 { o = msn_xor(o, dfs_cu(dfs_xor_mask)); }
    return o;
}
// getShadowOriginAddress(Addr, InstAlignment, Pos): (shadow ptr, origin ptr or -1)
fn dfs_shadow_origin_address(addr: i32, align: i64, pos: i32) -> i32, i32 {
    let sv = msn_irb_save();
    dfs_at(pos);
    let so = dfs_shadow_offset(addr);
    var sl = so;
    if dfs_shadow_base != 0 { sl = irb_binop(OP_ADD, sl, dfs_cu(dfs_shadow_base), "", false); }
    let sp = msn_cast(OP_INTTOPTR, sl, T_PTR, "");
    var opp: i32 = -1;
    if dfs_track {
        var ol = so;
        if dfs_origin_base != 0 { ol = irb_binop(OP_ADD, ol, dfs_cu(dfs_origin_base), "", false); }
        if align < DFS_MIN_ORIGIN_ALIGN {
            let mask = (DFS_MIN_ORIGIN_ALIGN - 1) as u64;
            ol = msn_and(ol, dfs_cu(~mask));
        }
        opp = msn_cast(OP_INTTOPTR, ol, T_PTR, "");
    }
    msn_irb_restore(sv);
    return sp, opp;
}
// getShadowAddress(Addr, Pos)
fn dfs_shadow_address(addr: i32, pos: i32) -> i32 {
    let sv = msn_irb_save();
    dfs_at(pos);
    var sa = dfs_shadow_offset(addr);
    if dfs_shadow_base != 0 { sa = irb_binop(OP_ADD, sa, dfs_cu(dfs_shadow_base), "", false); }
    dfs_at(pos);
    let r = msn_cast(OP_INTTOPTR, sa, T_PTR, "");
    msn_irb_restore(sv);
    return r;
}

// ---------------------------------------------------------------------------------------------
// Aggregate shadows

recursive fn dfs_expand_rec(shadow0: i32, sub: i32, ps: i32) -> i32 {
    var shadow = shadow0;
    let k = types[sub].kind;
    if k == TK_ARRAY {
        for i in types[sub].cnt {
            dfs_idx.push(i as i32);
            shadow = dfs_expand_rec(shadow, types[sub].a, ps);
            dfs_idx.pop();
        }
        return shadow;
    }
    if k == TK_STRUCT {
        for i in types[sub].cnt {
            dfs_idx.push(i as i32);
            shadow = dfs_expand_rec(shadow, ty_field(sub, i), ps);
            dfs_idx.pop();
        }
        return shadow;
    }
    return msn_insertvalue(shadow, ps, dfs_idx[..]);
}

// expandFromPrimitiveShadow(T, PrimitiveShadow, Pos)
fn dfs_expand(t: i32, ps: i32, pos: i32) -> i32 {
    let st = dfs_shadow_ty(t);
    if !ty_is_aggregate(st) { return ps; }
    if dfs_is_zero_shadow(ps) { return dfs_zero_shadow_ty(st); }
    let sv = msn_irb_save();
    dfs_at(pos);
    dfs_idx.clear();
    let sh = dfs_expand_rec(c_undef(st), st, ps);
    msn_irb_restore(sv);
    dfs_mset(dfs_ccmap, dfs_cckeys, sh, ps);
    return sh;
}

// collapseToPrimitiveShadow(Shadow, IRB) (collapseAggregateShadow)
recursive fn dfs_collapse_irb(sh: i32) -> i32 {
    let t = vals[sh].ty;
    if !ty_is_aggregate(t) { return sh; }
    let n = types[t].cnt;
    if n == 0 { return dfs_zero_shadow_c; }
    let i0: i32[1] = [0];
    let first = msn_extractvalue(sh, i0[..]);
    var agg = dfs_collapse_irb(first);
    for i in 1..n {
        let ii: i32[1] = [i as i32];
        let item = msn_extractvalue(sh, ii[..]);
        let inner = dfs_collapse_irb(item);
        agg = msn_or(agg, inner);
    }
    return agg;
}

// collapseToPrimitiveShadow(Shadow, Pos)
fn dfs_collapse_at(sh: i32, pos: i32) -> i32 {
    if !ty_is_aggregate(vals[sh].ty) { return sh; }
    let cs = dfs_mget(dfs_ccmap, sh);
    if cs >= 0 && dt_value_dominates_inst(cs, pos) { return cs; }
    let sv = msn_irb_save();
    dfs_at(pos);
    let ps = dfs_collapse_irb(sh);
    msn_irb_restore(sv);
    dfs_mset(dfs_ccmap, dfs_cckeys, sh, ps);
    return ps;
}

// ---------------------------------------------------------------------------------------------
// combineShadows / combineOrigins

fn dfs_se_contains(run: i32, v: i32) -> bool {
    let at = dfs_se_at[run] as i64;
    for k in dfs_se_n[run] as i64 { if dfs_se_pool[at + k] == v { return true; } }
    return false;
}
// llvm::includes(A, B): every element of B is in A
fn dfs_se_includes(a: i32, b: i32) -> bool {
    let at = dfs_se_at[b] as i64;
    for k in dfs_se_n[b] as i64 { if !dfs_se_contains(a, dfs_se_pool[at + k]) { return false; } }
    return true;
}

fn dfs_combine_shadows_then_convert(t: i32, v1: i32, v2: i32, pos: i32) -> i32 {
    let pv = dfs_combine_shadows(v1, v2, pos);
    return dfs_expand(t, pv, pos);
}

// combineShadows(V1, V2, Pos)
fn dfs_combine_shadows(v1: i32, v2: i32, pos: i32) -> i32 {
    if dfs_is_zero_shadow(v1) { return dfs_collapse_at(v2, pos); }
    if dfs_is_zero_shadow(v2) { return dfs_collapse_at(v1, pos); }
    if v1 == v2 { return dfs_collapse_at(v1, pos); }
    let e1 = dfs_mget(dfs_semap, v1);
    let e2 = dfs_mget(dfs_semap, v2);
    if e1 >= 0 && e2 >= 0 {
        if dfs_se_includes(e1, e2) { return dfs_collapse_at(v1, pos); }
        if dfs_se_includes(e2, e1) { return dfs_collapse_at(v2, pos); }
    } else if e1 >= 0 {
        if dfs_se_contains(e1, v2) { return dfs_collapse_at(v1, pos); }
    } else if e2 >= 0 {
        if dfs_se_contains(e2, v1) { return dfs_collapse_at(v2, pos); }
    }
    let lo = if v1 < v2 { v1 } else { v2 };
    let hi = if v1 < v2 { v2 } else { v1 };
    var ci = dfs_mget(dfs_cs_head, lo);
    while ci >= 0 && dfs_cs_hi[ci] != hi { ci = dfs_cs_next[ci]; }
    if ci >= 0 && dfs_cs_block[ci] >= 0 && dt_dominates_block(DT_DOM, dfs_cs_block[ci], inst_parent(pos)) { return dfs_cs_shadow[ci]; }
    let pv1 = dfs_collapse_at(v1, pos);
    let pv2 = dfs_collapse_at(v2, pos);
    let sv = msn_irb_save();
    dfs_at(pos);
    let sh = msn_or(pv1, pv2);
    msn_irb_restore(sv);
    if ci < 0 {
        ci = dfs_cs_hi.len as i32;
        dfs_cs_hi.push(hi);
        dfs_cs_next.push(dfs_mget(dfs_cs_head, lo));
        dfs_cs_block.push(-1);
        dfs_cs_shadow.push(-1);
        dfs_mset(dfs_cs_head, dfs_cs_hkeys, lo, ci);
    }
    dfs_cs_block[ci] = inst_parent(pos);
    dfs_cs_shadow[ci] = sh;
    // UnionElems
    let at = dfs_se_pool.len as i32;
    if e1 >= 0 {
        let a1 = dfs_se_at[e1] as i64;
        for k in dfs_se_n[e1] as i64 { dfs_se_pool.push(dfs_se_pool[a1 + k]); }
    } else { dfs_se_pool.push(v1); }
    if e2 >= 0 {
        let a2 = dfs_se_at[e2] as i64;
        for k in dfs_se_n[e2] as i64 {
            let x = dfs_se_pool[a2 + k];
            var dup = false;
            for j in (at as i64)..dfs_se_pool.len { if dfs_se_pool[j] == x { dup = true; } }
            if !dup { dfs_se_pool.push(x); }
        }
    } else {
        var dup = false;
        for j in (at as i64)..dfs_se_pool.len { if dfs_se_pool[j] == v2 { dup = true; } }
        if !dup { dfs_se_pool.push(v2); }
    }
    let run = dfs_se_at.len as i32;
    dfs_se_at.push(at);
    dfs_se_n.push((dfs_se_pool.len as i32) - at);
    dfs_mset(dfs_semap, dfs_sekeys, sh, run);
    return sh;
}

// combineOperandShadows(Inst)
fn dfs_combine_operand_shadows(i: i32) -> i32 {
    let n = nops(i);
    if n == 0 { return dfs_zero_shadow(i); }
    var sh = dfs_get_shadow(op(i, 0));
    for k in 1..n {
        let o = dfs_get_shadow(op(i, k));
        sh = dfs_combine_shadows(sh, o, i);
    }
    return dfs_expand(vals[i].ty, sh, i);
}

// combineOrigins(Shadows, Origins, Pos, Zero); zero = -1: ZeroPrimitiveShadow
fn dfs_combine_origins(shadows: const i32[:], origins: const i32[:], pos: i32, zero0: i32) -> i32 {
    if origins.len == 0 { return dfs_zero_origin; }
    var origin: i32 = -1;
    let zero = if zero0 < 0 { dfs_zero_shadow_c } else { zero0 };
    for k in origins.len {
        let oo = origins[k];
        if is_constant(oo) && is_null_value(oo) { continue; }
        if origin < 0 { origin = oo; continue; }
        let ps = dfs_collapse_at(shadows[k], pos);
        let sv = msn_irb_save();
        dfs_at(pos);
        let cond = msn_icmp(MSN_NE, ps, zero, "");
        origin = msn_select(cond, oo, origin, "");
        msn_irb_restore(sv);
    }
    return if origin >= 0 { origin } else { dfs_zero_origin };
}

// combineOperandOrigins(Inst)
fn dfs_combine_operand_origins(i: i32) -> i32 {
    var shs: i32[>..<] = [];
    var ors: i32[>..<] = [];
    for k in nops(i) {
        let o = op(i, k);
        let s = dfs_get_shadow(o);
        shs.push(s);
        let g = dfs_get_origin(o);
        ors.push(g);
    }
    return dfs_combine_origins(shs, ors, i, -1);
}

fn dfs_shadow_align(a: i64) -> i64 { if dfs_cl_preserve_alignment { a } else { 1 } }
fn dfs_origin_align(a: i64) -> i64 { if a > DFS_MIN_ORIGIN_ALIGN { a } else { DFS_MIN_ORIGIN_ALIGN } }

// isLookupTableConstant(P)
fn dfs_is_lookup_table_constant(p: i32) -> bool {
    let gv = strip_pointer_casts(p);
    if vals[gv].kind == VK_GVAR && globs[glob_of(gv)].is_const != 0 && vals[gv].name >= 0 {
        for t in dfs_lookup_tables { if t == vals[gv].name { return true; } }
    }
    return false;
}

// useCallbackLoadLabelAndOrigin(Size, InstAlignment)
fn dfs_use_callback_load_label_and_origin(size: i64, align: i64) -> bool {
    if dfs_cl_track_origins == 2 { return true; }
    if size <= 2 { return false; }
    return align < DFS_MIN_ORIGIN_ALIGN || !dfs_has_load_size_for_fast_path(size);
}

// ---------------------------------------------------------------------------------------------
// Loads

// loadNextOrigin(Pos, OriginAlign, &OriginAddr): (the load, the new address)
fn dfs_load_next_origin(pos: i32, oalign: i64, oaddr: i32) -> i32, i32 {
    let sv = msn_irb_save();
    dfs_at(pos);
    let na = irb_gep(T_I32, oaddr, [dfs_ci(1)], 0, "", false);
    let l = msn_load(T_I32, na, oalign, "");
    msn_irb_restore(sv);
    return l, na;
}

// loadShadowFast
fn dfs_load_shadow_fast(saddr0: i32, oaddr0: i32, size: i64, salign: i64, oalign: i64, first_origin: i32, pos: i32) -> i32, i32 {
    let track = dfs_track;
    var saddr = saddr0;
    var oaddr = oaddr0;
    var shs: i32[>..<] = [];
    var ors: i32[>..<] = [];
    let wty = if size == 4 { T_I32 } else { T_I64 };
    let wbits = types[wty].n as i64;
    let bpw = wbits / 8;
    dfs_at(pos);
    var comb = msn_load(wty, saddr, salign, "");
    if track {
        if bpw > 4 {
            if dl_big_endian { dfs_fail("origin tracking on a big-endian target"); }
            let lo = msn_binop(OP_SHL, comb, c_int(wty, wbits / 2), "");
            shs.push(comb);
            let no, na = dfs_load_next_origin(pos, oalign, oaddr);
            oaddr = na;
            ors.push(no);
            shs.push(lo);
            ors.push(first_origin);
        } else { shs.push(comb); ors.push(first_origin); }
    }
    var ofs = bpw;
    while ofs < size {
        dfs_at(pos);
        saddr = irb_gep(wty, saddr, [dfs_ci(1)], 0, "", false);
        let nw = msn_load(wty, saddr, salign, "");
        comb = msn_or(comb, nw);
        if track {
            let no, na = dfs_load_next_origin(pos, oalign, oaddr);
            oaddr = na;
            dfs_at(pos);
            if bpw > 4 {
                let lo = msn_binop(OP_SHL, nw, c_int(wty, wbits / 2), "");
                shs.push(nw);
                let no2, na2 = dfs_load_next_origin(pos, oalign, oaddr);
                oaddr = na2;
                ors.push(no2);
                shs.push(lo);
                ors.push(no);
            } else { shs.push(nw); ors.push(no); }
        }
        ofs += bpw;
    }
    dfs_at(pos);
    var w = wbits / 2;
    while w >= 8 {
        let shr = msn_binop(OP_LSHR, comb, c_int(wty, w), "");
        comb = msn_or(comb, shr);
        w = w / 2;
    }
    let res = msn_trunc(comb, T_I8);
    var o = dfs_zero_origin;
    if track { o = dfs_combine_origins(shs, ors, pos, c_int(T_I64, 0)); }
    return res, o;
}

fn dfs_is_alloca(v: i32) -> bool { is_inst(v) && iop(v) == OP_ALLOCA }

// loadShadowOriginSansLoadTracking(Addr, Size, InstAlignment, Pos)
fn dfs_load_shadow_origin_sans(addr: i32, size: i64, align: i64, pos: i32) -> i32, i32 {
    let track = dfs_track;
    if dfs_is_alloca(addr) {
        let sa = dfs_mget(dfs_asmap, addr);
        if sa >= 0 {
            dfs_at(pos);
            let sl = msn_load(T_I8, sa, dl_align(T_I8, true), "");
            var o: i32 = -1;
            if track { o = msn_load(T_I32, dfs_mget(dfs_aomap, addr), dl_align(T_I32, true), ""); }
            return sl, o;
        }
    }
    var objs: i32[>..<] = [];
    get_underlying_objects(addr, objs);
    var all_const = true;
    for obj in objs {
        let k = vals[obj].kind;
        if k == VK_FUNC || k == VK_BLOCKADDR { continue; }
        if k == VK_GVAR && globs[glob_of(obj)].is_const != 0 { continue; }
        all_const = false;
        break;
    }
    let zo = if track { dfs_zero_origin } else { -1 };
    if all_const { return dfs_zero_shadow_c, zo; }
    if size == 0 { return dfs_zero_shadow_c, zo; }
    if track && dfs_use_callback_load_label_and_origin(size, align) {
        dfs_at(pos);
        let a: i32[2] = [addr, dfs_ci(size)];
        let call = msn_call(dfs_load_label_and_origin_fn, a[..]);
        dfs_add_ret_attr(call, AK_ZExt);
        let sh = msn_trunc(msn_binop(OP_LSHR, call, c_int(T_I64, 32), ""), T_I8);
        let o = msn_trunc(call, T_I32);
        return sh, o;
    }
    let saddr, oaddr = dfs_shadow_origin_address(addr, align, pos);
    let salign = dfs_shadow_align(align);
    let oalign = dfs_origin_align(align);
    var origin: i32 = -1;
    if track { dfs_at(pos); origin = msn_load(T_I32, oaddr, oalign, ""); }
    if size == 1 {
        let li = create_inst(OP_LOAD, T_I8, [saddr]);
        sr_set_inst_align(li, salign);
        inst_insert_before(li, pos);
        return li, origin;
    }
    if size == 2 {
        dfs_at(pos);
        let sa1 = irb_gep(T_I8, saddr, [dfs_ci(1)], 0, "", false);
        let l0 = msn_load(T_I8, saddr, salign, "");
        let l1 = msn_load(T_I8, sa1, salign, "");
        return dfs_combine_shadows(l0, l1, pos), origin;
    }
    if dfs_has_load_size_for_fast_path(size) {
        let fs, fo = dfs_load_shadow_fast(saddr, oaddr, size, salign, oalign, origin, pos);
        return fs, fo;
    }
    dfs_at(pos);
    let a2: i32[2] = [saddr, dfs_ci(size)];
    let fc = msn_call(dfs_union_load_fn, a2[..]);
    dfs_add_ret_attr(fc, AK_ZExt);
    return fc, origin;
}

// loadShadowOrigin
fn dfs_load_shadow_origin(addr: i32, size: i64, align: i64, pos: i32) -> i32, i32 {
    let ps, o0 = dfs_load_shadow_origin_sans(addr, size, align, pos);
    var o = o0;
    if dfs_track && dfs_cl_track_origins == 2 {
        if !(is_constant(ps) && is_null_value(ps)) {
            dfs_at(pos);
            let a: i32[2] = [ps, o];
            o = msn_call(dfs_chain_origin_if_tainted_fn, a[..]);
        }
    }
    return ps, o;
}

// CallBase::addRetAttr(Kind)
fn dfs_add_ret_attr(c: i32, kind: i64) {
    let i = inst_of(c);
    let l = insts[i].attrs;
    var xs: i32[>..<] = [];
    xs.push(alist_fn(l));
    xs.push(aset_with(alist_ret(l), attr_enum(kind)));
    let n = if l == 0 { 0 } else { alists[l].n as i64 - 2 };
    for j in n { xs.push(alist_param(l, j)); }
    insts[i].attrs = alist_get(xs);
}

// ---------------------------------------------------------------------------------------------
// Stores

// updateOrigin(V, IRB) at the current builder
fn dfs_update_origin(v: i32) -> i32 {
    if !dfs_track { return v; }
    let a: i32[1] = [v];
    return msn_call(dfs_chain_origin_fn, a[..]);
}

// originToIntptr(IRB, Origin)
fn dfs_origin_to_intptr(o0: i32) -> i32 {
    let isz = dl_store_size(dfs_intptr);
    if isz == DFS_ORIGIN_BYTES { return o0; }
    let o = msn_int_cast(o0, dfs_intptr, false, "");
    return msn_or(o, msn_binop(OP_SHL, o, dfs_ci(DFS_ORIGIN_BYTES * 8), ""));
}

// paintOrigin(IRB, Origin, StoreOriginAddr, StoreOriginSize, Alignment) at the current builder
fn dfs_paint_origin(origin: i32, soa: i32, size: i64, alignment: i64) {
    let ialign = dl_align(dfs_intptr, true);
    let isz = dl_store_size(dfs_intptr);
    var ofs: i64 = 0;
    var cur = alignment;
    if alignment >= ialign && isz > DFS_ORIGIN_BYTES {
        let io = dfs_origin_to_intptr(origin);
        let ip = msn_pointer_cast(soa, T_PTR, "");
        for k in size / isz {
            let p = if k != 0 { msn_const_gep1_32(dfs_intptr, ip, k) } else { ip };
            msn_store(io, p, cur);
            ofs += isz / DFS_ORIGIN_BYTES;
            cur = ialign;
        }
    }
    var k = ofs;
    while k < (size + DFS_ORIGIN_BYTES - 1) / DFS_ORIGIN_BYTES {
        let g = if k != 0 { msn_const_gep1_32(T_I32, soa, k) } else { soa };
        msn_store(origin, g, cur);
        cur = DFS_MIN_ORIGIN_ALIGN;
        k++;
    }
}

// storeOrigin(Pos, Addr, Size, Shadow, Origin, StoreOriginAddr, InstAlignment)
fn dfs_store_origin(pos: i32, addr: i32, size: i64, sh: i32, origin: i32, soa: i32, align: i64) {
    let oal = dfs_origin_align(align);
    let col = dfs_collapse_at(sh, pos);
    dfs_at(pos);
    if is_constant(col) {
        if !is_null_value(col) { let u = dfs_update_origin(origin); dfs_paint_origin(u, soa, size, oal); }
        return;
    }
    if dfs_cl_call_threshold >= 0 && dfs_num_origin_stores >= dfs_cl_call_threshold {
        let a: i32[4] = [col, addr, dfs_ci(size), origin];
        msn_call(dfs_maybe_store_origin_fn, a[..]);
    } else {
        let cmp = msn_icmp(MSN_NE, col, c_int(vals[col].ty, 0), "_dfscmp");
        let term = split_block_and_insert_if_then(cmp, pos, false, dfs_origin_store_weights);
        dt_recalculate(dfs_f, DT_DOM);
        dfs_at(term);
        let u = dfs_update_origin(origin);
        dfs_paint_origin(u, soa, size, oal);
        dfs_num_origin_stores++;
    }
}

// storeZeroPrimitiveShadow(Addr, Size, ShadowAlign, Pos)
fn dfs_store_zero_primitive_shadow(addr: i32, size: i64, salign: i64, pos: i32) {
    let z = c_int(ty_int(size * 8), 0);
    let sa = dfs_shadow_address(addr, pos);
    dfs_at(pos);
    msn_store(z, sa, salign);
}

// storePrimitiveShadowOrigin(Addr, Size, InstAlignment, PrimitiveShadow, Origin, Pos)
fn dfs_store_primitive_shadow_origin(addr: i32, size: i64, align: i64, ps: i32, origin: i32, pos: i32) {
    let track = dfs_track && origin >= 0;
    if dfs_is_alloca(addr) {
        let sa = dfs_mget(dfs_asmap, addr);
        if sa >= 0 {
            dfs_at(pos);
            msn_store(ps, sa, dl_align(vals[ps].ty, true));
            if track && !dfs_is_zero_shadow(ps) {
                msn_store(origin, dfs_mget(dfs_aomap, addr), dl_align(vals[origin].ty, true));
            }
            return;
        }
    }
    let salign = dfs_shadow_align(align);
    if dfs_is_zero_shadow(ps) {
        dfs_store_zero_primitive_shadow(addr, size, salign, pos);
        return;
    }
    let saddr, oaddr = dfs_shadow_origin_address(addr, align, pos);
    dfs_at(pos);
    var offset: i64 = 0;
    var left = size;
    if left >= 8 {
        let vty = ty_vector(T_I8, 8, false);
        var vec = c_poison(vty);
        for k in 8 { vec = msn_insertelement(vec, ps, c_int(T_I32, k), ""); }
        loop {
            let cur = msn_const_gep1_32(vty, saddr, offset);
            msn_store(vec, cur, salign);
            left -= 8;
            offset++;
            if left < 8 { break; }
        }
        offset = offset * 8;
    }
    while left > 0 {
        let cur = msn_const_gep1_32(T_I8, saddr, offset);
        msn_store(ps, cur, salign);
        left--;
        offset++;
    }
    if track { dfs_store_origin(pos, addr, size, ps, origin, oaddr, align); }
}

// ---------------------------------------------------------------------------------------------
// Callbacks

// addConditionalCallbacksIfEnabled(I, Condition)
fn dfs_add_conditional_callbacks(i: i32, cond: i32) {
    if !dfs_cl_conditional_callbacks { return; }
    let csh = dfs_get_shadow(cond);
    var ci: i32 = -1;
    if dfs_track {
        let co = dfs_get_origin(cond);
        dfs_at(i);
        let a: i32[2] = [csh, co];
        ci = msn_call(dfs_conditional_callback_origin_fn, a[..]);
    } else {
        dfs_at(i);
        let a: i32[1] = [csh];
        ci = msn_call(dfs_conditional_callback_fn, a[..]);
    }
    gcv_add_call_param_attr(ci, 0, AK_ZExt);
}

// addReachesFunctionCallbacksIfEnabled(IRB, I, Data): the builder is the current irb state
fn dfs_add_reaches_function_callbacks(i: i32, data: i32) {
    if !dfs_cl_reaches_callbacks { return; }
    let sv = msn_irb_save();
    let dbg = inst_get_md(i, 0);
    let dsh0 = dfs_get_shadow(data);
    msn_irb_restore(sv);
    let dsh = dfs_collapse_irb(dsh0);
    var line: i32 = -1;
    var path: i32 = -1;
    if dbg < 0 {
        line = c_int(T_I32, 0);
        let sf = modules[dfs_m].source_filename;
        path = dfs_global_string(if sf >= 0 { sbytes(sf) } else { "" });
    } else {
        line = c_int(T_I32, dil_line(dbg));
        path = dfs_global_string(gcv_scope_filename(dil_scope(dbg)));
    }
    let fname = dfs_global_string(val_name(inst_func(i)));
    var cb: i32 = -1;
    if dfs_track {
        let o = dfs_get_origin(data);
        msn_irb_restore(sv);
        let a: i32[5] = [dsh, o, path, line, fname];
        cb = msn_call(dfs_reaches_callback_origin_fn, a[..]);
    } else {
        let a: i32[4] = [dsh, path, line, fname];
        cb = msn_call(dfs_reaches_callback_fn, a[..]);
    }
    gcv_add_call_param_attr(cb, 0, AK_ZExt);
    inst_set_md(cb, 0, dbg);
}
