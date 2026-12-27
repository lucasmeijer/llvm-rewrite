// Attributor::registerFunctionSignatureRewrite and Attributor::rewriteFunctionSignatures of
// llvm/lib/Transforms/IPO/Attributor.cpp, with the ArgumentReplacementInfo repair callbacks of
// AAPrivatizablePtrArgument::manifest (createInitialization, createReplacementValues, constructPointer) from
// llvm/lib/Transforms/IPO/AttributorAttributes.cpp and CallGraphUpdater::replaceFunctionWith
// (llvm/lib/Transforms/Utils/CallGraphUpdater.cpp). The function / call creation helpers are ipo_args.goose's.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import datalayout;
import dinfo;
import memloc;
import build_libcalls;
import attributor;
import attributor_query;
import attributor_cleanup;
import attributor_ptr;
import attributor_priv;
import ipo_args;
import ipo_globals;
import argpromotion;
import simplifycfg;
import lcg;
import jt;
import ic;

// The ArgumentReplacementInfos: one row per registration (rw_live: not replaced by a better one)
var rw_fn: i32[>..];
var rw_argno: i64[>..];
var rw_types: i32[>..];     // pool vector of the replacement types (-1: none)
var rw_kind: u8[>..];       // ARI_NONE (no repair callbacks) or ARI_PRIV
var rw_aa: i32[>..];        // the AAPrivatizablePtr
var rw_align_aa: i32[>..];  // its AAAlign of the argument (-1: none)
var rw_tails: i32[>..];     // pool vector of its function's tail calls
var rw_idx: u32 = 0;        // (function, argument number) -> live row
var rw_names: u32 = 0;      // (function, hash of a requested name) -> the rewritten function that created it
var rw_cur: i32 = -1;       // the function being rewritten

// LLVM rewrites the functions in the order of a DenseMap keyed by Function pointers: when the rewrites of two
// functions ask for the same new name in one function, which one is uniqued depends on that order
fn rw_check_name_order(f: i32, nm: const u8[:]) {
    var h: u64 = 14695981039346656037;
    for c in nm { h = (h ^ (c as u64)) * 1099511628211; }
    let key = h ^ ((f as u64) * 0x9E3779B97F4A7C15);
    let prev = ah_get(rw_names, key, -1);
    if prev >= 0 && prev != rw_cur as i64 { atr_not_ported("rewriteFunctionSignatures of several functions creating the same value name (LLVM's order is that of Function pointers)"); }
    ah_set(rw_names, key, rw_cur as i64);
}

fn rw_reset() {
    rw_fn.clear(); rw_argno.clear(); rw_types.clear(); rw_kind.clear(); rw_aa.clear(); rw_align_aa.clear(); rw_tails.clear();
    rw_idx = ah_new_map(); rw_names = ah_new_map();
}
fn rw_key(f: i32, k: i64) -> u64 { ((f as u64) << 32) | (k as u64) }
fn rw_row(f: i32, k: i64) -> i64 { ah_get(rw_idx, rw_key(f, k), -1) }
fn rw_ntypes(r: i64) -> i64 { av_len(rw_types[r]) }

// registerFunctionSignatureRewrite
fn atr_register_function_signature_rewrite(arg: i32, types: i32, repair: u8, aa: i32, align_aa: i32, tails: i32) -> bool {
    let f = arg_parent(arg);
    let k = arg_no(arg);
    let old = rw_row(f, k);
    if old >= 0 && rw_ntypes(old) <= av_len(types) { return false; }
    let r = rw_fn.len as i64;
    rw_fn.push(f); rw_argno.push(k); rw_types.push(types); rw_kind.push(repair); rw_aa.push(aa);
    rw_align_aa.push(align_aa); rw_tails.push(tails);
    ah_set(rw_idx, rw_key(f, k), r);
    av_insert(at_arg_repl_fns, f as i64);
    return true;
}

// IRBuilder<NoFolder>::CreatePtrAdd(Ptr, getInt64(Offset), Ptr->getName() + ".b" + Offset) before `pos`
fn rw_construct_pointer(base: i32, off: i64, pos: i32, head: bool) -> i32 {
    if off == 0 { return base; }
    let g = create_inst(OP_GEP, vals[base].ty, [base, c_int(T_I64, off)]);
    insts[inst_of(g)].ty2 = ty_int(8);
    var nm: u8[>..] = [];
    nm.append(val_name(base));
    nm.append(".b");
    format(nm, off);
    rw_check_name_order(inst_func(pos), nm);
    if head {
        // the insertion point is getFirstInsertionPt(): its head bit puts the instruction before pos's debug records
        inst_insert_before_head(g, pos);
        set_name(g, nm);
        let d = inst_get_md(pos, 0);
        if d >= 0 { inst_set_md(g, 0, d); }
    } else { ap_builder_insert(g, nm, pos); }
    return g;
}
// the byte offsets of the privatized type's constituents
fn rw_offsets(t: i32, out: i64[>..<]&) {
    out.clear();
    let k = ty_kind(t);
    if k == TK_STRUCT { for u in ty_count(t) { out.push(dl_struct_offset(t, u)); } return; }
    if k == TK_ARRAY { let sz = dl_store_size(ty_elem(t)); for u in ty_count(t) { out.push(u * sz); } return; }
    out.push(0);
}
// the FnRepairCB of AAPrivatizablePtrArgument::manifest
fn rw_priv_callee_repair(r: i64, nf: i32, first: i64) {
    let arg = func_arg(rw_fn[r], rw_argno[r]);
    let pt = priv_ty(rw_aa[r]) as i32;
    let ip = first_insertion_pt(func_entry(nf));
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = pt;
    insts[inst_of(ai)].align = ap_log2a(dl_align(pt, false));
    insts[inst_of(ai)].as_ = dl_alloca_addr_space as i32;
    inst_insert_before_head(ai, ip);
    var nm: u8[>..] = [];
    nm.append(val_name(arg));
    nm.append(".priv");
    set_name(ai, nm);
    // createInitialization
    var offs: i64[>..<] = [];
    rw_offsets(pt, offs);
    for u in offs.len {
        let p = rw_construct_pointer(ai, offs[u], ip, true);
        let v = func_arg(nf, first + u);
        let si = create_inst(OP_STORE, T_VOID, [v, p]);
        insts[inst_of(si)].align = ap_log2a(dl_align(vals[v].ty, true));
        inst_insert_before_head(si, ip);
    }
    var nv = ai;
    if vals[ai].ty != vals[arg].ty {
        nv = create_inst(OP_ADDRSPACECAST, vals[arg].ty, [ai]);
        inst_insert_before_head(nv, ip);
    }
    scf_rauw(arg, nv);
    let tc = rw_tails[r];
    for j in av_len(tc) { insts[inst_of(av_geti(tc, j))].pred = 0; }
}
// the ACSRepairCB of AAPrivatizablePtrArgument::manifest (createReplacementValues)
fn rw_priv_acs_repair(r: i64, cb: i32, out: i32[>..<]&) {
    let pt = priv_ty(rw_aa[r]) as i32;
    let al = rw_align_aa[r];
    if al < 0 { atr_not_ported("AAPrivatizablePtr's rewrite without an AAAlign"); }
    let a = ap_log2a(atr_align_value(aas[al].s.assumed) as i64);
    let base = cb_arg(cb, rw_argno[r]);
    var offs: i64[>..<] = [];
    rw_offsets(pt, offs);
    let k = ty_kind(pt);
    for u in offs.len {
        let et = if k == TK_STRUCT { ty_field(pt, u) } else if k == TK_ARRAY { ty_elem(pt) } else { pt };
        let p = rw_construct_pointer(base, offs[u], cb, false);
        let li = create_inst(OP_LOAD, et, [p]);
        insts[inst_of(li)].align = a;
        inst_insert_before(li, cb);
        out.push(li);
    }
}

// the largest vector width of the new argument types
fn rw_largest_vector_width(tys: i32[>..<]&) -> u64 {
    var largest: u64 = 0;
    for t in tys {
        let k = ty_kind(t);
        if k == TK_FVEC || k == TK_SVEC {
            let w = (ty_count(t) * ic::ty_prim_bits_any(ty_elem(t))) as u64;
            if w > largest { largest = w; }
        }
    }
    return largest;
}
// Value::takeName for instructions and arguments
fn rw_take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { if vals[dst].name >= 0 { set_name(dst, ""); } return; }
    var buf: u8[>..] = [];
    buf.append(sbytes(vals[src].name));
    set_name(src, "");
    set_name(dst, buf);
}

// CallSiteReplacementCreator: the new call site, pushed onto `pairs` after the old one
fn rw_replace_call_site(f: i32, nf: i32, cb: i32, largest: u64, pairs: i32) -> bool {
    let cpal = insts[inst_of(cb)].attrs;
    var args: i32[>..<] = [];
    var sets: i32[>..<] = [];
    sets.push(alist_fn(cpal));
    sets.push(alist_ret(cpal));
    for k in func_nargs(f) {
        let r = rw_row(f, k);
        if r >= 0 {
            if rw_kind[r] == ARI_PRIV { rw_priv_acs_repair(r, cb, args); }
            for j in rw_ntypes(r) { sets.push(0); }
        } else {
            args.push(cb_arg(cb, k));
            sets.push(alist_param(cpal, k));
        }
    }
    let nfty = globs[glob_of(nf)].vty;
    let ncb = ig_create_call_like(cb, nfty, nf, args, cb, -1);
    if iop(cb) == OP_CALL { insts[inst_of(ncb)].pred = insts[inst_of(cb)].pred; }
    ig_copy_prof_dbg(ncb, cb);
    insts[inst_of(ncb)].cc = insts[inst_of(cb)].cc;
    rw_take_name(ncb, cb);
    insts[inst_of(ncb)].attrs = alist_get(sets);
    ap_update_min_legal_vector_width(inst_func(ncb), largest);
    av_push(pairs, cb as i64);
    av_push(pairs, ncb as i64);
    return true;
}

// rewriteFunctionSignatures
recursive fn atr_rewrite_function_signatures() -> bool {
    var changed = false;
    for x in av_len(at_arg_repl_fns) {
        let f = av_geti(at_arg_repl_fns, x);
        if !atr_fn_in_set(f) || av_has(at_deleted_fns, f as i64) { continue; }
        rw_cur = f;
        let g = glob_of(f);
        let pal = globs[g].attrs;
        var tys: i32[>..<] = [];
        var sets: i32[>..<] = [];
        sets.push(alist_fn(pal));
        sets.push(alist_ret(pal));
        for k in func_nargs(f) {
            let r = rw_row(f, k);
            if r >= 0 {
                for j in rw_ntypes(r) { tys.push(av_geti(rw_types[r], j)); sets.push(0); }
            } else {
                tys.push(vals[func_arg(f, k)].ty);
                sets.push(alist_param(pal, k));
            }
        }
        let largest = rw_largest_vector_width(tys);
        let fty = globs[g].vty;
        let nfty = ty_func_of(ty_fn_ret(fty), tys, ty_fn_vararg(fty));
        let nf = ig_new_function(globs[g].module, nfty, gv_linkage(f), ptr_as(vals[f].ty));
        at_functions.push(nf);
        ah_set(at_fn_set, nf as u64, 1);
        ig_insert_global_before(nf, f);
        ig_take_name(nf, f);
        ig_fn_copy_attributes_from(nf, f);
        let sp = dinfo_func_subprogram(f);
        if sp >= 0 { glob_add_md(nf, 0, sp); ap_erase_glob_md(f, 0); }
        globs[glob_of(nf)].attrs = alist_get(sets);
        ap_update_min_legal_vector_width(nf, largest);
        let me = fn_memory_effects(nf);
        if me_get(me, LOC_ARG) != MR_NO {
            var all = true;
            for k in tys.len {
                if ty_is_ptr_or_ptr_vector(tys[k]) && !fn_has(nf, k + 2, AK_ReadNone) { all = false; }
            }
            if all { fn_add_attr(nf, 0, attr_int(AK_Memory, me_without(me, LOC_ARG))); }
        }
        ig_splice_body(nf, f);
        let pairs = av_new();
        var uai = false;
        let ok = atr_check_call_sites_of(f, true, -1, uai, true) { acs => rw_replace_call_site(f, nf, acs.cb, largest, pairs) };
        if !ok { atr_fatal("internal: Attributor: assumed call site replacement to succeed"); }
        // rewire the arguments
        var ni: i64 = 0;
        for k in func_nargs(f) {
            let a = func_arg(f, k);
            let r = rw_row(f, k);
            if r >= 0 {
                if rw_kind[r] == ARI_PRIV { rw_priv_callee_repair(r, nf, ni); }
                if rw_ntypes(r) == 0 { scf_rauw(a, c_poison(vals[a].ty)); }
                ni += rw_ntypes(r);
            } else {
                let na = func_arg(nf, ni);
                rw_take_name(na, a);
                scf_rauw(a, na);
                ni += 1;
            }
        }
        for j in av_len(pairs) / 2 {
            let ocb = av_geti(pairs, 2 * j);
            let ncb = av_geti(pairs, 2 * j + 1);
            av_insert(at_cg_modified, inst_func(ocb) as i64);
            scf_rauw(ocb, ncb);
            scf_erase(ocb);
        }
        // CallGraphUpdater::replaceFunctionWith
        ig_remove_dead_constant_users(f);
        at_cg_replaced.push(f);
        if !at_is_module_pass { let n = lcg_lookup(f); if n >= 0 { lcg_replace_node_function(n, nf); } }
        atr_cg_remove_function(f);
        let mi = av_find(at_cg_modified, f as i64);
        if mi >= 0 { av_erase_at(at_cg_modified, mi); av_insert(at_cg_modified, nf as i64); }
        changed = true;
    }
    return changed;
}
