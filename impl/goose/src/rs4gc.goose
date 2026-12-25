// RewriteStatepointsForGC (rewrite-statepoints-for-gc): port of llvm/lib/Transforms/Scalar/RewriteStatepointsForGC.cpp
// (runOnFunction with the CFG normalizations, inlineGetBaseAndOffset, insertParsePoints: the liveness analysis
// computeLiveInValues / findLiveSetAtInst, findBaseDefiningValue and the findBasePointer fixpoint over BDVStates,
// the rematerialization of derived pointers (at uses and after statepoints), makeStatepointExplicit with gc.result
// and gc.relocate, relocationViaAlloca + PromoteMemToReg, stripNonValidData), with the GCStrategy queries of
// llvm/lib/IR/BuiltinGCs.cpp (statepoint-example, coreclr), parseStatepointDirectivesFromAttrs
// (llvm/lib/IR/Statepoint.cpp), callsGCLeafFunction (llvm/lib/Transforms/Utils/Local.cpp) and the IRBuilder
// statepoint helpers (CreateGCStatepointCall / Invoke, CreateGCResult; llvm/lib/IR/IRBuilder.cpp).
//
// MapVector / SetVector are insertion-ordered lists here (with an HMap index where lookups are frequent). The one
// pointer-keyed DenseMap LLVM iterates (relocationViaAlloca's AllocaMap) only decides where promoted loads and
// stores go, which PromoteMemToReg removes again.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import cfgutil;
import flags;
import scev;
import tli;
import tti;
import tti_x86;
import mem2reg;
import loopsimplify;
import autoupgrade;
import intrinsics;
import inline_function;
import datalayout;
import domtree;
import ipo_args;

fn rs_np(what: const u8[:]) { fatal(str("rewrite-statepoints-for-gc: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// GCStrategy

fn rs_gc_name(f: i32) -> const u8[:] { let g = globs[glob_of(f)].gc; if g < 0 { "" } else { sbytes(g) } }
// shouldRewriteStatepointsIn(F): useRS4GC of the function's GC strategy
fn rs_should_rewrite(f: i32) -> bool {
    if globs[glob_of(f)].gc < 0 { return false; }
    let n = rs_gc_name(f);
    if n == "statepoint-example" || n == "coreclr" { return true; }
    if n == "erlang" || n == "ocaml" || n == "shadow-stack" { return false; }
    fatal(str("unsupported GC: ", n));
    return false;
}
// isGCPointerType / isHandledGCPointerType (both RS4GC strategies: addrspace(1))
fn rs_is_gc_ptr_ty(t: i32) -> bool { types[t].kind == TK_PTR && types[t].n == 1 }
fn rs_is_handled_ty(t: i32) -> bool {
    if rs_is_gc_ptr_ty(t) { return true; }
    if ty_is_vector(t) && rs_is_gc_ptr_ty(ty_elem(t)) { return true; }
    return false;
}

// ---------------------------------------------------------------------------------------------
// Value lists (SetVector<Value *>) in a pool: list id l is rsv_items[rsv_off[l] .. rsv_off[l] + rsv_n[l]]

var rsv_off: i64[>..<];
var rsv_n: i64[>..<];
var rsv_items: i32[>..<];
fn rsv_reset() { rsv_off.clear(); rsv_n.clear(); rsv_items.clear(); rsv_off.push(0); rsv_n.push(0); }
fn rsv_build(xs: const i32[:]) -> i32 {
    rsv_off.push(rsv_items.len);
    rsv_n.push(xs.len);
    for x in xs { rsv_items.push(x); }
    return (rsv_off.len - 1) as i32;
}
fn rsv_load(l: i32, out_xs: i32[>..<]&) { out_xs.clear(); for k in rsv_n[l] { out_xs.push(rsv_items[rsv_off[l] + k]); } }
fn rsv_size(l: i32) -> i64 { rsv_n[l] }
fn lst_has(xs: const i32[:], v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }
fn lst_insert(xs: i32[>..<]&, v: i32) { if !lst_has(xs, v) { xs.push(v); } }
// SetVector::remove: keeps the order of the others
fn lst_remove(xs: i32[>..<]&, v: i32) {
    var k: i64 = 0;
    while k < xs.len {
        if xs[k] == v {
            var j = k;
            while j + 1 < xs.len { xs[j] = xs[j + 1]; j++; }
            xs.pop();
            return;
        }
        k++;
    }
}
fn lst_union(xs: i32[>..<]&, l: i32) { for k in rsv_n[l] { lst_insert(xs, rsv_items[rsv_off[l] + k]); } }
fn lst_subtract(xs: i32[>..<]&, l: i32) { for k in rsv_n[l] { lst_remove(xs, rsv_items[rsv_off[l] + k]); } }

// ---------------------------------------------------------------------------------------------
// Liveness (computeLiveInValues, computeLiveOutSeed, computeKillSet, findLiveSetAtInst)

var lv_bbidx = hm_new();     // block -> index
var lv_kill: i32[>..<];
var lv_set: i32[>..<];
var lv_in: i32[>..<];
var lv_out: i32[>..<];

fn lv_idx(bb: i32) -> i64 { hm_get(lv_bbidx, bb as u64, -1) }

// computeLiveInValues(Begin, End, LiveTmp): the instructions from `last` back to `first` (inclusive)
fn lv_scan_back(last: i32, first: i32, live: i32[>..<]&) {
    var i = last;
    while i >= 0 {
        lst_remove(live, i);
        if iop(i) != OP_PHI {
            for k in nops(i) {
                let v = op(i, k);
                if v < 0 { continue; }
                if rs_is_handled_ty(vals[v].ty) && !is_constant(v) { lst_insert(live, v); }
            }
        }
        if i == first { break; }
        i = inst_prev(i);
    }
}
fn lv_compute(fv: i32) {
    hm_clear(lv_bbidx);
    lv_kill.clear(); lv_set.clear(); lv_in.clear(); lv_out.clear();
    var wl: i32[>..<] = [];
    var tmp: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        hm_put(lv_bbidx, bb as u64, lv_kill.len);
        // computeKillSet
        tmp.clear();
        var i = block_first(bb);
        while i >= 0 { if rs_is_handled_ty(vals[i].ty) { lst_insert(tmp, i); } i = inst_next(i); }
        let kill = rsv_build(tmp);
        lv_kill.push(kill);
        tmp.clear();
        if block_last(bb) >= 0 { lv_scan_back(block_last(bb), block_first(bb), tmp); }
        let set = rsv_build(tmp);
        lv_set.push(set);
        // computeLiveOutSeed
        var out_l: i32[>..<] = [];
        let t = block_terminator(bb);
        if t >= 0 {
            for s in term_nsucc(t) {
                let succ = term_succ(t, s);
                var p = block_first(succ);
                while p >= 0 && iop(p) == OP_PHI {
                    let v = op(p, phi_block_index(p, bb));
                    if rs_is_handled_ty(vals[v].ty) && !is_constant(v) { lst_insert(out_l, v); }
                    p = inst_next(p);
                }
            }
        }
        lv_out.push(rsv_build(out_l));
        lst_union(tmp, lv_out[lv_out.len - 1]);
        lst_subtract(tmp, kill);
        lv_in.push(rsv_build(tmp));
        if tmp.len > 0 { each_pred(bb) { p => lst_insert(wl, p); }; }
        bb = block_next(bb);
    }
    while wl.len > 0 {
        let b = wl.pop();
        let bi = lv_idx(b);
        var out_l: i32[>..<] = [];
        rsv_load(lv_out[bi], out_l);
        let old = out_l.len;
        let t = block_terminator(b);
        if t >= 0 { for s in term_nsucc(t) { lst_union(out_l, lv_in[lv_idx(term_succ(t, s))]); } }
        if old == out_l.len { continue; }
        lv_out[bi] = rsv_build(out_l);
        var lt: i32[>..<] = [];
        for x in out_l { lt.push(x); }
        lst_union(lt, lv_set[bi]);
        lst_subtract(lt, lv_kill[bi]);
        if rsv_size(lv_in[bi]) != lt.len {
            lv_in[bi] = rsv_build(lt);
            each_pred(b) { p => lst_insert(wl, p); };
        }
    }
}
// findLiveSetAtInst
fn lv_live_at(i: i32, out_l: i32[>..<]&) {
    let bb = inst_parent(i);
    rsv_load(lv_out[lv_idx(bb)], out_l);
    lv_scan_back(block_last(bb), i, out_l);
    lst_remove(out_l, i);
}

// ---------------------------------------------------------------------------------------------
// Base pointers

var dv_cache = hm_new();     // DefiningValueMapTy
var kb_map = hm_new();       // IsKnownBaseMapTy: value -> 0 / 1

fn dv_get(v: i32) -> i32 { hm_get(dv_cache, v as u64, -1) as i32 }
fn dv_set(v: i32, b: i32) { hm_put(dv_cache, v as u64, b as i64); }
fn kb_set(v: i32, b: bool) { hm_put(kb_map, v as u64, if b { 1 } else { 0 }); }
fn kb_is(v: i32) -> bool {
    let j = hm_find(kb_map, v as u64);
    if j < 0 { fatal("internal: rewrite-statepoints-for-gc: value not present in the known-bases map"); }
    return kb_map.slots[j].val != 0;
}
fn rs_both_vector_or_scalar(a: i32, b: i32) -> bool { ty_is_vector(vals[a].ty) == ty_is_vector(vals[b].ty) }
fn rs_set_self(i: i32, known: bool) -> i32 { dv_set(i, i); kb_set(i, known); return i; }

// findBaseDefiningValueOfVector
recursive fn rs_bdv_vector(i: i32) -> i32 {
    let c = dv_get(i);
    if c >= 0 { return c; }
    if is_arg(i) { return rs_set_self(i, true); }
    if is_constant(i) {
        // ConstantAggregateZero::get (not the vector ConstantPointerNull a `splat (ptr null)` is)
        let z = c_simple(VK_AGGZERO, vals[i].ty);
        dv_set(i, z);
        kb_set(z, true);
        return z;
    }
    let o = iop(i);
    if o == OP_LOAD { return rs_set_self(i, true); }
    if o == OP_INSERTELEMENT || o == OP_SHUFFLEVECTOR { return rs_set_self(i, false); }
    if o == OP_GEP || o == OP_FREEZE || o == OP_BITCAST {
        let b = rs_bdv(op(i, 0));
        dv_set(i, b);
        return b;
    }
    if o == OP_CALL || o == OP_INVOKE { return rs_set_self(i, true); }
    if o != OP_SELECT && o != OP_PHI { rs_np("a vector instruction without a base"); }
    return rs_set_self(i, false);
}
// findBaseDefiningValue
recursive fn rs_bdv(i: i32) -> i32 {
    let c = dv_get(i);
    if c >= 0 { return c; }
    if ty_is_vector(vals[i].ty) { return rs_bdv_vector(i); }
    if is_arg(i) { return rs_set_self(i, true); }
    if is_constant(i) {
        let z = c_null(vals[i].ty);
        dv_set(i, z);
        kb_set(z, true);
        return z;
    }
    let o = iop(i);
    if o == OP_INTTOPTR { return rs_set_self(i, true); }
    if o == OP_BITCAST || o == OP_ADDRSPACECAST || o == OP_PTRTOINT || o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT {
        // CastInst: stripPointerCasts
        let d = strip_ptr_casts(i);
        let b = rs_bdv(d);
        dv_set(i, b);
        return b;
    }
    if o == OP_LOAD { return rs_set_self(i, true); }
    if o == OP_GEP || o == OP_FREEZE {
        let b = rs_bdv(op(i, 0));
        dv_set(i, b);
        return b;
    }
    let id = inst_iid(i);
    if id == IID_experimental_gc_statepoint || id == IID_experimental_gc_relocate || id == IID_gcroot {
        rs_np("repeated safepoint insertion / gcroot");
    }
    if id == IID_experimental_gc_get_pointer_base {
        let b = rs_bdv(op(i, 0));
        dv_set(i, b);
        return b;
    }
    if o == OP_CALL || o == OP_INVOKE { return rs_set_self(i, true); }
    if o == OP_LANDINGPAD { rs_np("a landing pad as a base"); }
    if o == OP_CMPXCHG || o == OP_ATOMICRMW || o == OP_EXTRACTVALUE { return rs_set_self(i, true); }
    if o == OP_INSERTVALUE { rs_np("the base of a struct"); }
    let known = inst_get_md(i, md_kind_id("is_base_value")) >= 0;
    kb_set(i, known);
    dv_set(i, i);
    if o == OP_EXTRACTELEMENT { return i; }
    if o != OP_SELECT && o != OP_PHI { rs_np("an instruction kind in findBaseDefiningValue"); }
    return i;
}
// findBaseDefiningValueCached
fn rs_bdv_cached(i: i32) -> i32 {
    if dv_get(i) < 0 { let b = rs_bdv(i); dv_set(i, b); }
    return dv_get(i);
}
// findBaseOrBDV
fn rs_base_or_bdv(i: i32) -> i32 {
    let d = rs_bdv_cached(i);
    let f = dv_get(d);
    if f >= 0 { return f; }
    return d;
}

// BDVState: status 0 Unknown, 1 Base, 2 Conflict
let BDV_UNKNOWN = 0;
let BDV_BASE = 1;
let BDV_CONFLICT = 2;
var st_key: i32[>..<];        // States (a MapVector): key, status, base value
var st_status: i64[>..<];
var st_base: i32[>..<];

fn st_find(v: i32) -> i64 { for k in st_key.len { if st_key[k] == v { return k; } } return -1; }
fn st_erase(v: i32) {
    let k = st_find(v);
    if k < 0 { return; }
    var j = k;
    while j + 1 < st_key.len { st_key[j] = st_key[j + 1]; st_status[j] = st_status[j + 1]; st_base[j] = st_base[j + 1]; j++; }
    st_key.pop(); st_status.pop(); st_base.pop();
}

// visitBDVOperands
fn rs_bdv_operands(bdv: i32, out_ops: i32[>..<]&) {
    out_ops.clear();
    let o = iop(bdv);
    if o == OP_PHI { for k in nops(bdv) { out_ops.push(op(bdv, k)); } }
    else if o == OP_SELECT { out_ops.push(op(bdv, 1)); out_ops.push(op(bdv, 2)); }
    else if o == OP_EXTRACTELEMENT { out_ops.push(op(bdv, 0)); }
    else if o == OP_INSERTELEMENT { out_ops.push(op(bdv, 0)); out_ops.push(op(bdv, 1)); }
    else if o == OP_SHUFFLEVECTOR {
        out_ops.push(op(bdv, 0));
        if !rs_is_zero_elt_splat(bdv) { out_ops.push(op(bdv, 1)); }
    } else {
        fatal("internal: rewrite-statepoints-for-gc: unexpected BDV type");
    }
}
// ShuffleVectorInst::isZeroEltSplat: the mask is all zeros (no undef elements)
fn rs_is_zero_elt_splat(sv: i32) -> bool {
    let n = insts[inst_of(sv)].naux as i64;
    for k in n { if ints[insts[inst_of(sv)].aux as i64 + k] != 0 { return false; } }
    return true;
}

fn rs_suffixed_name_or(v: i32, suffix: const u8[:], dflt: const u8[:], out_s: u8[>..]&) {
    out_s.clear();
    if vals[v].name >= 0 && val_name(v).len > 0 { out_s.append(val_name(v)); out_s.append(suffix); }
    else { out_s.append(dflt); }
}

// findBasePointer
fn rs_find_base_pointer(i: i32) -> i32 {
    let def = rs_base_or_bdv(i);
    if kb_is(def) && rs_both_vector_or_scalar(def, i) { return def; }
    st_key.clear(); st_status.clear(); st_base.clear();
    var wl: i32[>..<] = [];
    wl.push(def);
    st_key.push(def); st_status.push(BDV_UNKNOWN); st_base.push(-1);
    var opsv: i32[>..<] = [];
    while wl.len > 0 {
        let cur = wl.pop();
        rs_bdv_operands(cur, opsv);
        var ops2: i32[>..<] = [];
        for x in opsv { ops2.push(x); }
        for inv in ops2 {
            let b = rs_base_or_bdv(inv);
            if kb_is(b) && rs_both_vector_or_scalar(b, inv) { continue; }
            if st_find(b) < 0 {
                st_key.push(b); st_status.push(BDV_UNKNOWN); st_base.push(-1);
                wl.push(b);
            }
        }
    }
    // prune states whose inputs are all bases or the state itself
    var to_remove: i32[>..<] = [];
    loop {
        to_remove.clear();
        for k in st_key.len {
            let bdv = st_key[k];
            rs_bdv_operands(bdv, opsv);
            var can_prune = true;
            for v in opsv {
                if !can_prune { break; }
                if strip_ptr_casts(v) == bdv { continue; }
                let vb = rs_base_or_bdv(v);
                if strip_ptr_casts(v) != vb { can_prune = false; continue; }
                if st_find(vb) >= 0 { can_prune = false; }
            }
            if can_prune { to_remove.push(bdv); }
        }
        for v in to_remove { st_erase(v); dv_set(v, v); }
        if to_remove.len == 0 { break; }
    }
    if st_find(def) < 0 { return def; }
    // the fixpoint
    var progress = true;
    while progress {
        progress = false;
        for k in st_key.len {
            let bdv = st_key[k];
            var ns: i64 = BDV_UNKNOWN;
            var nb: i32 = -1;
            rs_bdv_operands(bdv, opsv);
            for o in opsv {
                let b = rs_base_or_bdv(o);
                // GetStateForBDV
                var os: i64 = BDV_BASE;
                var ob: i32 = b;
                let sk = st_find(b);
                if sk >= 0 { os = st_status[sk]; ob = st_base[sk]; }
                // meet
                if ns == BDV_CONFLICT { continue; }
                if ns == BDV_UNKNOWN { ns = os; nb = ob; continue; }
                if os == BDV_UNKNOWN { continue; }
                if os == BDV_CONFLICT { ns = BDV_CONFLICT; nb = -1; continue; }
                if nb != ob { ns = BDV_CONFLICT; nb = -1; }
            }
            // MarkConflict
            if nb >= 0 {
                let ob = iop(bdv);
                if ob == OP_INSERTELEMENT || ob == OP_EXTRACTELEMENT || ob == OP_SHUFFLEVECTOR || !rs_both_vector_or_scalar(nb, bdv) {
                    ns = BDV_CONFLICT; nb = -1;
                }
            }
            if st_status[k] != ns || st_base[k] != nb {
                progress = true;
                st_status[k] = ns;
                st_base[k] = nb;
            }
        }
    }
    // the base instructions of the conflicts
    var nm: u8[>..] = [];
    for k in st_key.len {
        if st_status[k] == BDV_UNKNOWN { fatal("internal: rewrite-statepoints-for-gc: optimistic algorithm didn't complete"); }
        if st_status[k] != BDV_CONFLICT { continue; }
        let bi = st_key[k];
        let o = iop(bi);
        let dflt = if o == OP_PHI { "base_phi" } else if o == OP_SELECT { "base_select" } else if o == OP_EXTRACTELEMENT { "base_ee" }
                   else if o == OP_INSERTELEMENT { "base_ie" } else { "base_sv" };
        rs_suffixed_name_or(bi, ".base", dflt, nm);
        let base = inst_clone(bi);
        inst_insert_before(base, bi);
        set_name(base, nm);
        inst_set_md(base, md_kind_id("is_base_value"), md_get(MK_TUPLE, -1, [], false));
        st_base[k] = base;
        kb_set(base, true);
    }
    // the base instructions' operands
    for k in st_key.len {
        if st_status[k] != BDV_CONFLICT { continue; }
        let bdv = st_key[k];
        let base = st_base[k];
        let o = iop(base);
        if o == OP_PHI {
            var blk_k: i32[>..<] = [];
            var blk_v: i32[>..<] = [];
            for j in nops(bdv) {
                let inv = op(bdv, j);
                let inb = phi_block(bdv, j);
                var found: i32 = -1;
                for q in blk_k.len { if blk_k[q] == inb { found = blk_v[q]; } }
                if found < 0 {
                    found = rs_base_for_input(inv, block_terminator(inb));
                    blk_k.push(inb);
                    blk_v.push(found);
                }
                set_op(base, j, found);
            }
        } else if o == OP_SELECT {
            set_op(base, 1, rs_base_for_input(op(bdv, 1), base));
            set_op(base, 2, rs_base_for_input(op(bdv, 2), base));
        } else if o == OP_EXTRACTELEMENT {
            set_op(base, 0, rs_base_for_input(op(bdv, 0), base));
        } else if o == OP_INSERTELEMENT {
            set_op(base, 0, rs_base_for_input(op(bdv, 0), base));
            set_op(base, 1, rs_base_for_input(op(bdv, 1), base));
        } else {
            set_op(base, 0, rs_base_for_input(op(bdv, 0), base));
            if !rs_is_zero_elt_splat(bdv) { set_op(base, 1, rs_base_for_input(op(bdv, 1), base)); }
            else { set_op(base, 1, c_poison(vals[op(bdv, 1)].ty)); }
        }
    }
    for k in st_key.len { dv_set(st_key[k], st_base[k]); }
    return dv_get(def);
}
// getBaseForInput(Input, InsertPt)
fn rs_base_for_input(input: i32, ip: i32) -> i32 {
    let bdv = rs_base_or_bdv(input);
    var base: i32 = -1;
    let sk = st_find(bdv);
    if sk < 0 { base = bdv; } else { base = st_base[sk]; }
    if base < 0 { fatal("internal: rewrite-statepoints-for-gc: a null base"); }
    if vals[base].ty != vals[input].ty && ip >= 0 {
        let bc = create_inst(OP_BITCAST, vals[input].ty, [base]);
        inst_insert_before(bc, ip);
        set_name(bc, "cast");
        base = bc;
    }
    return base;
}

// PointerToBase (a MapVector)
var ptb_key: i32[>..<];
var ptb_val: i32[>..<];
var ptb_map = hm_new();
fn ptb_get(k: i32) -> i32 { let j = hm_get(ptb_map, k as u64, -1); if j < 0 { -1 } else { ptb_val[j] } }
fn ptb_set(k: i32, v: i32) {
    let j = hm_get(ptb_map, k as u64, -1);
    if j >= 0 { ptb_val[j] = v; return; }
    ptb_key.push(k); ptb_val.push(v);
    hm_put(ptb_map, k as u64, (ptb_key.len - 1) as i64);
}
// insert({V, V}): only if absent
fn ptb_insert(k: i32, v: i32) { if hm_get(ptb_map, k as u64, -1) < 0 { ptb_set(k, v); } }
fn ptb_clear() { ptb_key.clear(); ptb_val.clear(); hm_clear(ptb_map); }

// ---------------------------------------------------------------------------------------------
// The safepoint records

var rec_call: i32[>..<];
var rec_live: i32[>..<];        // LiveSet (list id)
var rec_token: i32[>..<];
var rec_unwind: i32[>..<];
var rec_remat_off: i64[>..<];   // RematerializedValues: (new value, original) pairs in rm_new / rm_orig
var rec_remat_n: i64[>..<];
var rm_new: i32[>..<];
var rm_orig: i32[>..<];

fn rs_deopt_bundle(c: i32) -> i64 {
    for k in cb_nbundles(c) { if sbytes(cb_bundle_tag(c, k)) == "deopt" { return k; } }
    return -1;
}
fn rs_bundle(c: i32, tag: const u8[:]) -> i64 {
    for k in cb_nbundles(c) { if sbytes(cb_bundle_tag(c, k)) == tag { return k; } }
    return -1;
}

// __tmp_use: Module::getOrInsertFunction("__tmp_use", void (...))
fn rs_get_or_insert_fn(m: i32, name: const u8[:], fty: i32) -> i32 {
    let f = symtab_lookup(modules[m].symtab, intern(name));
    if f >= 0 {
        // a FunctionCallee of (FTy, F): with opaque pointers the existing function is the callee
        if vals[f].kind != VK_FUNC { rs_np("getOrInsertFunction of a non-function"); }
        return f;
    }
    let nf = ig_new_function(m, fty, LK_EXTERNAL, 0);
    module_append_global(nf);
    set_name(nf, name);
    return nf;
}
fn rs_call_new(f: i32, args: const i32[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in args { opsv.push(a); }
    opsv.push(f);
    let fty = globs[glob_of(f)].vty;
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return c;
}
fn rs_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}
// insertUseHolderAfter
fn rs_insert_use_holder(m: i32, c: i32, values: const i32[:], holders: i32[>..<]&) {
    if values.len == 0 { return; }
    let at = ints.len as i32;
    ints.push(T_VOID);
    let fty = ty_func_run(at, 1, true);
    let f = rs_get_or_insert_fn(m, "__tmp_use", fty);
    if iop(c) == OP_CALL {
        let h = rs_call_new(f, values);
        let nx = inst_next(c);
        inst_insert_before(h, nx);
        holders.push(h);
        return;
    }
    let h1 = rs_call_new(f, values);
    inst_insert_before(h1, rs_first_insertion_pt(invoke_normal_dest(c)));
    holders.push(h1);
    let h2 = rs_call_new(f, values);
    inst_insert_before(h2, rs_first_insertion_pt(invoke_unwind_dest(c)));
    holders.push(h2);
}

// ---------------------------------------------------------------------------------------------
// Rematerialization

// findRematerializableChainToBasePointer: (root, chain in chain_out)
fn rs_is_noop_cast(ci: i32) -> bool {
    let o = iop(ci);
    if o == OP_BITCAST { return true; }
    if o == OP_PTRTOINT { return ty_bits(vals[ci].ty) == dl_ptr(types[vals[op(ci, 0)].ty].n as i64).bits; }
    if o == OP_INTTOPTR { return ty_bits(vals[op(ci, 0)].ty) == dl_ptr(types[vals[ci].ty].n as i64).bits; }
    return false;
}
fn rs_is_cast(o: i64) -> bool {
    o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT || o == OP_FPTRUNC || o == OP_FPEXT || o == OP_FPTOUI || o == OP_FPTOSI ||
    o == OP_UITOFP || o == OP_SITOFP || o == OP_PTRTOINT || o == OP_INTTOPTR || o == OP_BITCAST || o == OP_ADDRSPACECAST ||
    o == OP_PTRTOADDR
}
fn rs_remat_chain(chain: i32[>..<]&, cur0: i32) -> i32 {
    var cur = cur0;
    loop {
        if !is_inst(cur) { return cur; }
        if iop(cur) == OP_GEP { chain.push(cur); cur = op(cur, 0); continue; }
        if rs_is_cast(iop(cur)) {
            if !rs_is_noop_cast(cur) { return cur; }
            chain.push(cur);
            cur = op(cur, 0);
            continue;
        }
        return cur;
    }
    return cur;
}
// chainToBasePointerCost
fn rs_chain_cost(chain: const i32[:]) -> i64 {
    var cost: i64 = 0;
    for i in chain {
        if rs_is_cast(iop(i)) {
            cost += tti_cast_cost_i(iop(i), vals[i].ty, vals[op(i, 0)].ty, TCK_SIZE_AND_LATENCY, i);
        } else {
            // getAddressComputationCost(GEP type, nullptr, nullptr, SizeAndLatency) = 0 on X86 without SE
            var all_const = true;
            for k in 1..nops(i) { if !is_cint(op(i, k)) { all_const = false; } }
            if !all_const { cost += 2; }
        }
    }
    return cost;
}
// AreEquivalentPhiNodes
fn rs_equivalent_phis(a: i32, b: i32) -> bool {
    let n = nops(a);
    if n != nops(b) || inst_parent(a) != inst_parent(b) { return false; }
    // CurrentIncomingValues[value] = block (the last block of a repeated value wins)
    for i in n {
        let v = op(b, i);
        var blk: i32 = -1;
        for j in n { if op(a, j) == v { blk = phi_block(a, j); } }
        if blk < 0 || blk != phi_block(b, i) { return false; }
    }
    return true;
}

// RematCandTy (a MapVector): candidate, chain (rc_chain list id), root, cost
var rc_key: i32[>..<];
var rc_chain: i32[>..<];
var rc_root: i32[>..<];
var rc_cost: i64[>..<];
fn rc_find(k: i32) -> i64 { for j in rc_key.len { if rc_key[j] == k { return j; } } return -1; }

fn rs_find_remat_candidates() {
    rc_key.clear(); rc_chain.clear(); rc_root.clear(); rc_cost.clear();
    for k in ptb_key.len {
        let derived = ptb_key[k];
        let base = ptb_val[k];
        if derived == base { continue; }
        var chain: i32[>..<] = [];
        let root = rs_remat_chain(chain, derived);
        if chain.len == 0 || chain.len > 10 { continue; }
        if root != base {
            if !is_inst_op(root, OP_PHI) || !is_inst_op(base, OP_PHI) { continue; }
            if !rs_equivalent_phis(root, base) { continue; }
        }
        let cost = rs_chain_cost(chain);
        if rc_find(derived) >= 0 { continue; }
        rc_key.push(derived);
        rc_chain.push(rsv_build(chain));
        rc_root.push(root);
        rc_cost.push(cost);
    }
}

// rematerializeChain: the clones inserted before `before` (head: before its debug records)
fn rs_rematerialize_chain(chain_l: i32, before: i32, head: bool, root: i32, alt: i32) -> i32 {
    var chain: i32[>..<] = [];
    rsv_load(chain_l, chain);
    var last_clone: i32 = -1;
    var last_val: i32 = -1;
    var k = chain.len - 1;
    var nm: u8[>..] = [];
    while k >= 0 {
        let instr = chain[k];
        let c = inst_clone(instr);
        if head { inst_insert_before_head(c, before); } else { inst_insert_before(c, before); }
        nm.clear();
        nm.append(val_name(instr));
        nm.append(".remat");
        set_name(c, nm);
        if last_clone >= 0 { rs_replace_uses_of_with(c, last_val, last_clone); }
        else if root != alt { rs_replace_uses_of_with(c, root, alt); }
        last_clone = c;
        last_val = instr;
        k--;
    }
    return last_clone;
}
// User::replaceUsesOfWith
fn rs_replace_uses_of_with(u: i32, from: i32, to: i32) { for k in nops(u) { if op(u, k) == from { set_op(u, k, to); } } }

fn rs_num_uses(v: i32) -> i64 { var n: i64 = 0; var u = vals[v].first_use; while u >= 0 { n++; u = uses[u].next; } return n; }

// rematerializeLiveValuesAtUses
fn rs_remat_at_uses() {
    if !flag_bool("rs4gc-remat-derived-at-uses", true) { return; }
    let thr = flag_int("spp-rematerialization-threshold", 6);
    var deleted: i32[>..<] = [];
    for k in rc_key.len {
        let cand = rc_key[k];
        if rc_cost[k] >= thr { continue; }
        let fu = vals[cand].first_use;
        if fu < 0 { continue; }
        if uses[fu].next < 0 {
            let u = uses[fu].user;
            if is_inst(u) && inst_parent(u) == inst_parent(cand) { continue; }
        }
        var phi_user = false;
        var x = fu;
        while x >= 0 { if is_inst_op(uses[x].user, OP_PHI) { phi_user = true; } x = uses[x].next; }
        if phi_user { continue; }
        var nlive: i64 = 0;
        var lv: i32[>..<] = [];
        for r in rec_call.len { rsv_load(rec_live[r], lv); if lst_has(lv, cand) { nlive++; } }
        let nuses = rs_num_uses(cand);
        if nlive < nuses { continue; }
        if nlive == nuses && rc_cost[k] > 0 { continue; }
        if rsv_size(rc_chain[k]) > 1 {
            var chain: i32[>..<] = [];
            rs_remat_chain(chain, cand);
            rc_chain[k] = rsv_build(chain);
        }
        while vals[cand].first_use >= 0 {
            let user = uses[vals[cand].first_use].user;
            let rc = rs_rematerialize_chain(rc_chain[k], user, false, rc_root[k], ptb_get(cand));
            rs_replace_uses_of_with(user, cand, rc);
            ptb_set(rc, ptb_get(cand));
        }
        deleted.push(cand);
    }
    for cand in deleted {
        let j = rc_find(cand);
        if j >= 0 {
            var q = j;
            while q + 1 < rc_key.len { rc_key[q] = rc_key[q + 1]; rc_chain[q] = rc_chain[q + 1]; rc_root[q] = rc_root[q + 1]; rc_cost[q] = rc_cost[q + 1]; q++; }
            rc_key.pop(); rc_chain.pop(); rc_root.pop(); rc_cost.pop();
        }
        var lv: i32[>..<] = [];
        for r in rec_call.len {
            rsv_load(rec_live[r], lv);
            if lst_has(lv, cand) { lst_remove(lv, cand); rec_live[r] = rsv_build(lv); }
        }
    }
    if deleted.len > 0 {
        for k in rc_key.len {
            if rsv_size(rc_chain[k]) > 1 {
                var chain: i32[>..<] = [];
                rs_remat_chain(chain, rc_key[k]);
                rc_chain[k] = rsv_build(chain);
            }
        }
    }
}

// rematerializeLiveValues(Call, Info)
fn rs_remat_live_values(r: i32) {
    let thr = flag_int("spp-rematerialization-threshold", 6);
    let c = rec_call[r];
    var live: i32[>..<] = [];
    rsv_load(rec_live[r], live);
    var del: i32[>..<] = [];
    rec_remat_off[r] = rm_new.len;
    rec_remat_n[r] = 0;
    for lvv in live {
        let j = rc_find(lvv);
        if j < 0 { continue; }
        var cost = rc_cost[j];
        if iop(c) == OP_INVOKE { cost = cost * 2; }
        if cost >= thr { continue; }
        del.push(lvv);
        if iop(c) == OP_CALL {
            let v = rs_rematerialize_chain(rc_chain[j], inst_next(c), false, rc_root[j], ptb_get(lvv));
            rs_remat_record(r, v, lvv);
        } else {
            let nv = rs_rematerialize_chain(rc_chain[j], rs_first_insertion_pt(invoke_normal_dest(c)), true, rc_root[j], ptb_get(lvv));
            let uv = rs_rematerialize_chain(rc_chain[j], rs_first_insertion_pt(invoke_unwind_dest(c)), true, rc_root[j], ptb_get(lvv));
            rs_remat_record(r, nv, lvv);
            rs_remat_record(r, uv, lvv);
        }
    }
    for d in del { lst_remove(live, d); }
    rec_live[r] = rsv_build(live);
}
// RematerializedValues[New] = Orig: the records of r are contiguous (built in one call)
fn rs_remat_record(r: i32, nv: i32, orig: i32) {
    let off = rec_remat_off[r];
    for k in rec_remat_n[r] { if rm_new[off + k] == nv { rm_orig[off + k] = orig; return; } }
    rm_new.push(nv);
    rm_orig.push(orig);
    rec_remat_n[r] += 1;
}

// ---------------------------------------------------------------------------------------------
// makeStatepointExplicit

var rs_bld_dl: i32 = -1;        // the builder's current debug location

// parseStatepointDirectivesFromAttrs: (has id, id, has patch bytes, patch bytes)
fn rs_directive(c: i32, key: const u8[:]) -> bool, u64 {
    let a = aset_find_str(alist_fn(insts[inst_of(c)].attrs), key);
    if a < 0 { return false, 0; }
    let v = if attrs[a].sval >= 0 { sbytes(attrs[a].sval) } else { "" };
    if v.len == 0 { return false, 0; }
    var x: u64 = 0;
    for ch in v {
        if ch < '0' || ch > '9' { return false, 0; }
        x = x * 10 + ((ch - '0') as u64);
    }
    return true, x;
}
// getDeoptLowering
fn rs_deopt_lowering(c: i32) -> const u8[:] {
    let a = aset_find_str(alist_fn(insts[inst_of(c)].attrs), "deopt-lowering");
    if a >= 0 { return if attrs[a].sval >= 0 { sbytes(attrs[a].sval) } else { "" }; }
    let f = called_function(c);
    if f >= 0 {
        let b = aset_find_str(alist_fn(func_attrs(f)), "deopt-lowering");
        if b >= 0 { return if attrs[b].sval >= 0 { sbytes(attrs[b].sval) } else { "" }; }
    }
    return "live-through";
}

// legalizeCallAttributes(Call, IsMemIntrinsic, StatepointAL)
fn rs_legalize_attrs(c: i32, is_mem: bool, sp_al: i32) -> i32 {
    let orig = insts[inst_of(c)].attrs;
    if orig == 0 { return sp_al; }
    var keep: i32[>..<] = [];
    let ofs = alist_fn(orig);
    for k in aset_n(ofs) {
        let a = aset_attr(ofs, k);
        let kind = attrs[a].kind as i64;
        if kind == AK_Memory || kind == AK_NoSync || kind == AK_NoFree { continue; }
        if kind == 0 {
            let key = sbytes(attrs[a].skey);
            if key == "statepoint-id" || key == "statepoint-num-patch-bytes" { continue; }
        }
        keep.push(a);
    }
    // StatepointAL.addFnAttributes(FnAttrs)
    var sets: i32[>..<] = [];
    let n = alists[sp_al].n as i64;
    for k in n { sets.push(alist_runs[alists[sp_al].at + k]); }
    while sets.len < 2 { sets.push(0); }
    var fnx: i32[>..<] = [];
    for k in aset_n(sets[0]) { fnx.push(aset_attr(sets[0], k)); }
    for a in keep { fnx.push(a); }
    sets[0] = aset_get(fnx);
    if !is_mem {
        for i in cb_nargs(c) {
            let ps = alist_param(orig, i);
            if ps == 0 { continue; }
            let idx = 2 + 5 + i;
            while sets.len <= idx { sets.push(0); }
            var px: i32[>..<] = [];
            for k in aset_n(sets[idx]) { px.push(aset_attr(sets[idx], k)); }
            for k in aset_n(ps) { px.push(aset_attr(ps, k)); }
            sets[idx] = aset_get(px);
        }
    }
    return alist_get(sets);
}

// CreateGCRelocates(LiveVariables, BasePtrs, StatepointToken, Builder)
fn rs_create_relocates(live: const i32[:], bases: const i32[:], token: i32, before: i32, head: bool) {
    if live.len == 0 { return; }
    var tys: i32[>..<] = [];
    var decls: i32[>..<] = [];
    var nm: u8[>..] = [];
    for i in live.len {
        var bidx: i64 = -1;
        for j in live.len { if live[j] == bases[i] { bidx = j; break; } }
        if bidx < 0 { fatal("internal: rewrite-statepoints-for-gc: base not found in the live vector"); }
        let ty = vals[live[i]].ty;
        var decl: i32 = -1;
        for q in tys.len { if tys[q] == ty { decl = decls[q]; } }
        if decl < 0 {
            let asp = types[ty_scalar(ty)].n as i64;
            var nt = ty_ptr(asp);
            if ty_is_vector(ty) { nt = ty_vector(nt, ty_count(ty), false); }
            let ov: i32[1] = [nt];
            decl = au_get_declaration(IID_experimental_gc_relocate as i64, ov[..]);
            tys.push(ty);
            decls.push(decl);
        }
        let args: i32[3] = [token, c_int(ty_int(32), bidx), c_int(ty_int(32), i)];
        let rl = rs_call_new(decl, args[..]);
        if before < 0 { fatal("internal: rewrite-statepoints-for-gc: no insertion point for relocates"); }
        if head { inst_insert_before_head(rl, before); } else { inst_insert_before(rl, before); }
        rs_suffixed_name_or(live[i], ".relocated", "", nm);
        if nm.len > 0 { set_name(rl, nm); }
        insts[inst_of(rl)].cc = 9;
        if rs_bld_dl >= 0 { inst_set_md(rl, 0, rs_bld_dl); }
    }
}

// DeferredReplacement
var rp_old: i32[>..<];
var rp_new: i32[>..<];
var rp_deopt: bool[>..<];

fn rs_add_param_attr(al: i32, idx: i64, a: i32) -> i32 {
    var sets: i32[>..<] = [];
    let n = alists[al].n as i64;
    for k in n { sets.push(alist_runs[alists[al].at + k]); }
    while sets.len <= 2 + idx { sets.push(0); }
    var px: i32[>..<] = [];
    for k in aset_n(sets[2 + idx]) { px.push(aset_attr(sets[2 + idx], k)); }
    px.push(a);
    sets[2 + idx] = aset_get(px);
    return alist_get(sets);
}

// makeStatepointExplicitImpl
fn rs_make_statepoint_explicit(r: i32, bases: const i32[:], live: const i32[:]) {
    let c = rec_call[r];
    let fv = inst_func(c);
    let m = globs[glob_of(fv)].module;
    rs_bld_dl = inst_get_md(c, 0);
    let has_id, sid = rs_directive(c, "statepoint-id");
    let has_pb, pbytes = rs_directive(c, "statepoint-num-patch-bytes");
    let id: u64 = if has_id { sid } else { 0xABCDEF00 };
    let npatch: u64 = if has_pb { pbytes & 0xFFFFFFFF } else { 0 };
    var flags_v: i64 = 0;
    var call_args: i32[>..<] = [];
    for k in cb_nargs(c) { call_args.push(cb_arg(c, k)); }
    let db = rs_bundle(c, "deopt");
    let tb = rs_bundle(c, "gc-transition");
    if tb >= 0 { flags_v |= 1; }
    let dlow = rs_deopt_lowering(c);
    if dlow == "live-in" { flags_v |= 2; }
    var target = cb_callee(c);
    var target_fty = insts[inst_of(c)].ty2;
    var is_deopt = false;
    var is_mem = false;
    if vals[target].kind == VK_FUNC {
        let iid = func_iid(target) as i32;
        if iid == IID_experimental_deoptimize {
            let at = ints.len as i32;
            ints.push(T_VOID);
            for a in call_args { ints.push(vals[a].ty); }
            let fty = ty_func_run(at, call_args.len + 1, false);
            target = rs_get_or_insert_fn(m, "__llvm_deoptimize", fty);
            target_fty = fty;
            is_deopt = true;
        } else if iid == IID_memcpy_element_unordered_atomic || iid == IID_memmove_element_unordered_atomic {
            is_mem = true;
            let es = cint_zext(call_args[3]);
            let dst = call_args[0];
            let src = call_args[1];
            let len = call_args[2];
            let db0, doff = rs_base_and_offset(dst, c);
            let sb0, soff = rs_base_and_offset(src, c);
            call_args.clear();
            call_args.push(db0); call_args.push(doff); call_args.push(sb0); call_args.push(soff); call_args.push(len);
            let at = ints.len as i32;
            ints.push(T_VOID);
            for a in call_args { ints.push(vals[a].ty); }
            let fty = ty_func_run(at, call_args.len + 1, false);
            if es != 1 && es != 2 && es != 4 && es != 8 && es != 16 { fatal("unexpected element size!"); }
            let base_nm = if iid == IID_memcpy_element_unordered_atomic { "__llvm_memcpy_element_unordered_atomic_safepoint_" } else { "__llvm_memmove_element_unordered_atomic_safepoint_" };
            target = rs_get_or_insert_fn(m, str(base_nm, es as i64), fty);
            target_fty = fty;
        }
    }
    // the statepoint: CreateGCStatepointCall / CreateGCStatepointInvoke
    let ov: i32[1] = [vals[target].ty];
    let decl = au_get_declaration(IID_experimental_gc_statepoint as i64, ov[..]);
    var opsv: i32[>..<] = [];
    opsv.push(c_int(ty_int(64), id as i64));
    opsv.push(c_int(ty_int(32), npatch as i64));
    opsv.push(target);
    opsv.push(c_int(ty_int(32), call_args.len));
    opsv.push(c_int(ty_int(32), flags_v));
    for a in call_args { opsv.push(a); }
    opsv.push(c_int(ty_int(32), 0));
    opsv.push(c_int(ty_int(32), 0));
    let nargs = opsv.len;
    var pairs: i32[>..<] = [];
    if db >= 0 {
        let b = cb_bundle_begin(c, db);
        let n = cb_bundle_count(c, db);
        for j in n { opsv.push(op(c, b + j)); }
        pairs.push(intern("deopt")); pairs.push(n as i32);
    }
    if tb >= 0 {
        let b = cb_bundle_begin(c, tb);
        let n = cb_bundle_count(c, tb);
        for j in n { opsv.push(op(c, b + j)); }
        pairs.push(intern("gc-transition")); pairs.push(n as i32);
    }
    if live.len > 0 {
        for v in live { opsv.push(v); }
        pairs.push(intern("gc-live")); pairs.push(live.len as i32);
    }
    let dfty = globs[glob_of(decl)].vty;
    var token: i32 = -1;
    var after: i32 = -1;       // the builder position for the gc.result and the relocates
    var after_head = false;
    if iop(c) == OP_CALL {
        opsv.push(decl);
        token = create_inst(OP_CALL, ty_fn_ret(dfty), opsv);
        insts[inst_of(token)].ty2 = dfty;
        if pairs.len > 0 { cb_set_bundles(token, nargs, pairs, 0); }
        inst_insert_before(token, c);
        set_name(token, "safepoint_token");
        if rs_bld_dl >= 0 { inst_set_md(token, 0, rs_bld_dl); }
        insts[inst_of(token)].attrs = rs_add_param_attr(0, 2, attr_type(AK_ElementType, target_fty));
        insts[inst_of(token)].pred = insts[inst_of(c)].pred;
        insts[inst_of(token)].cc = insts[inst_of(c)].cc;
        insts[inst_of(token)].attrs = rs_legalize_attrs(c, is_mem, insts[inst_of(token)].attrs);
        after = inst_next(c);
        rs_bld_dl = inst_get_md(after, 0);
    } else {
        let nd = invoke_normal_dest(c);
        let ud = invoke_unwind_dest(c);
        opsv.push(nd);
        opsv.push(ud);
        opsv.push(decl);
        token = create_inst(OP_INVOKE, ty_fn_ret(dfty), opsv);
        insts[inst_of(token)].ty2 = dfty;
        if pairs.len > 0 { cb_set_bundles(token, nargs, pairs, 0); }
        inst_insert_before(token, c);
        set_name(token, "statepoint_token");
        if rs_bld_dl >= 0 { inst_set_md(token, 0, rs_bld_dl); }
        insts[inst_of(token)].attrs = rs_add_param_attr(0, 2, attr_type(AK_ElementType, target_fty));
        insts[inst_of(token)].cc = insts[inst_of(c)].cc;
        insts[inst_of(token)].attrs = rs_legalize_attrs(c, is_mem, insts[inst_of(token)].attrs);
        rs_bld_dl = inst_get_md(c, 0);
        let lp = first_non_phi(ud);
        if lp < 0 || iop(lp) != OP_LANDINGPAD { rs_np("an invoke whose unwind block has no landingpad"); }
        rec_unwind[r] = lp;
        rs_create_relocates(live, bases, lp, rs_first_insertion_pt(ud), true);
        after = rs_first_insertion_pt(nd);
        after_head = true;
        rs_bld_dl = if after >= 0 { inst_get_md(after, 0) } else { -1 };
    }
    if is_deopt {
        rp_old.push(c); rp_new.push(-1); rp_deopt.push(true);
    } else {
        // Value::setName: nothing when the name is already that
        if val_name(token) != "statepoint_token" { set_name(token, "statepoint_token"); }
        if vals[c].ty != T_VOID && vals[c].first_use >= 0 {
            let rty = vals[c].ty;
            let ov2: i32[1] = [rty];
            let rdecl = au_get_declaration(IID_experimental_gc_result as i64, ov2[..]);
            let a1: i32[1] = [token];
            let gr = rs_call_new(rdecl, a1[..]);
            if after_head { inst_insert_before_head(gr, after); } else { inst_insert_before(gr, after); }
            if vals[c].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(c)); set_name(gr, nm); }
            if rs_bld_dl >= 0 { inst_set_md(gr, 0, rs_bld_dl); }
            let ret_attrs = alist_ret(insts[inst_of(c)].attrs);
            if ret_attrs != 0 {
                let sets: i32[2] = [0, ret_attrs];
                insts[inst_of(gr)].attrs = alist_get(sets[..]);
            }
            rp_old.push(c); rp_new.push(gr); rp_deopt.push(false);
        } else {
            rp_old.push(c); rp_new.push(-1); rp_deopt.push(false);
        }
    }
    rec_token[r] = token;
    rs_create_relocates(live, bases, token, after, after_head);
}
// GetBaseAndOffset (element-unordered-atomic memcpy / memmove)
fn rs_base_and_offset(derived: i32, before: i32) -> i32, i32 {
    var base: i32 = -1;
    if is_constant(derived) { base = c_null(vals[derived].ty); }
    else { base = ptb_get(derived); }
    if base < 0 { fatal("internal: rewrite-statepoints-for-gc: no base for a memcpy pointer"); }
    let bits = dl_ptr(types[vals[derived].ty].n as i64).bits;
    let it = ty_int(bits);
    let bi = rs_ptrtoint(base, it, before);
    let di = rs_ptrtoint(derived, it, before);
    // IRBuilder::CreateSub with the constant folder
    var sub: i32 = -1;
    if is_constant(bi) && is_constant(di) {
        if !is_cint(bi) || !is_null_value(bi) { rs_np("folding a sub of non-zero constants"); }
        sub = di;
    } else {
        sub = create_inst(OP_SUB, it, [di, bi]);
        inst_insert_before(sub, before);
        if rs_bld_dl >= 0 { inst_set_md(sub, 0, rs_bld_dl); }
    }
    return base, sub;
}
// IRBuilder::CreatePtrToInt with the constant folder: null folds to 0, other constants become a ptrtoint expression
fn rs_ptrtoint(v: i32, it: i32, before: i32) -> i32 {
    if is_constant(v) {
        if is_null_value(v) { return c_int(it, 0); }
        return c_expr(OP_PTRTOINT, it, [v], 0, 0, -1, -1);
    }
    let pi = create_inst(OP_PTRTOINT, it, [v]);
    inst_insert_before(pi, before);
    if rs_bld_dl >= 0 { inst_set_md(pi, 0, rs_bld_dl); }
    return pi;
}
fn rs_do_replacements() {
    for k in rp_old.len {
        let o = rp_old[k];
        if rp_new[k] >= 0 { rauw(o, rp_new[k]); }
        if rp_deopt[k] {
            let ri = block_terminator(inst_parent(o));
            let un = create_inst(OP_UNREACHABLE, T_VOID, []);
            inst_insert_before(un, ri);
            inst_erase_from_parent(ri);
        }
        inst_erase_from_parent(o);
    }
    rp_old.clear(); rp_new.clear(); rp_deopt.clear();
}

// ---------------------------------------------------------------------------------------------
// relocationViaAlloca

fn rs_new_store(v: i32, ptr: i32) -> i32 {
    let st = create_inst(OP_STORE, T_VOID, [v, ptr]);
    insts[inst_of(st)].align = ((log2_exact(dl_align(vals[v].ty, true)) + 1) as u8);
    return st;
}
fn rs_new_load(ty: i32, ptr: i32) -> i32 {
    let ld = create_inst(OP_LOAD, ty, [ptr]);
    insts[inst_of(ld)].align = ((log2_exact(dl_align(ty, true)) + 1) as u8);
    return ld;
}
fn rs_relocation_via_alloca(fv: i32, live: const i32[:]) {
    var am_key: i32[>..<] = [];
    var am_alloca: i32[>..<] = [];
    var promotable: i32[>..<] = [];
    let entry = func_entry(fv);
    let clobber = flag_bool("rs4gc-clobber-non-live", false);
    for v in live { rs_emit_alloca(v, entry, am_key, am_alloca, promotable); }
    for r in rec_call.len {
        for k in rec_remat_n[r] {
            let orig = rm_orig[rec_remat_off[r] + k];
            if lst_has(am_key, orig) { continue; }
            rs_emit_alloca(orig, entry, am_key, am_alloca, promotable);
        }
    }
    for r in rec_call.len {
        let sp = rec_token[r];
        var visited: i32[>..<] = [];
        rs_insert_relocation_stores(sp, am_key, am_alloca, visited);
        if iop(sp) == OP_INVOKE { rs_insert_relocation_stores(rec_unwind[r], am_key, am_alloca, visited); }
        for k in rec_remat_n[r] {
            let nv = rm_new[rec_remat_off[r] + k];
            let orig = rm_orig[rec_remat_off[r] + k];
            let a = am_alloca[position(am_key, orig)];
            let st = rs_new_store(nv, a);
            inst_insert_after_raw(st, nv);
            visited.push(orig);
        }
        if clobber {
            var cl_ty: i32[>..<] = [];
            var cl_a: i32[>..<] = [];
            for k in am_key.len {
                if lst_has(visited, am_key[k]) { continue; }
                cl_ty.push(vals[am_key[k]].ty);
                cl_a.push(am_alloca[k]);
            }
            if iop(sp) == OP_INVOKE {
                rs_insert_clobbers(rs_first_insertion_pt(invoke_normal_dest(sp)), true, cl_ty, cl_a);
                rs_insert_clobbers(rs_first_insertion_pt(invoke_unwind_dest(sp)), true, cl_ty, cl_a);
            } else {
                rs_insert_clobbers(inst_next(sp), false, cl_ty, cl_a);
            }
        }
    }
    for k in am_key.len {
        let def = am_key[k];
        let a = am_alloca[k];
        var users: i32[>..<] = [];
        var u = vals[def].first_use;
        while u >= 0 {
            let us = uses[u].user;
            if is_inst(us) { lst_insert(users, us); }
            u = uses[u].next;
        }
        for us in users {
            if iop(us) == OP_PHI {
                for i in nops(us) {
                    if op(us, i) == def {
                        let ld = rs_new_load(vals[def].ty, a);
                        inst_insert_before(ld, block_terminator(phi_block(us, i)));
                        set_op(us, i, ld);
                    }
                }
            } else {
                let ld = rs_new_load(vals[def].ty, a);
                inst_insert_before(ld, us);
                rs_replace_uses_of_with(us, def, ld);
            }
        }
        let st = rs_new_store(def, a);
        if is_inst(def) {
            if iop(def) == OP_INVOKE {
                let nd = invoke_normal_dest(def);
                inst_insert_before_head(st, first_non_phi(nd));
            } else {
                inst_insert_after_raw(st, def);
            }
        } else {
            inst_insert_after_raw(st, a);
        }
    }
    if promotable.len > 0 {
        dt_recalculate(fv, DT_DOM);
        promote_mem_to_reg(fv, promotable);
    }
}
fn rs_emit_alloca(v: i32, entry: i32, am_key: i32[>..<]&, am_alloca: i32[>..<]&, promotable: i32[>..<]&) {
    let a = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space as i64), [c_int(ty_int(32), 1)]);
    insts[inst_of(a)].ty2 = vals[v].ty;
    insts[inst_of(a)].align = ((log2_exact(dl_align(vals[v].ty, false)) + 1) as u8);
    inst_insert_before_head(a, first_non_phi(entry));
    am_key.push(v);
    am_alloca.push(a);
    promotable.push(a);
}
// insertRelocationStores(GCRelocs = the users of the token)
fn rs_insert_relocation_stores(token: i32, am_key: i32[>..<]&, am_alloca: i32[>..<]&, visited: i32[>..<]&) {
    var users: i32[>..<] = [];
    var u = vals[token].first_use;
    while u >= 0 { users.push(uses[u].user); u = uses[u].next; }
    for us in users {
        if !is_inst(us) || inst_iid(us) != IID_experimental_gc_relocate { continue; }
        // getDerivedPtr: the gc-live operand at the derived index
        let derived = rs_relocate_derived(us);
        let p = position(am_key, derived);
        if p < 0 { fatal("internal: rewrite-statepoints-for-gc: no alloca for a relocated value"); }
        let st = rs_new_store(us, am_alloca[p]);
        inst_insert_after_raw(st, us);
        visited.push(derived);
    }
}
// GCRelocateInst::getDerivedPtr
fn rs_relocate_derived(rl: i32) -> i32 {
    var tok = cb_arg(rl, 0);
    if iop(tok) == OP_LANDINGPAD {
        // the statepoint of the landing pad's block's unique predecessor (an invoke)
        let p = single_pred(inst_parent(tok));
        if p < 0 { fatal("internal: rewrite-statepoints-for-gc: landing pad without a unique predecessor"); }
        tok = block_terminator(p);
    }
    let idx = cint_zext(cb_arg(rl, 2)) as i64;
    let gb = rs_bundle(tok, "gc-live");
    if gb < 0 { fatal("internal: rewrite-statepoints-for-gc: statepoint without gc-live"); }
    return op(tok, cb_bundle_begin(tok, gb) + idx);
}
fn rs_insert_clobbers(ip: i32, head: bool, tys: const i32[:], allocas: const i32[:]) {
    for k in tys.len {
        let st = create_inst(OP_STORE, T_VOID, [c_null(tys[k]), allocas[k]]);
        insts[inst_of(st)].align = ((log2_exact(dl_align(tys[k], true)) + 1) as u8);
        if head { inst_insert_before_head(st, ip); } else { inst_insert_before(st, ip); }
    }
}
// Instruction::insertAfter
fn inst_insert_after_raw(i: i32, pos: i32) {
    let nx = inst_next(pos);
    if nx < 0 { block_append_inst(inst_parent(pos), i); } else { inst_insert_before(i, nx); }
}

// ---------------------------------------------------------------------------------------------
// insertParsePoints

fn rs_unique_pred(bb: i32) -> i32 {
    var p: i32 = -1;
    var ok = true;
    each_pred(bb) { x => if p < 0 { p = x; } else if x != p { ok = false; } };
    return if ok { p } else { -1 };
}
// normalizeForInvokeSafepoint
fn rs_normalize_for_invoke(bb: i32, invoke_parent: i32) {
    var ret = bb;
    if rs_unique_pred(bb) < 0 {
        let preds: i32[1] = [invoke_parent];
        ret = split_block_predecessors(bb, preds[..], "", true, false, false);
    }
    cu_fold_single_entry_phis(ret);
}

fn rs_insert_parse_points(fv: i32, calls0: const i32[:]) -> bool {
    let m = globs[glob_of(fv)].module;
    for c in calls0 {
        if iop(c) != OP_INVOKE { continue; }
        rs_normalize_for_invoke(invoke_normal_dest(c), inst_parent(c));
        rs_normalize_for_invoke(invoke_unwind_dest(c), inst_parent(c));
    }
    var holders: i32[>..<] = [];
    for c in calls0 {
        var dv: i32[>..<] = [];
        let db = rs_deopt_bundle(c);
        if db >= 0 {
            for j in cb_bundle_count(c, db) {
                let a = op(c, cb_bundle_begin(c, db) + j);
                if rs_is_handled_ty(vals[a].ty) { dv.push(a); }
            }
        }
        rs_insert_use_holder(m, c, dv, holders);
    }
    rec_call.clear(); rec_live.clear(); rec_token.clear(); rec_unwind.clear(); rec_remat_off.clear(); rec_remat_n.clear();
    rm_new.clear(); rm_orig.clear();
    for c in calls0 { rec_call.push(c); rec_live.push(0); rec_token.push(-1); rec_unwind.push(-1); rec_remat_off.push(0); rec_remat_n.push(0); }
    // findLiveReferences
    lv_compute(fv);
    var lst: i32[>..<] = [];
    for r in rec_call.len { lv_live_at(rec_call[r], lst); rec_live[r] = rsv_build(lst); }
    // findBasePointers
    ptb_clear();
    for r in rec_call.len {
        let c = rec_call[r];
        rsv_load(rec_live[r], lst);
        let db = rs_deopt_bundle(c);
        if db >= 0 {
            for j in cb_bundle_count(c, db) {
                let v = op(c, cb_bundle_begin(c, db) + j);
                if !lst_has(lst, v) { continue; }
                lst_remove(lst, v);
                ptb_set(v, v);
            }
        }
        var ptrs: i32[>..<] = [];
        for x in lst { ptrs.push(x); }
        for p in ptrs { let b = rs_find_base_pointer(p); ptb_set(p, b); }
    }
    for r in rec_call.len {
        rsv_load(rec_live[r], lst);
        var bases: i32[>..<] = [];
        for d in lst { bases.push(ptb_get(d)); }
        rs_insert_use_holder(m, rec_call[r], bases, holders);
    }
    // recomputeLiveInValues
    lv_compute(fv);
    for r in rec_call.len {
        lv_live_at(rec_call[r], lst);
        for v in lst { ptb_insert(v, v); }
        rec_live[r] = rsv_build(lst);
    }
    for r in rec_call.len {
        rsv_load(rec_live[r], lst);
        var keep: i32[>..<] = [];
        for v in lst { if !is_constant(ptb_get(v)) { keep.push(v); } }
        rec_live[r] = rsv_build(keep);
    }
    for h in holders { inst_erase_from_parent(h); }
    holders.clear();
    rs_find_remat_candidates();
    rs_remat_at_uses();
    for r in rec_call.len { rs_remat_live_values(r as i32); }
    for r in rec_call.len {
        rsv_load(rec_live[r], lst);
        var bases: i32[>..<] = [];
        for l in lst { bases.push(ptb_get(l)); }
        rs_make_statepoint_explicit(r as i32, bases, lst);
    }
    rs_do_replacements();
    ptb_clear();
    var live: i32[>..<] = [];
    for r in rec_call.len {
        let t = rec_token[r];
        let gb = rs_bundle(t, "gc-live");
        if gb < 0 { continue; }
        for j in cb_bundle_count(t, gb) { lst_insert(live, op(t, cb_bundle_begin(t, gb) + j)); }
    }
    rs_relocation_via_alloca(fv, live);
    return rec_call.len > 0;
}

// inlineGetBaseAndOffset
fn rs_inline_get_base_and_offset(fv: i32, intrs: const i32[:]) -> bool {
    var changed = false;
    var nm: u8[>..] = [];
    for cs in intrs {
        let id = inst_iid(cs);
        if id == IID_experimental_gc_get_pointer_base {
            changed = true;
            let base = rs_find_base_pointer(op(cs, 0));
            rauw(cs, base);
            if vals[base].name < 0 || val_name(base).len == 0 { take_name(base, cs); }
            inst_erase_from_parent(cs);
        } else if id == IID_experimental_gc_get_pointer_offset {
            changed = true;
            let derived = op(cs, 0);
            let base = rs_find_base_pointer(derived);
            let bits = dl_ptr(types[vals[derived].ty].n as i64).bits;
            let it = ty_int(bits);
            let dl = inst_get_md(cs, 0);
            if is_constant(base) || is_constant(derived) { rs_np("gc.get.pointer.offset of a constant"); }
            let bi = create_inst(OP_PTRTOINT, it, [base]);
            inst_insert_before(bi, cs);
            rs_suffixed_name_or(base, ".int", "", nm);
            if nm.len > 0 { set_name(bi, nm); }
            let di = create_inst(OP_PTRTOINT, it, [derived]);
            inst_insert_before(di, cs);
            rs_suffixed_name_or(derived, ".int", "", nm);
            if nm.len > 0 { set_name(di, nm); }
            let sub = create_inst(OP_SUB, it, [di, bi]);
            inst_insert_before(sub, cs);
            if dl >= 0 { inst_set_md(bi, 0, dl); inst_set_md(di, 0, dl); inst_set_md(sub, 0, dl); }
            rauw(cs, sub);
            take_name(sub, cs);
            inst_erase_from_parent(cs);
        } else {
            fatal("internal: rewrite-statepoints-for-gc: unknown intrinsic");
        }
    }
    return changed;
}
// Value::takeName
fn take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var nm: u8[>..] = [];
    nm.append(val_name(src));
    set_name(src, "");
    set_name(dst, nm);
}

// callsGCLeafFunction(Call, TLI)
fn rs_calls_gc_leaf(c: i32) -> bool {
    if call_has_fn_str_attr(c, "gc-leaf-function") { return true; }
    let f = called_function(c);
    if f >= 0 {
        let id = func_iid(f) as i32;
        if id != 0 {
            return id != IID_experimental_gc_statepoint && id != IID_experimental_deoptimize &&
                   id != IID_memcpy_element_unordered_atomic && id != IID_memmove_element_unordered_atomic;
        }
        if aset_has(alist_fn(insts[inst_of(c)].attrs), AK_NoBuiltin) { return false; }
        let lf = tli_get_libfunc(f);
        if lf >= 0 { return tli_has(lf); }
    }
    return false;
}

// runOnFunction
fn rs_run_on_function(fv: i32) -> bool {
    tli_cur_fn = fv;
    tli_init(globs[glob_of(fv)].module);
    tti_init_function(fv, globs[glob_of(fv)].module);
    let allow_no_deopt = flag_bool("rs4gc-allow-statepoint-with-no-deopt-info", true);
    var changed = cu_remove_unreachable_blocks(fv);
    var pp: i32[>..<] = [];
    var intrs: i32[>..<] = [];
    each_inst(fv) { i =>
        if is_callbase(i) {
            var needs = true;
            if call_iid(i) == IID_experimental_gc_statepoint { needs = false; }
            else if rs_calls_gc_leaf(i) { needs = false; }
            else if !allow_no_deopt && rs_deopt_bundle(i) < 0 { needs = false; }
            if needs { pp.push(i); }
        }
        if iop(i) == OP_CALL {
            let id = inst_iid(i);
            if id == IID_experimental_gc_get_pointer_base || id == IID_experimental_gc_get_pointer_offset { intrs.push(i); }
        }
    };
    if pp.len == 0 && intrs.len == 0 { return changed; }
    var bb = func_first_block(fv);
    while bb >= 0 {
        if rs_unique_pred(bb) >= 0 && cu_fold_single_entry_phis(bb) { changed = true; }
        bb = block_next(bb);
    }
    bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_CONDBR {
            let cnd = op(t, 0);
            if is_inst_op(cnd, OP_ICMP) && vals[cnd].first_use >= 0 && uses[vals[cnd].first_use].next < 0 {
                changed = true;
                inst_move_before(cnd, t);
            }
        }
        bb = block_next(bb);
    }
    // vector GEPs with a scalar base: splat the base
    var geps: i32[>..<] = [];
    each_inst(fv) { i => if iop(i) == OP_GEP { geps.push(i); } };
    for g in geps {
        var vf: i64 = 0;
        for k in nops(g) { let t = vals[op(g, k)].ty; if ty_is_vector(t) { vf = ty_count(t); } }
        if !ty_is_vector(vals[op(g, 0)].ty) && vf != 0 {
            let base = op(g, 0);
            if is_constant(base) { rs_np("splatting a constant GEP base"); }
            let vt = ty_vector(vals[base].ty, vf, false);
            let dl = inst_get_md(g, 0);
            let ie = create_inst(OP_INSERTELEMENT, vt, [c_poison(vt), base, c_int(ty_int(64), 0)]);
            inst_insert_before(ie, g);
            set_name(ie, ".splatinsert");
            let sv = create_shuffle_zero(ie, vf);
            inst_insert_before(sv, g);
            set_name(sv, ".splat");
            if dl >= 0 { inst_set_md(ie, 0, dl); inst_set_md(sv, 0, dl); }
            set_op(g, 0, sv);
            changed = true;
        }
    }
    hm_clear(dv_cache);
    hm_clear(kb_map);
    if intrs.len > 0 && rs_inline_get_base_and_offset(fv, intrs) { changed = true; }
    if pp.len > 0 && rs_insert_parse_points(fv, pp) { changed = true; }
    return changed;
}
// shufflevector %v, poison, zeroinitializer
fn create_shuffle_zero(v: i32, n: i64) -> i32 {
    let vt = vals[v].ty;
    let rt = ty_vector(ty_elem(vt), n, false);
    let sv = create_inst(OP_SHUFFLEVECTOR, rt, [v, c_poison(vt)]);
    let at = ints.len as i32;
    for k in n { ints.push(0); }
    insts[inst_of(sv)].aux = at;
    insts[inst_of(sv)].naux = n as i32;
    return sv;
}

// ---------------------------------------------------------------------------------------------
// stripNonValidData

fn rs_strip_kinds() -> i64[6] { [AK_Dereferenceable, AK_DereferenceableOrNull, AK_ReadNone, AK_ReadOnly, AK_WriteOnly, AK_NoAlias] }
fn rs_strip_set(s: i32) -> i32 {
    if s == 0 { return 0; }
    var keep: i32[>..<] = [];
    var changed = false;
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        let kind = attrs[a].kind as i64;
        if kind == AK_Dereferenceable || kind == AK_DereferenceableOrNull || kind == AK_ReadNone || kind == AK_ReadOnly ||
           kind == AK_WriteOnly || kind == AK_NoAlias || kind == AK_NoFree { changed = true; continue; }
        keep.push(a);
    }
    if !changed { return s; }
    return aset_get(keep);
}
fn rs_strip_fn_set(s: i32) -> i32 {
    if s == 0 { return 0; }
    var keep: i32[>..<] = [];
    var changed = false;
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        let kind = attrs[a].kind as i64;
        if kind == AK_Memory || kind == AK_NoSync || kind == AK_NoFree { changed = true; continue; }
        keep.push(a);
    }
    if !changed { return s; }
    return aset_get(keep);
}
// the attribute list with the pointer parameters' / return's / function's attributes stripped
fn rs_strip_alist(l: i32, arg_ty: i32[>..<]&, ret_ptr: bool, strip_fn: bool) -> i32 {
    if l == 0 { return 0; }
    var sets: i32[>..<] = [];
    let n = alists[l].n as i64;
    for k in n { sets.push(alist_runs[alists[l].at + k]); }
    if strip_fn && sets.len > 0 { sets[0] = rs_strip_fn_set(sets[0]); }
    if ret_ptr && sets.len > 1 { sets[1] = rs_strip_set(sets[1]); }
    for i in arg_ty.len {
        if 2 + i < sets.len && types[arg_ty[i]].kind == TK_PTR { sets[2 + i] = rs_strip_set(sets[2 + i]); }
    }
    return alist_get(sets);
}
fn rs_strip_prototype(f: i32) {
    let g = glob_of(f);
    let id = func_iid(f);
    if id != 0 {
        globs[g].attrs = intr_attributes(id, globs[g].vty);
        return;
    }
    var at: i32[>..<] = [];
    for k in func_nargs(f) { at.push(vals[func_arg(f, k)].ty); }
    let rt = ty_fn_ret(globs[g].vty);
    globs[g].attrs = rs_strip_alist(globs[g].attrs, at, types[rt].kind == TK_PTR, true);
}
fn rs_strip_body(f: i32) {
    if func_is_decl(f) { return; }
    let keep_names: const u8[:][] = ["tbaa", "range", "alias.scope", "nontemporal", "nonnull", "align", "type"];
    var keep: i32[>..<] = [];
    for nm in keep_names { keep.push(md_kind_id(nm)); }
    let tbaa = md_kind_id("tbaa");
    var inv: i32[>..<] = [];
    each_inst(f) { i =>
        if inst_iid(i) == IID_invariant_start { inv.push(i); }
        else {
            let tag = inst_get_md(i, tbaa);
            if tag >= 0 { let mt = rs_mutable_tbaa(tag); if mt >= 0 { inst_set_md(i, tbaa, mt); } }
            if iop(i) == OP_LOAD || iop(i) == OP_STORE {
                // dropUnknownNonDebugMetadata(ValidMetadataAfterRS4GC)
                let ii = inst_of(i);
                var drop: i32[>..<] = [];
                for k in insts[ii].nmd as i64 {
                    let kind = md_att[insts[ii].md + 2 * k];
                    if kind != 0 && !lst_has(keep, kind) { drop.push(kind); }
                }
                for kd in drop { inst_set_md(i, kd, -1); }
            }
            if is_callbase(i) {
                var at: i32[>..<] = [];
                for k in cb_nargs(i) { at.push(vals[cb_arg(i, k)].ty); }
                insts[inst_of(i)].attrs = rs_strip_alist(insts[inst_of(i)].attrs, at, types[vals[i].ty].kind == TK_PTR, false);
            }
        }
    };
    for ii in inv {
        rauw(ii, c_poison(vals[ii].ty));
        inst_erase_from_parent(ii);
    }
}
// MDBuilder::createMutableTBAAAccessTag: only an immutable tag changes
fn rs_check_mutable_tbaa(tag: i32) {
    let n = mds[tag].nops as i64;
    if n < 3 { return; }
    let access = md_op(tag, 1);
    let new_format = access >= 0 && mds[access].nops > 0 && md_op(access, 0) >= 0 && mds[md_op(access, 0)].kind != MK_STRING;
    let flag_op: i64 = if new_format { 4 } else { 3 };
    if n <= flag_op { return; }
    let fl = md_op(tag, flag_op);
    if fl >= 0 && mds[fl].kind == MK_VALUE && !is_null_value(mds[fl].extra) { rs_mutable_tag_pending = true; }
}
var rs_mutable_tag_pending = false;
// createMutableTBAAAccessTag(Tag): the tag without the immutability flag (createTBAAStructTagNode /
// createTBAAAccessTag), -1 when Tag is already mutable
fn rs_mutable_tbaa(tag: i32) -> i32 {
    let n = mds[tag].nops as i64;
    if n < 3 { return -1; }
    let access = md_op(tag, 1);
    let new_format = access >= 0 && mds[access].nops > 0 && md_op(access, 0) >= 0 && mds[md_op(access, 0)].kind != MK_STRING;
    let flag_op: i64 = if new_format { 4 } else { 3 };
    if n <= flag_op { return -1; }
    let fl = md_op(tag, flag_op);
    if fl < 0 || mds[fl].kind != MK_VALUE || is_null_value(mds[fl].extra) { return -1; }
    var opsv: i32[>..<] = [];
    opsv.push(md_op(tag, 0));
    opsv.push(md_op(tag, 1));
    opsv.push(md_op(tag, 2));
    if new_format { opsv.push(md_op(tag, 3)); }
    return md_get(MK_TUPLE, -1, opsv, false);
}

// RewriteStatepointsForGC::run
fn rewrite_statepoints_run(m: i32) -> u32 {
    rsv_reset();
    var changed = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let nf = globs[glob_of(f)].next;
        if !func_is_decl(f) && rs_should_rewrite(f) {
            dt_get(f, DT_DOM);
            if rs_run_on_function(f) { changed = true; }
        }
        f = nf;
    }
    if !changed { return PA_ALL; }
    f = modules[m].first_func;
    while f >= 0 { rs_strip_prototype(f); f = globs[glob_of(f)].next; }
    f = modules[m].first_func;
    while f >= 0 { rs_strip_body(f); f = globs[glob_of(f)].next; }
    return PA_NONE;
}
