// LLVM 23 DenseMap / DenseSet with `unsigned` keys, reproducing the bucket layout so that iteration follows
// LLVM's order: port of the parts of llvm/include/llvm/ADT/DenseMap.h these maps use (linear probing from
// DenseMapInfo<unsigned>::getHashValue = Val * 37, growth to max(64, NextPowerOf2(n - 1)) buckets once
// 4 * entries reaches 3 * buckets, rehashing in old bucket order (moveFrom), Knuth Algorithm R erase, clear()
// with shrink_and_clear, initializer-list construction with getMinBucketToReserveForEntries, copies keeping the
// layout). Tables are ids; their buckets are regions of one pool (a grown table moves to a new region).
import std;

var ldm_off: i64[>..<];
var ldm_nb: i64[>..<];
var ldm_n: i64[>..<];
var ldp_used: bool[>..<];
var ldp_key: u32[>..<];
var ldp_val: i64[>..<];
var ldf_head: i64[48];          // free regions by log2(size): a linked list through ldp_val[off], -1 ends
var ldf_init = false;

fn ldm_reset_all() {
    ldm_off.clear(); ldm_nb.clear(); ldm_n.clear();
    ldp_used.clear(); ldp_key.clear(); ldp_val.clear();
    for k in 48 { ldf_head[k] = -1; }
    ldf_init = true;
}

fn ldm_hash(k: u32) -> u64 { ((k as u64) * 37) & 0xFFFFFFFF }

fn ldm_log2(nb: i64) -> i64 { var l: i64 = 0; while ((1 as i64) << l) < nb { l++; } return l; }
fn ldm_alloc_region(nb: i64) -> i64 {
    if !ldf_init { for k in 48 { ldf_head[k] = -1; } ldf_init = true; }
    let c = ldm_log2(nb);
    let h = ldf_head[c];
    if h >= 0 {
        ldf_head[c] = ldp_val[h];
        for k in nb { ldp_used[h + k] = false; }
        return h;
    }
    let off = ldp_used.len;
    for k in nb { ldp_used.push(false); ldp_key.push(0); ldp_val.push(0); }
    return off;
}

// NextPowerOf2(A): the smallest power of two strictly greater than A (64-bit)
fn ldm_next_pow2(a: u64) -> u64 {
    var x = a;
    x |= x >> 1; x |= x >> 2; x |= x >> 4; x |= x >> 8; x |= x >> 16; x |= x >> 32;
    return x + 1;
}
// DenseMap::roundUpNumBuckets
fn ldm_round_up(min_nb: i64) -> i64 {
    let m = ((min_nb - 1) as u64) & 0xFFFFFFFF;
    let p = ldm_next_pow2(m) & 0xFFFFFFFF;
    return if p < 64 { 64 } else { p as i64 };
}

fn ldm_free_region(off: i64, nb: i64) {
    if nb == 0 { return; }
    let c = ldm_log2(nb);
    ldp_val[off] = ldf_head[c];
    ldf_head[c] = off;
}
// the destructor: the buckets go back to the pool (the id stays allocated, empty)
fn ldm_destroy(t: i32) {
    ldm_free_region(ldm_off[t], ldm_nb[t]);
    ldm_off[t] = 0; ldm_nb[t] = 0; ldm_n[t] = 0;
}
// a default-constructed map (no buckets)
fn ldm_new() -> i32 {
    ldm_off.push(0); ldm_nb.push(0); ldm_n.push(0);
    return (ldm_off.len - 1) as i32;
}
// DenseMap(InitNumEntries) / the initializer-list constructor: getMinBucketToReserveForEntries
fn ldm_new_reserved(entries: i64) -> i32 {
    let t = ldm_new();
    if entries > 0 {
        let nb = ldm_next_pow2((entries * 4 / 3 + 1) as u64) as i64;
        ldm_off[t] = ldm_alloc_region(nb);
        ldm_nb[t] = nb;
    }
    return t;
}
// a set constructed from {k}
fn lds_new1(k: u32) -> i32 { let t = ldm_new_reserved(1); ldm_insert(t, k, 0); return t; }

fn ldm_size(t: i32) -> i64 { ldm_n[t] }

// LookupBucketFor: (found, bucket index relative to the table)
fn ldm_lookup(t: i32, k: u32) -> bool, i64 {
    let nb = ldm_nb[t];
    if nb == 0 { return false, -1; }
    let mask = (nb - 1) as u64;
    var b = (ldm_hash(k) & mask) as i64;
    let off = ldm_off[t];
    loop {
        if !ldp_used[off + b] { return false, b; }
        if ldp_key[off + b] == k { return true, b; }
        b = (((b + 1) as u64) & mask) as i64;
    }
    return false, -1;
}
fn ldm_contains(t: i32, k: u32) -> bool { let f, b = ldm_lookup(t, k); return f; }
fn ldm_get(t: i32, k: u32, dflt: i64) -> i64 {
    let f, b = ldm_lookup(t, k);
    if !f { return dflt; }
    return ldp_val[ldm_off[t] + b];
}
// grow(MinNumBuckets): a new table of roundUpNumBuckets(MinNumBuckets), filled in old bucket order
fn ldm_grow(t: i32, min_nb: i64) {
    let nb = ldm_round_up(min_nb);
    let old_off = ldm_off[t];
    let old_nb = ldm_nb[t];
    let off = ldm_alloc_region(nb);
    let mask = (nb - 1) as u64;
    for i in old_nb {
        if !ldp_used[old_off + i] { continue; }
        let k = ldp_key[old_off + i];
        var b = (ldm_hash(k) & mask) as i64;
        while ldp_used[off + b] { b = (((b + 1) as u64) & mask) as i64; }
        ldp_used[off + b] = true;
        ldp_key[off + b] = k;
        ldp_val[off + b] = ldp_val[old_off + i];
    }
    ldm_free_region(old_off, old_nb);
    ldm_off[t] = off;
    ldm_nb[t] = nb;
}
// try_emplace / insert(pair): (inserted, absolute pool index of the bucket)
fn ldm_insert(t: i32, k: u32, v: i64) -> bool, i64 {
    var f, b = ldm_lookup(t, k);
    if f { return false, ldm_off[t] + b; }
    let nn = ldm_n[t] + 1;
    if nn * 4 >= ldm_nb[t] * 3 {
        ldm_grow(t, ldm_nb[t] * 2);
        let f2, b2 = ldm_lookup(t, k);
        b = b2;
    }
    let at = ldm_off[t] + b;
    ldp_used[at] = true;
    ldp_key[at] = k;
    ldp_val[at] = v;
    ldm_n[t] = nn;
    return true, at;
}
// operator[] = v
fn ldm_set(t: i32, k: u32, v: i64) {
    let ins, at = ldm_insert(t, k, v);
    if !ins { ldp_val[at] = v; }
}
// erase(Val): Algorithm R gap closing
fn ldm_erase(t: i32, k: u32) -> bool {
    let f, b0 = ldm_lookup(t, k);
    if !f { return false; }
    ldm_n[t] -= 1;
    let off = ldm_off[t];
    let mask = (ldm_nb[t] - 1) as u64;
    var i = b0 as u64;
    var j = i;
    loop {
        j = (j + 1) & mask;
        if !ldp_used[off + (j as i64)] { break; }
        let ideal = ldm_hash(ldp_key[off + (j as i64)]) & mask;
        if ((i - ideal) & mask) < ((j - ideal) & mask) {
            ldp_key[off + (i as i64)] = ldp_key[off + (j as i64)];
            ldp_val[off + (i as i64)] = ldp_val[off + (j as i64)];
            i = j;
        }
    }
    ldp_used[off + (i as i64)] = false;
    return true;
}
// clear()
fn ldm_clear(t: i32) {
    let n = ldm_n[t];
    if n == 0 { return; }
    let nb = ldm_nb[t];
    if n * 4 < nb && nb > 64 {
        // shrink_and_clear: planShrinkAndClear
        var lg: i64 = 0;
        while ((1 as i64) << lg) < n { lg++; }
        var nnb = (1 as i64) << (lg + 1);
        if nnb < 64 { nnb = 64; }
        if nnb != nb {
            ldm_free_region(ldm_off[t], nb);
            ldm_off[t] = ldm_alloc_region(nnb);
            ldm_nb[t] = nnb;
            ldm_n[t] = 0;
            return;
        }
    }
    let off = ldm_off[t];
    for i in nb { ldp_used[off + i] = false; }
    ldm_n[t] = 0;
}
// the copy constructor / copy assignment: the same layout
fn ldm_copy(from: i32) -> i32 {
    let t = ldm_new();
    ldm_assign(t, from);
    return t;
}
fn ldm_assign(t: i32, from: i32) {
    ldm_free_region(ldm_off[t], ldm_nb[t]);
    let nb = ldm_nb[from];
    ldm_n[t] = ldm_n[from];
    ldm_nb[t] = nb;
    if nb == 0 { ldm_off[t] = 0; return; }
    let off = ldm_alloc_region(nb);
    let fo = ldm_off[from];
    for i in nb { ldp_used[off + i] = ldp_used[fo + i]; ldp_key[off + i] = ldp_key[fo + i]; ldp_val[off + i] = ldp_val[fo + i]; }
    ldm_off[t] = off;
}
fn ldm_swap(a: i32, b: i32) {
    let o = ldm_off[a]; ldm_off[a] = ldm_off[b]; ldm_off[b] = o;
    let nb = ldm_nb[a]; ldm_nb[a] = ldm_nb[b]; ldm_nb[b] = nb;
    let n = ldm_n[a]; ldm_n[a] = ldm_n[b]; ldm_n[b] = n;
}
// erase(iterator) at an absolute pool index
fn ldm_erase_at(t: i32, at: i64) { ldm_erase(t, ldp_key[at]); }
// set_intersect(t, keep) through DenseSet::remove_if: drop the keys not in `keep` in bucket order, then
// grow(NumBuckets) when anything was removed
fn ldm_remove_not_in(t: i32, keep: i32) -> bool {
    let off = ldm_off[t];
    var removed = false;
    for i in ldm_nb[t] {
        if !ldp_used[off + i] { continue; }
        if !ldm_contains(keep, ldp_key[off + i]) {
            ldp_used[off + i] = false;
            ldm_n[t] -= 1;
            removed = true;
        }
    }
    if removed { ldm_grow(t, ldm_nb[t]); }
    return removed;
}
// true if every key sits in its home bucket: then the layout (and iteration order) does not depend on the
// insertion order
fn ldm_order_independent(t: i32) -> bool {
    let off = ldm_off[t];
    let nb = ldm_nb[t];
    if nb == 0 { return true; }
    let mask = (nb - 1) as u64;
    for i in nb {
        if ldp_used[off + i] && ((ldm_hash(ldp_key[off + i]) & mask) as i64) != i { return false; }
    }
    return true;
}
// iteration in bucket order: the absolute pool index of the first used bucket at or after relative index i, -1
fn ldm_iter_from(t: i32, i0: i64) -> i64 {
    let off = ldm_off[t];
    var i = i0;
    while i < ldm_nb[t] { if ldp_used[off + i] { return off + i; } i++; }
    return -1;
}
fn ldm_first(t: i32) -> i64 { ldm_iter_from(t, 0) }
fn ldm_next(t: i32, at: i64) -> i64 { ldm_iter_from(t, at - ldm_off[t] + 1) }
fn ldm_key_at(at: i64) -> u32 { ldp_key[at] }
fn ldm_val_at(at: i64) -> i64 { ldp_val[at] }
fn ldm_set_val_at(at: i64, v: i64) { ldp_val[at] = v; }
// the keys in iteration order
fn ldm_keys(t: i32, out: u32[>..<]&) {
    out.clear();
    var at = ldm_first(t);
    while at >= 0 { out.push(ldp_key[at]); at = ldm_next(t, at); }
}
