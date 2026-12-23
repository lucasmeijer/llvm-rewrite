// MergeFunctions: merge functions that are equivalent (a thunk, an alias or a direct replacement).
// Ports of:
//   llvm/lib/Transforms/IPO/MergeFunctions.cpp       (MergeFunctions::run/insert/remove/removeUsers, mergeTwoFunctions,
//                                                     writeThunk, writeAlias, writeThunkOrAliasIfNeeded,
//                                                     replaceDirectCallers)
//   llvm/lib/Transforms/Utils/FunctionComparator.cpp (FunctionComparator)
//   llvm/lib/IR/StructuralHash.cpp                   (StructuralHash(F), the non-detailed hash)
//   llvm/lib/Support/xxhash.cpp                      (xxh3_64bits, stable_hash_combine)
//
// The FnTree (a std::set ordered by (hash, FunctionComparator)) is kept as buckets of equal hash, searched for an
// element that compares equal: a set holds at most one element equal to a key and insert() only needs that one,
// so the result is the tree's. For the same reason the comparator only has to decide equality: compare() == 0
// does not depend on GlobalNumberState's numbering (two globals are equal iff they are the same global), and the
// serial numbers of cmpValues are equal at every step iff the operands pair up one to one, whatever order the
// operands are visited in. Deferred entries are WeakTrackingVHs (wvh.goose).
// -mergefunc-preserve-debug-info (MergeFunctionsPDI): the thunk is written into G's entry block, keeping the
// parameter debug info (filterInstsUnrelatedToPDI).
import std;
import os;
import ir;
import irutil;
import calls;
import instinfo;
import gen_attrs;
import gen_iids;
import flags;
import wvh;
import vt;
import pm;
import scev;
import datalayout;
import ipoutil;
import ipo_globals;
import ipo_args;
import psi;
import inline_function;
import instident;
import constfold;
import dinfo;
import debugify;
import loop_unroll;

// ---------------------------------------------------------------------------------------------
// xxh3_64bits (scalar path) and stable_hash_combine

let XXH_SECRET: u8[192] = [
    0xb8, 0xfe, 0x6c, 0x39, 0x23, 0xa4, 0x4b, 0xbe, 0x7c, 0x01, 0x81, 0x2c, 0xf7, 0x21, 0xad, 0x1c,
    0xde, 0xd4, 0x6d, 0xe9, 0x83, 0x90, 0x97, 0xdb, 0x72, 0x40, 0xa4, 0xa4, 0xb7, 0xb3, 0x67, 0x1f,
    0xcb, 0x79, 0xe6, 0x4e, 0xcc, 0xc0, 0xe5, 0x78, 0x82, 0x5a, 0xd0, 0x7d, 0xcc, 0xff, 0x72, 0x21,
    0xb8, 0x08, 0x46, 0x74, 0xf7, 0x43, 0x24, 0x8e, 0xe0, 0x35, 0x90, 0xe6, 0x81, 0x3a, 0x26, 0x4c,
    0x3c, 0x28, 0x52, 0xbb, 0x91, 0xc3, 0x00, 0xcb, 0x88, 0xd0, 0x65, 0x8b, 0x1b, 0x53, 0x2e, 0xa3,
    0x71, 0x64, 0x48, 0x97, 0xa2, 0x0d, 0xf9, 0x4e, 0x38, 0x19, 0xef, 0x46, 0xa9, 0xde, 0xac, 0xd8,
    0xa8, 0xfa, 0x76, 0x3f, 0xe3, 0x9c, 0x34, 0x3f, 0xf9, 0xdc, 0xbb, 0xc7, 0xc7, 0x0b, 0x4f, 0x1d,
    0x8a, 0x51, 0xe0, 0x4b, 0xcd, 0xb4, 0x59, 0x31, 0xc8, 0x9f, 0x7e, 0xc9, 0xd9, 0x78, 0x73, 0x64,
    0xea, 0xc5, 0xac, 0x83, 0x34, 0xd3, 0xeb, 0xc3, 0xc5, 0x81, 0xa0, 0xff, 0xfa, 0x13, 0x63, 0xeb,
    0x17, 0x0d, 0xdd, 0x51, 0xb7, 0xf0, 0xda, 0x49, 0xd3, 0x16, 0x55, 0x26, 0x29, 0xd4, 0x68, 0x9e,
    0x2b, 0x16, 0xbe, 0x58, 0x7d, 0x47, 0xa1, 0xfc, 0x8f, 0xf8, 0xb8, 0xd1, 0x7a, 0xd0, 0x31, 0xce,
    0x45, 0xcb, 0x3a, 0x8f, 0x95, 0x16, 0x04, 0x28, 0xaf, 0xd7, 0xfb, 0xca, 0xbb, 0x4b, 0x40, 0x7e,
];
let XXH_PRIME32_1: u64 = 0x9E3779B1;
let XXH_PRIME32_2: u64 = 0x85EBCA77;
let XXH_PRIME32_3: u64 = 0xC2B2AE3D;
let XXH_PRIME64_1: u64 = 11400714785074694791;
let XXH_PRIME64_2: u64 = 14029467366897019727;
let XXH_PRIME64_3: u64 = 1609587929392839161;
let XXH_PRIME64_4: u64 = 9650029242287828579;
let XXH_PRIME64_5: u64 = 2870177450012600261;
let XXH_PRIME_MX1: u64 = 0x165667919E3779F9;
let XXH_PRIME_MX2: u64 = 0x9FB21C651E98DF25;

fn xx_r64(b: const u8[:], at: i64) -> u64 {
    var v: u64 = 0;
    for i in 8 { v |= (b[at + i] as u64) << ((8 * i) as u64); }
    return v;
}
fn xx_r32(b: const u8[:], at: i64) -> u64 {
    var v: u64 = 0;
    for i in 4 { v |= (b[at + i] as u64) << ((8 * i) as u64); }
    return v;
}
fn xx_s64(at: i64) -> u64 { xx_r64(XXH_SECRET[..], at) }
fn xx_rotl64(x: u64, r: u64) -> u64 { (x << r) | (x >> (64 - r)) }
fn xx_bswap64(x: u64) -> u64 {
    var r: u64 = 0;
    for i in 8 { r = (r << 8) | ((x >> ((8 * i) as u64)) & 0xff); }
    return r;
}
fn xx_avalanche64(h0: u64) -> u64 {
    var h = h0;
    h ^= h >> 33; h *= XXH_PRIME64_2; h ^= h >> 29; h *= XXH_PRIME64_3; h ^= h >> 32;
    return h;
}
fn xx3_avalanche(h0: u64) -> u64 { var h = h0; h ^= h >> 37; h *= XXH_PRIME_MX1; h ^= h >> 32; return h; }
// XXH3_mul128_fold64 (the portable cross-product form)
fn xx_mul128_fold64(lhs: u64, rhs: u64) -> u64 {
    let lo_lo = (lhs & 0xFFFFFFFF) * (rhs & 0xFFFFFFFF);
    let hi_lo = (lhs >> 32) * (rhs & 0xFFFFFFFF);
    let lo_hi = (lhs & 0xFFFFFFFF) * (rhs >> 32);
    let hi_hi = (lhs >> 32) * (rhs >> 32);
    let cross = (lo_lo >> 32) + (hi_lo & 0xFFFFFFFF) + lo_hi;
    let upper = (hi_lo >> 32) + (cross >> 32) + hi_hi;
    let lower = (cross << 32) | (lo_lo & 0xFFFFFFFF);
    return upper ^ lower;
}
fn xx_mix16b(b: const u8[:], at: i64, sec: i64) -> u64 {
    let lhs = xx_s64(sec) ^ xx_r64(b, at);
    let rhs = xx_s64(sec + 8) ^ xx_r64(b, at + 8);
    return xx_mul128_fold64(lhs, rhs);
}
fn xx_acc512(acc: u64[8]&, b: const u8[:], at: i64, sec: i64) {
    for i in 8 {
        let dv = xx_r64(b, at + 8 * i);
        let dk = dv ^ xx_s64(sec + 8 * i);
        acc[i ^ 1] += dv;
        acc[i] += (dk & 0xFFFFFFFF) * (dk >> 32);
    }
}
fn xx_scramble(acc: u64[8]&, sec: i64) {
    for i in 8 { acc[i] ^= acc[i] >> 47; acc[i] ^= xx_s64(sec + 8 * i); acc[i] *= XXH_PRIME32_1; }
}
fn xxh3_64bits(b: const u8[:]) -> u64 {
    let len = b.len;
    let ulen = len as u64;
    if len <= 16 {
        if len > 8 {
            let lo = xx_s64(24) ^ xx_s64(32);
            let hi = xx_s64(40) ^ xx_s64(48);
            let ilo = lo ^ xx_r64(b, 0);
            let ihi = hi ^ xx_r64(b, len - 8);
            return xx3_avalanche(ulen + xx_bswap64(ilo) + ihi + xx_mul128_fold64(ilo, ihi));
        }
        if len >= 4 {
            let i1 = xx_r32(b, 0);
            let i2 = xx_r32(b, len - 4);
            var acc = xx_s64(8) ^ xx_s64(16);
            acc ^= i2 | (i1 << 32);
            acc ^= xx_rotl64(acc, 49) ^ xx_rotl64(acc, 24);
            acc *= XXH_PRIME_MX2;
            acc ^= (acc >> 35) + ulen;
            acc *= XXH_PRIME_MX2;
            return acc ^ (acc >> 28);
        }
        if len != 0 {
            let c1 = b[0] as u64;
            let c2 = b[len >> 1] as u64;
            let c3 = b[len - 1] as u64;
            let combined = (c1 << 16) | (c2 << 24) | c3 | (ulen << 8);
            let bitflip = xx_r32(XXH_SECRET[..], 0) ^ xx_r32(XXH_SECRET[..], 4);
            return xx_avalanche64(combined ^ bitflip);
        }
        return xx_avalanche64(xx_s64(56) ^ xx_s64(64));
    }
    if len <= 128 {
        var acc = ulen * XXH_PRIME64_1;
        acc += xx_mix16b(b, 0, 0);
        var acc_end = xx_mix16b(b, len - 16, 16);
        if len > 32 {
            acc += xx_mix16b(b, 16, 32);
            acc_end += xx_mix16b(b, len - 32, 48);
            if len > 64 {
                acc += xx_mix16b(b, 32, 64);
                acc_end += xx_mix16b(b, len - 48, 80);
                if len > 96 {
                    acc += xx_mix16b(b, 48, 96);
                    acc_end += xx_mix16b(b, len - 64, 112);
                }
            }
        }
        return xx3_avalanche(acc + acc_end);
    }
    if len <= 240 {
        var acc = ulen * XXH_PRIME64_1;
        let rounds = len / 16;
        for i in 8 { acc += xx_mix16b(b, 16 * i, 16 * i); }
        acc = xx3_avalanche(acc);
        for i in 8..rounds { acc += xx_mix16b(b, 16 * i, 16 * (i - 8) + 3); }
        acc += xx_mix16b(b, len - 16, 136 - 17);
        return xx3_avalanche(acc);
    }
    // XXH3_hashLong_64b with the default secret
    let ssize: i64 = 192;
    let stripes_per_block = (ssize - 64) / 8;
    let block_len = 64 * stripes_per_block;
    let nb_blocks = (len - 1) / block_len;
    var acc: u64[8] = [XXH_PRIME32_3, XXH_PRIME64_1, XXH_PRIME64_2, XXH_PRIME64_3, XXH_PRIME64_4, XXH_PRIME32_2,
                       XXH_PRIME64_5, XXH_PRIME32_1];
    for n in nb_blocks {
        for s in stripes_per_block { xx_acc512(acc, b, n * block_len + s * 64, s * 8); }
        xx_scramble(acc, ssize - 64);
    }
    let nb_stripes = (len - 1 - block_len * nb_blocks) / 64;
    for s in nb_stripes { xx_acc512(acc, b, nb_blocks * block_len + s * 64, s * 8); }
    xx_acc512(acc, b, len - 64, ssize - 64 - 7);
    var r = ulen * XXH_PRIME64_1;
    for i in 4 {
        r += xx_mul128_fold64(acc[2 * i] ^ xx_s64(11 + 16 * i), acc[2 * i + 1] ^ xx_s64(11 + 16 * i + 8));
    }
    return xx3_avalanche(r);
}

// stable_hash_combine(ArrayRef<stable_hash>): xxh3 of the words' bytes
var sh_bytes: u8[>..<];
fn stable_hash_combine(hs: const u64[:]) -> u64 {
    sh_bytes.clear();
    for h in hs { for i in 8 { sh_bytes.push(((h >> ((8 * i) as u64)) & 0xff) as u8); } }
    return xxh3_64bits(sh_bytes[..]);
}

// ---------------------------------------------------------------------------------------------
// StructuralHash(F, DetailedHash = false)

var sh_visited: i32[>..];     // block value id -> stamp
var sh_stamp: i32 = 0;
fn sh_visit(b: i32) -> bool {
    while sh_visited.len <= b as i64 { sh_visited.push(0); }
    if sh_visited[b] == sh_stamp { return false; }
    sh_visited[b] = sh_stamp;
    return true;
}

fn mf_structural_hash(f: i32) -> u64 {
    if func_is_decl(f) { return 4; }
    var hs: u64[>..<] = [];
    hs.push(4);
    hs.push(0x62642d6b6b2d6b72);    // FunctionHeaderHash
    hs.push(if ty_fn_vararg(func_type(f)) { 1 } else { 0 });
    hs.push(func_nargs(f) as u64);
    sh_stamp++;
    var stack: i32[>..<] = [];
    let entry = func_entry(f);
    stack.push(entry);
    sh_visit(entry);
    var one: u64[1] = [0];
    while stack.len > 0 {
        let bb = stack[stack.len - 1];
        stack.resize(stack.len - 1);
        hs.push(45798);             // BlockHeaderHash
        var i = block_first(bb);
        while i >= 0 {
            one[0] = iop(i) as u64;
            hs.push(stable_hash_combine(one[..]));
            i = inst_next(i);
        }
        for k in block_nsucc(bb) {
            let s = block_succ(bb, k);
            if sh_visit(s) { stack.push(s); }
        }
    }
    return stable_hash_combine(hs[..]);
}

// ---------------------------------------------------------------------------------------------
// FunctionComparator, as an equality test (see the header). The fc_* functions return 0 when LLVM's compare
// returns 0 and a nonzero value otherwise.

var fc_l: i32 = -1;           // FnL
var fc_r: i32 = -1;           // FnR
// sn_mapL / sn_mapR: value id -> serial number, valid when the stamp matches
var fc_snl: i32[>..];
var fc_snl_st: i32[>..];
var fc_snr: i32[>..];
var fc_snr_st: i32[>..];
var fc_nl: i32 = 0;
var fc_nr: i32 = 0;
var fc_stamp: i32 = 0;

fn fc_num(a: i64, b: i64) -> i64 { if a < b { -1 } else if a > b { 1 } else { 0 } }
fn fc_fail(what: const u8[:]) { write_stderr(str("opt: mergefunc: ", what, " is not implemented yet in the Goose opt\n")); exit(1); }

// cmpTypes: pointers of address space 0 compare as DL.getIntPtrType
recursive fn fc_types(tl0: i32, tr0: i32) -> i64 {
    var tl = tl0;
    var tr = tr0;
    if ty_kind(tl) == TK_PTR && types[tl].n == 0 { tl = ty_int(dl_ptr(0).bits); }
    if ty_kind(tr) == TK_PTR && types[tr].n == 0 { tr = ty_int(dl_ptr(0).bits); }
    if tl == tr { return 0; }
    let kl = ty_kind(tl) as i64;
    let kr = ty_kind(tr) as i64;
    if kl != kr { return fc_num(kl, kr); }
    if kl == TK_INT || kl == TK_BYTE { return fc_num(ty_bits(tl), ty_bits(tr)); }
    if kl == TK_PTR { return fc_num(types[tl].n as i64, types[tr].n as i64); }
    if kl == TK_STRUCT {
        let nl = types[tl].cnt;
        let nr = types[tr].cnt;
        if nl != nr { return fc_num(nl, nr); }
        let pl = (types[tl].flags & TF_PACKED) != 0;
        let pr = (types[tr].flags & TF_PACKED) != 0;
        if pl != pr { return if pl { 1 } else { -1 }; }
        for k in nl {
            let r = fc_types(ints[types[tl].a + k], ints[types[tr].a + k]);
            if r != 0 { return r; }
        }
        return 0;
    }
    if kl == TK_FUNC {
        let nl = ty_fn_nparams(tl);
        let nr = ty_fn_nparams(tr);
        if nl != nr { return fc_num(nl, nr); }
        if ty_fn_vararg(tl) != ty_fn_vararg(tr) { return if ty_fn_vararg(tl) { 1 } else { -1 }; }
        let rr = fc_types(ty_fn_ret(tl), ty_fn_ret(tr));
        if rr != 0 { return rr; }
        for k in nl {
            let r = fc_types(ty_fn_param(tl, k), ty_fn_param(tr, k));
            if r != 0 { return r; }
        }
        return 0;
    }
    if kl == TK_ARRAY {
        if types[tl].cnt != types[tr].cnt { return fc_num(types[tl].cnt, types[tr].cnt); }
        return fc_types(types[tl].a, types[tr].a);
    }
    if kl == TK_FVEC || kl == TK_SVEC {
        if types[tl].cnt != types[tr].cnt { return fc_num(types[tl].cnt, types[tr].cnt); }
        return fc_types(types[tl].a, types[tr].a);
    }
    if kl == TK_TARGETEXT { fc_fail("comparing target extension types"); }
    // void, the floating-point types, label, metadata, token, x86_amx: one type per kind
    return 0;
}

// cmpAPInts: the bit width, then the value
fn fc_apints(l: AP, r: AP) -> i64 {
    if l.w != r.w { return fc_num(l.w as i64, r.w as i64); }
    if ap_ugt(l, r) { return 1; }
    if ap_ugt(r, l) { return -1; }
    return 0;
}

// cmpAttrs: the number of attribute sets, then the sets pairwise (type attributes compare their types)
fn fc_attrs(l: i32, r: i32) -> i64 {
    if l == r { return 0; }
    let nl = alists[l].n as i64;
    let nr = alists[r].n as i64;
    if nl != nr { return fc_num(nl, nr); }
    for k in alists[l].n as i64 {
        let sl = alist_runs[alists[l].at + k];
        let sr = if k < alists[r].n as i64 { alist_runs[alists[r].at + k] } else { 0 };
        if sl == sr { continue; }
        let n1 = aset_n(sl);
        let n2 = aset_n(sr);
        var j: i64 = 0;
        while j < n1 && j < n2 {
            let a = aset_attr(sl, j);
            let b = aset_attr(sr, j);
            j++;
            if a == b { continue; }
            let ka = attrs[a].kind as i64;
            let kb = attrs[b].kind as i64;
            if fc_is_type_attr(ka) && fc_is_type_attr(kb) {
                if ka != kb { return fc_num(ka, kb); }
                let ta = attrs[a].ty;
                let tb = attrs[b].ty;
                if ta >= 0 && tb >= 0 { let res = fc_types(ta, tb); if res != 0 { return res; } continue; }
                if ta != tb { return fc_num(ta as i64, tb as i64); }
                continue;
            }
            // range / constant range list attributes compare their ranges (their payloads are not uniqued)
            if !ii_attr_same(a, b) { return 1; }
        }
        if j < n1 { return 1; }
        if j < n2 { return -1; }
    }
    return 0;
}

fn fc_is_type_attr(k: i64) -> bool { k > 0 && ATTR_CLASSES[k] as i64 == ATTR_CLASS_TYPE }

// cmpMetadata (MDString or ConstantAsMetadata operands; other metadata compares as "both not constants")
recursive fn fc_metadata(l: i32, r: i32) -> i64 {
    let sl = l >= 0 && mds[l].kind == MK_STRING;
    let sr = r >= 0 && mds[r].kind == MK_STRING;
    if sl && sr { if l == r { return 0; } return 1; }
    if sr { return -1; }
    if sl { return 1; }
    let cl = l >= 0 && mds[l].kind == MK_VALUE && is_constant(mds[l].extra);
    let cr = r >= 0 && mds[r].kind == MK_VALUE && is_constant(mds[r].extra);
    // CL == CR (both null included)
    if (!cl && !cr) || (cl && cr && l == r) { return 0; }
    if !cl { return -1; }
    if !cr { return 1; }
    return fc_constants(mds[l].extra, mds[r].extra);
}
recursive fn fc_mdnode(l: i32, r: i32) -> i64 {
    if l == r { return 0; }
    if l < 0 { return -1; }
    if r < 0 { return 1; }
    let nl = mds[l].nops as i64;
    let nr = mds[r].nops as i64;
    if nl != nr { return fc_num(nl, nr); }
    for k in nl {
        let res = fc_metadata(md_op(l, k), md_op(r, k));
        if res != 0 { return res; }
    }
    return 0;
}
// cmpInstMetadata: getAllMetadataOtherThanDebugLoc (by kind)
fn fc_inst_metadata(l: i32, r: i32) -> i64 {
    let il = inst_of(l);
    let ir_ = inst_of(r);
    var ml: i32[>..<] = [];
    var mr: i32[>..<] = [];
    for k in insts[il].nmd { if md_att[insts[il].md + 2 * k] != 0 { ml.push(md_att[insts[il].md + 2 * k]); ml.push(md_att[insts[il].md + 2 * k + 1]); } }
    for k in insts[ir_].nmd { if md_att[insts[ir_].md + 2 * k] != 0 { mr.push(md_att[insts[ir_].md + 2 * k]); mr.push(md_att[insts[ir_].md + 2 * k + 1]); } }
    if ml.len != mr.len { return fc_num(ml.len, mr.len); }
    var k: i64 = 0;
    while k < ml.len {
        if ml[k] != mr[k] { return fc_num(ml[k] as i64, mr[k] as i64); }
        let res = fc_mdnode(ml[k + 1], mr[k + 1]);
        if res != 0 { return res; }
        k += 2;
    }
    return 0;
}

// cmpOperandBundlesSchema
fn fc_bundles_schema(l: i32, r: i32) -> i64 {
    let nl = cb_nbundles(l);
    let nr = cb_nbundles(r);
    if nl != nr { return fc_num(nl, nr); }
    for k in nl {
        if cb_bundle_tag(l, k) != cb_bundle_tag(r, k) { return 1; }
        if cb_bundle_count(l, k) != cb_bundle_count(r, k) { return fc_num(cb_bundle_count(l, k), cb_bundle_count(r, k)); }
    }
    return 0;
}

// The raw data of a ConstantDataSequential (little-endian element bytes)
fn fc_cds_bytes(c: i32, out: u8[>..<]&) {
    let et = types[vals[c].ty].a;
    let ebits = if ty_is_int(et) { ty_bits(et) } else { ty_prim_bits_mf(et) };
    let ebytes = (ebits + 7) / 8;
    for k in nops(c) {
        let e = op(c, k);
        let lo = cint_lo(e);
        for i in ebytes { out.push(((lo >> ((8 * i) as u64)) & 0xff) as u8); }
    }
}
fn ty_prim_bits_mf(t: i32) -> i64 {
    let k = ty_kind(t) as i64;
    if k == TK_HALF || k == TK_BFLOAT { return 16; }
    if k == TK_FLOAT { return 32; }
    if k == TK_DOUBLE { return 64; }
    fc_fail("ConstantDataSequential of this element type");
    return 0;
}

fn fc_is_cds(c: i32) -> bool { let k = vals[c].kind; k == VK_CDARRAY || k == VK_CDVECTOR }

// cmpConstants
recursive fn fc_constants(l: i32, r: i32) -> i64 {
    let tyl = vals[l].ty as i32;
    let tyr = vals[r].ty as i32;
    let types_res = fc_types(tyl, tyr);
    if types_res != 0 {
        if !ty_is_first_class(tyl) { if ty_is_first_class(tyr) { return -1; } return types_res; }
        if !ty_is_first_class(tyr) { if ty_is_first_class(tyl) { return 1; } return types_res; }
        var wl: i64 = 0;
        var wr: i64 = 0;
        if ty_is_vector(tyl) { wl = types[tyl].cnt * fc_elem_bits(types[tyl].a); }
        if ty_is_vector(tyr) { wr = types[tyr].cnt * fc_elem_bits(types[tyr].a); }
        if wl != wr { return fc_num(wl, wr); }
        if wl == 0 {
            let pl = ty_kind(tyl) == TK_PTR;
            let pr = ty_kind(tyr) == TK_PTR;
            if pl && pr {
                let res = fc_num(types[tyl].n as i64, types[tyr].n as i64);
                if res != 0 { return res; }
            }
            if pl { return 1; }
            if pr { return -1; }
            return types_res;
        }
    }
    let nl = is_null_value(l);
    let nr = is_null_value(r);
    if nl && nr { return types_res; }
    if nl && !nr { return 1; }
    if !nl && nr { return -1; }
    let kl = vals[l].kind as i64;
    let kr = vals[r].kind as i64;
    let gl = kl <= VK_GVAR;
    let gr = kr <= VK_GVAR;
    // cmpGlobalValues: GlobalNumberState numbers, equal iff the same global
    if gl && gr { return if l == r { 0 } else { 1 }; }
    if kl != kr { return fc_num(kl, kr); }
    if fc_is_cds(l) {
        var bl: u8[>..<] = [];
        var br: u8[>..<] = [];
        fc_cds_bytes(l, bl);
        fc_cds_bytes(r, br);
        if bl.len != br.len { return fc_num(bl.len, br.len); }
        for k in bl.len { if bl[k] != br[k] { return fc_num(bl[k] as i64, br[k] as i64); } }
        return 0;
    }
    if kl == VK_UNDEF || kl == VK_POISON || kl == VK_CTOKENNONE { return types_res; }
    if kl == VK_CINT { return fc_apints(ci_ap(l), ci_ap(r)); }
    if kl == VK_CFP {
        // cmpAPFloats: the semantics, then the bits
        let fl = ty_kind(ty_scalar(tyl)) as i64;
        let fr = ty_kind(ty_scalar(tyr)) as i64;
        if fl != fr { return fc_num(fl, fr); }
        if cint_lo(l) != cint_lo(r) || cint_hi(l) != cint_hi(r) { return 1; }
        return 0;
    }
    if kl == VK_CARRAY || kl == VK_CSTRUCT || kl == VK_CVECTOR {
        let n1 = nops(l);
        let n2 = nops(r);
        if n1 != n2 { return fc_num(n1, n2); }
        for k in n1 { let res = fc_constants(op(l, k), op(r, k)); if res != 0 { return res; } }
        return 0;
    }
    if kl == VK_CEXPR {
        let cl = csts[vals[l].sub];
        let cr = csts[vals[r].sub];
        if cl.op != cr.op { return fc_num(cl.op as i64, cr.op as i64); }
        let n1 = nops(l);
        let n2 = nops(r);
        if n1 != n2 { return fc_num(n1, n2); }
        for k in n1 { let res = fc_constants(op(l, k), op(r, k)); if res != 0 { return res; } }
        if cl.op as i64 == OP_GEP {
            let res = fc_types(cl.ty2, cr.ty2);
            if res != 0 { return res; }
            if cl.flags != cr.flags { return fc_num(cl.flags as i64, cr.flags as i64); }
            if cl.inr >= 0 || cr.inr >= 0 {
                if cl.inr < 0 { return -1; }
                if cr.inr < 0 { return 1; }
                if !fc_same_inrange(l, r) { return 1; }
            }
        }
        let o = cl.op as i64;
        if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SHL {
            if (cl.flags & FL_NUW) != (cr.flags & FL_NUW) { return 1; }
            if (cl.flags & FL_NSW) != (cr.flags & FL_NSW) { return 1; }
        }
        return 0;
    }
    if kl == VK_BLOCKADDR {
        let res = fc_values(op(l, 0), op(r, 0));
        if res != 0 { return res; }
        if op(l, 0) == op(r, 0) { return if op(l, 1) == op(r, 1) { 0 } else { 1 }; }
        return fc_values(op(l, 1), op(r, 1));
    }
    if kl == VK_DSOLOCAL { return if op(l, 0) == op(r, 0) { 0 } else { 1 }; }
    if kl == VK_PTRAUTH {
        for k in 4 {
            if k >= nops(l) || k >= nops(r) { break; }
            let res = fc_constants(op(l, k), op(r, k));
            if res != 0 { return res; }
        }
        return 0;
    }
    fc_fail("comparing this kind of constant (FunctionComparator::cmpConstants)");
    return 1;
}
fn fc_elem_bits(t: i32) -> i64 {
    if ty_is_int(t) || ty_kind(t) == TK_BYTE { return ty_bits(t); }
    if ty_kind(t) == TK_PTR { return dl_ptr(types[t].n as i64).bits; }
    return ty_prim_bits_mf(t);
}
// GEPOperator::getInRange of two constant GEPs (cst.inr: index of the (lo, hi) pair in gep_inranges)
fn fc_same_inrange(l: i32, r: i32) -> bool {
    let a = csts[vals[l].sub].inr;
    let b = csts[vals[r].sub].inr;
    if a == b { return true; }
    return gep_inranges[2 * a] == gep_inranges[2 * b] && gep_inranges[2 * a + 1] == gep_inranges[2 * b + 1];
}

// cmpInlineAsm
fn fc_inline_asm(l: i32, r: i32) -> i64 {
    if l == r { return 0; }
    let res = fc_types(vals[l].ty as i32, vals[r].ty as i32);
    if res != 0 { return res; }
    let al = asms[vals[l].sub];
    let ar = asms[vals[r].sub];
    if al.asm_ != ar.asm_ || al.cons != ar.cons || al.side != ar.side || al.align != ar.align || al.dialect != ar.dialect {
        return 1;
    }
    return 0;
}

fn fc_sn(m: i32[>..]&, st: i32[>..]&, n: i32&, v: i32) -> i32 {
    while m.len <= v as i64 { m.push(0); st.push(0); }
    if st[v] != fc_stamp { st[v] = fc_stamp; m[v] = n; n++; }
    return m[v];
}

// cmpValues
recursive fn fc_values(l: i32, r: i32) -> i64 {
    if l == fc_l { return if r == fc_r { 0 } else { -1 }; }
    if r == fc_r { return 1; }
    let cl = l >= 0 && is_constant(l);
    let cr = r >= 0 && is_constant(r);
    if cl && cr { if l == r { return 0; } return fc_constants(l, r); }
    if cl { return 1; }
    if cr { return -1; }
    let ml = vals[l].kind == VK_MDVAL;
    let mr = vals[r].kind == VK_MDVAL;
    if ml && mr {
        if l == r || vals[l].sub == vals[r].sub { return 0; }
        return fc_metadata(vals[l].sub, vals[r].sub);
    }
    if ml { return 1; }
    if mr { return -1; }
    let al = vals[l].kind == VK_INLINEASM;
    let ar = vals[r].kind == VK_INLINEASM;
    if al && ar { return fc_inline_asm(l, r); }
    if al { return 1; }
    if ar { return -1; }
    let a = fc_sn(fc_snl, fc_snl_st, fc_nl, l);
    let b = fc_sn(fc_snr, fc_snr_st, fc_nr, r);
    return fc_num(a as i64, b as i64);
}

// cmpGEPs
fn fc_geps(l: i32, r: i32) -> i64 {
    let asl = ptr_as(vals[op(l, 0)].ty as i32);
    let asr = ptr_as(vals[op(r, 0)].ty as i32);
    if asl != asr { return fc_num(asl, asr); }
    let okl, offl = gep_accumulate_constant_offset(l);
    if okl {
        let okr, offr = gep_accumulate_constant_offset(r);
        if okr {
            let w = dl_ptr(asl).idx;
            let mask: u64 = if w >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (w as u64)) - 1 };
            return if ((offl as! u64) & mask) == ((offr as! u64) & mask) { 0 } else { 1 };
        }
    }
    let res = fc_types(gep_src_ty(l), gep_src_ty(r));
    if res != 0 { return res; }
    if nops(l) != nops(r) { return fc_num(nops(l), nops(r)); }
    for k in nops(l) { let x = fc_values(op(l, k), op(r, k)); if x != 0 { return x; } }
    return 0;
}

fn fc_tail_kind(i: i32) -> u8 { insts[inst_of(i)].pred }   // CallInst tail kind: 1 tail, 2 musttail, 3 notail

// cmpOperations
fn fc_operations(l: i32, r: i32, need_ops: bool&) -> i64 {
    need_ops = true;
    let res0 = fc_values(l, r);
    if res0 != 0 { return res0; }
    let o = iop(l);
    if o != iop(r) { return fc_num(o, iop(r)); }
    if o == OP_GEP {
        need_ops = false;
        let res = fc_values(op(l, 0), op(r, 0));
        if res != 0 { return res; }
        return fc_geps(l, r);
    }
    if nops(l) != nops(r) { return fc_num(nops(l), nops(r)); }
    let tr = fc_types(vals[l].ty as i32, vals[r].ty as i32);
    if tr != 0 { return tr; }
    let xl = insts[inst_of(l)];
    let xr = insts[inst_of(r)];
    // getRawSubclassOptionalData: the poison-generating flags and the fast-math flags
    if xl.flags != xr.flags || xl.fmf != xr.fmf { return 1; }
    for k in nops(l) {
        let a = op(l, k);
        let b = op(r, k);
        let res = fc_types(vals[a].ty as i32, vals[b].ty as i32);
        if res != 0 { return res; }
    }
    if o == OP_ALLOCA {
        let res = fc_types(xl.ty2, xr.ty2);
        if res != 0 { return res; }
        return fc_num(xl.align as i64, xr.align as i64);
    }
    if o == OP_LOAD {
        if (xl.bits & 1) != (xr.bits & 1) { return 1; }
        if xl.align != xr.align { return fc_num(xl.align as i64, xr.align as i64); }
        if xl.ord != xr.ord { return fc_num(xl.ord as i64, xr.ord as i64); }
        if xl.ss != xr.ss { return 1; }
        return fc_inst_metadata(l, r);
    }
    if o == OP_STORE {
        if (xl.bits & 1) != (xr.bits & 1) { return 1; }
        if xl.align != xr.align { return fc_num(xl.align as i64, xr.align as i64); }
        if xl.ord != xr.ord { return fc_num(xl.ord as i64, xr.ord as i64); }
        return if xl.ss != xr.ss { 1 } else { 0 };
    }
    if o == OP_ICMP || o == OP_FCMP { return fc_num(xl.pred as i64, xr.pred as i64); }
    if o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR {
        if xl.cc != xr.cc { return fc_num(xl.cc as i64, xr.cc as i64); }
        let ra = fc_attrs(xl.attrs, xr.attrs);
        if ra != 0 { return ra; }
        let rb = fc_bundles_schema(l, r);
        if rb != 0 { return rb; }
        if o == OP_CALL && fc_tail_kind(l) != fc_tail_kind(r) { return 1; }
        let k = md_kind_id("range");
        return fc_mdnode(inst_get_md(l, k), inst_get_md(r, k));
    }
    if o == OP_SWITCH {
        // the case values are operands here; cmpBasicBlocks compares them with the other operands
        return 0;
    }
    if o == OP_INSERTVALUE || o == OP_EXTRACTVALUE {
        if xl.naux != xr.naux { return fc_num(xl.naux as i64, xr.naux as i64); }
        for k in xl.naux { if ints[xl.aux + k] != ints[xr.aux + k] { return fc_num(ints[xl.aux + k] as i64, ints[xr.aux + k] as i64); } }
        if o == OP_INSERTVALUE { return 0; }
    }
    if o == OP_FENCE {
        if xl.ord != xr.ord { return fc_num(xl.ord as i64, xr.ord as i64); }
        return if xl.ss != xr.ss { 1 } else { 0 };
    }
    if o == OP_CMPXCHG {
        if (xl.bits & 1) != (xr.bits & 1) { return 1; }
        if (xl.bits & 2) != (xr.bits & 2) { return 1; }
        if xl.ord != xr.ord { return fc_num(xl.ord as i64, xr.ord as i64); }
        if xl.ord2 != xr.ord2 { return fc_num(xl.ord2 as i64, xr.ord2 as i64); }
        return if xl.ss != xr.ss { 1 } else { 0 };
    }
    if o == OP_ATOMICRMW {
        if xl.pred != xr.pred { return fc_num(xl.pred as i64, xr.pred as i64); }
        if (xl.bits & 1) != (xr.bits & 1) { return 1; }
        if xl.ord != xr.ord { return fc_num(xl.ord as i64, xr.ord as i64); }
        return if xl.ss != xr.ss { 1 } else { 0 };
    }
    if o == OP_SHUFFLEVECTOR {
        if xl.naux != xr.naux { return fc_num(xl.naux as i64, xr.naux as i64); }
        for k in xl.naux { if ints[xl.aux + k] != ints[xr.aux + k] { return fc_num(ints[xl.aux + k] as i64, ints[xr.aux + k] as i64); } }
    }
    if o == OP_PHI {
        for k in phi_nincoming(l) {
            let res = fc_values(phi_block(l, k), phi_block(r, k));
            if res != 0 { return res; }
        }
    }
    return 0;
}

// cmpBasicBlocks
fn fc_blocks(bl: i32, br: i32) -> i64 {
    var il = block_first(bl);
    var ir_ = block_first(br);
    loop {
        var need_ops = true;
        let res = fc_operations(il, ir_, need_ops);
        if res != 0 { return res; }
        if need_ops {
            for k in nops(il) {
                let x = fc_values(op(il, k), op(ir_, k));
                if x != 0 { return x; }
            }
        }
        il = inst_next(il);
        ir_ = inst_next(ir_);
        if il < 0 || ir_ < 0 { break; }
    }
    if il >= 0 && ir_ < 0 { return 1; }
    if il < 0 && ir_ >= 0 { return -1; }
    return 0;
}

// compareSignature
fn fc_signature() -> i64 {
    let gl = globs[glob_of(fc_l)];
    let gr = globs[glob_of(fc_r)];
    let ra = fc_attrs(gl.attrs, gr.attrs);
    if ra != 0 { return ra; }
    if (gl.gc >= 0) != (gr.gc >= 0) { return 1; }
    if gl.gc >= 0 && gl.gc != gr.gc { return 1; }
    if (gl.section >= 0) != (gr.section >= 0) { return 1; }
    if gl.section >= 0 && gl.section != gr.section { return 1; }
    if ty_fn_vararg(gl.vty) != ty_fn_vararg(gr.vty) { return 1; }
    if gl.cc != gr.cc { return fc_num(gl.cc as i64, gr.cc as i64); }
    let rt = fc_types(gl.vty, gr.vty);
    if rt != 0 { return rt; }
    for k in func_nargs(fc_l) {
        if fc_values(func_arg(fc_l, k), func_arg(fc_r, k)) != 0 { fatal("internal: mergefunc: Arguments repeat!"); }
    }
    return 0;
}

// FunctionComparator(FnL, FnR).compare()
var fc_visited: i32[>..];
var fc_vstamp: i32 = 0;
fn fc_compare(fl: i32, fr: i32) -> i64 {
    fc_l = fl;
    fc_r = fr;
    fc_stamp++;    // beginCompare: sn_mapL / sn_mapR cleared
    fc_nl = 0;
    fc_nr = 0;
    let rs = fc_signature();
    if rs != 0 { return rs; }
    var sl: i32[>..<] = [];
    var sr: i32[>..<] = [];
    sl.push(func_entry(fl));
    sr.push(func_entry(fr));
    fc_vstamp++;
    fc_visit(sl[0]);
    while sl.len > 0 {
        let bl = sl[sl.len - 1];
        let br = sr[sr.len - 1];
        sl.resize(sl.len - 1);
        sr.resize(sr.len - 1);
        let rv = fc_values(bl, br);
        if rv != 0 { return rv; }
        let rb = fc_blocks(bl, br);
        if rb != 0 { return rb; }
        let tl = block_terminator(bl);
        let tr = block_terminator(br);
        for k in term_nsucc(tl) {
            if !fc_visit(term_succ(tl, k)) { continue; }
            sl.push(term_succ(tl, k));
            sr.push(term_succ(tr, k));
        }
    }
    return 0;
}
fn fc_visit(b: i32) -> bool {
    while fc_visited.len <= b as i64 { fc_visited.push(0); }
    if fc_visited[b] == fc_vstamp { return false; }
    fc_visited[b] = fc_vstamp;
    return true;
}

// ---------------------------------------------------------------------------------------------
// MergeFunctions

// FnTree: nodes in buckets of equal hash. FunctionNode { F, Hash }; FNodesInTree: function -> node.
struct MfNode { f: i32, hash: u64, next: i32, live: bool }
var mf_nodes: MfNode[>..<];
var mf_bucket: HMap;               // hash -> first node of the bucket (+1; 0 = none)
var mf_in_tree: i32[>..];          // function value id -> node (-1)
var mf_deferred: i32[>..<];        // WeakTrackingVH handles
var mf_used: bool[>..];            // the llvm.used / llvm.compiler.used globals
var mf_module: i32 = -1;

fn mf_tree_node(f: i32) -> i32 { if (f as i64) < mf_in_tree.len { mf_in_tree[f] } else { -1 } }
fn mf_set_tree_node(f: i32, n: i32) { while mf_in_tree.len <= f as i64 { mf_in_tree.push(-1); } mf_in_tree[f] = n; }
fn mf_is_used(g: i32) -> bool { (g as i64) < mf_used.len && mf_used[g] }

fn mf_has_global_unnamed_addr(f: i32) -> bool { globs[glob_of(f)].unnamed == 2 }
fn mf_is_odr(f: i32) -> bool { let l = gv_linkage(f); l == LK_WEAK_ODR || l == LK_LINKONCE_ODR }
fn mf_no_ipa(f: i32) -> bool { aset_has(alist_fn(globs[glob_of(f)].attrs), AK_NoIPA) }

// hasDistinctMetadataIntrinsic
fn mf_has_distinct_md_intrinsic(f: i32) -> bool {
    var b = func_first_block(f);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if is_callbase(i) && iop(i) == OP_CALL && call_iid(i) != 0 {
                for k in nops(i) {
                    let o = op(i, k);
                    if o < 0 || vals[o].kind != VK_MDVAL { continue; }
                    let m = vals[o].sub;
                    if m >= 0 && mds[m].distinct != 0 && mds[m].kind != MK_STRING && mds[m].kind != MK_VALUE { return true; }
                }
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    return false;
}

// isEligibleForMerging
fn mf_is_eligible(f: i32) -> bool {
    return !func_is_decl(f) && !gv_has_available_externally_linkage(f) && !mf_no_ipa(f) && !mf_has_distinct_md_intrinsic(f);
}

// MergeFunctions::remove
fn mf_remove(f: i32) {
    let n = mf_tree_node(f);
    if n < 0 { return; }
    mf_nodes[n].live = false;
    mf_set_tree_node(f, -1);
    mf_deferred.push(wvh_new(f, WVH_WEAK_TRACKING));
}

// MergeFunctions::removeUsers: the functions of the instructions that use v
fn mf_remove_users(v: i32) {
    var fs: i32[>..<] = [];
    var u = first_use(v);
    while u >= 0 {
        let us = use_user(u);
        if is_inst(us) { fs.push(inst_func(us)); }
        u = use_next(u);
    }
    for f in fs { mf_remove(f); }
}

// replaceDirectCallers: every use of old as a call's callee is pointed at nw
fn mf_replace_direct_callers(old: i32, nw: i32) {
    var us: i32[>..<] = [];
    var u = first_use(old);
    while u >= 0 { us.push(u); u = use_next(u); }
    for x in us {
        let c = use_user(x);
        if !is_callbase(c) { continue; }
        // CB->isCallee(&U): the last operand
        if (x as i64) != (vals[c].ops as i64) + nops(c) - 1 { continue; }
        mf_remove(inst_func(c));
        use_set(x, nw);
    }
}

// canCreateThunkFor
fn mf_can_create_thunk_for(f: i32) -> bool {
    if ty_fn_vararg(func_type(f)) { return false; }
    let cc = globs[glob_of(f)].cc;
    // hasKernelCallingConv: AMDGPU_KERNEL, SPIR_KERNEL, PTX_Kernel
    if cc == 91 || cc == 76 || cc == 71 { return false; }
    let e = func_entry(f);
    if block_next(e) < 0 {
        var n = 0;
        var i = block_first(e);
        while i >= 0 { n++; i = inst_next(i); }
        if n < 2 { return false; }
    }
    return true;
}

// canCreateAliasFor
fn mf_can_create_alias_for(f: i32) -> bool {
    if !flag_bool("mergefunc-use-aliases", false) || !mf_has_global_unnamed_addr(f) { return false; }
    return true;
}

// copyMetadataIfPresent
fn mf_copy_md(from: i32, to: i32, kind: const u8[:]) {
    let k = md_kind_id(kind);
    let g = glob_of(from);
    var xs: i32[>..<] = [];
    for j in globs[g].nmd { if md_att[globs[g].md + 2 * j] == k { xs.push(md_att[globs[g].md + 2 * j + 1]); } }
    for x in xs { glob_add_md(to, k, x); }
}

// Function::Create(Ty, Linkage, AddrSpace, "", M): appended to the module's functions
fn mf_new_function(fty: i32, linkage: i64, as_: i64) -> i32 {
    let f = ig_new_function(mf_module, fty, linkage, as_);
    module_append_global(f);
    return f;
}

fn mf_append(bb: i32, i: i32) -> i32 { block_append_inst(bb, i); return i; }

// IRBuilder::CreateBitOrPointerCast
var mf_pdi = false;               // -mergefunc-preserve-debug-info

// filterInstsUnrelatedToPDI: the instructions and records of G's entry block that are not parameter debug info
fn mf_filter_pdi(entry: i32, insts_out: i32[>..<]&, recs_out: i32[>..<]&) {
    var rel_i: i32[>..<] = [];
    var rel_r: i32[>..<] = [];
    var i = block_first(entry);
    while i >= 0 {
        var r = inst_first_dbg(i);
        while r >= 0 {
            let k = dbgrecs[r].kind as i64;
            if k != DR_LABEL {
                let v = dbgrecs[r].dvar;
                let is_param = v >= 0 && di_int(v, "arg") != 0;
                if k == DR_VALUE || k == DR_ASSIGN {
                    if is_param { rel_r.push(r); }
                } else if k == DR_DECLARE && is_param {
                    var ops: i32[>..<] = [];
                    dbg_location_ops(r, ops);
                    let ai = if ops.len > 0 { ops[0] } else { -1 };
                    if ai >= 0 && is_inst(ai) && iop(ai) == OP_ALLOCA {
                        var u = first_use(ai);
                        while u >= 0 {
                            let us = use_user(u);
                            if is_inst(us) && iop(us) == OP_STORE {
                                let sv = op(us, 0);
                                if sv >= 0 && vals[sv].kind == VK_ARG { rel_i.push(ai); rel_i.push(us); rel_r.push(r); }
                            }
                            u = use_next(u);
                        }
                    }
                }
            }
            r = dbgrecs[r].next;
        }
        if block_terminator(entry) == i { rel_i.push(i); }
        i = inst_next(i);
    }
    i = block_first(entry);
    while i >= 0 {
        var r = inst_first_dbg(i);
        while r >= 0 {
            var found = false;
            for x in rel_r { if x == r { found = true; } }
            if !found { recs_out.push(r); }
            r = dbgrecs[r].next;
        }
        var found = false;
        for x in rel_i { if x == i { found = true; } }
        if !found { insts_out.push(i); }
        i = inst_next(i);
    }
}

// DILocation::get(Ctx, Line, 0, Scope)
fn mf_dilocation(line: i64, scope: i32) -> i32 {
    dbgify_slots_begin(DIK_LOCATION);
    dbgify_set_int(DIK_LOCATION, "line", line);
    dbgify_set(DIK_LOCATION, "scope", scope);
    return dbgify_node(DIK_LOCATION, false);
}

fn mf_bit_or_pointer_cast(bb: i32, v: i32, dt: i32) -> i32 {
    let st = vals[v].ty as i32;
    if st == dt { return v; }
    var opc = OP_BITCAST;
    if ty_kind(ty_scalar(st)) == TK_PTR && ty_is_int(ty_scalar(dt)) { opc = OP_PTRTOINT; }
    else if ty_is_int(ty_scalar(st)) && ty_kind(ty_scalar(dt)) == TK_PTR { opc = OP_INTTOPTR; }
    if is_constant(v) { fc_fail("a constant operand in a thunk cast"); }
    let c = new_inst(opc, dt, 1);
    set_op(c, 0, v);
    return mf_append(bb, c);
}

// IRBuilder::CreateAggregateCast
recursive fn mf_aggregate_cast(bb: i32, v: i32, dt: i32) -> i32 {
    let st = vals[v].ty as i32;
    if st == dt { return v; }
    if ty_is_aggregate(st) {
        let n = if ty_is_struct(st) { types[st].cnt } else { types[st].cnt };
        var res = c_poison(dt);
        for k in n {
            let et = if ty_is_struct(st) { ints[types[dt].a + k] } else { types[dt].a };
            let sty = if ty_is_struct(st) { ints[types[st].a + k] } else { types[st].a };
            let ev = new_inst(OP_EXTRACTVALUE, sty, 1);
            set_op(ev, 0, v);
            mf_set_index(ev, k);
            mf_append(bb, ev);
            let el = mf_aggregate_cast(bb, ev, et);
            let iv = new_inst(OP_INSERTVALUE, dt, 2);
            set_op(iv, 0, res);
            set_op(iv, 1, el);
            mf_set_index(iv, k);
            res = mf_append(bb, iv);
        }
        return res;
    }
    return mf_bit_or_pointer_cast(bb, v, dt);
}
fn mf_set_index(i: i32, k: i64) {
    let at = ints.len as i32;
    ints.push(k as i32);
    insts[inst_of(i)].aux = at;
    insts[inst_of(i)].naux = 1;
}

// writeThunk
fn mf_write_thunk(f: i32, g: i32) {
    let gec_ok, gec = fn_entry_count(g);
    let gg = glob_of(g);
    var ng: i32 = -1;
    var bb: i32 = -1;
    var pdi_insts: i32[>..<] = [];
    var pdi_recs: i32[>..<] = [];
    if mf_pdi {
        let entry = func_entry(g);
        mf_filter_pdi(entry, pdi_insts, pdi_recs);
        inst_erase_from_parent(block_terminator(entry));
        bb = entry;
    } else {
        ng = mf_new_function(globs[gg].vty, gv_linkage(g), globs[gg].addrspace as i64);
        globs[glob_of(ng)].comdat = globs[gg].comdat;
        bb = new_block(-1);
        func_append_block(ng, bb);
        globs[glob_of(ng)].is_decl = 0;
    }
    let h = if mf_pdi { g } else { ng };
    let ffty = func_type(f);
    var argv: i32[>..<] = [];
    for k in func_nargs(h) { argv.push(mf_aggregate_cast(bb, func_arg(h, k), ty_fn_param(ffty, k))); }
    let ci = new_inst(OP_CALL, ty_fn_ret(ffty), argv.len + 1);
    for k in argv.len { set_op(ci, k, argv[k]); }
    set_op(ci, argv.len, f);
    let cx = inst_of(ci);
    insts[cx].ty2 = ffty;
    // CallingConv::SwiftTail = 16
    let swift_tail = globs[glob_of(f)].cc == 16 && globs[gg].cc == 16;
    insts[cx].pred = if swift_tail { 2 } else { 1 };   // TCK_MustTail / TCK_Tail
    insts[cx].cc = globs[glob_of(f)].cc;
    insts[cx].attrs = globs[glob_of(f)].attrs;
    mf_append(bb, ci);
    let rty = ty_fn_ret(globs[glob_of(h)].vty);
    var ri: i32 = -1;
    if rty == T_VOID {
        ri = mf_append(bb, new_inst(OP_RET, T_VOID, 0));
    } else {
        let rv = mf_aggregate_cast(bb, ci, rty);
        ri = new_inst(OP_RET, T_VOID, 1);
        set_op(ri, 0, rv);
        mf_append(bb, ri);
    }
    if mf_pdi {
        let sp = func_subprogram(g);
        if sp >= 0 {
            let line = di_int(sp, "scopeLine");
            inst_set_md(ci, 0, mf_dilocation(line, sp));
            inst_set_md(ri, 0, mf_dilocation(line, sp));
        }
        // eraseTail(G): every block but the entry
        var tail: i32[>..<] = [];
        var b = block_next(func_entry(g));
        while b >= 0 {
            var i = block_first(b);
            while i >= 0 { drop_all_refs(i); i = inst_next(i); }
            tail.push(b);
            b = block_next(b);
        }
        var t = tail.len - 1;
        while t >= 0 { block_erase(tail[t]); t--; }
        // eraseInstsUnrelatedToPDI: from the back
        var q = pdi_insts.len - 1;
        while q >= 0 { inst_erase_from_parent(pdi_insts[q]); q--; }
        q = pdi_recs.len - 1;
        while q >= 0 { dbg_erase_record(pdi_recs[q]); q--; }
        return;
    }
    ig_fn_copy_attributes_from(ng, g);
    if gec_ok { fn_set_entry_count(ng, gec); }
    ig_take_name(ng, g);
    func_update_iid(ng);
    mf_copy_md(g, ng, "type");
    mf_copy_md(g, ng, "kcfi_type");
    mf_copy_md(g, ng, "callgraph");
    mf_remove_users(g);
    rauw(g, ng);
    func_erase_from_parent(g);
}

// writeAlias
fn mf_write_alias(f: i32, g: i32) {
    let gg = glob_of(g);
    let ga = new_glob(VK_ALIAS, ty_ptr(globs[gg].addrspace as i64), -1, 1);
    let ag = glob_of(ga);
    globs[ag].module = mf_module;
    globs[ag].vty = globs[gg].vty;
    globs[ag].addrspace = globs[gg].addrspace;
    ig_set_linkage(ga, gv_linkage(g));
    set_op(ga, 0, f);
    module_append_global(ga);
    let fa = globs[glob_of(f)].align;
    let gal = globs[gg].align;
    globs[glob_of(f)].align = if fa > gal { fa } else { gal };
    ig_take_name(ga, g);
    ig_set_visibility(ga, globs[gg].vis);
    globs[ag].unnamed = 2;
    mf_remove_users(g);
    rauw(g, ga);
    func_erase_from_parent(g);
}

// writeThunkOrAliasIfNeeded
fn mf_write_thunk_or_alias_if_needed(f: i32, g: i32) -> bool {
    if gv_is_discardable_if_unused(g) && ig_use_empty(g) && !mf_pdi {
        func_erase_from_parent(g);
        return true;
    }
    if mf_can_create_alias_for(g) { mf_write_alias(f, g); return true; }
    if mf_can_create_thunk_for(f) { mf_write_thunk(f, g); return true; }
    return false;
}

// mergeEntryCountsInto
fn mf_merge_entry_counts_into(f: i32, fok: bool, fc: u64, gok: bool, gc: u64) {
    if !fok && !gok { return; }
    let a = if fok { fc } else { 0 };
    let b = if gok { gc } else { 0 };
    var s = a + b;
    if s < a { s = 0xFFFFFFFFFFFFFFFF; }
    fn_set_entry_count(f, s);
}

// mergeTwoFunctions: g goes, f stays
fn mf_merge_two_functions(f: i32, g: i32) {
    let fec_ok, fec = fn_entry_count(f);
    let gec_ok, gec = fn_entry_count(g);
    if gv_is_interposable(f, true) || (mf_is_odr(f) && mf_is_odr(g)) {
        if !mf_can_create_thunk_for(f) && (!mf_can_create_alias_for(f) || !mf_can_create_alias_for(g)) { return; }
        let fg = glob_of(f);
        let nf = mf_new_function(globs[fg].vty, gv_linkage(f), globs[fg].addrspace as i64);
        ig_fn_copy_attributes_from(nf, f);
        ig_take_name(nf, f);
        func_update_iid(nf);
        globs[glob_of(nf)].comdat = globs[glob_of(f)].comdat;
        globs[glob_of(f)].comdat = -1;
        mf_copy_md(f, nf, "type");
        mf_copy_md(f, nf, "kcfi_type");
        mf_copy_md(f, nf, "callgraph");
        mf_remove_users(f);
        rauw(f, nf);
        if mf_is_odr(g) { mf_replace_direct_callers(g, f); }
        if mf_is_odr(f) { mf_replace_direct_callers(nf, f); }
        let nfa = globs[glob_of(nf)].align;
        let ga = globs[glob_of(g)].align;
        mf_write_thunk_or_alias_if_needed(f, g);
        if fec_ok { fn_set_entry_count(nf, fec); }
        mf_write_thunk_or_alias_if_needed(f, nf);
        globs[glob_of(f)].align = if nfa > ga { nfa } else { ga };
        ig_set_linkage(f, LK_PRIVATE);
        mf_merge_entry_counts_into(f, fec_ok, fec, gec_ok, gec);
        return;
    }
    if !gv_is_interposable(g, true) && !mf_pdi {
        if mf_has_global_unnamed_addr(g) && !mf_is_used(g) {
            mf_remove_users(g);
            rauw(g, f);
        } else {
            mf_replace_direct_callers(g, f);
        }
    }
    if gv_is_discardable_if_unused(g) && ig_use_empty(g) && !mf_pdi {
        mf_merge_entry_counts_into(f, fec_ok, fec, gec_ok, gec);
        func_erase_from_parent(g);
        return;
    }
    if mf_write_thunk_or_alias_if_needed(f, g) { mf_merge_entry_counts_into(f, fec_ok, fec, gec_ok, gec); }
}

// isFuncOrderCorrect: should f stay (be the merge target) rather than g
fn mf_is_func_order_correct(f: i32, g: i32) -> bool {
    if mf_is_odr(f) != mf_is_odr(g) { return mf_is_odr(g); }
    let fi = gv_is_interposable(f, true);
    if fi != gv_is_interposable(g, true) { return !fi; }
    let fl = gv_has_local_linkage(f);
    if fl != gv_has_local_linkage(g) { return !fl; }
    let a = if vals[f].name >= 0 { sbytes(vals[f].name) } else { "" };
    let b = if vals[g].name >= 0 { sbytes(vals[g].name) } else { "" };
    return str_le(a, b);
}
fn str_le(a: const u8[:], b: const u8[:]) -> bool {
    let n = if a.len < b.len { a.len } else { b.len };
    for k in n { if a[k] != b[k] { return a[k] < b[k]; } }
    return a.len <= b.len;
}

// MergeFunctions::insert
fn mf_insert(nf0: i32) -> bool {
    var nf = nf0;
    let h = mf_structural_hash(nf);
    // FnTree.insert(FunctionNode(NewFunction)): an equal node of the same hash
    var found: i32 = -1;
    var n = (hm_get(mf_bucket, h, 0) - 1) as i32;
    while n >= 0 {
        if mf_nodes[n].live && fc_compare(mf_nodes[n].f, nf) == 0 { found = n; break; }
        n = mf_nodes[n].next;
    }
    if found < 0 {
        let id = mf_nodes.len as i32;
        mf_nodes.push(MfNode { f: nf, hash: h, next: (hm_get(mf_bucket, h, 0) - 1) as i32, live: true });
        hm_put(mf_bucket, h, (id + 1) as i64);
        mf_set_tree_node(nf, id);
        return false;
    }
    if !mf_is_func_order_correct(mf_nodes[found].f, nf) {
        // replaceFunctionInTree
        let f = mf_nodes[found].f;
        mf_set_tree_node(f, -1);
        mf_set_tree_node(nf, found);
        mf_nodes[found].f = nf;
        nf = f;
    }
    mf_merge_two_functions(mf_nodes[found].f, nf);
    return true;
}

// MergeFunctionsPass::runOnModule / MergeFunctions::run
fn mergefunc_run(m: i32) -> bool {
    mf_pdi = flag_bool("mergefunc-preserve-debug-info", false);
    mf_module = m;
    let mark = wvh_mark();
    var used: i32[>..<] = [];
    ig_collect_used(m, false, used);
    ig_collect_used(m, true, used);
    for u in used { if u >= 0 { while mf_used.len <= u as i64 { mf_used.push(false); } mf_used[u] = true; } }
    // HashedFuncs, stable-sorted by hash
    var hf: u64[>..<] = [];
    var fs: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if mf_is_eligible(f) { hf.push(mf_structural_hash(f)); fs.push(f); }
        f = globs[glob_of(f)].next;
    }
    var order: i32[>..<] = [];
    for k in fs.len { order.push(k as i32); }
    // insertion sort keeps equal hashes in order (llvm::stable_sort with less_first)
    var a: i64 = 1;
    while a < order.len {
        let x = order[a];
        var b = a;
        while b > 0 && hf[order[b - 1]] > hf[x] { order[b] = order[b - 1]; b--; }
        order[b] = x;
        a++;
    }
    for k in order.len {
        let h = hf[order[k]];
        if (k > 0 && hf[order[k - 1]] == h) || (k + 1 < order.len && hf[order[k + 1]] == h) {
            mf_deferred.push(wvh_new(fs[order[k]], WVH_WEAK_TRACKING));
        }
    }
    var changed = false;
    while mf_deferred.len > 0 {
        var worklist: i32[>..<] = [];
        for x in mf_deferred { worklist.push(x); }
        mf_deferred.clear();
        for h in worklist {
            let g = wvh_get(h);
            if g < 0 { continue; }
            if vals[g].kind != VK_FUNC { fatal("internal: mergefunc: a deferred handle that is not a function"); }
            if !func_is_decl(g) && !gv_has_available_externally_linkage(g) && !mf_no_ipa(g) {
                if mf_insert(g) { changed = true; }
            }
        }
    }
    // FnTree.clear(), FNodesInTree.clear(), Used.clear()
    for nd in mf_nodes { if nd.f >= 0 && (nd.f as i64) < mf_in_tree.len { mf_in_tree[nd.f] = -1; } }
    mf_nodes.clear();
    hm_clear(mf_bucket);
    for u in used { if u >= 0 { mf_used[u] = false; } }
    wvh_release(mark);
    return changed;
}
