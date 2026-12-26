// BLAKE3 (unkeyed hash), the first 8 output bytes as a little-endian u64: what llvm::TruncatedBLAKE3<8> through
// HashBuilder computes for MemProf stack ids (llvm/lib/Transforms/Instrumentation/MemProfUse.cpp computeStackId,
// llvm/lib/ProfileData/MemProfCommon.cpp computeFullStackId). A port of the BLAKE3 reference implementation
// (llvm/lib/Support/BLAKE3/blake3.c computes the same function with SIMD).
import std;

let B3_IV: u32[8] = [0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A, 0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19];
let B3_PERM: i64[16] = [2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8];
let B3_CHUNK_START: u32 = 1;
let B3_CHUNK_END: u32 = 2;
let B3_PARENT: u32 = 4;
let B3_ROOT: u32 = 8;

var b3_s: u32[16];
var b3_m: u32[16];
var b3_pm: u32[16];
var b3_cv: u32[8];
// the pending output: chaining value, block words, counter, length, flags
var b3_ocv: u32[8];
var b3_oblock: u32[16];
var b3_ocounter: u64 = 0;
var b3_olen: u32 = 0;
var b3_oflags: u32 = 0;
var b3_stack: u32[>..];   // chaining values of completed subtrees, 8 words each
var b3_in: u8[>..];       // the bytes being hashed

fn b3_rotr(x: u32, n: u32) -> u32 { (x >> n) | (x << (32 - n)) }
fn b3_g(a: i64, b: i64, c: i64, d: i64, mx: u32, my: u32) {
    b3_s[a] = b3_s[a] + b3_s[b] + mx;
    b3_s[d] = b3_rotr(b3_s[d] ^ b3_s[a], 16);
    b3_s[c] = b3_s[c] + b3_s[d];
    b3_s[b] = b3_rotr(b3_s[b] ^ b3_s[c], 12);
    b3_s[a] = b3_s[a] + b3_s[b] + my;
    b3_s[d] = b3_rotr(b3_s[d] ^ b3_s[a], 8);
    b3_s[c] = b3_s[c] + b3_s[d];
    b3_s[b] = b3_rotr(b3_s[b] ^ b3_s[c], 7);
}
// compress(cv = b3_cv, block = b3_m) into b3_s
fn b3_compress(counter: u64, block_len: u32, flags: u32) {
    for k in 8 { b3_s[k] = b3_cv[k]; }
    for k in 4 { b3_s[8 + k] = B3_IV[k]; }
    b3_s[12] = (counter & 0xFFFFFFFF) as u32;
    b3_s[13] = (counter >> 32) as u32;
    b3_s[14] = block_len;
    b3_s[15] = flags;
    for r in 7 {
        b3_g(0, 4, 8, 12, b3_m[0], b3_m[1]);
        b3_g(1, 5, 9, 13, b3_m[2], b3_m[3]);
        b3_g(2, 6, 10, 14, b3_m[4], b3_m[5]);
        b3_g(3, 7, 11, 15, b3_m[6], b3_m[7]);
        b3_g(0, 5, 10, 15, b3_m[8], b3_m[9]);
        b3_g(1, 6, 11, 12, b3_m[10], b3_m[11]);
        b3_g(2, 7, 8, 13, b3_m[12], b3_m[13]);
        b3_g(3, 4, 9, 14, b3_m[14], b3_m[15]);
        if r < 6 {
            for k in 16 { b3_pm[k] = b3_m[B3_PERM[k]]; }
            for k in 16 { b3_m[k] = b3_pm[k]; }
        }
    }
    for k in 8 {
        b3_s[k] ^= b3_s[k + 8];
        b3_s[k + 8] ^= b3_cv[k];
    }
}
fn b3_words(off: i64, len: i64) {
    for k in 16 { b3_m[k] = 0; }
    for i in len { b3_m[i / 4] |= (b3_in[off + i] as u32) << ((8 * (i % 4)) as u32); }
}
// the chaining value of the pending output, into b3_cv
fn b3_output_cv() {
    for k in 8 { b3_cv[k] = b3_ocv[k]; }
    for k in 16 { b3_m[k] = b3_oblock[k]; }
    b3_compress(b3_ocounter, b3_olen, b3_oflags);
    for k in 8 { b3_cv[k] = b3_s[k]; }
}
// the output of one chunk (at most 1024 bytes at off)
fn b3_chunk_output(off: i64, len: i64, chunk: u64) {
    for k in 8 { b3_cv[k] = B3_IV[k]; }
    var pos: i64 = 0;
    var blocks: i64 = 0;
    while len - pos > 64 {
        let fl: u32 = if blocks == 0 { B3_CHUNK_START } else { 0 };
        b3_words(off + pos, 64);
        b3_compress(chunk, 64, fl);
        for k in 8 { b3_cv[k] = b3_s[k]; }
        pos += 64;
        blocks++;
    }
    for k in 8 { b3_ocv[k] = b3_cv[k]; }
    b3_words(off + pos, len - pos);
    for k in 16 { b3_oblock[k] = b3_m[k]; }
    b3_ocounter = chunk;
    b3_olen = (len - pos) as u32;
    b3_oflags = B3_CHUNK_END | (if blocks == 0 { B3_CHUNK_START } else { 0 });
}
// the pending output becomes parent(left = stack entry at `at`, right = b3_cv)
fn b3_parent_output(at: i64) {
    for k in 8 { b3_ocv[k] = B3_IV[k]; }
    for k in 8 { b3_oblock[k] = b3_stack[at + k]; b3_oblock[8 + k] = b3_cv[k]; }
    b3_ocounter = 0;
    b3_olen = 64;
    b3_oflags = B3_PARENT;
}

// BLAKE3(b3_in), the first 8 bytes as a little-endian u64
fn blake3_u64() -> u64 {
    b3_stack.resize(0);
    let total = b3_in.len;
    let nchunks = if total == 0 { 1 } else { (total + 1023) / 1024 };
    for c in nchunks {
        let off = c * 1024;
        let len = if total - off < 1024 { total - off } else { 1024 };
        b3_chunk_output(off, len, c as u64);
        if c == nchunks - 1 { break; }
        b3_output_cv();
        var tc = (c + 1) as u64;
        while (tc & 1) == 0 {
            let at = b3_stack.len - 8;
            b3_parent_output(at);
            b3_stack.resize(at);
            b3_output_cv();
            tc = tc >> 1;
        }
        for k in 8 { b3_stack.push(b3_cv[k]); }
    }
    var i = b3_stack.len;
    while i > 0 {
        i -= 8;
        b3_output_cv();
        b3_parent_output(i);
    }
    for k in 8 { b3_cv[k] = b3_ocv[k]; }
    for k in 16 { b3_m[k] = b3_oblock[k]; }
    b3_compress(0, b3_olen, b3_oflags | B3_ROOT);
    return (b3_s[0] as u64) | ((b3_s[1] as u64) << 32);
}
fn b3_add_u64(v: u64) { for k in 8 { b3_in.push(((v >> ((8 * k) as u64)) & 0xFF) as u8); } }
fn b3_add_u32(v: u64) { for k in 4 { b3_in.push(((v >> ((8 * k) as u64)) & 0xFF) as u8); } }
