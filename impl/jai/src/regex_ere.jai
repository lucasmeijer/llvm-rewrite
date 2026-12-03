// llvm::Regex (llvm/lib/Support/Regex.cpp over llvm/lib/Support/regcomp.c / regexec.c): POSIX extended regular
// expressions, `match` = "does the pattern match anywhere in the string" (no anchoring unless ^/$). Only a boolean
// match is needed (the -pass-remarks* filters), so POSIX's leftmost-longest rule does not matter and a backtracking
// matcher over a small node table is enough. Supported: literals, `.`, `[...]` (ranges, negation, [:class:]),
// `^`, `$`, groups, `|`, `*`, `+`, `?`, `{m}`, `{m,}`, `{m,n}`, `\` escapes of a single character. Anything else
// (back-references, collating elements) fails loudly.

Re_Op :: enum u8 { CHAR; ANY; SET; BOL; EOL; GROUP; ALT; }
Re_Node :: struct {
    op: Re_Op;
    c: u8;
    set: [256] bool;
    min: s32 = 1;
    max: s32 = 1;          // -1: unbounded
    kids: [..] s32;        // GROUP: the sequence; ALT: the alternatives (each a GROUP)
}
Regex :: struct { nodes: [..] Re_Node; root: s32 = -1; }

Re_Parser :: struct { s: string; i: s64; re: *Regex; }


re_compile :: (pattern: string, what: string) -> Regex {
    re: Regex;
    p: Re_Parser; p.s = pattern; p.re = *re;
    re.root = re_parse_alt(*p, what);
    if p.i != p.s.count fatal("%: invalid regular expression '%' (unmatched ')')", what, pattern);
    return re;
}
re_new :: (re: *Regex, op: Re_Op) -> s32 {
    n: Re_Node; n.op = op;
    array_add(*re.nodes, n);
    return cast(s32) (re.nodes.count - 1);
}
re_parse_alt :: (p: *Re_Parser, what: string) -> s32 {
    alt := re_new(p.re, .ALT);
    while true {
        seq := re_parse_seq(p, what);
        array_add(*p.re.nodes[alt].kids, seq);
        if p.i < p.s.count && p.s[p.i] == #char "|" { p.i += 1; continue; }
        break;
    }
    return alt;
}
re_parse_seq :: (p: *Re_Parser, what: string) -> s32 {
    seq := re_new(p.re, .GROUP);
    while p.i < p.s.count {
        c := p.s[p.i];
        if c == #char "|" || c == #char ")" break;
        atom: s32 = -1;
        if c == #char "(" {
            p.i += 1;
            inner := re_parse_alt(p, what);
            if p.i >= p.s.count || p.s[p.i] != #char ")" fatal("%: invalid regular expression '%' (unmatched '(')", what, p.s);
            p.i += 1;
            atom = re_new(p.re, .GROUP);
            array_add(*p.re.nodes[atom].kids, inner);
        } else if c == #char "." { p.i += 1; atom = re_new(p.re, .ANY); }
        else if c == #char "^" { p.i += 1; atom = re_new(p.re, .BOL); }
        else if c == #char "$" { p.i += 1; atom = re_new(p.re, .EOL); }
        else if c == #char "[" { atom = re_parse_set(p, what); }
        else if c == #char "\\" {
            if p.i + 1 >= p.s.count fatal("%: invalid regular expression '%' (trailing backslash)", what, p.s);
            e := p.s[p.i + 1];
            if e >= #char "1" && e <= #char "9" fatal("%: back-references in regular expressions are not supported ('%')", what, p.s);
            p.i += 2;
            atom = re_new(p.re, .CHAR); p.re.nodes[atom].c = e;
        } else if c == #char "*" || c == #char "+" || c == #char "?" {
            fatal("%: invalid regular expression '%' (repetition-operator operand invalid)", what, p.s);
        } else { p.i += 1; atom = re_new(p.re, .CHAR); p.re.nodes[atom].c = c; }
        // quantifiers
        while p.i < p.s.count {
            q := p.s[p.i];
            n := *p.re.nodes[atom];
            if q == #char "*" { p.i += 1; n.min = 0; n.max = -1; }
            else if q == #char "+" { p.i += 1; n.max = -1; }
            else if q == #char "?" { p.i += 1; n.min = 0; }
            else if q == #char "{" && p.i + 1 < p.s.count && p.s[p.i + 1] >= #char "0" && p.s[p.i + 1] <= #char "9" {
                p.i += 1;
                read_int :: (p: *Re_Parser) -> s32 { v: s32 = 0; while p.i < p.s.count && p.s[p.i] >= #char "0" && p.s[p.i] <= #char "9" { v = v * 10 + cast(s32) (p.s[p.i] - #char "0"); p.i += 1; } return v; }
                lo := read_int(p);
                hi := lo;
                if p.i < p.s.count && p.s[p.i] == #char "," {
                    p.i += 1;
                    if p.i < p.s.count && p.s[p.i] == #char "}" hi = -1; else hi = read_int(p);
                }
                if p.i >= p.s.count || p.s[p.i] != #char "}" fatal("%: invalid regular expression '%' (braces not balanced)", what, p.s);
                p.i += 1;
                // nested quantifiers: wrap the atom
                if n.min != 1 || n.max != 1 { g := re_new(p.re, .GROUP); array_add(*p.re.nodes[g].kids, atom); atom = g; n = *p.re.nodes[atom]; }
                n.min = lo; n.max = hi;
                continue;
            } else break;
        }
        array_add(*p.re.nodes[seq].kids, atom);
    }
    return seq;
}
re_parse_set :: (p: *Re_Parser, what: string) -> s32 {
    atom := re_new(p.re, .SET);
    set: [256] bool;
    p.i += 1;
    neg := false;
    if p.i < p.s.count && p.s[p.i] == #char "^" { neg = true; p.i += 1; }
    first := true;
    while true {
        if p.i >= p.s.count fatal("%: invalid regular expression '%' (brackets not balanced)", what, p.s);
        c := p.s[p.i];
        if c == #char "]" && !first { p.i += 1; break; }
        first = false;
        if c == #char "[" && p.i + 1 < p.s.count && p.s[p.i + 1] == #char ":" {
            e := find_index_from_left(slice(p.s, p.i + 2, p.s.count - p.i - 2), ":]");
            if e < 0 fatal("%: invalid regular expression '%' (invalid character class)", what, p.s);
            name := slice(p.s, p.i + 2, e);
            p.i += 2 + e + 2;
            for k: 0..255 {
                ch := cast(u8) k;
                inc := false;
                if name == {
                    case "alpha"; inc = (ch >= #char "a" && ch <= #char "z") || (ch >= #char "A" && ch <= #char "Z");
                    case "digit"; inc = ch >= #char "0" && ch <= #char "9";
                    case "alnum"; inc = (ch >= #char "a" && ch <= #char "z") || (ch >= #char "A" && ch <= #char "Z") || (ch >= #char "0" && ch <= #char "9");
                    case "upper"; inc = ch >= #char "A" && ch <= #char "Z";
                    case "lower"; inc = ch >= #char "a" && ch <= #char "z";
                    case "space"; inc = ch == #char " " || (ch >= 9 && ch <= 13);
                    case "punct"; inc = ch > 32 && ch < 127 && !((ch >= #char "a" && ch <= #char "z") || (ch >= #char "A" && ch <= #char "Z") || (ch >= #char "0" && ch <= #char "9"));
                    case "xdigit"; inc = (ch >= #char "0" && ch <= #char "9") || (ch >= #char "a" && ch <= #char "f") || (ch >= #char "A" && ch <= #char "F");
                    case; fatal("%: character class [:%:] in a regular expression is not supported", what, name);
                }
                if inc set[k] = true;
            }
            continue;
        }
        if c == #char "[" && p.i + 1 < p.s.count && (p.s[p.i + 1] == #char "." || p.s[p.i + 1] == #char "=")
            fatal("%: collating elements in regular expressions are not supported ('%')", what, p.s);
        lo := c;
        p.i += 1;
        if p.i + 1 < p.s.count && p.s[p.i] == #char "-" && p.s[p.i + 1] != #char "]" {
            hi := p.s[p.i + 1];
            p.i += 2;
            if hi < lo fatal("%: invalid regular expression '%' (invalid character range)", what, p.s);
            for k: lo..hi set[k] = true;
        } else set[lo] = true;
    }
    if neg { for k: 0..255 set[k] = !set[k]; }
    p.re.nodes[atom].set = set;
    return atom;
}

// Regex::match: anywhere in `s` (the set of end positions reachable from each start; only a boolean is needed)
re_match :: (re: *Regex, s: string) -> bool {
    for start: 0..s.count {
        ends: [..] s64; ends.allocator = temp;
        re_all_ends(re, re.root, s, start, *ends);
        if ends.count return true;
    }
    return false;
}
// every end position of a match of node n starting at pos (n is an ALT or GROUP sequence)
re_all_ends :: (re: *Regex, n: s32, s: string, pos: s64, out: *[..] s64) {
    node := *re.nodes[n];
    if node.op == .ALT { for node.kids re_all_ends(re, it, s, pos, out); return; }
    // a sequence: walk items, collecting reachable positions
    cur: [..] s64; cur.allocator = temp;
    array_add(*cur, pos);
    for item: node.kids {
        nxt: [..] s64; nxt.allocator = temp;
        for p: cur re_item_ends(re, item, s, p, *nxt);
        cur = nxt;
        if cur.count == 0 return;
    }
    for p: cur { dup := false; for out.* if it == p dup = true; if !dup array_add(out, p); }
}
// ends of an item with its quantifier
re_item_ends :: (re: *Regex, it: s32, s: string, pos: s64, out: *[..] s64) {
    node := *re.nodes[it];
    add :: (out: *[..] s64, p: s64) { for out.* if it == p return; array_add(out, p); }
    frontier: [..] s64; frontier.allocator = temp;
    array_add(*frontier, pos);
    reps: s32 = 0;
    if node.min == 0 add(out, pos);
    seen: [..] s64; seen.allocator = temp;
    while frontier.count && (node.max < 0 || reps < node.max) {
        nxt: [..] s64; nxt.allocator = temp;
        for p: frontier {
            single: [..] s64; single.allocator = temp;
            re_single_ends(re, it, s, p, *single);
            for e: single {
                if e == p && reps + 1 > node.min continue;   // no progress
                dup := false; for nxt if it == e dup = true;
                if !dup array_add(*nxt, e);
            }
        }
        reps += 1;
        if reps >= node.min for nxt add(out, it);
        if node.max < 0 {
            // stop when no new positions appear
            fresh: [..] s64; fresh.allocator = temp;
            for e: nxt { old := false; for seen if it == e old = true; if !old { array_add(*fresh, e); array_add(*seen, e); } }
            nxt = fresh;
        }
        frontier = nxt;
    }
}
re_single_ends :: (re: *Regex, it: s32, s: string, pos: s64, out: *[..] s64) {
    node := *re.nodes[it];
    if node.op == .CHAR { if pos < s.count && s[pos] == node.c array_add(out, pos + 1); return; }
    if node.op == .ANY { if pos < s.count && s[pos] != #char "\n" array_add(out, pos + 1); return; }
    if node.op == .SET { if pos < s.count && node.set[s[pos]] array_add(out, pos + 1); return; }
    if node.op == .BOL { if pos == 0 array_add(out, pos); return; }
    if node.op == .EOL { if pos == s.count array_add(out, pos); return; }
    if node.op == .GROUP { re_all_ends(re, node.kids[0], s, pos, out); return; }
}
