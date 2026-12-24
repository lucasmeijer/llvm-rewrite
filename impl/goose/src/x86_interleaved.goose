// X86TargetLowering::lowerInterleavedLoad / lowerInterleavedStore: port of
// llvm/lib/Target/X86/X86InterleavedAccess.cpp (X86InterleavedAccessGroup: isSupported, decompose, transpose_4x4,
// interleave8bitStride4VF8, interleave8bitStride4, interleave8bitStride3, deinterleave8bitStride3,
// lowerIntoOptimizedSequence and the mask helpers), with createUnpackShuffleMask (X86ISelLowering.cpp) and
// concatenateVectors / createSequentialMask (llvm/lib/Analysis/VectorUtils.cpp).
//
// An MVT here is (element bits, element count). The builder is IRBuilder<> Builder(Inst) (ConstantFolder): every
// new instruction goes in front of the wide load / store and gets its debug location.
import std;
import ir;
import irutil;
import instinfo;
import datalayout;
import tti_x86;
import vecutils;
import sroa;

// the 0..63 Concat table
fn xia_seq(n: i64, out: i32[>..<]&) { out.clear(); for k in n { out.push(k as i32); } }
// createSequentialMask(Start, NumInts, NumUndefs)
fn xia_sequential_mask(start: i64, n: i64, undefs: i64, out: i32[>..<]&) {
    out.clear();
    for k in n { out.push((start + k) as i32); }
    for k in undefs { out.push(-1); }
}
fn xia_shuf(a: i32, b: i32, mask: const i32[:]) -> i32 { irb_shuffle(a, b, mask, "", false) }
fn xia_shuf1(a: i32, mask: const i32[:]) -> i32 { irb_shuffle(a, -1, mask, "", false) }

// createUnpackShuffleMask(VT, Mask, Lo, Unary)
fn xia_unpack_mask(ebits: i64, n: i64, lo: bool, unary: bool, out: i32[>..<]&) {
    out.clear();
    let per_lane = 128 / ebits;
    for i in n {
        let lane_start = (i / per_lane) * per_lane;
        var pos = (i % per_lane) / 2 + lane_start;
        if !unary { pos += n * (i % 2); }
        if !lo { pos += per_lane / 2; }
        out.push(pos as i32);
    }
}
fn xia_narrow(scale: i64, mask: const i32[:], out: i32[>..<]&) { out.clear(); vu_narrow_mask(scale, mask, out); }

// genShuffleBland(VT, Mask, Out, LowOffset, HighOffset)
fn xia_gen_shuffle_bland(n: i64, mask: const i32[:], out: i32[>..<]&, low: i64, high: i64) {
    for i in mask { out.push((i as i64 + low) as i32); }
    for i in mask { out.push((i as i64 + high + n) as i32); }
}

// reorderSubVector(VT, TransposedMatrix, Vec, VPShuf, VecElems, Stride, Builder)
fn xia_reorder_sub_vector(n: i64, tm: i32[>..<]&, vec: const i32[:], vpshuf: const i32[:], vec_elems: i64, stride: i64) {
    if vec_elems == 16 {
        for i in stride { tm[i] = xia_shuf1(vec[i], vpshuf); }
        return;
    }
    var opt: i32[>..<] = [];
    var temp: i32[8] = [-1, -1, -1, -1, -1, -1, -1, -1];
    var i: i64 = 0;
    while i < (vec_elems / 16) * stride {
        opt.clear();
        xia_gen_shuffle_bland(n, vpshuf, opt, (i / stride) * 16, (i + 1) / stride * 16);
        temp[i / 2] = xia_shuf(vec[i % stride], vec[(i + 1) % stride], opt);
        i += 2;
    }
    if vec_elems == 32 {
        for k in stride { tm[k] = temp[k]; }
        return;
    }
    var cat: i32[>..<] = [];
    xia_seq(64, cat);
    for k in stride { tm[k] = xia_shuf(temp[2 * k], temp[2 * k + 1], cat); }
}

// transpose_4x4
fn xia_transpose_4x4(m: const i32[:], tm: i32[>..<]&) {
    tm.clear();
    for k in 4 { tm.push(-1); }
    let v1 = xia_shuf(m[0], m[2], [0, 1, 4, 5]);
    let v2 = xia_shuf(m[1], m[3], [0, 1, 4, 5]);
    let v3 = xia_shuf(m[0], m[2], [2, 3, 6, 7]);
    let v4 = xia_shuf(m[1], m[3], [2, 3, 6, 7]);
    tm[0] = xia_shuf(v1, v2, [0, 4, 2, 6]);
    tm[2] = xia_shuf(v3, v4, [0, 4, 2, 6]);
    tm[1] = xia_shuf(v1, v2, [1, 5, 3, 7]);
    tm[3] = xia_shuf(v3, v4, [1, 5, 3, 7]);
}

// interleave8bitStride4VF8
fn xia_interleave8_stride4_vf8(m: const i32[:], tm: i32[>..<]&) {
    tm.clear();
    for k in 2 { tm.push(-1); }
    var mask_low: i32[>..<] = [];
    for i in 8 { mask_low.push(i as i32); mask_low.push((i + 8) as i32); }
    var lt: i32[>..<] = [];
    var ht: i32[>..<] = [];
    var lw: i32[>..<] = [];
    var hw: i32[>..<] = [];
    xia_unpack_mask(16, 8, true, false, lt);
    xia_unpack_mask(16, 8, false, false, ht);
    xia_narrow(2, ht, hw);
    xia_narrow(2, lt, lw);
    let l1 = xia_shuf(m[0], m[1], mask_low);
    let l2 = xia_shuf(m[2], m[3], mask_low);
    tm[0] = xia_shuf(l1, l2, lw);
    tm[1] = xia_shuf(l1, l2, hw);
}

// interleave8bitStride4(Matrix, TransposedMatrix, NumOfElm)
fn xia_interleave8_stride4(m: const i32[:], tm: i32[>..<]&, n: i64) {
    tm.clear();
    for k in 4 { tm.push(-1); }
    var mh: i32[>..<] = [];
    var ml: i32[>..<] = [];
    var lh0: i32[>..<] = [];
    var lh1: i32[>..<] = [];
    var mht: i32[>..<] = [];
    var mlt: i32[>..<] = [];
    xia_unpack_mask(8, n, true, false, ml);
    xia_unpack_mask(8, n, false, false, mh);
    // HalfVT = scaleVectorType(VT)
    xia_unpack_mask(16, n / 2, true, false, mlt);
    xia_unpack_mask(16, n / 2, false, false, mht);
    xia_narrow(2, mlt, lh0);
    xia_narrow(2, mht, lh1);
    let iv0 = xia_shuf(m[0], m[1], ml);
    let iv1 = xia_shuf(m[0], m[1], mh);
    let iv2 = xia_shuf(m[2], m[3], ml);
    let iv3 = xia_shuf(m[2], m[3], mh);
    let ivs: i32[4] = [iv0, iv1, iv2, iv3];
    var out: i32[4] = [-1, -1, -1, -1];
    for i in 4 {
        if i % 2 == 0 { out[i] = xia_shuf(ivs[i / 2], ivs[i / 2 + 2], lh0); }
        else { out[i] = xia_shuf(ivs[i / 2], ivs[i / 2 + 2], lh1); }
    }
    if n == 16 {
        for k in 4 { tm[k] = out[k]; }
        return;
    }
    var cat: i32[>..<] = [];
    xia_seq(16, cat);
    xia_reorder_sub_vector(n, tm, out[..], cat, n, 4);
}

// createShuffleStride(VT, Stride, Mask)
fn xia_shuffle_stride(ebits: i64, n: i64, stride: i64, out: i32[>..<]&) {
    let size = ebits * n;
    let lanes = max(size / 128, 1);
    let lane_size = n / lanes;
    for lane in lanes {
        for i in lane_size { out.push(((i * stride) % lane_size + lane_size * lane) as i32); }
    }
}
// setGroupSize(VT, SizeInfo)
fn xia_group_size(ebits: i64, n: i64, out: i64[>..<]&) {
    let size = ebits * n;
    let vf = n / max(size / 128, 1);
    var first: i64 = 0;
    for i in 3 {
        let g = (vf - first + 2) / 3;   // std::ceil((VF - FirstGroupElement) / 3.0)
        out.push(g);
        first = (g * 3 + first) % vf;
    }
}
// DecodePALIGNRMask(VT, Imm, ShuffleMask, AlignDirection, Unary)
fn xia_palignr_mask(ebits: i64, n: i64, imm0: i64, out: i32[>..<]&, align_dir: bool, unary: bool) {
    let lanes = max(ebits * n / 128, 1);
    let lane_elts = n / lanes;
    let imm = if align_dir { imm0 } else { lane_elts - imm0 };
    let off = imm * (ebits / 8);
    var l: i64 = 0;
    while l != n {
        for i in lane_elts {
            var base = i + off;
            if base >= lane_elts { base = if unary { base % lane_elts } else { base + n - lane_elts }; }
            out.push((base + l) as i32);
        }
        l += lane_elts;
    }
}

// concatSubVector(Vec, InVec, VecElems, Builder)
fn xia_concat_sub_vector(vec: i32[>..<]&, inv: const i32[:], vec_elems: i64) {
    if vec_elems == 16 {
        for i in 3 { vec[i] = inv[i]; }
        return;
    }
    var c32: i32[>..<] = [];
    xia_seq(32, c32);
    for j in vec_elems / 32 {
        for i in 3 { vec[i + j * 3] = xia_shuf(inv[j * 6 + i], inv[j * 6 + i + 3], c32); }
    }
    if vec_elems == 32 { return; }
    var c64: i32[>..<] = [];
    xia_seq(64, c64);
    for i in 3 { vec[i] = xia_shuf(vec[i], vec[i + 3], c64); }
}

// deinterleave8bitStride3(InVec, TransposedMatrix, VecElems); VT = MVT::getVT(Shuffles[0]->getType())
fn xia_deinterleave8_stride3(inv: const i32[:], tm: i32[>..<]&, vec_elems: i64, sebits: i64, sn: i64) {
    tm.clear();
    for k in 3 { tm.push(-1); }
    var vpshuf: i32[>..<] = [];
    var va0: i32[>..<] = [];
    var va1: i32[>..<] = [];
    var va2: i32[>..<] = [];
    var va3: i32[>..<] = [];
    var gs: i64[>..<] = [];
    xia_shuffle_stride(sebits, sn, 3, vpshuf);
    xia_group_size(sebits, sn, gs);
    xia_palignr_mask(sebits, sn, gs[2], va0, false, false);
    xia_palignr_mask(sebits, sn, gs[1], va1, false, false);
    xia_palignr_mask(sebits, sn, gs[2] + gs[1], va2, true, true);
    xia_palignr_mask(sebits, sn, gs[1], va3, true, true);
    var vec: i32[>..<] = [];
    for k in 6 { vec.push(-1); }
    xia_concat_sub_vector(vec, inv, vec_elems);
    for i in 3 { vec[i] = xia_shuf1(vec[i], vpshuf); }
    var temp: i32[3] = [-1, -1, -1];
    for i in 3 { temp[i] = xia_shuf(vec[(i + 2) % 3], vec[i], va0); }
    for i in 3 { vec[i] = xia_shuf(temp[(i + 1) % 3], temp[i], va1); }
    let tv = xia_shuf1(vec[1], va3);
    tm[0] = xia_shuf1(vec[0], va2);
    tm[1] = if vec_elems == 8 { vec[2] } else { tv };
    tm[2] = if vec_elems == 8 { tv } else { vec[2] };
}

// group2Shuffle(VT, Mask, Output)
fn xia_group2_shuffle(ebits: i64, n: i64, mask: const i64[:], out: i32[>..<]&) {
    var ig: i64[3] = [0, 0, 0];
    var index: i64 = 0;
    let width = ebits * n;
    let lane = if width / 128 > 0 { width / 128 } else { 1 };
    for i in 3 {
        ig[(index * 3) % (n / lane)] = index;
        index += mask[i];
    }
    for i in n / lane {
        out.push(ig[i % 3] as i32);
        ig[i % 3] += 1;
    }
}

// interleave8bitStride3(InVec, TransposedMatrix, VecElems)
fn xia_interleave8_stride3(inv: const i32[:], tm: i32[>..<]&, vec_elems: i64) {
    tm.clear();
    for k in 3 { tm.push(-1); }
    var gs: i64[>..<] = [];
    var vpshuf: i32[>..<] = [];
    var va0: i32[>..<] = [];
    var va1: i32[>..<] = [];
    var va2: i32[>..<] = [];
    var vb2: i32[>..<] = [];
    var vb3: i32[>..<] = [];
    let n = vec_elems;
    xia_group_size(8, n, gs);
    xia_palignr_mask(8, n, gs[0], va0, true, false);
    xia_palignr_mask(8, n, gs[1], va1, true, false);
    xia_palignr_mask(8, n, gs[2], va2, true, false);
    xia_palignr_mask(8, n, gs[1] + gs[2], vb2, false, true);
    xia_palignr_mask(8, n, gs[1], vb3, false, true);
    var vec: i32[3] = [-1, -1, -1];
    vec[0] = xia_shuf1(inv[0], vb2);
    vec[1] = xia_shuf1(inv[1], vb3);
    vec[2] = inv[2];
    var temp: i32[3] = [-1, -1, -1];
    for i in 3 { temp[i] = xia_shuf(vec[i], vec[(i + 2) % 3], va1); }
    for i in 3 { vec[i] = xia_shuf(temp[i], temp[(i + 1) % 3], va2); }
    xia_group2_shuffle(8, n, gs, vpshuf);
    xia_reorder_sub_vector(n, tm, vec[..], vpshuf, n, 3);
}

// isSupported()
fn xia_is_supported(inst: i32, shuffles: const i32[:], factor: i64) -> bool {
    let sty = vals[shuffles[0]].ty as i32;
    let esize = dl_size_bits(types[sty].a);
    if !x86_avx() || (factor != 4 && factor != 3) { return false; }
    var wide: i64 = 0;
    if iop(inst) == OP_LOAD {
        wide = dl_size_bits(vals[inst].ty as i32);
        if types[vals[op(inst, 0)].ty].n != 0 { return false; }
    } else {
        wide = dl_size_bits(sty);
    }
    if esize == 64 && wide == 1024 && factor == 4 { return true; }
    if esize == 8 && iop(inst) == OP_STORE && factor == 4 && (wide == 256 || wide == 512 || wide == 1024 || wide == 2048) {
        return true;
    }
    if esize == 8 && factor == 3 && (wide == 384 || wide == 768 || wide == 1536) { return true; }
    return false;
}

fn xia_ldst_align(i: i32) -> i64 { let a = insts[inst_of(i)].align as i64; if a == 0 { 1 } else { 1 << (a - 1) } }
fn xia_common_align(a: i64, off: i64) -> i64 { if off == 0 { a } else { let lo = off & (0 - off); if lo < a { lo } else { a } } }

// decompose(VecInst, NumSubVectors, SubVecTy, DecomposedVectors)
fn xia_decompose(vi: i32, nsub: i64, sub_ty: i32, indices: const i64[:], out: i32[>..<]&) {
    if iop(vi) == OP_SHUFFLEVECTOR {
        let o0 = op(vi, 0);
        let o1 = op(vi, 1);
        var m: i32[>..<] = [];
        for i in nsub {
            xia_sequential_mask(indices[i], ty_count(sub_ty), 0, m);
            out.push(xia_shuf(o0, o1, m));
        }
        return;
    }
    var base_ty = sub_ty;
    var nloads = nsub;
    let len = dl_size_bits(vals[vi].ty as i32);
    let p = op(vi, 0);
    if len == 768 || len == 1536 {
        base_ty = ty_vector(T_I8, 16, false);
        nloads = nsub * (len / 384);
    }
    let first = xia_ldst_align(vi);
    let next = xia_common_align(first, dl_size_bits(base_ty) / 8);
    var al = first;
    for i in nloads {
        let g = irb_gep(base_ty, p, [c_int(T_I32, i)], 0, "", false);
        out.push(irb_load(base_ty, g, al, false, "", false));
        al = next;
    }
}

// concatenateVectors(Builder, Vecs)
fn xia_concatenate(vecs: const i32[:]) -> i32 {
    var res: i32[>..<] = [];
    for v in vecs { res.push(v); }
    var m: i32[>..<] = [];
    while res.len > 1 {
        var tmp: i32[>..<] = [];
        var i: i64 = 0;
        while i < res.len - 1 {
            let v0 = res[i];
            var v1 = res[i + 1];
            let n1 = ty_count(vals[v0].ty);
            let n2 = ty_count(vals[v1].ty);
            if n1 > n2 {
                xia_sequential_mask(0, n2, n1 - n2, m);
                v1 = xia_shuf1(v1, m);
            }
            xia_sequential_mask(0, n1 + n2, 0, m);
            tmp.push(xia_shuf(v0, v1, m));
            i += 2;
        }
        if res.len % 2 != 0 { tmp.push(res[res.len - 1]); }
        res.clear();
        for x in tmp { res.push(x); }
    }
    return res[0];
}

// X86TargetLowering::lowerInterleavedLoad(LI, nullptr, Shuffles, Indices, Factor, GapMask)
fn x86_lower_interleaved_load(ld: i32, shuffles: const i32[:], indices: const i64[:], factor: i64) -> bool {
    if !xia_is_supported(ld, shuffles, factor) { return false; }
    // lowerIntoOptimizedSequence, load half
    irb_set_before(ld);
    irb_set_prefix("");
    let sty = vals[shuffles[0]].ty as i32;
    let nsub = ty_count(vals[ld].ty) / factor;
    if !(nsub == 4 || nsub == 8 || nsub == 16 || nsub == 32 || nsub == 64) || ty_count(sty) != nsub { return false; }
    var dec: i32[>..<] = [];
    xia_decompose(ld, factor, sty, indices, dec);
    var tv: i32[>..<] = [];
    if nsub == 4 { xia_transpose_4x4(dec, tv); }
    else { xia_deinterleave8_stride3(dec, tv, nsub, dl_size_bits(types[sty].a), ty_count(sty)); }
    for i in shuffles.len { rauw(shuffles[i], tv[indices[i]]); }
    return true;
}

// X86TargetLowering::lowerInterleavedStore(SI, nullptr, SVI, Factor, GapMask)
fn x86_lower_interleaved_store(st: i32, sv: i32, factor: i64) -> bool {
    var indices: i64[>..<] = [];
    for k in factor { indices.push(ints[insts[inst_of(sv)].aux + k] as i64); }
    let shuffles: i32[1] = [sv];
    if !xia_is_supported(st, shuffles[..], factor) { return false; }
    irb_set_before(st);
    irb_set_prefix("");
    let sty = vals[sv].ty as i32;
    let et = types[sty].a as i32;
    let nsub = ty_count(sty) / factor;
    var dec: i32[>..<] = [];
    xia_decompose(sv, factor, ty_vector(et, nsub, false), indices, dec);
    var tv: i32[>..<] = [];
    if nsub == 4 { xia_transpose_4x4(dec, tv); }
    else if nsub == 8 { xia_interleave8_stride4_vf8(dec, tv); }
    else if nsub == 16 || nsub == 32 || nsub == 64 {
        if factor == 4 { xia_interleave8_stride4(dec, tv, nsub); }
        if factor == 3 { xia_interleave8_stride3(dec, tv, nsub); }
    } else {
        return false;
    }
    let wide = xia_concatenate(tv);
    irb_store(wide, op(st, 1), xia_ldst_align(st), false);
    return true;
}
