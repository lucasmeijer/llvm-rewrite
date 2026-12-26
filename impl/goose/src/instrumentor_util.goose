// Helpers of the Instrumentor:
// - the filter expression evaluator: port of llvm/lib/Transforms/IPO/InstrumentorUtils.cpp (FilterEvaluator;
//   evaluateFilter is in instrumentor.goose, which collects the property values into the inm_fp_* tables);
// - llvm::Regex as createRegex / match use it: the POSIX ERE of llvm/lib/Support/regcomp.c (p_ere, p_ere_exp,
//   p_bracket: the first error wins, with regerror.c's texts) run as a Thompson NFA (regexec: a match anywhere).
//   Not ported (fail loudly): bounds {m,n}, back-references, [: :] / [= =] / [. .] in brackets;
// - llvm::demangle (llvm/lib/Demangle/Demangle.cpp) for the Itanium names of plain functions: _Z <name>
//   <bare-function-type> with source / nested / std:: names, builtin types, P / R / O / K and substitutions
//   (llvm/include/llvm/Demangle/ItaniumDemangle.h prints them as "f(char const*, int&)"). Anything else that is a
//   mangled name (templates, operators, ctors / dtors, special names, Rust, D, Microsoft) fails loudly.
import std;
import ir;

fn inm_unsupported(what: const u8[:]) { fatal(str("instrumentor: ", what, " is not supported yet")); }

// ---------------------------------------------------------------------------------------------
// Regex

let RXK_CHAR: u8 = 0;
let RXK_ANY: u8 = 1;
let RXK_CLASS: u8 = 2;
let RXK_EPS: u8 = 3;
let RXK_SPLIT: u8 = 4;
let RXK_BOL: u8 = 5;
let RXK_EOL: u8 = 6;
let RXK_MATCH: u8 = 7;
var inm_rk: u8[>..<];
var inm_rc: u8[>..<];
var inm_rcls: i32[>..<];
var inm_ro1: i32[>..<];
var inm_ro2: i32[>..<];
var inm_rcl_pool: bool[>..<];
var inm_rx_pat: u8[>..];
var inm_rx_pos: i64 = 0;
var inm_rx_err: i64 = 0;          // 0 none, else REG_* code below
let REGE_EESCAPE = 5;
let REGE_EBRACK = 7;
let REGE_EPAREN = 8;
let REGE_BADRPT = 13;
let REGE_EMPTY = 14;

fn inm_rx_error_text(e: i64) -> const u8[:] {
    if e == REGE_EESCAPE { return "trailing backslash (\\)"; }
    if e == REGE_EBRACK { return "brackets ([ ]) not balanced"; }
    if e == REGE_EPAREN { return "parentheses not balanced"; }
    if e == REGE_BADRPT { return "repetition-operator operand invalid"; }
    return "empty (sub)expression";
}
fn inm_rx_new(k: u8, c: u8, o1: i32, o2: i32) -> i32 {
    let s = inm_rk.len as i32;
    inm_rk.push(k); inm_rc.push(c); inm_rcls.push(-1); inm_ro1.push(o1); inm_ro2.push(o2);
    return s;
}
// SETERROR: the first error wins; parsing stops (p->next = nuls)
fn inm_rx_seterr(e: i64) { if inm_rx_err == 0 { inm_rx_err = e; } inm_rx_pos = inm_rx_pat.len; }
fn inm_rx_more() -> bool { inm_rx_pos < inm_rx_pat.len }
fn inm_rx_peek() -> i64 { if inm_rx_more() { inm_rx_pat[inm_rx_pos] as i64 } else { -1 } }
fn inm_rx_is_digit_at(k: i64) -> bool { k < inm_rx_pat.len && inm_rx_pat[k] >= '0' && inm_rx_pat[k] <= '9' }
// a one-node fragment: node -> eps; returns (start, end)
fn inm_rx_atom(k: u8, c: u8) -> i32, i32 {
    let e = inm_rx_new(RXK_EPS, 0, -1, -1);
    let s = inm_rx_new(k, c, e, -1);
    return s, e;
}
fn inm_rx_bracket() -> i32, i32 {
    let off = inm_rcl_pool.len as i32;
    for k in 256 { inm_rcl_pool.push(false); }
    var neg = false;
    if inm_rx_peek() == '^' as i64 { neg = true; inm_rx_pos++; }
    if inm_rx_peek() == ']' as i64 { inm_rcl_pool[off + ']' as i32] = true; inm_rx_pos++; }
    else if inm_rx_peek() == '-' as i64 { inm_rcl_pool[off + '-' as i32] = true; inm_rx_pos++; }
    loop {
        if !inm_rx_more() { inm_rx_seterr(REGE_EBRACK); break; }
        let c = inm_rx_pat[inm_rx_pos];
        if c == ']' { inm_rx_pos++; break; }
        if c == '[' && inm_rx_pos + 1 < inm_rx_pat.len {
            let d = inm_rx_pat[inm_rx_pos + 1];
            if d == ':' || d == '=' || d == '.' { inm_unsupported("a regular expression with [: :], [= =] or [. .]"); }
        }
        inm_rx_pos++;
        if inm_rx_peek() == '-' as i64 && inm_rx_pos + 1 < inm_rx_pat.len && inm_rx_pat[inm_rx_pos + 1] != ']' {
            let hi = inm_rx_pat[inm_rx_pos + 1];
            inm_rx_pos += 2;
            var x = c as i64;
            while x <= hi as i64 { inm_rcl_pool[off + x as i32] = true; x++; }
        } else {
            inm_rcl_pool[off + c as i32] = true;
        }
    }
    if neg { for k in 256 { inm_rcl_pool[off + k as i32] = !inm_rcl_pool[off + k as i32]; } }
    let s, e = inm_rx_atom(RXK_CLASS, 0);
    inm_rcls[s] = off;
    return s, e;
}
// p_ere_exp: one atom and its repetition
recursive fn inm_rx_exp() -> i32, i32 {
    let c = inm_rx_pat[inm_rx_pos];
    inm_rx_pos++;
    var s: i32 = -1;
    var e: i32 = -1;
    var wascaret = false;
    if c == '(' {
        if !inm_rx_more() { inm_rx_seterr(REGE_EPAREN); return inm_rx_atom(RXK_EPS, 0); }
        if inm_rx_peek() == ')' as i64 {
            s = inm_rx_new(RXK_EPS, 0, -1, -1);
            e = s;
        } else {
            let a, b = inm_rx_ere(')' as i64);
            s = a; e = b;
        }
        if inm_rx_peek() == ')' as i64 { inm_rx_pos++; } else { inm_rx_seterr(REGE_EPAREN); }
    } else if c == ')' { inm_rx_seterr(REGE_EPAREN); return inm_rx_atom(RXK_EPS, 0); }
    else if c == '^' { let a, b = inm_rx_atom(RXK_BOL, 0); s = a; e = b; wascaret = true; }
    else if c == '$' { let a, b = inm_rx_atom(RXK_EOL, 0); s = a; e = b; }
    else if c == '|' { inm_rx_seterr(REGE_EMPTY); return inm_rx_atom(RXK_EPS, 0); }
    else if c == '*' || c == '+' || c == '?' { inm_rx_seterr(REGE_BADRPT); return inm_rx_atom(RXK_EPS, 0); }
    else if c == '.' { let a, b = inm_rx_atom(RXK_ANY, 0); s = a; e = b; }
    else if c == '[' { let a, b = inm_rx_bracket(); s = a; e = b; }
    else if c == '\\' {
        if !inm_rx_more() { inm_rx_seterr(REGE_EESCAPE); return inm_rx_atom(RXK_EPS, 0); }
        let d = inm_rx_pat[inm_rx_pos];
        inm_rx_pos++;
        if (d >= '1' && d <= '9') || d == 'g' { inm_unsupported("a regular expression with back-references"); }
        let a, b = inm_rx_atom(RXK_CHAR, d); s = a; e = b;
    } else if c == '{' && inm_rx_is_digit_at(inm_rx_pos) {
        inm_rx_seterr(REGE_BADRPT); return inm_rx_atom(RXK_EPS, 0);
    } else {
        let a, b = inm_rx_atom(RXK_CHAR, c); s = a; e = b;
    }
    if !inm_rx_more() { return s, e; }
    let r = inm_rx_pat[inm_rx_pos];
    if !(r == '*' || r == '+' || r == '?' || (r == '{' && inm_rx_is_digit_at(inm_rx_pos + 1))) { return s, e; }
    inm_rx_pos++;
    if wascaret { inm_rx_seterr(REGE_BADRPT); return s, e; }
    if r == '{' { inm_unsupported("a regular expression with bounds {m,n}"); }
    let ne = inm_rx_new(RXK_EPS, 0, -1, -1);
    if r == '*' {
        inm_rk[e] = RXK_SPLIT; inm_ro1[e] = s; inm_ro2[e] = ne;
        let ns = inm_rx_new(RXK_SPLIT, 0, s, ne);
        s = ns;
    } else if r == '+' {
        inm_rk[e] = RXK_SPLIT; inm_ro1[e] = s; inm_ro2[e] = ne;
    } else {
        inm_ro1[e] = ne;
        let ns = inm_rx_new(RXK_SPLIT, 0, s, ne);
        s = ns;
    }
    e = ne;
    if inm_rx_more() {
        let q = inm_rx_pat[inm_rx_pos];
        if q == '*' || q == '+' || q == '?' || (q == '{' && inm_rx_is_digit_at(inm_rx_pos + 1)) { inm_rx_seterr(REGE_BADRPT); }
    }
    return s, e;
}
// p_ere(stop): alternatives of concatenations
recursive fn inm_rx_ere(stop: i64) -> i32, i32 {
    var as_: i32 = -1;   // the alternation so far
    var ae: i32 = -1;
    loop {
        var cs: i32 = -1;
        var ce: i32 = -1;
        while inm_rx_more() && inm_rx_peek() != '|' as i64 && inm_rx_peek() != stop {
            let a, b = inm_rx_exp();
            if cs < 0 { cs = a; ce = b; } else { inm_ro1[ce] = a; ce = b; }
        }
        if cs < 0 { inm_rx_seterr(REGE_EMPTY); let a, b = inm_rx_atom(RXK_EPS, 0); cs = a; ce = b; }
        if as_ < 0 { as_ = cs; ae = ce; }
        else {
            let ne = inm_rx_new(RXK_EPS, 0, -1, -1);
            let ns = inm_rx_new(RXK_SPLIT, 0, as_, cs);
            inm_ro1[ae] = ne;
            inm_ro1[ce] = ne;
            as_ = ns; ae = ne;
        }
        if inm_rx_peek() == '|' as i64 { inm_rx_pos++; } else { break; }
    }
    return as_, ae;
}
// Regex(Str) + isValid: the start state (-1 with inm_rx_err set)
fn inm_rx_compile(pat: const u8[:]) -> i32 {
    inm_rk.clear(); inm_rc.clear(); inm_rcls.clear(); inm_ro1.clear(); inm_ro2.clear(); inm_rcl_pool.clear();
    inm_rx_pat.clear();
    inm_rx_pat.append(pat);
    inm_rx_pos = 0;
    inm_rx_err = 0;
    let s, e = inm_rx_ere(256);
    if inm_rx_err != 0 { return -1; }
    let m = inm_rx_new(RXK_MATCH, 0, -1, -1);
    inm_ro1[e] = m;
    return s;
}
var inm_rx_mark: i64[>..<];
var inm_rx_stamp: i64 = 0;
var inm_rx_stack: i32[>..<];
// adds the closure of state s at position pos; true if the match state is reached
fn inm_rx_add(s0: i32, set: i32[>..<]&, pos: i64, len: i64) -> bool {
    inm_rx_stack.clear();
    inm_rx_stack.push(s0);
    while inm_rx_stack.len > 0 {
        let s = inm_rx_stack.pop();
        if s < 0 || inm_rx_mark[s] == inm_rx_stamp { continue; }
        inm_rx_mark[s] = inm_rx_stamp;
        let k = inm_rk[s];
        if k == RXK_MATCH { return true; }
        if k == RXK_EPS { inm_rx_stack.push(inm_ro1[s]); }
        else if k == RXK_SPLIT { inm_rx_stack.push(inm_ro2[s]); inm_rx_stack.push(inm_ro1[s]); }
        else if k == RXK_BOL { if pos == 0 { inm_rx_stack.push(inm_ro1[s]); } }
        else if k == RXK_EOL { if pos == len { inm_rx_stack.push(inm_ro1[s]); } }
        else { set.push(s); }
    }
    return false;
}
// Regex::match(S): a match anywhere in S
fn inm_rx_match(start: i32, s: const u8[:]) -> bool {
    inm_rx_mark.clear();
    inm_rx_mark.resize(inm_rk.len, -1);
    var cur: i32[>..<] = [];
    var nxt: i32[>..<] = [];
    var pos: i64 = 0;
    loop {
        inm_rx_stamp++;
        // the states reached at pos: the ones carried over, then a new attempt starting here
        var carried: i32[>..<] = [];
        for x in cur { carried.push(x); }
        cur.clear();
        for x in carried { if inm_rx_add(x, cur, pos, s.len) { return true; } }
        if inm_rx_add(start, cur, pos, s.len) { return true; }
        if pos >= s.len { return false; }
        let ch = s[pos];
        nxt.clear();
        for st in cur {
            let k = inm_rk[st];
            var ok = false;
            if k == RXK_CHAR { ok = inm_rc[st] == ch; }
            else if k == RXK_ANY { ok = true; }
            else if k == RXK_CLASS { ok = inm_rcl_pool[inm_rcls[st] + ch as i32]; }
            if ok { nxt.push(inm_ro1[st]); }
        }
        cur.clear();
        for x in nxt { cur.push(x); }
        pos++;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// llvm::demangle (the subset above)

var inm_dm_s: u8[>..];
var inm_dm_p: i64 = 0;
var inm_dm_subs: i32[>..<];      // substitution candidates (printed text as string ids)

fn inm_dm_fail(name: const u8[:]) { fatal(str("instrumentor: demangling '", name, "' is not supported yet")); }
fn inm_dm_peek() -> u8 { if inm_dm_p < inm_dm_s.len { inm_dm_s[inm_dm_p] } else { 0 } }
fn inm_dm_builtin(c: u8) -> const u8[:] {
    if c == 'v' { return "void"; } if c == 'w' { return "wchar_t"; } if c == 'b' { return "bool"; }
    if c == 'c' { return "char"; } if c == 'a' { return "signed char"; } if c == 'h' { return "unsigned char"; }
    if c == 's' { return "short"; } if c == 't' { return "unsigned short"; } if c == 'i' { return "int"; }
    if c == 'j' { return "unsigned int"; } if c == 'l' { return "long"; } if c == 'm' { return "unsigned long"; }
    if c == 'x' { return "long long"; } if c == 'y' { return "unsigned long long"; } if c == 'n' { return "__int128"; }
    if c == 'o' { return "unsigned __int128"; } if c == 'f' { return "float"; } if c == 'd' { return "double"; }
    if c == 'e' { return "long double"; } if c == 'g' { return "__float128"; } if c == 'z' { return "..."; }
    return "";
}
// <source-name> ::= <length> <identifier>: string id, -1 on failure
fn inm_dm_source_name() -> i32 {
    var n: i64 = 0;
    let st = inm_dm_p;
    while inm_dm_peek() >= '0' && inm_dm_peek() <= '9' { n = n * 10 + (inm_dm_peek() - '0') as i64; inm_dm_p++; }
    if inm_dm_p == st || n == 0 || inm_dm_p + n > inm_dm_s.len { return -1; }
    let nm = inm_dm_s[inm_dm_p..inm_dm_p + n];
    inm_dm_p += n;
    // parseSourceName: names starting with _GLOBAL__N are the anonymous namespace
    if nm.len >= 10 && nm[..10] == "_GLOBAL__N" { return intern("(anonymous namespace)"); }
    return intern(nm);
}
// <substitution> ::= S_ | S <seq-id> _ (after the 'S'): string id, -1 on failure
fn inm_dm_subst() -> i32 {
    if inm_dm_peek() == '_' { inm_dm_p++; if inm_dm_subs.len == 0 { return -1; } return inm_dm_subs[0]; }
    var n: i64 = 0;
    loop {
        let c = inm_dm_peek();
        if c >= '0' && c <= '9' { n = n * 36 + (c - '0') as i64; }
        else if c >= 'A' && c <= 'Z' { n = n * 36 + (c - 'A') as i64 + 10; }
        else { break; }
        inm_dm_p++;
    }
    if inm_dm_peek() != '_' { return -1; }
    inm_dm_p++;
    if n + 1 >= inm_dm_subs.len { return -1; }
    return inm_dm_subs[n + 1];
}
// a class name: <source-name> | St <source-name> | N ... E | <substitution>: string id, -1 on failure
fn inm_dm_name(is_type: bool) -> i32 {
    let c = inm_dm_peek();
    if c >= '1' && c <= '9' {
        let r = inm_dm_source_name();
        if r >= 0 && is_type { inm_dm_subs.push(r); }
        return r;
    }
    if c == 'S' && inm_dm_p + 1 < inm_dm_s.len && inm_dm_s[inm_dm_p + 1] == 't' {
        inm_dm_p += 2;
        let r = inm_dm_source_name();
        if r < 0 { return -1; }
        let q = intern(str("std::", sbytes(r)));
        if is_type { inm_dm_subs.push(q); }
        return q;
    }
    if c == 'N' {
        inm_dm_p++;
        var cur: i32 = -1;
        loop {
            let d = inm_dm_peek();
            if d == 'E' { inm_dm_p++; break; }
            var part: i32 = -1;
            if d == 'S' && inm_dm_p + 1 < inm_dm_s.len && inm_dm_s[inm_dm_p + 1] == 't' && cur < 0 {
                inm_dm_p += 2;
                let r = inm_dm_source_name();
                if r < 0 { return -1; }
                part = intern(str("std::", sbytes(r)));
            } else if d == 'S' && cur < 0 {
                inm_dm_p++;
                part = inm_dm_subst();
                if part < 0 { return -1; }
                cur = part;
                continue;
            } else if d >= '1' && d <= '9' {
                let r = inm_dm_source_name();
                if r < 0 { return -1; }
                part = if cur < 0 { r } else { intern(str(sbytes(cur), "::", sbytes(r))) };
            } else {
                return -1;
            }
            cur = part;
            // parseNestedName: every prefix is a substitution candidate; the complete name only when it names a
            // type (the function's own name is not one)
            if is_type || inm_dm_peek() != 'E' { inm_dm_subs.push(cur); }
        }
        return cur;
    }
    if c == 'S' {
        inm_dm_p++;
        return inm_dm_subst();
    }
    return -1;
}
// <type>: string id, -1 on failure
recursive fn inm_dm_type() -> i32 {
    let c = inm_dm_peek();
    let b = inm_dm_builtin(c);
    if b.len > 0 { inm_dm_p++; return intern(b); }
    if c == 'P' || c == 'R' || c == 'O' || c == 'K' {
        inm_dm_p++;
        let t = inm_dm_type();
        if t < 0 { return -1; }
        let r = inm_dm_wrap(c, t);
        inm_dm_subs.push(r);
        return r;
    }
    return inm_dm_name(true);
}
fn inm_dm_wrap(c: u8, t: i32) -> i32 {
    let suffix = if c == 'P' { "*" } else if c == 'R' { "&" } else if c == 'O' { "&&" } else { " const" };
    return intern(str(sbytes(t), suffix));
}
// itaniumDemangle on "_Z..." (the subset): (ok, string id)
fn inm_dm_itanium(name: const u8[:]) -> i32 {
    inm_dm_s.clear();
    inm_dm_s.append(name);
    inm_dm_p = 2;
    inm_dm_subs.clear();
    if inm_dm_peek() == 'L' { inm_dm_p++; }
    if inm_dm_peek() == 'Z' { return inm_dm_local_name(name); }
    let fname = inm_dm_name(false);
    if fname < 0 { inm_dm_fail(name); }
    if inm_dm_p == inm_dm_s.len { return fname; }
    var out: u8[>..] = [];
    out.append(sbytes(fname));
    out.push('(');
    var first = true;
    let only_void = inm_dm_p + 1 == inm_dm_s.len && inm_dm_peek() == 'v';
    if only_void { inm_dm_p++; }
    while inm_dm_p < inm_dm_s.len {
        let t = inm_dm_type();
        if t < 0 { inm_dm_fail(name); }
        if !first { out.append(", "); }
        first = false;
        out.append(sbytes(t));
    }
    out.push(')');
    return intern(out);
}
fn inm_is_itanium_encoding(s: const u8[:]) -> bool {
    if starts_with(s, "__alloc_token_") { return true; }
    var k: i64 = 0;
    while k < s.len && s[k] == '_' { k++; }
    return k > 0 && k <= 4 && k < s.len && s[k] == 'Z';
}
// llvm::demangle(Name): a string id
fn inm_demangle(name: const u8[:]) -> i32 {
    var s = name;
    var dot = false;
    if s.len > 0 && s[0] == '.' { s = s[1..]; dot = true; }
    if inm_is_itanium_encoding(s) {
        var t = s;
        if starts_with(t, "__Z") { t = t[1..]; }
        if !starts_with(t, "_Z") { inm_dm_fail(name); }
        let r = inm_dm_itanium(t);
        if dot { return intern(str(".", sbytes(r))); }
        return r;
    }
    if starts_with(s, "_R") || starts_with(s, "_D") { inm_dm_fail(name); }
    // the retry without a leading '_'
    if name.len > 0 && name[0] == '_' {
        let u = name[1..];
        if inm_is_itanium_encoding(u) || starts_with(u, "_R") || starts_with(u, "_D") { inm_dm_fail(name); }
    }
    if starts_with(name, "??_C@") { return inm_dm_ms_string_literal(name); }
    if name.len > 0 && name[0] == '?' { inm_dm_fail(name); }
    return intern(name);
}

// <local-name> ::= Z <function encoding> E <entity name> (a data entity: "f(args)::name")
fn inm_dm_local_name(name: const u8[:]) -> i32 {
    inm_dm_p++;
    let fname = inm_dm_name(false);
    if fname < 0 { inm_dm_fail(name); }
    var out: u8[>..] = [];
    out.append(sbytes(fname));
    // a function encoding has a bare function type; a plain name (main) has none
    let has_fn_type = inm_dm_peek() != 'E';
    if has_fn_type { out.push('('); }
    if inm_dm_peek() == 'v' && inm_dm_p + 1 < inm_dm_s.len && inm_dm_s[inm_dm_p + 1] == 'E' { inm_dm_p++; }
    var first = true;
    while inm_dm_p < inm_dm_s.len && inm_dm_peek() != 'E' {
        let t = inm_dm_type();
        if t < 0 { inm_dm_fail(name); }
        if !first { out.append(", "); }
        first = false;
        out.append(sbytes(t));
    }
    if inm_dm_peek() != 'E' { inm_dm_fail(name); }
    inm_dm_p++;
    let c = inm_dm_peek();
    if !(c >= '1' && c <= '9') { inm_dm_fail(name); }
    let ent = inm_dm_source_name();
    if ent < 0 || inm_dm_p != inm_dm_s.len { inm_dm_fail(name); }
    if has_fn_type { out.push(')'); }
    out.append("::");
    out.append(sbytes(ent));
    return intern(out);
}

// MicrosoftDemangle's demangleStringLiteral for a narrow, untruncated, printable ASCII string: "\"text\""
fn inm_dm_ms_string_literal(name: const u8[:]) -> i32 {
    var s = name[5..];
    if !starts_with(s, "_0") { inm_dm_fail(name); }
    s = s[2..];
    // demangleNumber: a digit d is d + 1; else hex digits A..P ended by '@'
    var size: u64 = 0;
    if s.len > 0 && s[0] >= '0' && s[0] <= '9' { size = (s[0] - '0') as u64 + 1; s = s[1..]; }
    else {
        var k: i64 = 0;
        while k < s.len && s[k] >= 'A' && s[k] <= 'P' { size = size * 16 + (s[k] - 'A') as u64; k++; }
        if k == 0 || k >= s.len || s[k] != '@' { inm_dm_fail(name); }
        s = s[k + 1..];
    }
    var k: i64 = 0;
    while k < s.len && s[k] != '@' { k++; }
    if k >= s.len { inm_dm_fail(name); }
    s = s[k + 1..];
    var bytes: u8[>..] = [];
    while s.len > 0 && s[0] != '@' {
        if s[0] == '?' {
            if s.len >= 4 && s[1] == '$' && s[2] >= 'A' && s[2] <= 'P' && s[3] >= 'A' && s[3] <= 'P' {
                bytes.push(((s[2] - 'A') * 16 + (s[3] - 'A')) as u8);
                s = s[4..];
            } else { inm_dm_fail(name); }
        } else {
            bytes.push(s[0]);
            s = s[1..];
        }
    }
    if s.len != 1 || (bytes.len as u64) != size || bytes.len == 0 || bytes[bytes.len - 1] != 0 { inm_dm_fail(name); }
    var out: u8[>..] = [];
    out.push('"');
    for j in bytes.len - 1 {
        let c = bytes[j];
        if c < 32 || c >= 127 || c == '"' || c == '\\' { inm_dm_fail(name); }
        out.push(c);
    }
    out.push('"');
    return intern(out);
}

// ---------------------------------------------------------------------------------------------
// FilterEvaluator

let FPK_INT = 0;
let FPK_STRING = 1;
let FPK_POINTER = 2;
let FPK_DYNAMIC = 3;
// the property maps (IntPropertyValues, StringPropertyValues, PointerPropertyValues, DynamicProperties)
var inm_fp_name: i32[>..<];
var inm_fp_kind: i64[>..<];
var inm_fp_int: i64[>..<];
var inm_fp_str: i32[>..<];
var inm_fp_val: i32[>..<];
var inm_fp_dyn: i64[>..<];      // the PropertyType of a dynamic one (FPK_* with 3 = UNKNOWN)

var inm_fe_expr: u8[>..];
var inm_fe_pos: i64 = 0;
var inm_fe_err: u8[>..];

fn inm_fp_clear() { inm_fp_name.clear(); inm_fp_kind.clear(); inm_fp_int.clear(); inm_fp_str.clear(); inm_fp_val.clear(); inm_fp_dyn.clear(); }
fn inm_fp_add(name: i32, kind: i64, iv: i64, sv: i32, v: i32, dk: i64) {
    // a DenseMap: a repeated name overwrites
    for k in inm_fp_name.len {
        if inm_fp_name[k] == name && inm_fp_kind[k] == kind { inm_fp_int[k] = iv; inm_fp_str[k] = sv; inm_fp_val[k] = v; inm_fp_dyn[k] = dk; return; }
    }
    inm_fp_name.push(name); inm_fp_kind.push(kind); inm_fp_int.push(iv); inm_fp_str.push(sv); inm_fp_val.push(v); inm_fp_dyn.push(dk);
}
fn inm_fp_find(name: const u8[:], kind: i64) -> i64 {
    for k in inm_fp_name.len { if inm_fp_kind[k] == kind && sbytes(inm_fp_name[k]) == name { return k; } }
    return -1;
}
fn inm_fe_fail(msg: const u8[:]) { if inm_fe_err.len == 0 { inm_fe_err.append(msg); } }
fn inm_is_space(c: u8) -> bool { c == ' ' || c == '\t' || c == '\n' || c == 11 || c == 12 || c == '\r' }
fn inm_is_alpha(c: u8) -> bool { (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') }
fn inm_is_digit(c: u8) -> bool { c >= '0' && c <= '9' }
fn inm_fe_ws() { while inm_fe_pos < inm_fe_expr.len && inm_is_space(inm_fe_expr[inm_fe_pos]) { inm_fe_pos++; } }
fn inm_fe_at(k: i64) -> u8 { if k < inm_fe_expr.len { inm_fe_expr[k] } else { 0 } }
fn inm_fe_two(a: u8, b: u8) -> bool { inm_fe_at(inm_fe_pos) == a && inm_fe_pos + 1 < inm_fe_expr.len && inm_fe_expr[inm_fe_pos + 1] == b }

// evaluate(): (ok, result); the error text in inm_fe_err
fn inm_filter_evaluate(expr: const u8[:]) -> bool, bool {
    inm_fe_expr.clear();
    inm_fe_expr.append(expr);
    inm_fe_pos = 0;
    inm_fe_err.clear();
    if expr.len == 0 { return true, true; }
    let ok, r = inm_fe_or();
    inm_fe_ws();
    if inm_fe_pos < inm_fe_expr.len && ok {
        let n = min(10, inm_fe_expr.len - inm_fe_pos);
        inm_fe_fail(str("unexpected characters at position ", inm_fe_pos, ": '", inm_fe_expr[inm_fe_pos..inm_fe_pos + n], "'"));
        return false, false;
    }
    return ok, r;
}
recursive fn inm_fe_or() -> bool, bool {
    var ok, r = inm_fe_and();
    while ok {
        inm_fe_ws();
        if inm_fe_two('|', '|') {
            inm_fe_pos += 2;
            let ok2, r2 = inm_fe_and();
            if !ok2 { return false, false; }
            r = r || r2;
        } else { break; }
    }
    return ok, r;
}
recursive fn inm_fe_and() -> bool, bool {
    var ok, r = inm_fe_primary();
    while ok {
        inm_fe_ws();
        if inm_fe_two('&', '&') {
            inm_fe_pos += 2;
            let ok2, r2 = inm_fe_primary();
            if !ok2 { return false, false; }
            r = r && r2;
        } else { break; }
    }
    return ok, r;
}
recursive fn inm_fe_primary() -> bool, bool {
    inm_fe_ws();
    if inm_fe_at(inm_fe_pos) == '(' {
        inm_fe_pos++;
        let ok, r = inm_fe_or();
        inm_fe_ws();
        if ok && (inm_fe_pos >= inm_fe_expr.len || inm_fe_expr[inm_fe_pos] != ')') {
            inm_fe_fail_pos("expected ')' at position ");
            return false, false;
        }
        inm_fe_pos++;
        return ok, r;
    }
    return inm_fe_comparison();
}
fn inm_fe_fail_pos(msg: const u8[:]) { inm_fe_fail(str(msg, inm_fe_pos)); }
// parseStringLiteral: (ok, start, end)
fn inm_fe_string_literal() -> bool, i64, i64 {
    inm_fe_ws();
    if inm_fe_at(inm_fe_pos) != '"' || inm_fe_pos >= inm_fe_expr.len { inm_fe_fail_pos("expected string literal at position "); return false, 0, 0; }
    inm_fe_pos++;
    let st = inm_fe_pos;
    while inm_fe_pos < inm_fe_expr.len && inm_fe_expr[inm_fe_pos] != '"' { inm_fe_pos++; }
    if inm_fe_pos >= inm_fe_expr.len { inm_fe_fail(str("unclosed string literal starting at position ", st - 1)); return false, 0, 0; }
    let en = inm_fe_pos;
    inm_fe_pos++;
    return true, st, en;
}
// StringRef::getAsInteger(10, int64_t) on "-?[0-9]+"
fn inm_parse_s64(s: const u8[:]) -> bool, i64 {
    let neg = s.len > 0 && s[0] == '-';
    var v: u64 = 0;
    var k: i64 = if neg { 1 } else { 0 };
    while k < s.len {
        let d = (s[k] - '0') as u64;
        if v > (0xFFFFFFFFFFFFFFFF - d) / 10 { return false, 0; }
        v = v * 10 + d;
        k++;
    }
    if neg {
        if v > 0x8000000000000000 { return false, 0; }
        return true, (0 - v) as! i64;
    }
    if v > 0x7FFFFFFFFFFFFFFF { return false, 0; }
    return true, v as i64;
}
// parseComparison
fn inm_fe_comparison() -> bool, bool {
    inm_fe_ws();
    var st = inm_fe_pos;
    while inm_fe_pos < inm_fe_expr.len && (inm_is_alpha(inm_fe_expr[inm_fe_pos]) || inm_is_digit(inm_fe_expr[inm_fe_pos]) || inm_fe_expr[inm_fe_pos] == '_') { inm_fe_pos++; }
    var prop: u8[>..] = [];
    prop.append(inm_fe_expr[st..inm_fe_pos]);
    if prop.len == 0 { inm_fe_fail_pos("expected property name at position "); return false, false; }
    inm_fe_ws();
    if inm_fe_at(inm_fe_pos) == '.' && inm_fe_pos < inm_fe_expr.len {
        inm_fe_pos++;
        inm_fe_ws();
        st = inm_fe_pos;
        while inm_fe_pos < inm_fe_expr.len && inm_is_alpha(inm_fe_expr[inm_fe_pos]) { inm_fe_pos++; }
        var method: u8[>..] = [];
        method.append(inm_fe_expr[st..inm_fe_pos]);
        inm_fe_ws();
        if method == "startswith" {
            if inm_fe_pos >= inm_fe_expr.len || inm_fe_expr[inm_fe_pos] != '(' { inm_fe_fail_pos("expected '(' after 'startswith' at position "); return false, false; }
            inm_fe_pos++;
            let okp, ps, pe = inm_fe_string_literal();
            if !okp { return false, false; }
            inm_fe_ws();
            if inm_fe_pos >= inm_fe_expr.len || inm_fe_expr[inm_fe_pos] != ')' { inm_fe_fail_pos("expected ')' to close 'startswith' call at position "); return false, false; }
            inm_fe_pos++;
            let si = inm_fp_find(prop, FPK_STRING);
            if si >= 0 { return true, starts_with(sbytes(inm_fp_str[si]), inm_fe_expr[ps..pe]); }
            let di = inm_fp_find(prop, FPK_DYNAMIC);
            if di >= 0 && inm_fp_dyn[di] == FPK_STRING { return true, true; }
            inm_fe_fail(str("startswith is only valid on string properties not '", prop, "'"));
            return false, false;
        }
        inm_fe_fail(str("unknown method '", method, "' on property '", prop, "'"));
        return false, false;
    }
    let ii = inm_fp_find(prop, FPK_INT);
    if ii >= 0 {
        let lhs = inm_fp_int[ii];
        var o: i64 = 0;   // EQ NE LT GT LE GE
        if inm_fe_pos < inm_fe_expr.len {
            if inm_fe_two('=', '=') { o = 0; inm_fe_pos += 2; }
            else if inm_fe_two('!', '=') { o = 1; inm_fe_pos += 2; }
            else if inm_fe_two('<', '=') { o = 4; inm_fe_pos += 2; }
            else if inm_fe_two('>', '=') { o = 5; inm_fe_pos += 2; }
            else if inm_fe_expr[inm_fe_pos] == '<' { o = 2; inm_fe_pos++; }
            else if inm_fe_expr[inm_fe_pos] == '>' { o = 3; inm_fe_pos++; }
            else { inm_fe_fail_pos("expected comparison operator (==, !=, <, >, <=, >=) at position "); return false, false; }
        } else {
            inm_fe_fail(str("expected comparison operator after property '", prop, "'"));
            return false, false;
        }
        inm_fe_ws();
        st = inm_fe_pos;
        var negative = false;
        if inm_fe_at(inm_fe_pos) == '-' && inm_fe_pos < inm_fe_expr.len { negative = true; inm_fe_pos++; }
        let ds = inm_fe_pos;
        while inm_fe_pos < inm_fe_expr.len && inm_is_digit(inm_fe_expr[inm_fe_pos]) { inm_fe_pos++; }
        if inm_fe_pos == ds { inm_fe_fail_pos("expected integer value at position "); return false, false; }
        let okn, rv = inm_parse_s64(inm_fe_expr[st..inm_fe_pos]);
        if !okn { inm_fe_fail(str("invalid integer value '", inm_fe_expr[st..inm_fe_pos], "'")); return false, false; }
        var rhs = rv;
        if negative { rhs = 0 - rhs; }
        if o == 0 { return true, lhs == rhs; }
        if o == 1 { return true, lhs != rhs; }
        if o == 2 { return true, lhs < rhs; }
        if o == 3 { return true, lhs > rhs; }
        if o == 4 { return true, lhs <= rhs; }
        return true, lhs >= rhs;
    }
    let si = inm_fp_find(prop, FPK_STRING);
    if si >= 0 {
        var eq = true;
        if inm_fe_pos < inm_fe_expr.len {
            if inm_fe_two('=', '=') { inm_fe_pos += 2; }
            else if inm_fe_two('!', '=') { eq = false; inm_fe_pos += 2; }
            else { inm_fe_fail(str("string property '", prop, "' only supports == and != operators")); return false, false; }
        } else {
            inm_fe_fail(str("expected comparison operator after string property '", prop, "'"));
            return false, false;
        }
        inm_fe_ws();
        let okr, rs, re = inm_fe_string_literal();
        if !okr { return false, false; }
        let same = sbytes(inm_fp_str[si]) == inm_fe_expr[rs..re];
        return true, if eq { same } else { !same };
    }
    let pi = inm_fp_find(prop, FPK_POINTER);
    if pi >= 0 {
        var eq = true;
        if inm_fe_pos < inm_fe_expr.len {
            if inm_fe_two('=', '=') { inm_fe_pos += 2; }
            else if inm_fe_two('!', '=') { eq = false; inm_fe_pos += 2; }
            else { inm_fe_fail(str("pointer property '", prop, "' only supports == and != operators")); return false, false; }
        } else {
            inm_fe_fail(str("expected comparison operator after pointer property '", prop, "'"));
            return false, false;
        }
        inm_fe_ws();
        st = inm_fe_pos;
        while inm_fe_pos < inm_fe_expr.len && inm_is_alpha(inm_fe_expr[inm_fe_pos]) { inm_fe_pos++; }
        if inm_fe_expr[st..inm_fe_pos] != "null" {
            inm_fe_fail(str("pointer comparisons only support 'null' as right-hand side, got '", inm_fe_expr[st..inm_fe_pos], "'"));
            return false, false;
        }
        let v = inm_fp_val[pi];
        if !is_constant(v) { return true, true; }
        let isn = is_null_value(v);
        return true, if eq { isn } else { !isn };
    }
    if inm_fp_find(prop, FPK_DYNAMIC) >= 0 { return true, true; }
    inm_fe_fail(str("expected enabled property name, got '", prop, "'"));
    return false, false;
}
