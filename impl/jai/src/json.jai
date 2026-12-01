// llvm::json (llvm/lib/Support/JSON.cpp, llvm/include/llvm/Support/JSON.h): the parser (json::parse, with the same
// error messages and "[line:column, byte=offset]: msg" positions), the value model, and json::OStream (pretty
// printing with an indent). A json::Object is a DenseMap<ObjectKey, Value> keyed by
// DenseMapInfo<StringRef>::getHashValue = (unsigned)hash_value(Key) (xxh3 ^ the release execution seed), so iterating
// one visits the keys in bucket order: lj_object_order emulates LLVM 23's DenseMap (64 buckets at first, linear
// probing, doubling at 3/4 load, re-inserted in bucket order when growing).

Lj_Kind :: enum u8 { NULL; BOOL; INT; UINT; DOUBLE; STRING; ARRAY; OBJECT; }

Lj_Value :: struct {
    kind: Lj_Kind;
    b: bool;
    i: s64;
    u: u64;
    d: float64;
    s: string;
    elems: [..] *Lj_Value;   // ARRAY
    keys: [..] string;         // OBJECT: in first-insertion order (a duplicate key overwrites the value)
    vals: [..] *Lj_Value;
}

lj_new :: (kind: Lj_Kind) -> *Lj_Value {
    v := New(Lj_Value,, temp);
    v.kind = kind;
    v.elems.allocator = temp; v.keys.allocator = temp; v.vals.allocator = temp;
    return v;
}

lj_get_as_object :: (v: *Lj_Value) -> *Lj_Value { return ifx v && v.kind == .OBJECT then v else null; }
lj_get_as_string :: (v: *Lj_Value) -> bool, string { if v && v.kind == .STRING return true, v.s; return false, ""; }
lj_get_as_boolean :: (v: *Lj_Value) -> bool, bool { if v && v.kind == .BOOL return true, v.b; return false, false; }

// O[Key]: the slot for a key (inserted with a null value when new)
lj_object_slot :: (o: *Lj_Value, key: string) -> **Lj_Value {
    for o.keys if it == key return *o.vals[it_index];
    array_add(*o.keys, key);
    array_add(*o.vals, lj_new(.NULL));
    return *o.vals[o.vals.count - 1];
}

// DenseMapInfo<StringRef>::getHashValue
lj_key_hash :: (k: string) -> u32 { return cast,no_check(u32) (xxh3_64bits(cast([] u8) k) ^ 0xff51afd7ed558ccd); }

// The order a DenseMap<StringRef-like, ...> filled with `keys` (in insertion order, all distinct) iterates them.
dense_map_str_order :: (keys: [] string) -> [] s64 {
    nb: u32 = 0;
    buckets: [] s64;
    insert :: (buckets: [] s64, nb: u32, keys: [] string, k: s64) {
        b := lj_key_hash(keys[k]) & (nb - 1);
        while buckets[b] >= 0 b = (b + 1) & (nb - 1);
        buckets[b] = k;
    }
    count: u32 = 0;
    for k: 0..keys.count-1 {
        if (count + 1) * 4 >= nb * 3 {
            // grow(NumBuckets * 2): max(64, NextPowerOf2(2 * nb - 1)), re-insert in bucket order
            nnb: u32 = ifx nb == 0 then cast(u32) 64 else nb * 2;
            old := buckets;
            buckets = NewArray(nnb, s64,, temp);
            for * buckets it.* = -1;
            for old if it >= 0 insert(buckets, nnb, keys, it);
            nb = nnb;
        }
        insert(buckets, nb, keys, k);
        count += 1;
    }
    out: [..] s64; out.allocator = temp;
    for buckets if it >= 0 array_add(*out, it);
    return out;
}
lj_object_order :: (o: *Lj_Value) -> [] s64 { return dense_map_str_order(o.keys); }

// ---------------------------------------------------------------- the parser

Lj_Parser :: struct {
    text: string;
    p: s64;
    err: string;
    has_err: bool;
}

lj_parse :: (text: string) -> *Lj_Value, string {
    jp: Lj_Parser; jp.text = text;
    // checkUTF8
    ok, off := lj_is_utf8(text);
    if !ok { jp.p = off; lj_parse_error(*jp, "Invalid UTF-8 sequence"); return null, jp.err; }
    v := lj_new(.NULL);
    if lj_parse_value(*jp, v) {
        lj_eat_ws(*jp);
        if jp.p == jp.text.count return v, "";
        lj_parse_error(*jp, "Text after end of document");
    }
    return null, jp.err;
}

lj_next :: (jp: *Lj_Parser) -> u8 { if jp.p >= jp.text.count return 0; c := jp.text[jp.p]; jp.p += 1; return c; }
lj_peek :: (jp: *Lj_Parser) -> u8 { if jp.p >= jp.text.count return 0; return jp.text[jp.p]; }
lj_eat_ws :: (jp: *Lj_Parser) {
    while jp.p < jp.text.count {
        c := jp.text[jp.p];
        if c != #char " " && c != #char "\r" && c != #char "\n" && c != #char "\t" break;
        jp.p += 1;
    }
}
// parseError: always false; message "[line:column, byte=offset]: msg"
lj_parse_error :: (jp: *Lj_Parser, msg: string) -> bool {
    line := 1; sol := 0;
    for x: 0..jp.p-1 if jp.text[x] == 0x0A { line += 1; sol = x + 1; }
    jp.err = tprint("[%:%, byte=%]: %", line, jp.p - sol, jp.p, msg);
    jp.has_err = true;
    return false;
}

lj_is_number_char :: (c: u8) -> bool {
    return (c >= #char "0" && c <= #char "9") || c == #char "e" || c == #char "E" || c == #char "+" || c == #char "-" || c == #char ".";
}

lj_parse_value :: (jp: *Lj_Parser, out: *Lj_Value) -> bool {
    lj_eat_ws(jp);
    if jp.p >= jp.text.count return lj_parse_error(jp, "Unexpected EOF");
    c := lj_next(jp);
    if c == {
      case #char "n";
        out.kind = .NULL;
        return (lj_next(jp) == #char "u" && lj_next(jp) == #char "l" && lj_next(jp) == #char "l") || lj_parse_error(jp, "Invalid JSON value (null?)");
      case #char "t";
        out.kind = .BOOL; out.b = true;
        return (lj_next(jp) == #char "r" && lj_next(jp) == #char "u" && lj_next(jp) == #char "e") || lj_parse_error(jp, "Invalid JSON value (true?)");
      case #char "f";
        out.kind = .BOOL; out.b = false;
        return (lj_next(jp) == #char "a" && lj_next(jp) == #char "l" && lj_next(jp) == #char "s" && lj_next(jp) == #char "e") || lj_parse_error(jp, "Invalid JSON value (false?)");
      case #char "\"";
        ok, s := lj_parse_string(jp);
        if !ok return false;
        out.kind = .STRING; out.s = s;
        return true;
      case #char "[";
        out.kind = .ARRAY;
        lj_eat_ws(jp);
        if lj_peek(jp) == #char "]" { jp.p += 1; return true; }
        while true {
            e := lj_new(.NULL);
            array_add(*out.elems, e);
            if !lj_parse_value(jp, e) return false;
            lj_eat_ws(jp);
            n := lj_next(jp);
            if n == #char "," { lj_eat_ws(jp); continue; }
            if n == #char "]" return true;
            return lj_parse_error(jp, "Expected , or ] after array element");
        }
      case #char "{";
        out.kind = .OBJECT;
        lj_eat_ws(jp);
        if lj_peek(jp) == #char "}" { jp.p += 1; return true; }
        while true {
            if lj_next(jp) != #char "\"" return lj_parse_error(jp, "Expected object key");
            ok, k := lj_parse_string(jp);
            if !ok return false;
            lj_eat_ws(jp);
            if lj_next(jp) != #char ":" return lj_parse_error(jp, "Expected : after object key");
            lj_eat_ws(jp);
            slot := lj_object_slot(out, k);
            v := lj_new(.NULL);
            slot.* = v;
            if !lj_parse_value(jp, v) return false;
            lj_eat_ws(jp);
            n := lj_next(jp);
            if n == #char "," { lj_eat_ws(jp); continue; }
            if n == #char "}" return true;
            return lj_parse_error(jp, "Expected , or } after object property");
        }
      case;
        if lj_is_number_char(c) return lj_parse_number(jp, c, out);
        return lj_parse_error(jp, "Invalid JSON value");
    }
    return false;
}

lj_libc :: #system_library "libc";
lj_c_strtoll :: (s: *u8, end: **u8, base: s32) -> s64 #foreign lj_libc "strtoll";
lj_c_strtoull :: (s: *u8, end: **u8, base: s32) -> u64 #foreign lj_libc "strtoull";
lj_c_strtod :: (s: *u8, end: **u8) -> float64 #foreign lj_libc "strtod";
lj_c_errno :: () -> *s32 #foreign lj_libc "__errno_location";

lj_parse_number :: (jp: *Lj_Parser, first: u8, out: *Lj_Value) -> bool {
    start := jp.p - 1;
    while lj_is_number_char(lj_peek(jp)) jp.p += 1;
    s := temp_c_string(slice(jp.text, start, jp.p - start));
    n := jp.p - start;
    ERANGE :: 34;
    end: *u8;
    lj_c_errno().* = 0;
    i := lj_c_strtoll(s, *end, 10);
    if end == s + n && lj_c_errno().* != ERANGE { out.kind = .INT; out.i = i; return true; }
    if first != #char "-" {
        lj_c_errno().* = 0;
        u := lj_c_strtoull(s, *end, 10);
        if end == s + n && lj_c_errno().* != ERANGE { out.kind = .UINT; out.u = u; return true; }
    }
    out.kind = .DOUBLE;
    out.d = lj_c_strtod(s, *end);
    return end == s + n || lj_parse_error(jp, "Invalid JSON value (number?)");
}

lj_encode_utf8 :: (rune: u32, out: *String_Builder) {
    if rune < 0x80 append(out, cast(u8) (rune & 0x7F));
    else if rune < 0x800 { append(out, cast(u8) (0xC0 | ((rune & 0x7C0) >> 6))); append(out, cast(u8) (0x80 | (rune & 0x3F))); }
    else if rune < 0x10000 {
        append(out, cast(u8) (0xE0 | ((rune & 0xF000) >> 12))); append(out, cast(u8) (0x80 | ((rune & 0xFC0) >> 6)));
        append(out, cast(u8) (0x80 | (rune & 0x3F)));
    } else {
        append(out, cast(u8) (0xF0 | ((rune & 0x1F0000) >> 18))); append(out, cast(u8) (0x80 | ((rune & 0x3F000) >> 12)));
        append(out, cast(u8) (0x80 | ((rune & 0xFC0) >> 6))); append(out, cast(u8) (0x80 | (rune & 0x3F)));
    }
}

lj_parse_string :: (jp: *Lj_Parser) -> bool, string {
    sb: String_Builder; sb.allocator = temp;
    c := lj_next(jp);
    while c != #char "\"" {
        if jp.p >= jp.text.count { lj_parse_error(jp, "Unterminated string"); return false, ""; }
        if (c & 0x1f) == c { lj_parse_error(jp, "Control character in string"); return false, ""; }
        if c != #char "\\" { append(*sb, c); c = lj_next(jp); continue; }
        c = lj_next(jp);
        if c == {
          case #char "\""; append(*sb, c);
          case #char "\\"; append(*sb, c);
          case #char "/"; append(*sb, c);
          case #char "b"; append(*sb, 0x08);
          case #char "f"; append(*sb, 0x0C);
          case #char "n"; append(*sb, 0x0A);
          case #char "r"; append(*sb, 0x0D);
          case #char "t"; append(*sb, 0x09);
          case #char "u"; if !lj_parse_unicode(jp, *sb) return false, "";
          case; lj_parse_error(jp, "Invalid escape sequence"); return false, "";
        }
        c = lj_next(jp);
    }
    return true, builder_to_string(*sb,, temp);
}

lj_parse_unicode :: (jp: *Lj_Parser, out: *String_Builder) -> bool {
    invalid :: (out: *String_Builder) { append(out, 0xEF); append(out, 0xBF); append(out, 0xBD); }
    parse4 :: (jp: *Lj_Parser) -> bool, u16 {
        v: u16 = 0;
        bytes: [4] u8;
        for 0..3 bytes[it] = lj_next(jp);
        for c: bytes {
            hex := (c >= #char "0" && c <= #char "9") || (c >= #char "a" && c <= #char "f") || (c >= #char "A" && c <= #char "F");
            if !hex { lj_parse_error(jp, "Invalid \\u escape sequence"); return false, 0; }
            v <<= 4;
            v |= ifx c > #char "9" then cast(u16) ((c & ~0x20) - #char "A" + 10) else cast(u16) (c - #char "0");
        }
        return true, v;
    }
    ok, first := parse4(jp);
    if !ok return false;
    while true {
        if first < 0xD800 || first >= 0xE000 { lj_encode_utf8(first, out); return true; }
        if first >= 0xDC00 { invalid(out); return true; }
        if jp.p + 2 > jp.text.count || jp.text[jp.p] != #char "\\" || jp.text[jp.p + 1] != #char "u" { invalid(out); return true; }
        jp.p += 2;
        ok2, second := parse4(jp);
        if !ok2 return false;
        if second < 0xDC00 || second >= 0xE000 { invalid(out); first = second; continue; }
        lj_encode_utf8(0x10000 | ((cast(u32) first - 0xD800) << 10) | (cast(u32) second - 0xDC00), out);
        return true;
    }
    return true;
}

// isUTF8 (isLegalUTF8String): (ok, offset of the first bad sequence)
lj_is_utf8 :: (s: string) -> bool, s64 {
    i := 0;
    while i < s.count {
        c := s[i];
        if c < 0x80 { i += 1; continue; }
        n := 0;
        if c >= 0xC2 && c <= 0xDF n = 2;
        else if c >= 0xE0 && c <= 0xEF n = 3;
        else if c >= 0xF0 && c <= 0xF4 n = 4;
        else return false, i;
        if i + n > s.count return false, i;
        for k: 1..n-1 if (s[i + k] & 0xC0) != 0x80 return false, i;
        c1 := s[i + 1];
        if c == 0xE0 && c1 < 0xA0 return false, i;
        if c == 0xED && c1 > 0x9F return false, i;
        if c == 0xF0 && c1 < 0x90 return false, i;
        if c == 0xF4 && c1 > 0x8F return false, i;
        i += n;
    }
    return true, 0;
}

// ---------------------------------------------------------------- json::OStream

Lj_Ctx :: enum u8 { SINGLETON; ARRAY; OBJECT; }
Lj_Frame :: struct { ctx: Lj_Ctx; has_value: bool; }
Lj_OStream :: struct {
    out: String_Builder;
    stack: [..] Lj_Frame;
    indent_size: s64;
    indent: s64;
}

lj_os_init :: (j: *Lj_OStream, indent_size: s64) {
    j.out.allocator = temp; j.stack.allocator = temp;
    j.indent_size = indent_size;
    array_add(*j.stack, .{.SINGLETON, false});
}
lj_newline :: (j: *Lj_OStream) {
    if j.indent_size { append(*j.out, "\n"); for 1..j.indent append(*j.out, " "); }
}
lj_value_begin :: (j: *Lj_OStream) {
    top := *j.stack[j.stack.count - 1];
    if top.has_value append(*j.out, ",");
    if top.ctx == .ARRAY lj_newline(j);
    top.has_value = true;
}
lj_quote :: (j: *Lj_OStream, s: string) {
    append(*j.out, "\"");
    for c: cast([] u8) s {
        if c == 0x22 || c == 0x5C append(*j.out, "\\");
        if c >= 0x20 { append(*j.out, c); continue; }
        append(*j.out, "\\");
        if c == #char "\t" append(*j.out, "t");
        else if c == #char "\n" append(*j.out, "n");
        else if c == #char "\r" append(*j.out, "r");
        else { append(*j.out, "u"); append(*j.out, tprint("%", formatInt(c, base = 16, minimum_digits = 4))); }
    }
    append(*j.out, "\"");
}
lj_object_begin :: (j: *Lj_OStream) {
    lj_value_begin(j);
    array_add(*j.stack, .{.OBJECT, false});
    j.indent += j.indent_size;
    append(*j.out, "{");
}
lj_object_end :: (j: *Lj_OStream) {
    j.indent -= j.indent_size;
    if j.stack[j.stack.count - 1].has_value lj_newline(j);
    append(*j.out, "}");
    pop(*j.stack);
}
lj_attribute_begin :: (j: *Lj_OStream, key: string) {
    top := *j.stack[j.stack.count - 1];
    if top.has_value append(*j.out, ",");
    lj_newline(j);
    top.has_value = true;
    array_add(*j.stack, .{.SINGLETON, false});
    lj_quote(j, key);
    append(*j.out, ":");
    if j.indent_size append(*j.out, " ");
}
lj_attribute_end :: (j: *Lj_OStream) { pop(*j.stack); }
lj_attribute_string :: (j: *Lj_OStream, key: string, v: string) {
    lj_attribute_begin(j, key); lj_value_begin(j); lj_quote(j, v); lj_attribute_end(j);
}
lj_attribute_bool :: (j: *Lj_OStream, key: string, v: bool) {
    lj_attribute_begin(j, key); lj_value_begin(j); append(*j.out, ifx v then "true" else "false"); lj_attribute_end(j);
}
