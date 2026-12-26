// pgo_icp: indirect call promotion from value profiles (pgo-icall-prom, PGOIndirectCallPromotion) and the
// CallPromotionUtils it uses. Ported from llvm/lib/Transforms/Instrumentation/IndirectCallPromotion.cpp
// (promoteIndirectCalls, IndirectCallPromoter::processFunction, getPromotionCandidatesForCallSite,
// isValidTarget, tryToPromoteWithFuncCmp, updateFuncValueProfiles, pgo::promoteIndirectCall,
// createBranchWeights), llvm/lib/Analysis/IndirectCallPromotionAnalysis.cpp
// (getPromotionCandidatesForInstruction, getProfitablePromotionCandidates, isPromotionProfitable),
// llvm/lib/Transforms/Utils/CallPromotionUtils.cpp (versionCallSite, versionCallSiteWithCond, fixupPHINodeFor*,
// createRetPHINode, createRetBitCast, isLegalToPromote, promoteCall, promoteCallWithIfThenElse),
// llvm/lib/Transforms/Utils/BasicBlockUtils.cpp (SplitBlockAndInsertIfThenElse without a DTU),
// llvm/lib/ProfileData/InstrProf.cpp (InstrProfSymtab::create / addFuncWithName / getCanonicalName / getFunction,
// getValueProfDataFromInst, mayHaveValueProfileOfKind) and llvm/lib/IR/ProfDataUtils.cpp (fitWeights).
//
// Not ported (fail loudly): -enable-vtable-profile-use (vtable comparison), two different functions with one
// PGO-name MD5 in the symtab (LLVM's unstable sort picks one), return type casts on invokes.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import datalayout;
import psi;
import ipoutil;
import md5;
import constfold;
import sroa;
import breakcrit;
import simplifycfg;
import cfgutil;
import pgo_gen;
import pgo_use;
import ic;

fn icp_np(what: const u8[:]) { fatal(str("opt: pgo-icall-prom: ", what, " is not implemented yet in the Goose opt")); }

// ---------------------------------------------------------------------------------------------
// InstrProfSymtab (functions only): MD5 of the PGO names -> function

var icp_sym_hash: u64[>..<];
var icp_sym_fn: i32[>..<];

// getIRPGOFuncName / getPGOFuncName with InLTO: the PGOFuncName metadata, else the plain name
fn icp_pgo_name(f: i32, in_lto: bool, legacy: bool, out: u8[>..]&) {
    out.clear();
    if !in_lto {
        if legacy { pg_legacy_func_name(f, out); } else { pg_irpgo_func_name(f, out); }
        return;
    }
    let k = md_kind_id("PGOFuncName");
    let g = glob_of(f);
    for j in globs[g].nmd {
        if md_att[globs[g].md + 2 * j] == k {
            let n = md_att[globs[g].md + 2 * j + 1];
            out.append(sbytes(mds[md_op(n, 0)].extra));
            return;
        }
    }
    var nm = val_name(f);
    if nm.len > 0 && nm[0] == 1 { nm = nm[1..]; }
    out.append(nm);
}
// FunctionSamples::getCanonicalFnName(Name, {".llvm.", ".part."}, "selected")
fn icp_canonical(name: const u8[:]) -> const u8[:] {
    var cand = name;
    for suf in [".llvm.", ".part."] {
        var it: i64 = -1;
        if cand.len >= suf.len {
            var p = cand.len - suf.len;
            while p >= 0 { if cand[p..p + suf.len] == suf { it = p; break; } p--; }
        }
        if it < 0 { continue; }
        var dit: i64 = -1;
        var q = cand.len - 1;
        while q >= 0 { if cand[q] == '.' { dit = q; break; } q--; }
        if dit == it || dit == it + suf.len - 1 { cand = cand[..it]; }
    }
    return cand;
}
// addFuncWithName(F, PGOFuncName, AddCanonical = true)
fn icp_add_func_with_name(f: i32, name: const u8[:]) {
    icp_sym_hash.push(md5_hash_u64(name));
    icp_sym_fn.push(f);
    let c = icp_canonical(name);
    if c.len != name.len { icp_sym_hash.push(md5_hash_u64(c)); icp_sym_fn.push(f); }
}
// InstrProfSymtab::create(M, InLTO)
fn icp_symtab_create(m: i32, in_lto: bool) {
    icp_sym_hash.clear(); icp_sym_fn.clear();
    var a: u8[>..] = [];
    var b: u8[>..] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if val_name(f).len > 0 {
            icp_pgo_name(f, in_lto, false, a);
            icp_add_func_with_name(f, a[..]);
            icp_pgo_name(f, in_lto, true, b);
            if a[..] != b[..] { icp_add_func_with_name(f, b[..]); }
        }
        f = globs[glob_of(f)].next;
    }
}
// getFunction(FuncMD5Hash): -1 if none
fn icp_symtab_get(h: u64) -> i32 {
    var r: i32 = -1;
    for k in icp_sym_hash.len {
        if icp_sym_hash[k] != h { continue; }
        if r >= 0 && r != icp_sym_fn[k] { icp_np("two functions with one PGO-name MD5 in the InstrProfSymtab"); }
        r = icp_sym_fn[k];
    }
    return r;
}

// ---------------------------------------------------------------------------------------------
// CallPromotionUtils

// CastInst::isBitOrNoopPointerCastable(SrcTy, DestTy, DL)
fn icp_bit_or_noop_ptr_castable(s0: i32, d0: i32) -> bool {
    var s = s0;
    var d = d0;
    if ty_kind(s) == TK_PTR && ty_is_int(d) { return ty_bits(d) == dl_ptr(ty_bits(s)).bits; }
    if ty_kind(d) == TK_PTR && ty_is_int(s) { return ty_bits(s) == dl_ptr(ty_bits(d)).bits; }
    // isBitCastable
    if s == d { return true; }
    if ty_is_vector(s) && ty_is_vector(d) && ty_count(s) == ty_count(d) && ty_kind(s) == ty_kind(d) { s = ty_scalar(s); d = ty_scalar(d); }
    if ty_kind(d) == TK_PTR && ty_kind(s) == TK_PTR { return ty_bits(s) == ty_bits(d); }
    let sb = icp_prim_bits(s0);
    let db = icp_prim_bits(d0);
    if sb == 0 || db == 0 { return false; }
    return sb == db;
}
// Type::getPrimitiveSizeInBits (0 for pointers, aggregates)
fn icp_prim_bits(t: i32) -> i64 {
    let e = ty_scalar(t);
    var b: i64 = 0;
    if ty_is_int(e) { b = ty_bits(e); } else if ty_is_fp(e) { b = ic::ty_prim_bits(e); }
    return if ty_is_vector(t) { b * ty_count(t) } else { b };
}

// isLegalToPromote(CB, Callee): "" if legal, else the reason
fn icp_legal_to_promote(cb: i32, f: i32) -> const u8[:] {
    let fty = globs[glob_of(f)].vty;
    let crt = vals[cb].ty;
    let frt = ty_fn_ret(fty);
    if crt != frt && !icp_bit_or_noop_ptr_castable(frt, crt) { return "Return type mismatch"; }
    let np = ty_fn_nparams(fty);
    let na = cb_nargs(cb);
    if na != np && !ty_fn_vararg(fty) { return "The number of arguments mismatch"; }
    let cal = insts[inst_of(cb)].attrs;
    for k in np {
        if fn_has(f, k + 2, AK_ByVal) != aset_has(alist_param(cal, k), AK_ByVal) { return "byval mismatch"; }
        if fn_has(f, k + 2, AK_InAlloca) != aset_has(alist_param(cal, k), AK_InAlloca) { return "inalloca mismatch"; }
        let ft = ty_fn_param(fty, k);
        let at = vals[cb_arg(cb, k)].ty;
        if ft == at { continue; }
        if !icp_bit_or_noop_ptr_castable(at, ft) { return "Argument type mismatch"; }
        if ic::call_is_musttail(cb) {
            if ty_kind(ft) != TK_PTR || ty_kind(at) != TK_PTR || ty_bits(ft) != ty_bits(at) { return "Musttail call Argument type mismatch"; }
        }
    }
    for k in np..na { if call_param_has_attr(cb, k, AK_StructRet) { return "SRet arg to vararg function"; } }
    let x = aset_find_str(alist_fn(func_attrs(f)), "target-features");
    if x >= 0 && attrs[x].sval >= 0 {
        let y = aset_find_str(alist_fn(func_attrs(inst_func(cb))), "target-features");
        let cf = if y >= 0 && attrs[y].sval >= 0 { sbytes(attrs[y].sval) } else { "" };
        let fs = sbytes(attrs[x].sval);
        var st: i64 = 0;
        for j in 0..fs.len + 1 {
            if j == fs.len || fs[j] == ',' {
                let feat = fs[st..j];
                if feat.len > 0 && feat[0] == '+' && !str_contains(cf, feat) { return "Incompatible target features"; }
                st = j + 1;
            }
        }
    }
    return "";
}

// CastInst::CreateBitOrPointerCast(V, Ty, "", Before)
fn icp_bit_or_ptr_cast(v: i32, t: i32, before: i32) -> i32 {
    let st = vals[v].ty;
    let o = if ty_kind(st) == TK_PTR && ty_is_int(t) { OP_PTRTOINT } else if ty_is_int(st) && ty_kind(t) == TK_PTR { OP_INTTOPTR } else { OP_BITCAST };
    let c = create_inst(o, t, [v]);
    inst_insert_before(c, before);
    return c;
}
// User::replaceUsesOfWith(From, To) for an instruction
fn icp_replace_uses_of_with(u: i32, from: i32, to: i32) {
    for k in nops(u) { if op(u, k) == from { set_op(u, k, to); } }
}
// the users of v, in use-list order (SmallVector(V->users()))
fn icp_users(v: i32, out: i32[>..<]&) {
    out.clear();
    var u = first_use(v);
    while u >= 0 { out.push(uses[u].user); u = use_next(u); }
}

// promoteCall(CB, Callee)
fn icp_promote_call(cb: i32, f: i32) -> i32 {
    set_op(cb, nops(cb) - 1, f);
    inst_erase_md(cb, MDK_PROF);
    inst_erase_md(cb, MDK_CALLEES);
    let fty = globs[glob_of(f)].vty;
    if insts[inst_of(cb)].ty2 == fty { return cb; }
    let csrt = vals[cb].ty;
    let fret = ty_fn_ret(fty);
    insts[inst_of(cb)].ty2 = fty;
    let pal = insts[inst_of(cb)].attrs;
    var new_args: i32[>..<] = [];
    var changed = false;
    for k in ty_fn_nparams(fty) {
        let a = cb_arg(cb, k);
        let ft = ty_fn_param(fty, k);
        if ft != vals[a].ty {
            let c = icp_bit_or_ptr_cast(a, ft, cb);
            set_op(cb, k, c);
            var s = ic::aset_remove_incompatible(ft, alist_param(pal, k), 3);
            if aset_has(s, AK_ByVal) || aset_has(s, AK_InAlloca) { icp_np("promoteCall of a byval / inalloca argument with a different type"); }
            new_args.push(s);
            changed = true;
        } else { new_args.push(alist_param(pal, k)); }
    }
    var rs = alist_ret(pal);
    if csrt != T_VOID && csrt != fret {
        // createRetBitCast
        if iop(cb) != OP_CALL { icp_np("promoteCall of an invoke with a different return type"); }
        var us: i32[>..<] = [];
        icp_users(cb, us);
        vals[cb].ty = fret as u16 in types;
        let c = create_inst(if ty_kind(fret) == TK_PTR && ty_is_int(csrt) { OP_PTRTOINT } else if ty_is_int(fret) && ty_kind(csrt) == TK_PTR { OP_INTTOPTR } else { OP_BITCAST }, csrt, [cb]);
        inst_insert_after(c, cb);
        for u in us { icp_replace_uses_of_with(u, cb, c); }
        rs = ic::aset_remove_incompatible(fret, rs, 3);
        changed = true;
    }
    if changed {
        var sets: i32[>..<] = [];
        sets.push(alist_fn(pal));
        sets.push(rs);
        for s in new_args { sets.push(s); }
        insts[inst_of(cb)].attrs = alist_get(sets);
    }
    return cb;
}

// SplitBlockAndInsertIfThenElse(Cond, SplitBefore, &ThenTerm, &ElseTerm, BranchWeights): (then, else, tail)
fn icp_split_if_then_else(cond: i32, at: i32, weights: i32) -> i32, i32, i32 {
    let head = inst_parent(at);
    let fv = block_func(head);
    let tail = split_block(head, at, "");
    let dl = inst_get_md(at, MDK_DBG);
    let thenb = create_block_before(fv, tail, "");
    let tbr = create_inst(OP_BR, T_VOID, [tail]);
    block_append_inst(thenb, tbr);
    if dl >= 0 { inst_set_md(tbr, MDK_DBG, dl); }
    let elseb = create_block_before(fv, tail, "");
    let ebr = create_inst(OP_BR, T_VOID, [tail]);
    block_append_inst(elseb, ebr);
    if dl >= 0 { inst_set_md(ebr, MDK_DBG, dl); }
    let hbr = block_terminator(head);
    let nt = create_inst(OP_CONDBR, T_VOID, [cond, thenb, elseb]);
    if weights >= 0 { inst_set_md(nt, MDK_PROF, weights); }
    let odl = inst_get_md(hbr, MDK_DBG);
    inst_insert_before(nt, hbr);
    if odl >= 0 { inst_set_md(nt, MDK_DBG, odl); }
    inst_erase_from_parent(hbr);
    return thenb, elseb, tail;
}

// versionCallSite(CB, Callee, BranchWeights) + versionCallSiteWithCond: the new direct call
fn icp_version_call_site(cb: i32, f: i32, weights: i32) -> i32 {
    let callee = cb_callee(cb);
    if vals[callee].ty != vals[f].ty { icp_np("versionCallSite with callee pointers in different address spaces"); }
    irb_set_before(cb);
    irb_set_prefix("");
    let c = create_inst(OP_ICMP, T_I1, [callee, f]);
    insts[inst_of(c)].pred = 32;   // ICMP_EQ
    let cond = irb_insert(c, "", false);
    let orig_bb = inst_parent(cb);
    if ic::call_is_musttail(cb) {
        let tt0 = split_block_and_insert_if_then(cond, cb, false, weights);
        set_name(inst_parent(tt0), "if.true.direct_targ");
        let ni0 = inst_clone(cb);
        inst_insert_before(ni0, tt0);
        var nrv = ni0;
        var nx = inst_next(cb);
        if nx >= 0 && iop(nx) == OP_BITCAST {
            let nb = inst_clone(nx);
            icp_replace_uses_of_with(nb, cb, ni0);
            inst_insert_before(nb, tt0);
            nrv = nb;
            nx = inst_next(nx);
        }
        if nx < 0 || iop(nx) != OP_RET { fatal("internal: pgo-icall-prom: musttail call must precede a ret with an optional bitcast"); }
        let nr = inst_clone(nx);
        if nops(nx) > 0 { icp_replace_uses_of_with(nr, op(nx, 0), nrv); }
        inst_insert_before(nr, tt0);
        inst_erase_from_parent(tt0);
        return ni0;
    }
    let thenb, elseb, merge = icp_split_if_then_else(cond, cb, weights);
    set_name(thenb, "if.true.direct_targ");
    set_name(elseb, "if.false.orig_indirect");
    set_name(merge, "if.end.icp");
    let tt = block_terminator(thenb);
    let et = block_terminator(elseb);
    let ni = inst_clone(cb);
    inst_move_before(cb, et);
    inst_insert_before(ni, tt);
    if iop(cb) == OP_INVOKE {
        inst_erase_from_parent(tt);
        inst_erase_from_parent(et);
        let nd = invoke_normal_dest(cb);
        let br = create_inst(OP_BR, T_VOID, [nd]);
        block_append_inst(merge, br);
        if irb_dl >= 0 { inst_set_md(br, MDK_DBG, irb_dl); }
        // fixupPHINodeForNormalDest(OrigInvoke, OrigBlock, MergeBlock)
        var p = block_first(nd);
        while p >= 0 && iop(p) == OP_PHI {
            let k = phi_block_index(p, orig_bb);
            if k >= 0 { phi_set_block(p, k, merge); }
            p = inst_next(p);
        }
        // fixupPHINodeForUnwindDest(OrigInvoke, MergeBlock, ThenBlock, ElseBlock)
        let ud = invoke_unwind_dest(cb);
        p = block_first(ud);
        while p >= 0 && iop(p) == OP_PHI {
            let k = phi_block_index(p, merge);
            if k >= 0 {
                let v = phi_value(p, k);
                phi_set_block(p, k, thenb);
                phi_add_incoming(p, v, elseb);
            }
            p = inst_next(p);
        }
        set_op(cb, nops(cb) - 3, merge);
        set_op(ni, nops(ni) - 3, merge);
    }
    // createRetPHINode
    if vals[cb].ty != T_VOID && first_use(cb) >= 0 {
        let first = block_first(merge);
        let phi = create_inst(OP_PHI, vals[cb].ty, []);
        if first >= 0 { inst_insert_before(phi, first); } else { block_append_inst(merge, phi); }
        let pdl = if first >= 0 { inst_get_md(first, MDK_DBG) } else { irb_dl };
        if pdl >= 0 { inst_set_md(phi, MDK_DBG, pdl); }
        var us: i32[>..<] = [];
        icp_users(cb, us);
        for u in us { icp_replace_uses_of_with(u, cb, phi); }
        phi_add_incoming(phi, cb, inst_parent(cb));
        phi_add_incoming(phi, ni, inst_parent(ni));
    }
    return ni;
}

// ---------------------------------------------------------------------------------------------
// IndirectCallPromoter

var icp_vd_val: u64[>..<];   // ValueDataArray of the current call site
var icp_vd_cnt: u64[>..<];
var icp_ncallsites: i64 = 0;   // NumOfPGOICallsites
var icp_npromoted: i64 = 0;    // NumOfPGOICallPromotion

// getValueProfDataFromInst(Inst, IPVK_IndirectCallTarget, MaxNumValueData, TotalC): false if none
fn icp_value_prof_data(i: i32, maxn: i64) -> bool, u64 {
    icp_vd_val.clear(); icp_vd_cnt.clear();
    let md = inst_get_md(i, MDK_PROF);
    if md < 0 || mds[md].nops < 5 { return false, 0; }
    if !pd_md_string_is(md_op(md, 0), "VP") { return false, 0; }
    let ko = md_op(md, 1);
    if ko < 0 || mds[ko].kind != MK_VALUE || vals[mds[ko].extra].kind != VK_CINT || cint_lo(mds[ko].extra) != 0 { return false, 0; }
    let to = md_op(md, 2);
    if to < 0 || mds[to].kind != MK_VALUE || vals[mds[to].extra].kind != VK_CINT { return false, 0; }
    let total = cint_lo(mds[to].extra);
    let n = mds[md].nops as i64;
    var k: i64 = 3;
    while k < n {
        if icp_vd_val.len >= maxn { break; }
        let vo = md_op(md, k);
        let co = if k + 1 < n { md_op(md, k + 1) } else { -1 };
        if vo < 0 || co < 0 || mds[vo].kind != MK_VALUE || mds[co].kind != MK_VALUE || vals[mds[vo].extra].kind != VK_CINT ||
           vals[mds[co].extra].kind != VK_CINT {
            icp_vd_val.clear(); icp_vd_cnt.clear();
            return true, total;
        }
        let c = cint_lo(mds[co].extra);
        k += 2;
        if c == 0xFFFFFFFFFFFFFFFF { continue; }   // NOMORE_ICP_MAGICNUM
        icp_vd_val.push(cint_lo(mds[vo].extra));
        icp_vd_cnt.push(c);
    }
    return true, total;
}

// isPromotionProfitable
fn icp_profitable(c: u64, total: u64, remaining: u64) -> bool {
    c >= flag_u64("icp-minimum-count-threshold", 0) && c * 100 >= flag_u64("icp-remaining-percent-threshold", 30) * remaining &&
        c * 100 >= flag_u64("icp-total-percent-threshold", 5) * total
}
// getPromotionCandidatesForInstruction: NumCandidates, TotalCount
fn icp_candidates_for_instruction(i: i32) -> i64, u64 {
    let maxp = flag_int("icp-max-prom", 3);
    let has, total = icp_value_prof_data(i, maxp);
    if icp_vd_val.len == 0 { return 0, total; }
    var rem = total;
    var k: i64 = 0;
    while k < maxp && k < icp_vd_val.len {
        let c = icp_vd_cnt[k];
        if !icp_profitable(c, total, rem) { return k, total; }
        rem = rem - c;
        k++;
    }
    return k, total;
}

// createBranchWeights(Context, TrueWeight, FalseWeight)
fn icp_branch_weights(t: u64, f: u64) -> i32 {
    let mx = if t > f { t } else { f };
    let scale: u64 = if mx < 0xFFFFFFFF { 1 } else { mx / 0xFFFFFFFF + 1 };
    let a = c_int(T_I32, (t / scale) as! i64);
    let b = c_int(T_I32, (f / scale) as! i64);
    return md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(a), md_value(b)], false);
}

// pgo::promoteIndirectCall(CB, DirectCallee, Count, TotalCount, AttachProfToDirectCall)
fn icp_promote_indirect_call(cb: i32, f: i32, count: u64, total: u64, attach: bool) -> i32 {
    let ni = icp_promote_call(icp_version_call_site(cb, f, icp_branch_weights(count, total - count)), f);
    if attach {
        // setFittedBranchWeights(NewInst, {Count})
        var w = count;
        if w > 0xFFFFFFFF {
            var lz: u64 = 0;
            var x = w;
            while (x & 0x8000000000000000) == 0 { x = x << 1; lz++; }
            w = w >> (32 - lz);
        }
        let c = c_int(T_I32, w as! i64);
        inst_set_md(ni, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c)], false));
    }
    return ni;
}

// updateFuncValueProfiles(CB, CallVDs, TotalCount, MaxMDCount)
fn icp_update_func_value_profiles(cb: i32, total: u64, max_md: i64) {
    inst_erase_md(cb, MDK_PROF);
    // stable_sort by Count, descending
    let n = icp_vd_val.len;
    var a: i64 = 1;
    while a < n {
        var b = a;
        while b > 0 && icp_vd_cnt[b] > icp_vd_cnt[b - 1] {
            let tc = icp_vd_cnt[b]; icp_vd_cnt[b] = icp_vd_cnt[b - 1]; icp_vd_cnt[b - 1] = tc;
            let tv = icp_vd_val[b]; icp_vd_val[b] = icp_vd_val[b - 1]; icp_vd_val[b - 1] = tv;
            b--;
        }
        a++;
    }
    var m: i64 = 0;
    while m < n && icp_vd_cnt[m] > 0 { m++; }
    if total == 0 { return; }
    // annotateValueSite(M, CB, VDs, TotalCount, IPVK_IndirectCallTarget, MaxMDCount)
    if m == 0 { return; }
    var opsv: i32[>..<] = [];
    opsv.push(md_string("VP"));
    opsv.push(md_value(c_int(T_I32, 0)));
    opsv.push(md_value(c_int(T_I64, total as! i64)));
    var mdc = max_md;
    var zero: u64 = 0;
    var seen: u64[>..<] = [];
    for j in m {
        let v = icp_vd_val[j];
        let c = icp_vd_cnt[j];
        var dup = false;
        for x in seen { if x == v { dup = true; } }
        if !dup { seen.push(v); }
        if v != 0 && dup { continue; }
        if v == 0 { zero = zero + c; }
        else { opsv.push(md_value(c_int(T_I64, v as! i64))); opsv.push(md_value(c_int(T_I64, c as! i64))); }
        mdc = mdc - 1;
        if mdc == 0 { break; }
    }
    if zero != 0 { opsv.push(md_value(c_int(T_I64, 0))); opsv.push(md_value(c_int(T_I64, zero as! i64))); }
    if opsv.len >= 5 { inst_set_md(cb, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false)); }
}

// processFunction(PSI)
fn icp_process_function(fv: i32, sample_pgo: bool) -> bool {
    var changed = false;
    var calls: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if is_callbase(i) && pg_is_indirect_call(i) { calls.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    for cb in calls {
        let ncand, total0 = icp_candidates_for_instruction(cb);
        if ncand == 0 { continue; }
        if psi_has_summary {
            if psi_is_cold_count(total0) { continue; }
            if flag_bool("icp-allow-hot-only", true) && !psi_is_hot_count(total0) { continue; }
        }
        // getPromotionCandidatesForCallSite
        var cand_f: i32[>..<] = [];
        var cand_c: u64[>..<] = [];
        var cand_i: i64[>..<] = [];
        icp_ncallsites++;
        let skip = flag_int("icp-csskip", 0);
        if !(skip != 0 && icp_ncallsites <= skip) {
            for k in ncand {
                let c = icp_vd_cnt[k];
                let target = icp_vd_val[k];
                if flag_bool("icp-invoke-only", false) && iop(cb) == OP_CALL { break; }
                if flag_bool("icp-call-only", false) && iop(cb) == OP_INVOKE { break; }
                let cutoff = flag_int("icp-cutoff", 0);
                if cutoff != 0 && icp_npromoted >= cutoff { break; }
                let tf = icp_symtab_get(target);
                // isValidTarget
                var ok = tf >= 0;
                if ok && !flag_bool("icp-allow-decls", false) && func_is_decl(tf) { ok = false; }
                if ok && icp_legal_to_promote(cb, tf).len > 0 { ok = false; }
                if !ok { if flag_bool("icp-allow-candidate-skip", false) { continue; } else { break; } }
                cand_f.push(tf); cand_c.push(c); cand_i.push(k);
            }
        }
        // tryToPromoteWithFuncCmp
        var total = total0;
        var np: i64 = 0;
        for j in cand_f.len {
            let fc = cand_c[j];
            icp_promote_indirect_call(cb, cand_f[j], fc, total, sample_pgo);
            total = total - fc;
            icp_npromoted++;
            np++;
            icp_vd_cnt[cand_i[j]] = 0;
        }
        if np == 0 { continue; }
        icp_update_func_value_profiles(cb, total, ncand);
        changed = true;
    }
    return changed;
}

// PGOIndirectCallPromotion::run / promoteIndirectCalls
fn pgo_icp_run(m: i32, in_lto0: bool, sample0: bool) -> bool {
    psi_get(m);
    if flag_bool("disable-icp", false) { return false; }
    if flag_bool("enable-vtable-profile-use", false) { icp_np("-enable-vtable-profile-use (vtable comparison)"); }
    let in_lto = in_lto0 || flag_bool("icp-lto", false);
    let sample = sample0 || flag_bool("icp-samplepgo", false);
    pg_set_module(m);
    icp_symtab_create(m, in_lto);
    icp_ncallsites = 0;
    icp_npromoted = 0;
    let saved_dtu = cu_dtu;
    cu_dtu = false;
    var changed = false;
    var fns: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 { fns.push(f); f = globs[glob_of(f)].next; }
    for fv in fns {
        if func_is_decl(fv) || func_has_fn_attr(fv, AK_OptimizeNone) { continue; }
        if icp_process_function(fv, sample) { changed = true; }
        let cutoff = flag_int("icp-cutoff", 0);
        if cutoff != 0 && icp_npromoted >= cutoff { break; }
    }
    cu_dtu = saved_dtu;
    return changed;
}
