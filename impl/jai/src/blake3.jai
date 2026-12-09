// BLAKE3 (unkeyed hash), the first 8 output bytes: what llvm::TruncatedBLAKE3<8> / HashBuilder computes for MemProf
// stack ids (MemProfUse.cpp computeStackId, MemProfCommon.cpp computeFullStackId). A port of the BLAKE3 reference
// implementation (llvm/lib/Support/BLAKE3/blake3.c computes the same function with SIMD).

B3_IV :: u32.[0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A, 0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19];
B3_PERM :: s32.[2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8];
B3_CHUNK_START :: cast(u32) 1;
B3_CHUNK_END :: cast(u32) 2;
B3_PARENT :: cast(u32) 4;
B3_ROOT :: cast(u32) 8;

b3_rotr :: inline (x: u32, n: u32) -> u32 { return (x >> n) | (x << (32 - n)); }

b3_g :: (s: *[16] u32, a: s32, b: s32, c: s32, d: s32, mx: u32, my: u32) {
    s.*[a] = s.*[a] + s.*[b] + mx;
    s.*[d] = b3_rotr(s.*[d] ^ s.*[a], 16);
    s.*[c] = s.*[c] + s.*[d];
    s.*[b] = b3_rotr(s.*[b] ^ s.*[c], 12);
    s.*[a] = s.*[a] + s.*[b] + my;
    s.*[d] = b3_rotr(s.*[d] ^ s.*[a], 8);
    s.*[c] = s.*[c] + s.*[d];
    s.*[b] = b3_rotr(s.*[b] ^ s.*[c], 7);
}

b3_compress :: (cv: [8] u32, block: [16] u32, counter: u64, block_len: u32, flags: u32) -> [16] u32 {
    s: [16] u32;
    for 0..7 s[it] = cv[it];
    for 0..3 s[8 + it] = B3_IV[it];
    s[12] = cast,trunc(u32) counter;
    s[13] = cast,trunc(u32) (counter >> 32);
    s[14] = block_len;
    s[15] = flags;
    m := block;
    for r: 0..6 {
        b3_g(*s, 0, 4, 8, 12, m[0], m[1]);
        b3_g(*s, 1, 5, 9, 13, m[2], m[3]);
        b3_g(*s, 2, 6, 10, 14, m[4], m[5]);
        b3_g(*s, 3, 7, 11, 15, m[6], m[7]);
        b3_g(*s, 0, 5, 10, 15, m[8], m[9]);
        b3_g(*s, 1, 6, 11, 12, m[10], m[11]);
        b3_g(*s, 2, 7, 8, 13, m[12], m[13]);
        b3_g(*s, 3, 4, 9, 14, m[14], m[15]);
        if r < 6 {
            pm: [16] u32;
            for 0..15 pm[it] = m[B3_PERM[it]];
            m = pm;
        }
    }
    for 0..7 {
        s[it] ^= s[it + 8];
        s[it + 8] ^= cv[it];
    }
    return s;
}

b3_words :: (data: [] u8, off: s64, len: s64) -> [16] u32 {
    w: [16] u32;
    for i: 0..len - 1 w[i / 4] |= (cast(u32) data[off + i]) << (8 * cast(u32) (i % 4));
    return w;
}

// an "output": the inputs of the compression that produces a chaining value or the root output
B3_Output :: struct { cv: [8] u32; block: [16] u32; counter: u64; block_len: u32; flags: u32; }
b3_output_cv :: (o: B3_Output) -> [8] u32 {
    s := b3_compress(o.cv, o.block, o.counter, o.block_len, o.flags);
    r: [8] u32;
    for 0..7 r[it] = s[it];
    return r;
}

// the output of one chunk (at most 1024 bytes of data starting at `off`)
b3_chunk_output :: (data: [] u8, off: s64, len: s64, chunk_counter: u64) -> B3_Output {
    cv: [8] u32;
    for 0..7 cv[it] = B3_IV[it];
    pos := 0;
    blocks := 0;
    while len - pos > 64 {
        flags := ifx blocks == 0 then B3_CHUNK_START else 0;
        s := b3_compress(cv, b3_words(data, off + pos, 64), chunk_counter, 64, flags);
        for 0..7 cv[it] = s[it];
        pos += 64;
        blocks += 1;
    }
    o: B3_Output;
    o.cv = cv;
    o.block = b3_words(data, off + pos, len - pos);
    o.counter = chunk_counter;
    o.block_len = cast(u32) (len - pos);
    o.flags = B3_CHUNK_END | (ifx blocks == 0 then B3_CHUNK_START else 0);
    return o;
}

b3_parent_output :: (left: [8] u32, right: [8] u32) -> B3_Output {
    o: B3_Output;
    for 0..7 o.cv[it] = B3_IV[it];
    for 0..7 { o.block[it] = left[it]; o.block[8 + it] = right[it]; }
    o.counter = 0;
    o.block_len = 64;
    o.flags = B3_PARENT;
    return o;
}

// BLAKE3(data), first 8 bytes read as a little-endian u64
blake3_u64 :: (data: [] u8) -> u64 {
    stack: [..] [8] u32; stack.allocator = temp;
    total := data.count;
    nchunks := ifx total == 0 then 1 else (total + 1023) / 1024;
    out: B3_Output;
    for c: 0..nchunks - 1 {
        off := c * 1024;
        len := min(1024, total - off);
        o := b3_chunk_output(data, off, len, cast(u64) c);
        if c == nchunks - 1 { out = o; break; }
        // add_chunk_chaining_value: merge completed subtrees (total_chunks = c + 1)
        cv := b3_output_cv(o);
        tc := cast(u64) (c + 1);
        while (tc & 1) == 0 {
            cv = b3_output_cv(b3_parent_output(pop(*stack), cv));
            tc >>= 1;
        }
        array_add(*stack, cv);
    }
    i := stack.count;
    while i > 0 {
        i -= 1;
        out = b3_parent_output(stack[i], b3_output_cv(out));
    }
    s := b3_compress(out.cv, out.block, 0, out.block_len, out.flags | B3_ROOT);
    return (cast(u64) s[0]) | ((cast(u64) s[1]) << 32);
}
