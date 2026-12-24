// The memory intrinsic loop expansions PreISelIntrinsicLowering uses on X86: llvm.memcpy.inline / llvm.memset.inline
// with a non-constant length and llvm.experimental.memset.pattern (as a loop, or as a memset_pattern16 call).
// Port of llvm/lib/Transforms/Utils/LowerMemIntrinsics.cpp (getAverageMemOpLoopTripCount, insertLoopExpansion,
// createMemCpyLoopUnknownSize, createMemSetLoopUnknownSize, createMemSetPatternLoop, expandMemCpyAsLoop,
// expandMemSetAsLoop, expandMemSetPatternAsLoop) and of the memset.pattern case of
// llvm/lib/CodeGen/PreISelIntrinsicLowering.cpp (getMemSetPattern16Value, expandMemIntrinsicUses).
//
// X86 keeps TargetTransformInfo's default getMemcpyLoopLoweringType (i8), so every loop moves one unit per
// iteration and no residual loop is ever requested; the expansion of constant lengths (createMem*LoopKnownSize,
// only reached for memcpy / memset, which X86 always leaves to the memcpy / memset libcalls) and of memmove are
// not ported. No ScalarEvolution is passed, so the copies can always overlap (no alias scopes).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import analyses;
import datalayout;
import constfold;
import cfold;
import bfi;
import profdata;
import tli;
import gen_tli;
import build_libcalls;
import memintr;
import ipo_globals;
import ic_loadstorealloca;
import sroa;
import tti;

fn lm_np(what: const u8[:]) { fatal(str("pre-isel-intrinsic-lowering: ", what, " is not ported yet")); }

// getAverageMemOpLoopTripCount(I): (has, count)
fn lm_average_trip_count(ci: i32) -> bool, u64 {
    if flag_bool("profcheck-disable-metadata-fixes", false) { return false, 0; }
    let has, ec = bf_entry_count(inst_func(ci));
    if !has || ec == 0 { return false, 0; }
    let len = cb_arg(ci, 2);
    if is_cint(len) {
        if ty_bits(vals[len].ty as i32) > 64 { lm_np("a memory intrinsic length wider than 64 bits"); }
        return true, cint_lo(len);
    }
    // getValueProfDataFromInst(I, IPVK_MemOPSize, UINT32_MAX, Total)
    let m = inst_get_md(ci, MDK_PROF);
    if m < 0 || mds[m].nops < 3 || !pd_md_string_is(md_op(m, 0), "VP") { return false, 0; }
    if !lm_md_is_cint(m, 1) || lm_md_u64(m, 1) != 1 { return false, 0; }
    if !lm_md_is_cint(m, 2) { return false, 0; }
    let total = lm_md_u64(m, 2);
    if total == 0 { return false, 0; }
    var tc: u64 = 0;
    var k: i64 = 3;
    let n = mds[m].nops as i64;
    while k < n {
        if k + 1 >= n || !lm_md_is_cint(m, k) || !lm_md_is_cint(m, k + 1) { tc = 0; break; }
        let v = lm_md_u64(m, k);
        let c = lm_md_u64(m, k + 1);
        if c != 0xFFFFFFFFFFFFFFFF { tc += c * v; }
        k += 2;
    }
    return true, lm_round(1.0 * (tc as f64) / (total as f64));
}
fn lm_md_is_cint(m: i32, k: i64) -> bool {
    let o = md_op(m, k);
    return o >= 0 && mds[o].kind == MK_VALUE && vals[mds[o].extra].kind == VK_CINT;
}
fn lm_md_u64(m: i32, k: i64) -> u64 { pd_md_weight(m, k) }
// std::round to uint64_t
fn lm_round(x: f64) -> u64 {
    if x <= 0.0 { return 0; }
    let f = x as u64;
    return if x - (f as f64) >= 0.5 { f + 1 } else { f };
}

// setExplicitlyUnknownBranchWeightsIfProfiled(I, "lower-mem-intrinsics")
fn lm_unknown_weights(i: i32) {
    if flag_bool("profcheck-disable-metadata-fixes", false) { return; }
    let has, c = bf_entry_count(inst_func(i));
    if !has || c == 0 { return; }
    let ops: i32[2] = [md_string("unknown"), md_string("lower-mem-intrinsics")];
    inst_set_md(i, MDK_PROF, md_get(MK_TUPLE, -1, ops[..], false));
}
// MDBuilder::createLikelyBranchWeights(): (1 << 20) - 1 to 1
fn lm_likely_weights(i: i32) {
    let ws: u64[2] = [(1 << 20) - 1, 1];
    inst_set_md(i, MDK_PROF, pd_create(ws[..], false));
}

fn lm_icmp(p: i64, a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) {
        let r = cf_compare(p, a, b);
        if r >= 0 { return r; }
    }
    let c = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", false);
}
fn lm_condbr(c: i32, t: i32, f: i32) -> i32 { irb_insert(create_inst(OP_CONDBR, T_VOID, [c, t, f]), "", false) }
fn lm_br(d: i32) -> i32 { irb_insert(create_inst(OP_BR, T_VOID, [d]), "", false) }

// LoopExpansionInfo
struct LEI { main_ip: i32, main_index: i32, res_ip: i32, res_index: i32 }

// insertLoopExpansion(InsertBefore, Len, MainLoopStep, ResidualLoopStep, BBNamePrefix, ExpectedUnits)
fn lm_insert_loop_expansion(at: i32, len: i32, main_step: u64, res_step: u64, prefix: const u8[:], has_exp: bool, exp: u64) -> LEI {
    var lei = LEI { main_ip: -1, main_index: -1, res_ip: -1, res_index: -1 };
    if is_cint(len) && cint_lo(len) == 0 && ty_bits(vals[len].ty as i32) <= 64 { return lei; }
    if main_step != 1 { lm_np("memory intrinsic loops with more than one unit per iteration"); }
    let pre = inst_parent(at);
    let fv = block_func(pre);
    let post = split_block(pre, at, str(prefix, "-post-expansion"));
    let dl = inst_get_md(at, 0);
    let lt = vals[len].ty as i32;
    let zero = c_int(lt, 0);
    // MainLoopStep == 1: LoopUnits = Len
    var must_main = false;
    if is_cint(len) { must_main = true; }
    let loop_units = len;
    let mb = create_block_before(fv, post, str(prefix, "-expansion-main-body"));
    irb_set_end(mb);
    irb_dl = dl;
    irb_set_prefix("");
    let idx = irb_phi(lt, 2, "loop-index");
    lei.main_index = idx;
    phi_add_incoming(idx, zero, pre);
    let ni = irb_binop(OP_ADD, idx, c_int(lt, main_step as i64), "", false);
    phi_add_incoming(idx, ni, mb);
    lei.main_ip = ni;
    let mbr = lm_condbr(lm_icmp(P_ULT, ni, loop_units), mb, post);
    if has_exp {
        var btc = exp / main_step;
        if btc > 0 { btc -= 1; }
        let ws: u64[2] = [btc, 1];
        pd_set_fitted(mbr, ws[..], false, false);
    } else {
        lm_unknown_weights(mbr);
    }
    // the pre-loop branch
    irb_set_before(block_terminator(pre));
    irb_dl = dl;
    if must_main {
        lm_br(mb);
    } else {
        let br = lm_condbr(lm_icmp(P_NE, loop_units, zero), mb, post);
        if has_exp { lm_likely_weights(br); } else { lm_unknown_weights(br); }
    }
    inst_erase_from_parent(block_terminator(pre));
    return lei;
}

// commonAlignment(A, Offset)
fn lm_common_align(a: u64, off: u64) -> u64 {
    if off == 0 { return a; }
    let lo = off & (0 - off);
    return if lo < a { lo } else { a };
}
fn lm_align_or_one(a: u64) -> u64 { if a == 0 { 1 } else { a } }
fn lm_volatile(ci: i32) -> bool { !is_null_value(cb_arg(ci, 3)) }

// createMemCpyLoopUnknownSize(...) for memcpy.inline with a non-constant length
fn lm_expand_memcpy_unknown(ci: i32) {
    let dst = cb_arg(ci, 0);
    let src = cb_arg(ci, 1);
    let len = cb_arg(ci, 2);
    let vol = lm_volatile(ci);
    let sal = lm_align_or_one(mi_source_align(ci));
    let dal = lm_align_or_one(mi_dest_align(ci));
    let has, tc = lm_average_trip_count(ci);
    // getMemcpyLoopLoweringType: i8; the residual type is i8 too, so no residual loop
    let lei = lm_insert_loop_expansion(ci, len, 1, 1, "dynamic-memcpy", has, tc);
    irb_set_before(lei.main_ip);
    let psa = lm_common_align(sal, 1);
    let pda = lm_common_align(dal, 1);
    let sg = irb_gep(T_I8, src, [lei.main_index], GEP_INBOUNDS | GEP_NUSW, "", false);
    let ld = irb_load(T_I8, sg, psa as i64, vol, "", false);
    let dg = irb_gep(T_I8, dst, [lei.main_index], GEP_INBOUNDS | GEP_NUSW, "", false);
    irb_store(ld, dg, pda as i64, vol);
}

// createMemSetLoopUnknownSize(...) for memset.inline with a non-constant length
fn lm_expand_memset_unknown(ci: i32) {
    let dst = cb_arg(ci, 0);
    let v = cb_arg(ci, 1);
    let len = cb_arg(ci, 2);
    let vol = lm_volatile(ci);
    let dal = lm_align_or_one(mi_dest_align(ci));
    let has, tc = lm_average_trip_count(ci);
    // createMemSetSplat(DL, B, SetValue, i8): SetValue itself
    let lei = lm_insert_loop_expansion(ci, len, 1, 1, "dynamic-memset", has, tc);
    irb_set_before(lei.main_ip);
    let dg = irb_gep(T_I8, dst, [lei.main_index], GEP_INBOUNDS | GEP_NUSW, "", false);
    irb_store(v, dg, lm_common_align(dal, 1) as i64, vol);
}

// createMemSetPatternLoop(...) / expandMemSetPatternAsLoop
fn lm_expand_memset_pattern_loop(ci: i32) {
    let dst = cb_arg(ci, 0);
    let v = cb_arg(ci, 1);
    let len = cb_arg(ci, 2);
    let vol = lm_volatile(ci);
    let dal = lm_align_or_one(mi_dest_align(ci));
    let has, tc = lm_average_trip_count(ci);
    let ot = vals[v].ty as i32;
    if dl_ty_scalable(ot) { lm_np("memset.pattern of a scalable vector"); }
    // the preferred type (i8) is never larger than the pattern: MainLoopStep 1 of the original type, no residual
    let lei = lm_insert_loop_expansion(ci, len, 1, 0, "memset.pattern", has, tc);
    let pal = lm_common_align(dal, dl_alloc_size(ot) as u64);
    if lei.main_ip >= 0 {
        irb_set_before(lei.main_ip);
        let dg = irb_gep(ot, dst, [lei.main_index], GEP_INBOUNDS | GEP_NUSW, "", false);
        irb_store(v, dg, pal as i64, vol);
    }
}

// getMemSetPattern16Value(Inst, TLI): -1 for nullptr
fn lm_memset_pattern16_value(ci: i32) -> i32 {
    if ptr_as(vals[cb_arg(ci, 0)].ty) != 0 { return -1; }
    let v = cb_arg(ci, 1);
    let vt = vals[v].ty as i32;
    if !blc_is_emittable(LF_memset_pattern16) { return -1; }
    if !is_constant(v) || is_cexpr(v) { return -1; }
    if dl_ty_scalable(vt) { return -1; }
    let size = dl_size_bits(vt);
    if dl_size_bits(vt) != dl_store_size(vt) * 8 || size == 0 || (size & (size - 1)) != 0 { return -1; }
    if dl_big_endian { return -1; }
    let bytes = size / 8;
    if bytes > 16 { return -1; }
    if bytes == 16 { return v; }
    let n = 16 / bytes;
    var elems: i32[>..<] = [];
    for k in n { elems.push(v); }
    return c_aggregate(ty_array(vt, n), elems);
}

// CMap: pattern constant -> its .memset_pattern global (one per pass run)
var lm_cmap_keys: i32[>..<];
var lm_cmap_vals: i32[>..<];

// the experimental_memset_pattern case of expandMemIntrinsicUses
fn lm_lower_memset_pattern(ci: i32) {
    let pv = lm_memset_pattern16_value(ci);
    if pv < 0 {
        lm_expand_memset_pattern_loop(ci);
        inst_erase_from_parent(ci);
        return;
    }
    irb_set_before(ci);
    irb_set_prefix("");
    let m = globs[glob_of(inst_func(ci))].module;
    let dpt = vals[cb_arg(ci, 0)].ty as i32;
    let st = ty_int(tli_sizet_bits());
    let fty = ty_func_of(T_VOID, [dpt, ty_ptr(0), st], false);
    let msp = blc_get_or_insert(LF_memset_pattern16, fty, 0);
    blc_infer_by_name("memset_pattern16");
    var gv: i32 = -1;
    let at = position(lm_cmap_keys, pv);
    if at >= 0 { gv = lm_cmap_vals[at]; }
    else {
        gv = ig_new_gvar(m, vals[pv].ty as i32, true, LK_PRIVATE, pv, 0, 0);
        module_append_global(gv);
        set_name(gv, ".memset_pattern");
        globs[glob_of(gv)].unnamed = 2;
        globs[glob_of(gv)].align = cm_log2(16);
        lm_cmap_keys.push(pv);
        lm_cmap_vals.push(gv);
    }
    let len = cb_arg(ci, 2);
    let lz = if ty_bits(vals[len].ty as i32) < ty_bits(st) { irb_cast(OP_ZEXT, len, st, "", false) }
             else { irb_cast(OP_TRUNC, len, st, "", false) };
    let nb = irb_binop(OP_MUL, c_int(st, dl_alloc_size(vals[cb_arg(ci, 1)].ty as i32)), lz, "", false);
    let call = create_inst(OP_CALL, T_VOID, [cb_arg(ci, 0), gv, nb, msp]);
    insts[inst_of(call)].ty2 = globs[glob_of(msp)].vty;
    let nob: i32[0] = [];
    cb_set_bundles(call, 3, nob[..], 0);
    irb_insert(call, "", false);
    ic::lsa_copy_aa_metadata(call, ci);
    let pa = alist_param(insts[inst_of(ci)].attrs, 0);
    if pa != 0 { mi_set_param_set(call, 0, pa); }
    inst_erase_from_parent(ci);
}

fn lm_begin_module() { lm_cmap_keys.clear(); lm_cmap_vals.clear(); }

// expandMemIntrinsicUses(F, CMap) for memcpy.inline / memset.inline / experimental.memset.pattern
fn lm_expand_mem_intrinsic_uses(f: i32, id: i64) -> bool {
    var changed = false;
    var u = vals[f].first_use;
    while u >= 0 {
        let nu = use_next(u);
        let ci = use_user(u);
        u = nu;
        if !(is_inst(ci) && iop(ci) == OP_CALL) { lm_np("a memory intrinsic used by something other than a call"); }
        let pf = inst_func(ci);
        tti_init_function(pf, globs[glob_of(pf)].module);
        let save_fn = tli_cur_fn;
        tli_cur_fn = pf;   // LookupTLI(*ParentFunc)
        let ch = lm_expand_one(ci, id);
        tli_cur_fn = save_fn;
        if ch { changed = true; }
    }
    return changed;
}
fn lm_expand_one(ci: i32, id: i64) -> bool {
    if id == IID_memcpy_inline {
        if is_cint(cb_arg(ci, 2)) { return false; }
        lm_expand_memcpy_unknown(ci);
        inst_erase_from_parent(ci);
    } else if id == IID_memset_inline {
        if is_cint(cb_arg(ci, 2)) { return false; }
        lm_expand_memset_unknown(ci);
        inst_erase_from_parent(ci);
    } else {
        lm_lower_memset_pattern(ci);
    }
    return true;
}
