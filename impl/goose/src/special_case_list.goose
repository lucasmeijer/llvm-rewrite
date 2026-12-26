// special_case_list: port of llvm/lib/Support/SpecialCaseList.cpp and llvm/lib/Support/GlobPattern.cpp
// (SpecialCaseList::createOrDie / parse / addSection / inSection(Blame), Matcher (match with the v3-v4 dot-slash
// rules), GlobMatcher, GlobPattern::create / match, SubGlobPattern::create / match, parseBraceExpansions).
// GlobMatcher's RadixTrees are only a filter in front of GlobPattern::match: the result is the line of the
// highest-index matching glob, so every glob is matched here. The `#!special-case-list-v1` regex matcher
// (llvm::Regex) is only supported for patterns without regex metacharacters (after `*` -> `.*`); anything else
// fails loudly. SlashAgnostic is only set on Windows hosts, so it is always false.
// One list is live at a time (scl_create_or_die resets it); everything lives in flat tables of this file.
import std;
import os;
import ir;

struct SclGlob { prefix: i64, suffix: i64, pat: i32, subs_at: i32, nsubs: i32 }
struct SclSub { pat: i32, br_at: i32, nbr: i32 }
struct SclBr { next: i64, b0: u64, b1: u64, b2: u64, b3: u64 }
struct SclMatcher { use_globs: bool, rds: bool, wds: bool, warned: bool }
struct SclRule { matcher: i32, name: i32, line: i64, glob: i32 }
struct SclSec { name: i32, file: i64, matcher: i32 }
struct SclEnt { sec: i32, prefix: i32, cat: i32, matcher: i32 }

var scl_globs: SclGlob[>..<];
var scl_subs: SclSub[>..<];
var scl_brs: SclBr[>..<];
var scl_matchers: SclMatcher[>..<];
var scl_rules: SclRule[>..<];
var scl_secs: SclSec[>..<];
var scl_ents: SclEnt[>..<];
var scl_err: u8[>..];
var scl_tmp: i32[>..<];     // brace expansion scratch (interned sub-pattern strings)

fn scl_reset() {
    scl_globs.clear(); scl_subs.clear(); scl_brs.clear(); scl_matchers.clear(); scl_rules.clear();
    scl_secs.clear(); scl_ents.clear();
}

fn scl_set_err(a: const u8[:]) { scl_err.clear(); scl_err.append(a); }

fn scl_bv_get(b: SclBr, c: u8) -> bool {
    let w = (c as i64) >> 6;
    let x = if w == 0 { b.b0 } else if w == 1 { b.b1 } else if w == 2 { b.b2 } else { b.b3 };
    return ((x >> ((c as u64) & 63)) & 1) != 0;
}
fn scl_bv_set(b: SclBr&, c: u8) {
    let w = (c as i64) >> 6;
    let bit = (1 as u64) << ((c as u64) & 63);
    if w == 0 { b.b0 = b.b0 | bit; } else if w == 1 { b.b1 = b.b1 | bit; } else if w == 2 { b.b2 = b.b2 | bit; } else { b.b3 = b.b3 | bit; }
}

fn scl_find_char(s: const u8[:], c: u8, from: i64) -> i64 {
    var i = from;
    while i < s.len { if s[i] == c { return i; } i++; }
    return -1;
}
fn scl_find_first_of(s: const u8[:], chars: const u8[:]) -> i64 {
    for i in s.len { for c in chars { if s[i] == c { return i; } } }
    return -1;
}
fn scl_find_last_of(s: const u8[:], chars: const u8[:]) -> i64 {
    var i = s.len - 1;
    while i >= 0 { for c in chars { if s[i] == c { return i; } } i--; }
    return -1;
}

// expand(S, Original): the character ranges of a bracket expression; false on error (scl_err)
fn scl_expand(s0: const u8[:], original: const u8[:], b: SclBr&) -> bool {
    var s = s0;
    loop {
        if s.len < 3 { break; }
        let start = s[0];
        let end = s[2];
        if s[1] != '-' { scl_bv_set(b, start); s = s[1..]; continue; }
        if start > end { scl_set_err(str("invalid glob pattern: ", original)); return false; }
        var c = start as i64;
        while c <= end as i64 { scl_bv_set(b, c as u8); c++; }
        s = s[3..];
    }
    for c in s { scl_bv_set(b, c); }
    return true;
}

// parseBraceExpansions(S, MaxSubPatterns): the sub patterns go to scl_tmp
fn scl_parse_brace_expansions(s: const u8[:], max_sub: i64) -> bool {
    scl_tmp.clear();
    scl_tmp.push(intern(s));
    if scl_find_char(s, '{', 0) < 0 { return true; }
    // the brace expansions: start, length and a run of terms (interned)
    var bstart: i64[>..<] = [];
    var blen: i64[>..<] = [];
    var bterm_at: i64[>..<] = [];
    var bterm_n: i64[>..<] = [];
    var terms: i32[>..<] = [];
    var cur: i64 = -1;
    var term_begin: i64 = 0;
    var i: i64 = 0;
    while i < s.len {
        let c = s[i];
        if c == '[' {
            i = scl_find_char(s, ']', i + 2);
            if i < 0 { scl_set_err("invalid glob pattern, unmatched '['"); return false; }
        } else if c == '{' {
            if cur >= 0 { scl_set_err("nested brace expansions are not supported"); return false; }
            bstart.push(i); blen.push(0); bterm_at.push(terms.len); bterm_n.push(0);
            cur = bstart.len - 1;
            term_begin = i + 1;
        } else if c == ',' {
            if cur >= 0 { terms.push(intern(s[term_begin..i])); bterm_n[cur] = bterm_n[cur] + 1; term_begin = i + 1; }
        } else if c == '}' {
            if cur >= 0 {
                if bterm_n[cur] == 0 { scl_set_err("empty or singleton brace expansions are not supported"); return false; }
                terms.push(intern(s[term_begin..i]));
                bterm_n[cur] = bterm_n[cur] + 1;
                blen[cur] = i - bstart[cur] + 1;
                cur = -1;
            }
        } else if c == '\\' {
            i++;
            if i == s.len { scl_set_err("invalid glob pattern, stray '\\'"); return false; }
        }
        i++;
    }
    if cur >= 0 { scl_set_err("incomplete brace expansion"); return false; }
    var n: u64 = 1;
    for k in bstart.len {
        let t = bterm_n[k] as u64;
        if n > 0xFFFFFFFFFFFFFFFF / t { n = 0xFFFFFFFFFFFFFFFF; break; }
        n = n * t;
    }
    if n > max_sub as u64 { scl_set_err("too many brace expansions"); return false; }
    var k = bstart.len - 1;
    while k >= 0 {
        var orig: i32[>..<] = [];
        for x in scl_tmp { orig.push(x); }
        scl_tmp.clear();
        for t in bterm_n[k] {
            let term = terms[bterm_at[k] + t];
            for o in orig {
                // std::string(Orig).replace(Start, Length, Term)
                let os = sbytes(o);
                var r: u8[>..] = [];
                r.append(os[..bstart[k]]);
                r.append(sbytes(term));
                r.append(os[bstart[k] + blen[k]..]);
                scl_tmp.push(intern(r));
            }
        }
        k--;
    }
    return true;
}

// SubGlobPattern::create(S): appends to scl_subs / scl_brs
fn scl_sub_create(s: const u8[:]) -> bool {
    let br_at = scl_brs.len as i32;
    var i: i64 = 0;
    while i < s.len {
        if s[i] == '[' {
            i++;
            let j = scl_find_char(s, ']', i + 1);
            if j < 0 { scl_set_err("invalid glob pattern, unmatched '['"); return false; }
            var chars = s[i..j];
            let invert = s[i] == '^' || s[i] == '!';
            if invert { chars = chars[1..]; }
            var b = SclBr { next: j + 1, b0: 0, b1: 0, b2: 0, b3: 0 };
            if !scl_expand(chars, s, b) { return false; }
            if invert { b.b0 = ~b.b0; b.b1 = ~b.b1; b.b2 = ~b.b2; b.b3 = ~b.b3; }
            scl_brs.push(b);
            i = j;
        } else if s[i] == '\\' {
            i++;
            if i == s.len { scl_set_err("invalid glob pattern, stray '\\'"); return false; }
        }
        i++;
    }
    scl_subs.push(SclSub { pat: intern(s), br_at: br_at, nbr: (scl_brs.len as i32) - br_at });
    return true;
}

// GlobPattern::create(S, MaxSubPatterns): the index of the new glob, -1 on error (scl_err)
fn scl_glob_create(s0: const u8[:], max_sub: i64) -> i32 {
    let gi = scl_globs.len as i32;
    let pre = scl_find_first_of(s0, "?*[{\\");
    if pre < 0 {
        scl_globs.push(SclGlob { prefix: s0.len, suffix: 0, pat: intern(s0), subs_at: scl_subs.len as i32, nsubs: 0 });
        return gi;
    }
    var s = s0[pre..];
    var ss = scl_find_last_of(s, "?*[]{}\\");
    if s[ss] == '\\' { ss++; }
    if ss < s.len { ss++; }
    let suffix = s.len - ss;
    s = s[..ss];
    if !scl_parse_brace_expansions(s, max_sub) { return -1; }
    var subs: i32[>..<] = [];
    for x in scl_tmp { subs.push(x); }
    let subs_at = scl_subs.len as i32;
    for sp in subs { if !scl_sub_create(sbytes(sp)) { return -1; } }
    scl_globs.push(SclGlob { prefix: pre, suffix: suffix, pat: intern(s0), subs_at: subs_at, nsubs: (scl_subs.len as i32) - subs_at });
    return gi;
}

// SubGlobPattern::match
fn scl_sub_match(g: SclSub, q: const u8[:]) -> bool {
    let pat = sbytes(g.pat);
    var p: i64 = 0;
    var seg: i64 = -1;
    var s: i64 = 0;
    var saved_s: i64 = 0;
    var b: i64 = 0;
    var saved_b: i64 = 0;
    while s != q.len {
        if p == pat.len {
        } else if pat[p] == '*' {
            p++;
            seg = p;
            saved_s = s;
            saved_b = b;
            continue;
        } else if pat[p] == '[' {
            let br = scl_brs[(g.br_at as i64) + b];
            if scl_bv_get(br, q[s]) {
                p = br.next;
                b++;
                s++;
                continue;
            }
        } else if pat[p] == '\\' {
            p++;
            if pat[p] == q[s] { p++; s++; continue; }
        } else if pat[p] == q[s] || pat[p] == '?' {
            p++;
            s++;
            continue;
        }
        if seg < 0 { return false; }
        p = seg;
        saved_s++;
        s = saved_s;
        b = saved_b;
    }
    while p < pat.len { if pat[p] != '*' { return false; } p++; }
    return true;
}

// GlobPattern::match
fn scl_glob_match(gi: i32, q0: const u8[:]) -> bool {
    let g = scl_globs[gi];
    let pat = sbytes(g.pat);
    let pre = pat[..g.prefix];
    if !starts_with(q0, pre) { return false; }
    var q = q0[pre.len..];
    let suf = pat[pat.len - g.suffix..];
    if !(suf.len <= q.len && q[q.len - suf.len..] == suf) { return false; }
    q = q[..q.len - suf.len];
    if g.nsubs == 0 && q.len == 0 { return true; }
    for k in g.nsubs {
        if scl_sub_match(scl_subs[(g.subs_at as i64) + k], q) { return true; }
    }
    return false;
}

fn scl_new_matcher(use_globs: bool, rds: bool, wds: bool) -> i32 {
    scl_matchers.push(SclMatcher { use_globs: use_globs, rds: rds, wds: wds, warned: false });
    return (scl_matchers.len - 1) as i32;
}

// Matcher::insert (GlobMatcher::insert / RegexMatcher::insert): false on error (scl_err)
fn scl_matcher_insert(m: i32, pattern: const u8[:], line: i64) -> bool {
    var gi: i32 = -1;
    if scl_matchers[m].use_globs {
        if pattern.len == 0 { scl_set_err("Supplied glob was blank"); return false; }
        gi = scl_glob_create(pattern, 1024);
        if gi < 0 { return false; }
    } else {
        if pattern.len == 0 { scl_set_err("Supplied regex was blank"); return false; }
        for c in pattern {
            if c == '.' || c == '^' || c == '$' || c == '|' || c == '(' || c == ')' || c == '[' || c == ']' ||
               c == '{' || c == '}' || c == '+' || c == '?' || c == '\\' {
                fatal(str("opt: special case list: the regex '", pattern, "' (a #!special-case-list-v1 file) needs llvm::Regex, which is not supported by the Goose opt"));
            }
        }
    }
    scl_rules.push(SclRule { matcher: m, name: intern(pattern), line: line, glob: gi });
    return true;
}

// a literal regex where `*` became `.*`, anchored: `*` matches any string
fn scl_literal_star_match(pat: i32, q: const u8[:]) -> bool {
    return scl_sub_match(SclSub { pat: pat, br_at: 0, nbr: 0 }, q);
}

// Matcher::matchInternal: the line of the last (highest-index) matching rule, 0 = none
fn scl_match_internal(m: i32, q: const u8[:]) -> i64 {
    let globs = scl_matchers[m].use_globs;
    var k = scl_rules.len - 1;
    while k >= 0 {
        let r = scl_rules[k];
        if r.matcher == m {
            if globs { if scl_glob_match(r.glob, q) { return r.line; } }
            else if scl_literal_star_match(r.name, q) { return r.line; }
        }
        k--;
    }
    return 0;
}

// sys::path::remove_leading_dotslash (posix)
fn scl_remove_leading_dotslash(p0: const u8[:]) -> const u8[:] {
    var p = p0;
    while p.len > 2 && p[0] == '.' && p[1] == '/' {
        p = p[2..];
        while p.len > 0 && p[0] == '/' { p = p[1..]; }
    }
    return p;
}

// Matcher::match
fn scl_matcher_match(m: i32, q: const u8[:]) -> i64 {
    let mo = scl_matchers[m];
    if !mo.rds { return scl_match_internal(m, q); }
    if !mo.wds { return scl_match_internal(m, scl_remove_leading_dotslash(q)); }
    let fixed = scl_remove_leading_dotslash(q);
    let fm = scl_match_internal(m, fixed);
    if fixed.len == q.len { return fm; }
    let om = scl_match_internal(m, q);
    if om > fm {
        if !scl_matchers[m].warned {
            scl_matchers[m].warned = true;
            var rule: i32 = -1;
            for r in scl_rules { if r.matcher == m && r.line == om && rule < 0 { rule = r.name; } }
            write_stderr(str("warning: Deprecated behaviour: pattern '", sbytes(rule), "' matches '", q, "', update it to match '", fixed, "' instead (further warnings suppressed).\n"));
        }
        return om;
    }
    return fm;
}

// SpecialCaseList::addSection
fn scl_add_section(s: const u8[:], file: i64, line: i64, use_globs: bool) -> bool {
    let m = scl_new_matcher(use_globs, false, false);
    scl_secs.push(SclSec { name: intern(s), file: file, matcher: m });
    if !scl_matcher_insert(m, s, line) {
        var e: u8[>..] = [];
        e.append(scl_err);
        scl_set_err(str("malformed section at line ", line, ": '", s, "': ", e));
        return false;
    }
    return true;
}

fn scl_is_space(c: u8) -> bool { c == ' ' || c == '\t' || c == '\n' || c == 11 || c == 12 || c == '\r' }

// SpecialCaseList::parse(FileIdx, MB, Error)
fn scl_parse(file: i64, buf: const u8[:]) -> bool {
    var version: u64 = 2;
    let hdr = "#!special-case-list-v";
    if starts_with(buf, hdr) {
        // consumeUnsignedInteger(Header, 10, Version): leaves Version alone without digits
        var k = hdr.len;
        if k < buf.len && buf[k] >= '0' && buf[k] <= '9' {
            var v: u64 = 0;
            while k < buf.len && buf[k] >= '0' && buf[k] <= '9' { v = v * 10 + (buf[k] - '0') as u64; k++; }
            version = v;
        }
    }
    let use_globs = version >= 2;
    let rds = version >= 3;
    let wds = version >= 4 && !(version >= 5);
    if !scl_add_section("*", file, 1, true) { return false; }
    var cur = (scl_secs.len - 1) as i32;
    var line_no: i64 = 0;
    var pos: i64 = 0;
    while pos < buf.len {
        var e = pos;
        while e < buf.len && buf[e] != '\n' { e++; }
        var raw = buf[pos..e];
        pos = e + 1;
        line_no++;
        if raw.len > 0 && raw[raw.len - 1] == '\r' { raw = raw[..raw.len - 1]; }
        if raw.len == 0 { continue; }
        if raw[0] == '#' { continue; }
        var a: i64 = 0;
        var z = raw.len;
        while a < z && scl_is_space(raw[a]) { a++; }
        while z > a && scl_is_space(raw[z - 1]) { z--; }
        let line = raw[a..z];
        if line.len == 0 { continue; }
        if line[0] == '[' {
            if line[line.len - 1] != ']' { scl_set_err(str("malformed section header on line ", line_no, ": ", line)); return false; }
            let inner = if line.len >= 2 { line[1..line.len - 1] } else { line[1..] };
            if !scl_add_section(inner, file, line_no, use_globs) { return false; }
            cur = (scl_secs.len - 1) as i32;
            continue;
        }
        let colon = scl_find_char(line, ':', 0);
        var prefix = line;
        var postfix = line[line.len..];
        if colon >= 0 { prefix = line[..colon]; postfix = line[colon + 1..]; }
        if postfix.len == 0 { scl_set_err(str("malformed line ", line_no, ": '", line, "'")); return false; }
        let is_path = prefix == "src" || prefix == "!src" || prefix == "mainfile" || prefix == "source";
        let eq = scl_find_char(postfix, '=', 0);
        var pattern = postfix;
        var category = postfix[postfix.len..];
        if eq >= 0 { pattern = postfix[..eq]; category = postfix[eq + 1..]; }
        let pi = intern(prefix);
        let ci = intern(category);
        var m: i32 = -1;
        for en in scl_ents { if en.sec == cur && en.prefix == pi && en.cat == ci { m = en.matcher; } }
        if m < 0 {
            m = scl_new_matcher(use_globs, is_path && rds, is_path && wds);
            scl_ents.push(SclEnt { sec: cur, prefix: pi, cat: ci, matcher: m });
        }
        if !scl_matcher_insert(m, pattern, line_no) {
            var er: u8[>..] = [];
            er.append(scl_err);
            scl_set_err(str("malformed ", if use_globs { "glob" } else { "regex" }, " in line ", line_no, ": '", pattern, "': ", er));
            return false;
        }
    }
    return true;
}

// SpecialCaseList::createOrDie(Paths, RealFileSystem): report_fatal_error on any error
fn scl_create_or_die(paths: const i32[:]) {
    scl_reset();
    for p, i in paths {
        let path = sbytes(p);
        var text: u8[>..] = [];
        if !read_file(path, text) { fatal(str("LLVM ERROR: can't open file '", path, "': No such file or directory")); }
        if !scl_parse(i as i64, text) {
            var e: u8[>..] = [];
            e.append(scl_err);
            fatal(str("LLVM ERROR: error parsing file '", path, "': ", e));
        }
    }
}

// SpecialCaseList::inSection(Section, Prefix, Query, Category)
fn scl_in_section(section: const u8[:], prefix: const u8[:], query: const u8[:], category: const u8[:]) -> bool {
    let pi = intern(prefix);
    let ci = intern(category);
    var k = scl_secs.len - 1;
    while k >= 0 {
        let sec = scl_secs[k];
        if scl_matcher_match(sec.matcher, section) != 0 {
            for en in scl_ents {
                if en.sec == k as i32 && en.prefix == pi && en.cat == ci {
                    if scl_matcher_match(en.matcher, query) != 0 { return true; }
                }
            }
        }
        k--;
    }
    return false;
}
