// InterleavedAccess: port of llvm/lib/CodeGen/InterleavedAccessPass.cpp (InterleavedAccessImpl::runOnFunction,
// lowerInterleavedLoad, replaceBinOpShuffles, tryReplaceExtracts, lowerInterleavedStore, lowerDeinterleaveIntrinsic,
// lowerInterleaveIntrinsic, isDeInterleaveMask, isReInterleaveMask) with ShuffleVectorInst::isDeInterleaveMaskOfFactor
// and isInterleaveMask (llvm/lib/IR/Instructions.cpp) and X86TargetLowering::getMaxSupportedInterleaveFactor (4).
// X86's lowerInterleavedLoad / lowerInterleavedStore (AVX only) are in x86_interleaved.goose. The (de)interleave intrinsics are never
// lowered on X86 (lower*IntrinsicTo* are TargetLowering's defaults) and neither are masked / vp accesses (X86 needs a
// LoadInst / StoreInst), but getMask still runs for them and can leave an `and` or a vector.extract behind.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import domtree;
import cfgutil;
import gen_iids;
import tti_x86;
import sroa;
import cgp_inst;
import x86_interleaved;
import constfold;

fn ia_np(what: const u8[:]) { fatal(str("interleaved-access: ", what, " is not ported yet")); }

let IA_MAX_FACTOR: i64 = 4;

fn ia_mask_len(sv: i32) -> i64 { insts[inst_of(sv)].naux as i64 }
fn ia_mask(sv: i32, k: i64) -> i64 { ints[insts[inst_of(sv)].aux + k] as i64 }

// ShuffleVectorInst::isDeInterleaveMaskOfFactor(Mask, Factor, Index): the index or -1
fn ia_deinterleave_index(sv: i32, factor: i64) -> i64 {
    let n = ia_mask_len(sv);
    for idx in factor {
        var i: i64 = 0;
        while i < n {
            let m = ia_mask(sv, i);
            if m >= 0 && m != idx + i * factor { break; }
            i++;
        }
        if i == n { return idx; }
    }
    return -1;
}

// isDeInterleaveMask(Mask, Factor, Index, MaxFactor, NumLoadElements): (factor, index) or (-1, -1)
fn ia_is_deinterleave_mask(sv: i32, nload: i64) -> i64, i64 {
    let n = ia_mask_len(sv);
    if n < 2 { return -1, -1; }
    var f: i64 = 2;
    while f <= IA_MAX_FACTOR {
        if n * f > nload { return -1, -1; }
        let idx = ia_deinterleave_index(sv, f);
        if idx >= 0 { return f, idx; }
        f++;
    }
    return -1, -1;
}

// ShuffleVectorInst::isInterleaveMask(Mask, Factor, NumInputElts)
fn ia_is_interleave_mask(sv: i32, factor: i64, n_in: i64) -> bool {
    var starts: i64[>..<] = [];
    return ia_is_interleave_mask_starts(sv, factor, n_in, starts);
}
// ShuffleVectorInst::isInterleaveMask(Mask, Factor, NumInputElts, StartIndexes)
fn ia_is_interleave_mask_starts(sv: i32, factor: i64, n_in: i64, starts: i64[>..<]&) -> bool {
    starts.clear();
    let n = ia_mask_len(sv);
    if n % factor != 0 { return false; }
    let lane_len = n / factor;
    if lane_len <= 0 || (lane_len & (lane_len - 1)) != 0 { return false; }
    for i in factor {
        var saved_val: i64 = 0;
        var saved_no_undefs: i64 = 0;
        var j: i64 = 0;
        while j < lane_len - 1 {
            let lane = j * factor + i;
            let next = lane + factor;
            let lv = ia_mask(sv, lane);
            let nv = ia_mask(sv, next);
            if lv >= 0 && nv >= 0 && lv + 1 != nv { break; }
            if lv >= 0 && nv < 0 { saved_val = lv; saved_no_undefs = 1; }
            if saved_no_undefs > 0 && lv < 0 {
                saved_no_undefs++;
                if nv >= 0 && saved_val + saved_no_undefs != nv { break; }
            }
            j++;
        }
        if j < lane_len - 1 { return false; }
        var start: i64 = 0;
        if ia_mask(sv, i) >= 0 { start = ia_mask(sv, i); }
        else if ia_mask(sv, (lane_len - 1) * factor + i) >= 0 { start = ia_mask(sv, (lane_len - 1) * factor + i) - j; }
        else if saved_no_undefs > 0 { start = saved_val - (lane_len - 1 - saved_no_undefs); }
        if start < 0 { return false; }
        if start + lane_len > n_in { return false; }
        starts.push(start);
    }
    return true;
}

// getMaskOperand(II)
fn ia_mask_operand(ii: i32) -> i32 {
    let id = inst_iid(ii);
    if id == IID_vp_load || id == IID_masked_load { return op(ii, 1); }
    return op(ii, 2);
}

// getGapMask(MaskConst, Factor, LeafMaskLen, GapMask)
fn ia_gap_mask(c: i32, factor: i64, leaf_len: i64, gap0: u64) -> u64 {
    var gap = gap0;
    for f in factor {
        var all_zero = true;
        for idx in leaf_len {
            let e = c_aggregate_element(c, f + idx * factor);
            if e < 0 { ia_np("getGapMask of a constant expression mask"); }
            if !is_null_value(e) { all_zero = false; break; }
        }
        if all_zero { gap &= ~((1 as u64) << (f as u64)); }
    }
    return gap;
}

// getMask(WideMask, Factor, LeafValueEC): (mask or -1, gap mask); only whether a mask is found and the IR it
// creates matter on X86. leaf_sc: the leaf count leaf_n is a scalable vector's minimum.
recursive fn ia_get_mask(wide: i32, factor: i64, leaf_n: i64, leaf_sc: bool) -> i32, u64 {
    var gap: u64 = ((1 as u64) << (factor as u64)) - 1;
    if is_inst(wide) && iop(wide) == OP_CALL {
        let id = inst_iid(wide);
        if id != 0 && ia_interleave_factor(id) == factor {
            var refa: i32 = -1;
            for k in cb_nargs(wide) {
                let a = cb_arg(wide, k);
                if is_constant(a) && is_null_value(a) { gap &= ~((1 as u64) << (k as u64)); continue; }
                if refa < 0 { refa = a; } else if refa != a { return -1, gap; }
            }
            return if refa >= 0 { refa } else { cb_arg(wide, 0) }, gap;
        }
    }
    if is_inst(wide) && iop(wide) == OP_AND {
        let ml, gl = ia_get_mask(op(wide, 0), factor, leaf_n, leaf_sc);
        let mr, gr = ia_get_mask(op(wide, 1), factor, leaf_n, leaf_sc);
        if ml < 0 || mr < 0 { return -1, gap; }
        // IRBuilder<>(AndOp).CreateAnd(MaskLHS, MaskRHS): constants fold
        irb_set_prefix("");
        irb_set_before(wide);
        return irb_binop(OP_AND, ml, mr, "", false), gl & gr;
    }
    if is_constant(wide) && ty_is_vector(vals[wide].ty) {
        let sp = c_splat_value(wide);
        if sp >= 0 { return c_splat(ty_vector(vals[sp].ty, leaf_n, leaf_sc), sp), gap; }
        if !leaf_sc {
            gap = ia_gap_mask(wide, factor, leaf_n, gap);
            var leaf: i32[>..<] = [];
            for k in leaf_n { leaf.push(-1); }
            for idx in leaf_n * factor {
                if (gap & ((1 as u64) << ((idx % factor) as u64))) == 0 { continue; }
                let c = c_aggregate_element(wide, idx);
                if leaf[idx / factor] >= 0 && leaf[idx / factor] != c { return -1, gap; }
                leaf[idx / factor] = c;
            }
            // ConstantVector::get(LeafMask): a gap leaves a null entry only when every field is a gap
            for c in leaf { if c < 0 { ia_np("an all-gap constant mask"); } }
            return c_aggregate(ty_vector(vals[leaf[0]].ty, leaf_n, false), leaf), gap;
        }
    }
    if is_inst(wide) && iop(wide) == OP_SHUFFLEVECTOR {
        let t1 = vals[op(wide, 1)].ty;
        if types[t1].kind != TK_FVEC { return -1, gap; }
        let nsrc = ty_count(t1);
        var starts: i64[>..<] = [];
        if ia_is_interleave_mask_starts(wide, factor, nsrc * 2, starts) {
            var ok = true;
            for x in starts { if x != 0 { ok = false; } }
            for k in ia_mask_len(wide) { if ia_mask(wide, k) >= nsrc { ok = false; } }
            if ok {
                if leaf_sc { ia_np("a scalable leaf of a shuffled mask"); }
                // IRBuilder<>(SVI).CreateExtractVector(<leaf x i1>, SVI->getOperand(0), 0)
                irb_set_prefix("");
                irb_set_before(wide);
                let src = op(wide, 0);
                let lt = ty_vector(T_I1, leaf_n, false);
                let ov: i32[2] = [lt, vals[src].ty];
                let z = c_int(T_I64, 0);
                let av: i32[2] = [src, z];
                let none: i32[0] = [];
                return irb_intrinsic_call(IID_vector_extract, ov[..], av[..], none[..]), gap;
            }
        }
    }
    return -1, gap;
}

fn ia_is_undef_op(v: i32) -> bool { let k = vals[v].kind; k == VK_UNDEF || k == VK_POISON }

// lowerInterleavedLoad (a load, vp.load or masked.load)
fn ia_lower_interleaved_load(ld: i32) -> bool {
    let t = vals[ld].ty;
    if types[t].kind == TK_SVEC { return false; }
    let is_ld = iop(ld) == OP_LOAD;
    let li = inst_of(ld);
    if is_ld && (insts[li].ord != 0 || (insts[li].bits & 1) != 0) { return false; }
    var shuffles: i32[>..<] = [];
    var extracts: i32[>..<] = [];
    var binops: i32[>..<] = [];
    var u = vals[ld].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if iop(us) == OP_EXTRACTELEMENT && is_cint(op(us, 1)) { extracts.push(us); continue; }
        let o = iop(us);
        if o == OP_ADD || o == OP_FADD || o == OP_SUB || o == OP_FSUB || o == OP_MUL || o == OP_FMUL || o == OP_UDIV ||
           o == OP_SDIV || o == OP_FDIV || o == OP_UREM || o == OP_SREM || o == OP_FREM || o == OP_SHL || o == OP_LSHR ||
           o == OP_ASHR || o == OP_AND || o == OP_OR || o == OP_XOR {
            var all = vals[us].first_use >= 0;
            var w = vals[us].first_use;
            while w >= 0 {
                let su = uses[w].user;
                if !(iop(su) == OP_SHUFFLEVECTOR && ia_is_undef_op(op(su, 1))) { all = false; break; }
                w = uses[w].next;
            }
            if all {
                w = vals[us].first_use;
                while w >= 0 { let su = uses[w].user; if cgp_pos(binops, su) < 0 { binops.push(su); } w = uses[w].next; }
                continue;
            }
        }
        if iop(us) != OP_SHUFFLEVECTOR || !ia_is_undef_op(op(us, 1)) { return false; }
        shuffles.push(us);
    }
    if shuffles.len == 0 && binops.len == 0 { return false; }
    let nload = ty_count(t);
    let first = if shuffles.len > 0 { shuffles[0] } else { binops[0] };
    let factor, index0 = ia_is_deinterleave_mask(first, nload);
    if factor < 0 { return false; }
    let vty = vals[first].ty;
    var indices: i64[>..<] = [];
    for s in shuffles {
        if vals[s].ty != vty { return false; }
        let idx = ia_deinterleave_index(s, factor);
        if idx < 0 { return false; }
        indices.push(idx);
    }
    for s in binops {
        if vals[s].ty != vty { return false; }
        let idx = ia_deinterleave_index(s, factor);
        if idx < 0 { return false; }
        let bi = op(s, 0);
        if op(bi, 0) == ld { indices.push(idx); }
        if op(bi, 1) == ld { indices.push(idx); }
    }
    if !ia_try_replace_extracts(extracts, shuffles) { return false; }
    let bchanged = ia_replace_binop_shuffles(binops, shuffles, ld);
    if !is_ld {
        let mask, gap = ia_get_mask(ia_mask_operand(ld), factor, ty_count(vty), false);
        if mask < 0 { return false; }
        // X86TargetLowering::lowerInterleavedLoad needs a LoadInst
        return extracts.len > 0 || bchanged;
    }
    if !x86_lower_interleaved_load(ld, shuffles, indices, factor) { return extracts.len > 0 || bchanged; }
    for s in shuffles { ia_dead_add(s); }
    ia_dead_add(ld);
    return true;
}

// replaceBinOpShuffles
fn ia_replace_binop_shuffles(binops: i32[>..<]&, shuffles: i32[>..<]&, ld: i32) -> bool {
    for sv in binops {
        let bi = op(sv, 0);
        let o0 = op(bi, 0);
        let o1 = op(bi, 1);
        let n = ia_mask_len(sv);
        var mask: i32[>..<] = [];
        for k in n { mask.push(ia_mask(sv, k) as i32); }
        let s1 = ia_new_shuffle(o0, mask, sv);
        set_name_from(s1, sv);
        let s2 = ia_new_shuffle(o1, mask, sv);
        set_name_from(s2, sv);
        // BinaryOperator::CreateWithCopiedFlags(Opc, S1, S2, BI, Name, InsertPos)
        let nb = create_inst(iop(bi), vals[s1].ty, [s1, s2]);
        insts[inst_of(nb)].flags = insts[inst_of(bi)].flags;
        insts[inst_of(nb)].fmf = insts[inst_of(bi)].fmf;
        inst_insert_before(nb, sv);
        set_name_from(nb, bi);
        rauw(sv, nb);
        cu_recursively_delete_dead(sv);
        if op(s1, 0) == ld { shuffles.push(s1); }
        if op(s2, 0) == ld { shuffles.push(s2); }
    }
    return binops.len > 0;
}
// new ShuffleVectorInst(V, poison, Mask, Name, InsertPos)
fn ia_new_shuffle(v: i32, mask: i32[>..<]&, before: i32) -> i32 {
    let rt = ty_vector(types[vals[v].ty].a, mask.len, false);
    let s = create_inst(OP_SHUFFLEVECTOR, rt, [v, c_poison(vals[v].ty)]);
    let at = ints.len as i32;
    for m in mask { ints.push(m); }
    insts[inst_of(s)].aux = at;
    insts[inst_of(s)].naux = mask.len as i32;
    inst_insert_before(s, before);
    return s;
}

// tryReplaceExtracts
fn ia_try_replace_extracts(extracts: i32[>..<]&, shuffles: i32[>..<]&) -> bool {
    if extracts.len == 0 { return true; }
    var rv: i32[>..<] = [];
    var ri: i64[>..<] = [];
    for e in extracts {
        let index = cint_sext(op(e, 1));
        var found = false;
        for s in shuffles {
            if !dt_value_dominates_inst(s, e) { continue; }
            for i in ia_mask_len(s) {
                if ia_mask(s, i) == index { rv.push(s); ri.push(i); found = true; break; }
            }
            if found { break; }
        }
        if !found { return false; }
    }
    // the replacements (a DenseMap walk in LLVM: each replacement is local to its extract)
    for k in extracts.len {
        let e = extracts[k];
        irb_set_prefix("");
        irb_set_before(e);
        let ne = irb_extractelement(rv[k], c_int(T_I64, ri[k]), "");
        rauw(e, ne);
        inst_erase_from_parent(e);
    }
    return true;
}

// lowerInterleavedStore (a store, vp.store or masked.store)
fn ia_lower_interleaved_store(st: i32) -> bool {
    let si = inst_of(st);
    let is_st = iop(st) == OP_STORE;
    if is_st && (insts[si].ord != 0 || (insts[si].bits & 1) != 0) { return false; }
    let sv = if is_st { op(st, 0) } else { cb_arg(st, 0) };
    if !is_inst(sv) || iop(sv) != OP_SHUFFLEVECTOR || !cgp_one_use(sv) || types[vals[sv].ty].kind == TK_SVEC { return false; }
    // isReInterleaveMask(SVI, Factor, MaxFactor)
    if ia_mask_len(sv) < 4 { return false; }
    let opty = vals[op(sv, 0)].ty;
    if types[opty].kind != TK_FVEC { return false; }
    var f: i64 = 2;
    var found = false;
    while f <= IA_MAX_FACTOR {
        if ia_is_interleave_mask(sv, f, ty_count(opty) * 2) { found = true; break; }
        f++;
    }
    if !found { return false; }
    if !is_st {
        let mask, gap = ia_get_mask(ia_mask_operand(st), f, ia_mask_len(sv) / f, false);
        // X86TargetLowering::lowerInterleavedStore needs a StoreInst
        return false;
    }
    if !x86_lower_interleaved_store(st, sv, f) { return false; }
    ia_dead_add(st);
    ia_dead_add(sv);
    return true;
}

fn ia_deinterleave_factor(id: i32) -> i64 {
    if id == IID_vector_deinterleave2 { return 2; }
    if id == IID_vector_deinterleave3 { return 3; }
    if id == IID_vector_deinterleave4 { return 4; }
    if id == IID_vector_deinterleave5 { return 5; }
    if id == IID_vector_deinterleave6 { return 6; }
    if id == IID_vector_deinterleave7 { return 7; }
    if id == IID_vector_deinterleave8 { return 8; }
    return 0;
}
fn ia_interleave_factor(id: i32) -> i64 {
    if id == IID_vector_interleave2 { return 2; }
    if id == IID_vector_interleave3 { return 3; }
    if id == IID_vector_interleave4 { return 4; }
    if id == IID_vector_interleave5 { return 5; }
    if id == IID_vector_interleave6 { return 6; }
    if id == IID_vector_interleave7 { return 7; }
    if id == IID_vector_interleave8 { return 8; }
    return 0;
}

// DeadInsts (SmallSetVector): erased at the end of the function
var ia_dead: i32[>..<];
fn ia_dead_add(i: i32) { if position(ia_dead, i) < 0 { ia_dead.push(i); } }

fn interleaved_access_run(fv: i32) -> u32 {
    dt_get(fv, DT_DOM);
    ia_dead.clear();
    var changed = false;
    // instructions(F): the next instruction is taken after the current one is processed
    var b = func_first_block(fv);
    while b >= 0 {
      var i = block_first(b);
      while i >= 0 {
        let o = iop(i);
        let id = inst_iid(i);
        if o == OP_LOAD || id == IID_vp_load || id == IID_masked_load { if ia_lower_interleaved_load(i) { changed = true; } }
        if o == OP_STORE || id == IID_vp_store || id == IID_masked_store { if ia_lower_interleaved_store(i) { changed = true; } }
        if id != 0 && ia_deinterleave_factor(id) != 0 {
            // lowerDeinterleaveIntrinsic: lowerDeinterleaveIntrinsicToLoad is TargetLowering's (false)
            let lv = cb_arg(i, 0);
            if is_inst(lv) && cgp_one_use(lv) && (inst_iid(lv) == IID_masked_load || inst_iid(lv) == IID_vp_load) {
                let dt = ty_field(vals[i].ty, 0);
                let mask, gap = ia_get_mask(ia_mask_operand(lv), ia_deinterleave_factor(id), ty_count(dt), types[dt].kind == TK_SVEC);
            }
        } else if id != 0 && ia_interleave_factor(id) != 0 {
            // lowerInterleaveIntrinsic: lowerInterleaveIntrinsicToStore is TargetLowering's (false)
            if cgp_one_use(i) {
                let sb = uses[vals[i].first_use].user;
                let sid = inst_iid(sb);
                if is_inst(sb) && (sid == IID_masked_store || sid == IID_vp_store) {
                    let at = vals[cb_arg(i, 0)].ty;
                    let factor = ia_interleave_factor(id);
                    let mask, gap = ia_get_mask(ia_mask_operand(sb), factor, ty_count(at), types[at].kind == TK_SVEC);
                    // a gap mask: "it is possible that we already changed the IR, hence returning true"
                    if mask >= 0 && gap != ((1 as u64) << (factor as u64)) - 1 { changed = true; }
                }
            }
        }
        i = inst_next(i);
      }
      b = block_next(b);
    }
    for d in ia_dead { inst_erase_from_parent(d); }
    ia_dead.clear();
    if !changed { return PA_ALL; }
    // the legacy pass preserves nothing besides its required DominatorTree's users' view; CFG unchanged
    return PA_CFG;
}
