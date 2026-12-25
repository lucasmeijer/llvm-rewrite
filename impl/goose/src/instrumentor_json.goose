// The JSON side of the Instrumentor: port of llvm/lib/Transforms/IPO/InstrumentorConfigFile.cpp's helpers
// (closestOption) with the pieces of LLVM's support library they rely on: the iteration order of a json::Object
// (a DenseMap<ObjectKey, Value> keyed by DenseMapInfo<StringRef>::getHashValue = (unsigned)(xxh3_64bits ^ the
// release execution seed 0xff51afd7ed558ccd); llvm/include/llvm/ADT/DenseMap.h: linear probing, 64 buckets at
// first, doubling once 4 * entries reaches 3 * buckets, re-inserted in old bucket order), the iteration order of
// a StringMap / StringSet (llvm/lib/Support/StringMap.cpp: xxh3_64bits truncated to 32 bits, linear probing from
// 16 buckets, doubling when more than 3/4 full), StringRef::edit_distance_insensitive
// (llvm/include/llvm/ADT/edit_distance.h ComputeMappedEditDistance) and json::OStream with an indent of 2
// (llvm/lib/Support/JSON.cpp: attributeBegin / objectBegin / objectEnd / quote).
// The parser is ir2vec.goose's jv_* (json::parse); its error texts differ from LLVM's (they only reach a warning).
import std;
import ir;
import ir2vec;
import mergefunc;

fn inm_lower(c: u8) -> u8 { if c >= 'A' && c <= 'Z' { c + 32 } else { c } }

// StringRef::edit_distance_insensitive(Other, AllowReplacements, MaxEditDistance)
fn inm_edit_distance(from: const u8[:], to: const u8[:], allow_repl: bool, max_edit: i64) -> i64 {
    let m = from.len;
    let n = to.len;
    if max_edit > 0 {
        let d = if m > n { m - n } else { n - m };
        if d > max_edit { return max_edit + 1; }
    }
    var row: i64[>..<] = [];
    for i in n + 1 { row.push(i); }
    var y: i64 = 1;
    while y <= m {
        row[0] = y;
        var best = row[0];
        var previous = y - 1;
        let cur = inm_lower(from[y - 1]);
        var x: i64 = 1;
        while x <= n {
            let old = row[x];
            let same = cur == inm_lower(to[x - 1]);
            if allow_repl {
                row[x] = min(previous + (if same { 0 } else { 1 }), min(row[x - 1], row[x]) + 1);
            } else if same {
                row[x] = previous;
            } else {
                row[x] = min(row[x - 1], row[x]) + 1;
            }
            previous = old;
            best = min(best, row[x]);
            x++;
        }
        if max_edit > 0 && best > max_edit { return max_edit + 1; }
        y++;
    }
    return row[n];
}

// closestOption(Options, Missing): the key (string id) with the smallest edit distance below 5, the first one in
// the map's iteration order on ties; -1 if none
fn inm_closest(keys_in_order: const i32[:], missing: const u8[:]) -> i32 {
    var max_edit: i64 = 5;
    var closest: i32 = -1;
    for k in keys_in_order {
        let d = inm_edit_distance(missing, sbytes(k), true, max_edit);
        if d < max_edit { closest = k; max_edit = d; }
    }
    return closest;
}

// DenseMapInfo<StringRef>::getHashValue
fn inm_dm_hash(s: const u8[:]) -> u64 { (xxh3_64bits(s) ^ 0xff51afd7ed558ccd) & 0xFFFFFFFF }

fn inm_dm_insert(buckets: i32[>..<]&, keys: const i32[:], k: i32) {
    let nb = buckets.len as u64;
    var b = inm_dm_hash(sbytes(keys[k])) & (nb - 1);
    while buckets[b as i64] >= 0 { b = (b + 1) & (nb - 1); }
    buckets[b as i64] = k;
}
// The order a DenseMap<StringRef-like, ...> filled with the distinct `keys` (in insertion order) iterates them:
// indices into keys
fn inm_dm_order(keys: const i32[:], out: i32[>..<]&) {
    out.clear();
    var buckets: i32[>..<] = [];
    var old: i32[>..<] = [];
    var count: i64 = 0;
    for k in keys.len {
        if (count + 1) * 4 >= buckets.len * 3 {
            let nnb = if buckets.len == 0 { 64 } else { buckets.len * 2 };
            old.clear();
            for b in buckets { old.push(b); }
            buckets.clear();
            buckets.resize(nnb, -1);
            for b in old { if b >= 0 { inm_dm_insert(buckets, keys, b); } }
        }
        inm_dm_insert(buckets, keys, k as i32);
        count++;
    }
    for b in buckets { if b >= 0 { out.push(b); } }
}

// The order a StringMap filled with the distinct `keys` (in insertion order) iterates them: indices into keys
fn inm_sm_order(keys: const i32[:], out: i32[>..<]&) {
    out.clear();
    var nb: u64 = 16;
    var table: i32[>..<] = [];
    var hashes: u32[>..<] = [];
    table.resize(nb as i64, -1);
    hashes.resize(nb as i64, 0);
    var cnt: u64 = 0;
    for e in keys.len {
        let h = (xxh3_64bits(sbytes(keys[e])) & 0xFFFFFFFF) as u32;
        var b = (h as u64) & (nb - 1);
        while table[b as i64] >= 0 { b = (b + 1) & (nb - 1); }
        table[b as i64] = e as i32;
        hashes[b as i64] = h;
        cnt++;
        if cnt * 4 > nb * 3 {
            let ns = nb * 2;
            var nt: i32[>..<] = [];
            var nh: u32[>..<] = [];
            nt.resize(ns as i64, -1);
            nh.resize(ns as i64, 0);
            for i in nb as i64 {
                if table[i] < 0 { continue; }
                var x = (hashes[i] as u64) & (ns - 1);
                while nt[x as i64] >= 0 { x = (x + 1) & (ns - 1); }
                nt[x as i64] = table[i];
                nh[x as i64] = hashes[i];
            }
            table.clear(); hashes.clear();
            for v in nt { table.push(v); }
            for v in nh { hashes.push(v); }
            nb = ns;
        }
    }
    for t in table { if t >= 0 { out.push(t); } }
}
// keys (string ids) of a StringMap in its iteration order
fn inm_sm_keys(keys: const i32[:], out: i32[>..<]&) {
    var ord: i32[>..<] = [];
    inm_sm_order(keys, ord);
    out.clear();
    for i in ord { out.push(keys[i]); }
}

// ---------------------------------------------------------------------------------------------
// json::Object over the jv_* table: the distinct keys in first-insertion order (O[K] = value: a repeated key keeps
// the last value), visited in the DenseMap's iteration order

// fills keys (string ids) and values (jv ids) of object o in iteration order
fn inm_jobj_entries(o: i32, keys: i32[>..<]&, values: i32[>..<]&) {
    var dk: i32[>..<] = [];
    var dv: i32[>..<] = [];
    var c = jv[o].first;
    while c >= 0 {
        let k = jv[c].key;
        var at: i64 = -1;
        for i in dk.len { if dk[i] == k { at = i; } }
        if at < 0 { dk.push(k); dv.push(c); } else { dv[at] = c; }
        c = jv[c].next;
    }
    var ord: i32[>..<] = [];
    inm_dm_order(dk, ord);
    keys.clear();
    values.clear();
    for i in ord { keys.push(dk[i]); values.push(dv[i]); }
}
fn inm_jv_is_obj(v: i32) -> bool { v >= 0 && jv[v].kind == JV_OBJ as u8 }
// getAsString: (ok, string id)
fn inm_jv_string(v: i32) -> bool, i32 {
    if v >= 0 && jv[v].kind == JV_STR as u8 { return true, jv[v].s; }
    return false, -1;
}
// getAsBoolean: (ok, value)
fn inm_jv_bool(v: i32) -> bool, bool {
    if v >= 0 && jv[v].kind == JV_BOOL as u8 { return true, jv[v].num != 0.0; }
    return false, false;
}
// json::parse(text): the root value, -1 with jv_err set on a malformed document
fn inm_json_parse(text: const u8[:]) -> i32 {
    jv.clear();
    jv_text.clear();
    jv_text.append(text);
    jv_pos = 0;
    jv_err.clear();
    for c in text { if c >= 0x80 { fatal("instrumentor: a configuration file with non-ASCII bytes is not supported"); } }
    let r = jv_parse_value();
    if r < 0 { return -1; }
    jv_ws();
    if jv_pos != jv_text.len { jv_fail("Text after end of document"); return -1; }
    return r;
}

// ---------------------------------------------------------------------------------------------
// json::OStream(OS, 2): objects and scalar attributes

var inm_jw_out: u8[>..];
var inm_jw_has: bool[>..<];      // per open object: HasValue
var inm_jw_indent: i64 = 0;

fn inm_jw_reset() { inm_jw_out.clear(); inm_jw_has.clear(); inm_jw_indent = 0; }
fn inm_jw_quote(s: const u8[:]) {
    inm_jw_out.push('"');
    for c in s {
        if c == 0x22 || c == 0x5C { inm_jw_out.push('\\'); }
        if c >= 0x80 { fatal("instrumentor: writing a non-ASCII string into the JSON configuration is not supported"); }
        if c >= 0x20 { inm_jw_out.push(c); continue; }
        inm_jw_out.push('\\');
        if c == '\t' { inm_jw_out.push('t'); }
        else if c == '\n' { inm_jw_out.push('n'); }
        else if c == '\r' { inm_jw_out.push('r'); }
        else {
            inm_jw_out.append("u00");
            inm_jw_out.push("0123456789abcdef"[(c >> 4) as i64]);
            inm_jw_out.push("0123456789abcdef"[(c & 15) as i64]);
        }
    }
    inm_jw_out.push('"');
}
fn inm_jw_newline() { inm_jw_out.push('\n'); for k in inm_jw_indent { inm_jw_out.push(' '); } }
fn inm_jw_object_begin() { inm_jw_has.push(false); inm_jw_indent += 2; inm_jw_out.push('{'); }
fn inm_jw_object_end() {
    inm_jw_indent -= 2;
    if inm_jw_has[inm_jw_has.len - 1] { inm_jw_newline(); }
    inm_jw_out.push('}');
    inm_jw_has.pop();
}
// attributeBegin(Key): the value follows
fn inm_jw_key(k: const u8[:]) {
    if inm_jw_has.len > 0 {
        if inm_jw_has[inm_jw_has.len - 1] { inm_jw_out.push(','); }
        inm_jw_newline();
        inm_jw_has[inm_jw_has.len - 1] = true;
    }
    inm_jw_quote(k);
    inm_jw_out.append(": ");
}
fn inm_jw_attr_bool(k: const u8[:], b: bool) { inm_jw_key(k); inm_jw_out.append(if b { "true" } else { "false" }); }
fn inm_jw_attr_str(k: const u8[:], s: const u8[:]) { inm_jw_key(k); inm_jw_quote(s); }
