// LoopStrengthReduce, part 4: formula generation. Port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp
// (CollectSubexprs, LSRInstance::GenerateReassociations(Impl), GenerateCombinations, GenerateSymbolicOffsets(Impl),
// GenerateConstantOffsets(Impl), GenerateICmpZeroScales, GenerateScales, getAnyExtendConsideringPostIncUses,
// GenerateTruncates, GenerateCrossUseConstantOffsets, GenerateAllReuseFormulae). AMK is AMK_None on X86, so the
// pre / post-indexed paths (mayUsePostIncMode) never apply.
// GenerateReassociations recurses through InsertFormula: its AddOps lists are runs on lsr_gs (marks).
import std;
import ir;
import irutil;
import apint;
import pm;
import loopinfo;
import scev;
import scev_create;
import scev_eval;
import tti;
import tti_x86;
import lsr;
import lsr_collect;
import lsr_chain;

var lsr_gs: i32[>..<];

// CollectSubexprs(S, C, Ops, L, SE, Depth): Ops pushed on lsr_gs; C = -1 for nullptr; returns -1 for nullptr
recursive fn lsr_collect_subexprs(s: i32, c: i32, depth: i64) -> i32 {
    if depth >= 3 { return s; }
    if sc_kind(s) == SC_ADD {
        for k in sc_nops(s) {
            let r = lsr_collect_subexprs(sc_op(s, k), c, depth + 1);
            if r >= 0 { lsr_gs.push(if c >= 0 { sc_mul(c, r) } else { r }); }
        }
        return -1;
    }
    if sc_is_addrec(s) && sc_is_affine(s) {
        let start = sc_op(s, 0);
        let step = sc_op(s, 1);
        if sc_is_zero(start) { return s; }
        var r = lsr_collect_subexprs(start, c, depth + 1);
        if r >= 0 && (sc_loop(s) == lsr_l || !sc_is_addrec(r)) {
            lsr_gs.push(if c >= 0 { sc_mul(c, r) } else { r });
            r = -1;
        }
        if r != start {
            if r < 0 { r = sc_get_zero(sc_ty(s)); }
            let b = ss.len;
            ss.push(r); ss.push(step);
            return sc_addrec_n(b, sc_loop(s), SF_ANY);
        }
    } else if sc_kind(s) == SC_MUL && sc_nops(s) == 2 && sc_is_const(sc_op(s, 0)) {
        let op0 = sc_op(s, 0);
        let nc = if c >= 0 { sc_mul(c, op0) } else { op0 };
        let r = lsr_collect_subexprs(sc_op(s, 1), nc, depth + 1);
        if r >= 0 { lsr_gs.push(sc_mul(nc, r)); }
        return -1;
    }
    return s;
}

fn lsr_log2_32(n: i64) -> i64 { var k: i64 = -1; var x = n; while x > 0 { k++; x = x >> 1; } return k; }

// GenerateReassociationsImpl(LU, LUIdx, Base, Depth, Idx, IsScaledReg)
recursive fn lsr_gen_reassociations_impl(u: i64, base: LF, depth: i64, idx: i64, is_scaled: bool) {
    let base_reg = if is_scaled { base.sreg } else { lf_reg(base, idx) };
    let mark = lsr_gs.len;
    let rem = lsr_collect_subexprs(base_reg, -1, 0);
    if rem >= 0 { lsr_gs.push(rem); }
    let nops = lsr_gs.len - mark;
    if nops == 1 { lsr_gs.resize(mark); return; }
    let x = lsr_uses[u];
    for j in nops {
        let jv = lsr_gs[mark + j];
        if sc_is_unknown(jv) && !sc_is_loop_invariant(jv, lsr_l) { continue; }
        if lsr_is_always_foldable_s(x.minoff, x.maxoff, x.kind, x.mty, x.mas, jv, lf_num_regs(base) > 1) { continue; }
        // InnerAddOps: AddOps without J
        if nops - 1 == 1 {
            let only = lsr_gs[mark + (if j == 0 { 1 } else { 0 })];
            if lsr_is_always_foldable_s(x.minoff, x.maxoff, x.kind, x.mty, x.mas, only, lf_num_regs(base) > 1) { continue; }
        }
        let b = ss.len;
        for k in nops { if k != j { ss.push(lsr_gs[mark + k]); } }
        let inner = sc_add_n(b, SF_ANY, 0);
        if sc_is_zero(inner) { continue; }
        var f = base;
        if sc_is_const(inner) && sc_type_bits(sc_ty(inner)) <= 64 &&
           lsr_tti_legal_add_imm(((f.unf as! u64) + ap_zext64(sc_ap(inner))) as! i64) {
            f.unf = ((f.unf as! u64) + ap_zext64(sc_ap(inner))) as! i64;
            if is_scaled { f.sreg = -1; f.scale = 0; }
            else {
                // BaseRegs.erase(begin() + Idx): order preserved
                lf_own(f);
                for k in idx..(f.n as i64 - 1) { lsr_rp[f.at + k] = lsr_rp[f.at + k + 1]; }
                lsr_rp.pop();
                f.n -= 1;
            }
        } else if is_scaled { f.sreg = inner; }
        else { lf_set_reg(f, idx, inner); }
        if sc_is_const(jv) && sc_type_bits(sc_ty(jv)) <= 64 &&
           lsr_tti_legal_add_imm(((f.unf as! u64) + ap_zext64(sc_ap(jv))) as! i64) {
            f.unf = ((f.unf as! u64) + ap_zext64(sc_ap(jv))) as! i64;
        } else {
            lf_push_reg(f, jv);
        }
        lf_canonicalize(f, lsr_l);
        if lsr_insert_formula(u, f) {
            lsr_gen_reassociations(u, lsr_last_formula(u), depth + 1 + (lsr_log2_32(nops) >> 2));
        }
    }
    lsr_gs.resize(mark);
}
// GenerateReassociations(LU, LUIdx, Base, Depth)
recursive fn lsr_gen_reassociations(u: i64, base: LF, depth: i64) {
    if depth >= 3 { return; }
    for i in base.n { lsr_gen_reassociations_impl(u, base, depth, i as i64, false); }
    if base.scale == 1 { lsr_gen_reassociations_impl(u, base, depth, -1, true); }
}

// GenerateCombinations(LU, LUIdx, Base)
fn lsr_gen_combinations(u: i64, base0: LF) {
    var base = base0;
    if (base.n as i64) + (if base.scale == 1 { 1 } else { 0 }) + (if base.unf != 0 { 1 } else { 0 }) <= 1 { return; }
    lf_unscale(base);
    var ops: i32[>..<] = [];
    var nb = base;
    nb.n = 0;
    nb.at = lsr_rp.len as i32;
    var cty: i32 = -1;
    for k in base.n {
        let br = lf_reg(base, k);
        if sc_properly_dominates(br, loop_header(lsr_l)) && !sc_has_computable_loop_evolution(br, lsr_l) {
            if cty < 0 { cty = sc_effective_ty(sc_ty(br)); }
            ops.push(br);
        } else {
            lf_push_reg(nb, br);
        }
    }
    if ops.len == 0 { return; }
    if ops.len > 1 {
        let b = ss.len;
        for o in ops { ss.push(o); }
        lsr_gen_combination_formula(u, nb, sc_add_n(b, SF_ANY, 0));
    }
    if nb.unf != 0 {
        ops.push(lsr_cst(cty, nb.unf, true));
        nb.unf = 0;
        let b = ss.len;
        for o in ops { ss.push(o); }
        lsr_gen_combination_formula(u, nb, sc_add_n(b, SF_ANY, 0));
    }
}
fn lsr_gen_combination_formula(u: i64, nb: LF, sum: i32) {
    var f = nb;
    if sc_is_zero(sum) { return; }
    lf_push_reg(f, sum);
    lf_canonicalize(f, lsr_l);
    lsr_insert_formula(u, f);
}

// GenerateSymbolicOffsets(Impl)
fn lsr_gen_symbolic_offsets_impl(u: i64, base: LF, idx: i64, is_scaled: bool) {
    let g0 = if is_scaled { base.sreg } else { lf_reg(base, idx) };
    let gv, g = lsr_extract_symbol(g0);
    if sc_is_zero(g) || gv < 0 { return; }
    var f = base;
    f.gv = gv;
    if !lsr_is_legal_use_f(u, f) { return; }
    if is_scaled { f.sreg = g; } else { lf_set_reg(f, idx, g); }
    lsr_insert_formula(u, f);
}
fn lsr_gen_symbolic_offsets(u: i64, base: LF) {
    if base.gv >= 0 { return; }
    for i in base.n { lsr_gen_symbolic_offsets_impl(u, base, i as i64, false); }
    if base.scale == 1 { lsr_gen_symbolic_offsets_impl(u, base, -1, true); }
}

// GenerateConstantOffsetsImpl(LU, LUIdx, Base, Worklist, Idx, IsScaledReg)
fn lsr_gen_offset(u: i64, base: LF, g: i32, off: i64, idx: i64, is_scaled: bool) {
    var f = base;
    f.boff = ((base.boff as! u64) - (off as! u64)) as! i64;
    if lsr_is_legal_use_f(u, f) {
        let noff = lsr_cst(sc_ty(g), off, false);
        let ng = sc_add(noff, g);
        if sc_is_zero(ng) {
            if is_scaled { f.scale = 0; f.sreg = -1; }
            else { lf_delete_base_reg(f, idx); }
            lf_canonicalize(f, lsr_l);
        } else if is_scaled { f.sreg = ng; }
        else { lf_set_reg(f, idx, ng); }
        lsr_insert_formula(u, f);
    }
}
fn lsr_gen_constant_offsets_impl(u: i64, base: LF, w0: i64, w1: i64, nw: i64, idx: i64, is_scaled: bool) {
    let g0 = if is_scaled { base.sreg } else { lf_reg(base, idx) };
    lsr_gen_offset(u, base, g0, w0, idx, is_scaled);
    if nw > 1 { lsr_gen_offset(u, base, g0, w1, idx, is_scaled); }
    let imm, g = lsr_extract_immediate(g0);
    if sc_is_zero(g) || imm == 0 { return; }
    var f = base;
    f.boff = ((f.boff as! u64) + (imm as! u64)) as! i64;
    if !lsr_is_legal_use_f(u, f) { return; }
    if is_scaled { f.sreg = g; }
    else {
        lf_set_reg(f, idx, g);
        lf_canonicalize(f, lsr_l);
    }
    lsr_insert_formula(u, f);
}
fn lsr_gen_constant_offsets(u: i64, base: LF) {
    let x = lsr_uses[u];
    let w0 = x.minoff;
    let w1 = x.maxoff;
    let nw: i64 = if x.maxoff != x.minoff { 2 } else { 1 };
    for i in base.n { lsr_gen_constant_offsets_impl(u, base, w0, w1, nw, i as i64, false); }
    if base.scale == 1 { lsr_gen_constant_offsets_impl(u, base, w0, w1, nw, -1, true); }
}

// ConstantInt::isValueValidForType(IntTy, int64_t)
fn lsr_valid_for_type(t: i32, v: i64) -> bool {
    let nb = ty_bits(t);
    if nb == 1 { return v == 0 || v == 1 || v == -1; }
    if nb >= 64 { return true; }
    let mn = 0 - ((1 as i64) << ((nb - 1) as u64));
    let mx = ((1 as i64) << ((nb - 1) as u64)) - 1;
    return v >= mn && v <= mx;
}
fn lsr_mul_u(a: i64, b: i64) -> i64 { ((a as! u64) * (b as! u64)) as! i64 }
let LSR_I64_MIN: i64 = -9223372036854775807 - 1;

// GenerateICmpZeroScales(LU, LUIdx, Base)
fn lsr_gen_icmp_zero_scales(u: i64, base: LF) {
    let x = lsr_uses[u];
    if x.kind != LU_ICMPZERO { return; }
    let ity = lf_type(base);
    if ity < 0 { return; }
    if sc_type_bits(ity) > 64 { return; }
    if x.minoff != x.maxoff { return; }
    if base.sreg >= 0 && sc_is_ptr(base.sreg) { return; }
    for k in base.n { if sc_is_ptr(lf_reg(base, k)) { return; } }
    for factor in lsr_factors {
        if !lsr_valid_for_type(ity, factor) { continue; }
        if base.boff == LSR_I64_MIN && factor == -1 { continue; }
        let nbo = lsr_mul_u(base.boff, factor);
        if nbo / factor != base.boff { continue; }
        if ty_kind(ity) != TK_PTR && !lsr_valid_for_type(ity, nbo) { continue; }
        var off = x.minoff;
        if off == LSR_I64_MIN && factor == -1 { continue; }
        off = lsr_mul_u(off, factor);
        if off / factor != x.minoff { continue; }
        if ty_kind(ity) != TK_PTR && !lsr_valid_for_type(ity, off) { continue; }
        var f = base;
        f.boff = nbo;
        if !lsr_is_legal_use(off, off, x.kind, x.mty, x.mas, f.gv, f.boff, f.has_base, f.scale) { continue; }
        f.boff = (((f.boff as! u64) + (off as! u64)) - (x.minoff as! u64)) as! i64;
        let fs = lsr_cst(ity, factor, false);
        var bad = false;
        for i in f.n {
            let m = sc_mul(lf_reg(f, i), fs);
            lf_set_reg(f, i, m);
            if lsr_exact_sdiv(m, fs, false) != lf_reg(base, i) { bad = true; break; }
        }
        if bad { continue; }
        if f.sreg >= 0 {
            f.sreg = sc_mul(f.sreg, fs);
            if lsr_exact_sdiv(f.sreg, fs, false) != base.sreg { continue; }
        }
        if f.unf != 0 {
            if f.unf == LSR_I64_MIN && factor == -1 { continue; }
            f.unf = lsr_mul_u(f.unf, factor);
            if f.unf / factor != base.unf { continue; }
            if ty_kind(ity) != TK_PTR && !lsr_valid_for_type(ity, f.unf) { continue; }
        }
        lsr_insert_formula(u, f);
    }
}

// GenerateScales(LU, LUIdx, Base)
fn lsr_gen_scales(u: i64, base0: LF) {
    var base = base0;
    let ity = lf_type(base);
    if ity < 0 { return; }
    if base.scale != 0 && !lf_unscale(base) { return; }
    for factor in lsr_factors {
        base.scale = factor;
        base.has_base = base.n > 1;
        let x = lsr_uses[u];
        if !lsr_is_legal_use(x.minoff, x.maxoff, x.kind, x.mty, x.mas, base.gv, base.boff, base.has_base, base.scale) {
            if x.kind == LU_BASIC && lsr_is_legal_use(x.minoff, x.maxoff, LU_SPECIAL, x.mty, x.mas, base.gv, base.boff, base.has_base, base.scale) &&
               x.all_out {
                lsr_uses[u].kind = LU_SPECIAL;
            } else {
                continue;
            }
        }
        if lsr_uses[u].kind == LU_ICMPZERO && !base.has_base && base.boff == 0 && base.gv < 0 { continue; }
        for i in base.n {
            let ar = lf_reg(base, i);
            if sc_is_addrec(ar) && (sc_loop(ar) == lsr_l || lsr_uses[u].all_out) {
                let fs = lsr_cst(ity, factor, false);
                if sc_is_zero(fs) { continue; }
                let q = lsr_exact_sdiv(ar, fs, true);
                if q >= 0 && !sc_is_zero(q) {
                    var f = base;
                    f.sreg = q;
                    lf_delete_base_reg(f, i as i64);
                    if f.scale == 1 && (f.n == 0 || (sc_loop(ar) != lsr_l && lsr_uses[u].all_out)) { continue; }
                    if f.scale == 1 && lsr_uses[u].all_out { lf_canonicalize(f, lsr_l); }
                    lsr_insert_formula(u, f);
                }
            }
        }
    }
}

// getAnyExtendConsideringPostIncUses(Loops = the use's fixups' PostIncLoops, Expr, ToTy, SE): -1 = nullptr
fn lsr_any_extend_considering_post_inc_uses(u: i64, expr: i32, to: i32) -> i32 {
    var result: i32 = -1;
    for j in lu_nfx(u) {
        let fx = lsr_fx[lu_fxi(u, j)];
        sc_norm_loops.clear();
        for q in fx.npil { sc_norm_loops.push(lsr_pil[fx.pil + q]); }
        let den = sc_denormalize_for_post_inc_use(expr);
        let ne = sc_get_any_extend(den, to);
        let n = sc_normalize_for_post_inc_use(ne, true);
        sc_norm_loops.clear();
        if n < 0 || (result >= 0 && n != result) { return -1; }
        result = n;
    }
    return result;
}

// GenerateTruncates(LU, LUIdx, Base)
fn lsr_gen_truncates(u: i64, base: LF) {
    if base.gv >= 0 { return; }
    let dst = lf_type(base);
    if dst < 0 { return; }
    if ty_kind(dst) == TK_PTR { return; }
    if base.sreg >= 0 && sc_is_ptr(base.sreg) { return; }
    for k in base.n { if sc_is_ptr(lf_reg(base, k)) { return; } }
    for src in lsr_types {
        if src != dst && tti_is_truncate_free(src, dst) {
            var f = base;
            if f.sreg >= 0 {
                let ns = lsr_any_extend_considering_post_inc_uses(u, f.sreg, src);
                if ns < 0 || sc_is_zero(ns) { continue; }
                f.sreg = ns;
            }
            var zero_base = false;
            for k in f.n {
                let nbr = lsr_any_extend_considering_post_inc_uses(u, lf_reg(f, k), src);
                if nbr < 0 || sc_is_zero(nbr) { zero_base = true; break; }
                lf_set_reg(f, k as i64, nbr);
            }
            if zero_base { continue; }
            if !lf_has_regs_used_by_uses_other_than(f, u) { continue; }
            lf_canonicalize(f, lsr_l);
            lsr_insert_formula(u, f);
        }
    }
}

// GenerateCrossUseConstantOffsets
struct LWI { u: i32, imm: i64, orig: i32 }
fn lsr_gen_cross_use_constant_offsets() {
    // Map: Reg -> std::map<Immediate, SCEV> (kept sorted by immediate); Sequence; UsedByIndicesMap
    var seq: i32[>..<] = [];
    var seq_ix = hm_new();
    var imm_reg: i32[>..<] = [];      // (seq index)
    var imm_val: i64[>..<] = [];
    var imm_use: i32[>..<] = [];
    for use_reg in lsr_ru_seq {
        let imm, reg = lsr_extract_immediate(use_reg);
        var si: i64 = -1;
        if hm_has(seq_ix, reg as u64) { si = hm_get(seq_ix, reg as u64, -1); }
        else { si = seq.len; seq.push(reg); hm_put(seq_ix, reg as u64, si); }
        // std::map::insert: keeps the first value for an existing key
        var dup = false;
        for k in imm_reg.len { if imm_reg[k] as i64 == si && imm_val[k] == imm { dup = true; break; } }
        if !dup { imm_reg.push(si as i32); imm_val.push(imm); imm_use.push(use_reg); }
    }
    var wis: LWI[>..<] = [];
    var uniq = hm_new();
    for si in seq.len {
        // the sorted (immediate, original reg) entries of this Reg
        var ents: i64[>..<] = [];
        for k in imm_reg.len { if imm_reg[k] as i64 == si { ents.push(k); } }
        sort(ents) { a, b => imm_val[a] < imm_val[b] };
        if ents.len == 1 { continue; }
        // UsedByIndicesMap[Reg]: the union of the uses of every original reg with this Reg
        var union_count: i64 = 0;
        var nbits: i64 = 0;
        for e in ents { let sz = ru_used_by_size(imm_use[e]); if sz > nbits { nbits = sz; } }
        for b in nbits {
            var any = false;
            for e in ents { if ru_used_by(imm_use[e], b) { any = true; break; } }
            if any { union_count++; }
        }
        for j in ents.len {
            let orig = imm_use[ents[j]];
            let jimm = imm_val[ents[j]];
            if !sc_is_const(orig) && union_count == 1 { continue; }
            let first = imm_val[ents[0]];
            let last = imm_val[ents[ents.len - 1]];
            let fi = first;
            let li = last;
            var avg = (fi & li) + ((fi ^ li) >> 1);
            avg = avg + ((fi ^ li) & (((avg as! u64) >> 63) as! i64));
            // lower_bound(Avg)
            var lb = ents.len;
            for k in ents.len { if imm_val[ents[k]] >= avg { lb = k; break; } }
            let others: i64[3] = [0, ents.len - 1, lb];
            for m in others {
                if m == j || m == ents.len { continue; }
                let imm = ((jimm as! u64) - (imm_val[ents[m]] as! u64)) as! i64;
                let sz = ru_used_by_size(orig);
                for luidx in sz {
                    if !ru_used_by(orig, luidx) { continue; }
                    let key = hk2(luidx as i32, 0) ^ ((imm as! u64) * 0x9E3779B97F4A7C15);
                    var seen = false;
                    if hm_has(uniq, key) {
                        for w in wis { if w.u as i64 == luidx && w.imm == imm { seen = true; break; } }
                    }
                    if !seen {
                        hm_put(uniq, key, 1);
                        wis.push(LWI { u: luidx as i32, imm: imm, orig: orig });
                    }
                }
            }
        }
    }
    for wi in wis {
        let u = wi.u as i64;
        let imm = wi.imm;
        let orig = wi.orig;
        let ity = sc_effective_ty(sc_ty(orig));
        let neg_imm = lsr_cst(ity, ((0 as u64) - (imm as! u64)) as! i64, false);
        let bw = sc_type_bits(ity);
        let nf = lu_nf(u);
        for li in nf {
            var f = lu_f(u, li);
            lf_unscale(f);
            if f.sreg == orig {
                let off = ((f.boff as! u64) + (lsr_mul_u(imm, f.scale) as! u64)) as! i64;
                let s = lsr_cst(ity, ((0 as u64) - (off as! u64)) as! i64, false);
                if lf_references_reg(f, s) { continue; }
                var nfm = f;
                nfm.boff = off;
                if !lsr_is_legal_use_f(u, nfm) { continue; }
                nfm.sreg = sc_add(neg_imm, nfm.sreg);
                if sc_is_const(nfm.sreg) {
                    let c = sc_ap(nfm.sreg);
                    let absb = if nfm.boff < 0 { 0 - nfm.boff } else { nfm.boff };
                    // (C.abs() * APInt(BitWidth, F.Scale)).ule(std::abs(BaseOffset)): a 64-bit unsigned compare
                    let prod = ap_mul(ap_abs(c), ap_zext_or_trunc(ap_u64(f.scale as! u64, 64), bw));
                    let le = ap_active_bits(prod) <= 64 && ap_zext64(prod) <= (absb as! u64);
                    if ap_is_neg(c) != (nfm.boff < 0) && le { continue; }
                }
                lf_canonicalize(nfm, lsr_l);
                lsr_insert_formula(u, nfm);
            } else {
                for n in f.n {
                    let br = lf_reg(f, n);
                    if br != orig { continue; }
                    var nfm = f;
                    nfm.boff = ((nfm.boff as! u64) + (imm as! u64)) as! i64;
                    if !lsr_is_legal_use_f(u, nfm) {
                        let nunf = ((nfm.unf as! u64) + (imm as! u64)) as! i64;
                        if !lsr_is_legal_add_immediate(nunf) { continue; }
                        nfm = f;
                        nfm.unf = nunf;
                    }
                    lf_set_reg(nfm, n as i64, sc_add(neg_imm, br));
                    var skip = false;
                    for q in nfm.n {
                        let nr = lf_reg(nfm, q);
                        if sc_is_const(nr) {
                            // (C + BaseOffset).abs().slt(std::abs(BaseOffset)) && countr_zero(C + BaseOffset) >= countr_zero(BaseOffset)
                            let cw = sc_ap(nr);
                            let sum = ap_add(cw, ap_zext_or_trunc(ap_u64(nfm.boff as! u64, 64), cw.w as i64));
                            let absb = if nfm.boff < 0 { 0 - nfm.boff } else { nfm.boff };
                            let av = ap_abs(sum);
                            let lt = if ap_sig_bits(av) > 64 { ap_is_neg(av) } else { ap_sext64(av) < absb };
                            let ctz_b = lsr_ctz64(nfm.boff as! u64);
                            if lt && ap_countr_zero(sum) >= ctz_b { skip = true; break; }
                        }
                    }
                    if skip { continue; }
                    lf_canonicalize(nfm, lsr_l);
                    lsr_insert_formula(u, nfm);
                    break;
                }
            }
        }
    }
}
fn ap_from_i64_lsr(v: i64, w: i64) -> AP { ap_sext_or_trunc(ap_u64(v as! u64, 64), w) }
fn lsr_ctz64(x: u64) -> i64 { if x == 0 { return 64; } var n: i64 = 0; var y = x; while (y & 1) == 0 { n++; y = y >> 1; } return n; }

// GenerateAllReuseFormulae
fn lsr_generate_all_reuse_formulae() {
    for u in lsr_uses.len {
        let f1 = lu_nf(u);
        for i in f1 { lsr_gen_reassociations(u, lu_f(u, i), 0); }
        let f2 = lu_nf(u);
        for i in f2 { lsr_gen_combinations(u, lu_f(u, i)); }
    }
    for u in lsr_uses.len {
        let f1 = lu_nf(u);
        for i in f1 { lsr_gen_symbolic_offsets(u, lu_f(u, i)); }
        let f2 = lu_nf(u);
        for i in f2 { lsr_gen_constant_offsets(u, lu_f(u, i)); }
        let f3 = lu_nf(u);
        for i in f3 { lsr_gen_icmp_zero_scales(u, lu_f(u, i)); }
        let f4 = lu_nf(u);
        for i in f4 { lsr_gen_scales(u, lu_f(u, i)); }
    }
    for u in lsr_uses.len {
        let f = lu_nf(u);
        for i in f { lsr_gen_truncates(u, lu_f(u, i)); }
    }
    lsr_gen_cross_use_constant_offsets();
}
