// llvm::Regex (llvm/lib/Support/Regex.cpp) on Henry Spencer's regex library (llvm/lib/Support/regcomp.c,
// regengine.inc, regerror.c), POSIX extended syntax (Regex(Str) = REG_EXTENDED, no REG_ICASE / REG_NEWLINE).
// The parser is a port of regcomp.c's p_ere / p_ere_exp / p_bracket / p_b_term / p_b_cclass / p_b_coll_elem /
// p_count, with the same error codes in the same order (the first error wins and stops the parse; regerror's
// messages). Instead of Spencer's strip program and backtracking engine, the parse builds a small AST that is
// compiled to a Thompson NFA and simulated; Regex::match only asks whether some substring matches, which is the same
// for both engines. Not supported (fail loudly when used): back-references (\1-\9, \g{n}) and the [[:<:]] /
// [[:>:]] word boundaries.

REG_OK :: 0; REG_NOMATCH :: 1; REG_BADPAT :: 2; REG_ECOLLATE :: 3; REG_ECTYPE :: 4; REG_EESCAPE :: 5;
REG_ESUBREG :: 6; REG_EBRACK :: 7; REG_EPAREN :: 8; REG_EBRACE :: 9; REG_BADBR :: 10; REG_ERANGE :: 11;
REG_ESPACE :: 12; REG_BADRPT :: 13; REG_EMPTY :: 14; REG_ASSERT :: 15; REG_INVARG :: 16;

// regerror's table
rx_error_message :: (e: s32) -> string {
    if e == {
        case REG_NOMATCH; return "llvm_regexec() failed to match";
        case REG_BADPAT; return "invalid regular expression";
        case REG_ECOLLATE; return "invalid collating element";
        case REG_ECTYPE; return "invalid character class";
        case REG_EESCAPE; return "trailing backslash (\\)";
        case REG_ESUBREG; return "invalid backreference number";
        case REG_EBRACK; return "brackets ([ ]) not balanced";
        case REG_EPAREN; return "parentheses not balanced";
        case REG_EBRACE; return "braces not balanced";
        case REG_BADBR; return "invalid repetition count(s)";
        case REG_ERANGE; return "invalid character range";
        case REG_ESPACE; return "out of memory";
        case REG_BADRPT; return "repetition-operator operand invalid";
        case REG_EMPTY; return "empty (sub)expression";
        case REG_ASSERT; return "\"can't happen\" -- you found a bug";
        case REG_INVARG; return "invalid argument to regex routine";
    }
    return tprint("unknown regexp error 0x%", formatInt(e, base = 16));
}

RX_DUPMAX :: 255;
RX_INFINITY :: RX_DUPMAX + 1;
RX_NPAREN :: 10;

Rx_Node_Kind :: enum u8 { CHAR; ANY; SET; BOL; EOL; CAT; ALT; REPEAT; EMPTY_GROUP; }
Rx_Node :: struct {
    kind: Rx_Node_Kind;
    c: u8;
    set: s32;          // SET: index into Rx.sets
    kids: [..] s32;    // CAT / ALT: children; REPEAT: kids[0]
    min, max: s32;     // REPEAT (max = RX_INFINITY: unbounded)
}

Rx_State_Kind :: enum u8 { CHAR; ANY; SET; SPLIT; EPS; BOL; EOL; MATCH; }
Rx_State :: struct { kind: Rx_State_Kind; c: u8; set: s32; out1: s32 = -1; out2: s32 = -1; }

// A compiled regex (llvm::Regex): error = 0 when valid
Rx :: struct {
    error: s32;
    nodes: [..] Rx_Node;
    sets: [..] [256] bool;
    states: [..] Rx_State;
    start: s32 = -1;
    // parser state
    pat: string;
    pos: s64;
    end: s64;
    nsub: s32;
    pend: [RX_NPAREN] bool;
}

rx_compile :: (pattern: string) -> Rx {
    rx: Rx;
    rx.nodes.allocator = temp; rx.sets.allocator = temp; rx.states.allocator = temp;
    rx.pat = pattern; rx.pos = 0; rx.end = pattern.count;
    root := rx_p_ere(*rx, -1);
    if rx.error return rx;
    // Thompson construction
    m := rx_new_state(*rx, .MATCH);
    rx.start = rx_build(*rx, root, m);
    return rx;
}

rx_is_valid :: (rx: *Rx) -> bool { return rx.error == 0; }

// ---------------------------------------------------------------- parser (regcomp.c)

rx_more :: (p: *Rx) -> bool { return p.end - p.pos > 0; }
rx_more2 :: (p: *Rx) -> bool { return p.end - p.pos > 1; }
rx_peek :: (p: *Rx) -> u8 { return ifx p.pos < p.pat.count then p.pat[p.pos] else 0; }
rx_peek2 :: (p: *Rx) -> u8 { return ifx p.pos + 1 < p.pat.count then p.pat[p.pos + 1] else 0; }
rx_see :: (p: *Rx, c: u8) -> bool { return rx_more(p) && rx_peek(p) == c; }
rx_seetwo :: (p: *Rx, a: u8, b: u8) -> bool { return rx_more2(p) && rx_peek(p) == a && rx_peek2(p) == b; }
rx_eat :: (p: *Rx, c: u8) -> bool { if rx_see(p, c) { p.pos += 1; return true; } return false; }
rx_eattwo :: (p: *Rx, a: u8, b: u8) -> bool { if rx_seetwo(p, a, b) { p.pos += 2; return true; } return false; }
rx_getnext :: (p: *Rx) -> u8 { c := rx_peek(p); p.pos += 1; return c; }
// seterr: keep the earliest error, bring the parse to a halt
rx_seterr :: (p: *Rx, e: s32) { if p.error == 0 p.error = e; p.pos = 0; p.end = 0; p.pat = ""; }
rx_require :: (p: *Rx, cond: bool, e: s32) { if !cond rx_seterr(p, e); }
rx_musteat :: (p: *Rx, c: u8, e: s32) { rx_require(p, rx_more(p) && rx_getnext(p) == c, e); }
rx_isdigit :: (c: u8) -> bool { return c >= #char "0" && c <= #char "9"; }
rx_isalpha :: (c: u8) -> bool { return (c >= #char "a" && c <= #char "z") || (c >= #char "A" && c <= #char "Z"); }

rx_node :: (p: *Rx, kind: Rx_Node_Kind) -> s32 {
    n: Rx_Node; n.kind = kind; n.kids.allocator = temp;
    array_add(*p.nodes, n);
    return cast(s32) p.nodes.count - 1;
}
rx_char_node :: (p: *Rx, c: u8) -> s32 { n := rx_node(p, .CHAR); p.nodes[n].c = c; return n; }

// p_ere: alternation of concatenations; -1 = nothing emitted (only possible with an error)
rx_p_ere :: (p: *Rx, stop: s32) -> s32 {
    alts: [..] s32; alts.allocator = temp;
    while true {
        cat := rx_node(p, .CAT);
        emitted := false;
        while rx_more(p) && rx_peek(p) != #char "|" && cast(s32) rx_peek(p) != stop {
            e, any := rx_p_ere_exp(p);
            if any emitted = true;
            if e >= 0 array_add(*p.nodes[cat].kids, e);
            if p.error return -1;
        }
        rx_require(p, emitted, REG_EMPTY);   // require nonempty
        if p.error return -1;
        array_add(*alts, cat);
        if !rx_eat(p, #char "|") break;
    }
    if alts.count == 1 return alts[0];
    a := rx_node(p, .ALT);
    for alts array_add(*p.nodes[a].kids, it);
    return a;
}

// p_ere_exp: one atom and its repetitions. (node or -1, whether the strip got anything: `x{0}` drops its operand)
rx_p_ere_exp :: (p: *Rx) -> s32, bool {
    c := rx_getnext(p);
    atom: s32 = -1;
    wascaret := false;
    if c == {
      case #char "(";
        rx_require(p, rx_more(p), REG_EPAREN);
        if p.error return -1, false;
        p.nsub += 1;
        subno := p.nsub;
        inner: s32 = -1;
        if !rx_see(p, #char ")") inner = rx_p_ere(p, #char ")");
        if p.error return -1, false;
        if subno < RX_NPAREN p.pend[subno] = true;
        rx_musteat(p, #char ")", REG_EPAREN);
        if p.error return -1, false;
        atom = ifx inner >= 0 then inner else rx_node(p, .EMPTY_GROUP);
      case #char ")";   // an unmatched ) (POSIX_MISTAKE is not defined)
        rx_seterr(p, REG_EPAREN); return -1, false;
      case #char "^";
        atom = rx_node(p, .BOL); wascaret = true;
      case #char "$";
        atom = rx_node(p, .EOL);
      case #char "|";
        rx_seterr(p, REG_EMPTY); return -1, false;
      case #char "*"; #through;
      case #char "+"; #through;
      case #char "?";
        rx_seterr(p, REG_BADRPT); return -1, false;
      case #char ".";
        atom = rx_node(p, .ANY);
      case #char "[";
        atom = rx_p_bracket(p);
        if p.error return -1, false;
      case #char "\\";
        rx_require(p, rx_more(p), REG_EESCAPE);
        if p.error return -1, false;
        c = rx_getnext(p);
        backref := -1;
        if c >= #char "1" && c <= #char "9" backref = c - #char "0";
        else if c == #char "g" {
            rx_musteat(p, #char "{", REG_BADRPT);
            if p.error return -1, false;
            backref = 0;
            while rx_more(p) && rx_isdigit(rx_peek(p)) backref = backref * 10 + rx_getnext(p) - #char "0";
            rx_musteat(p, #char "}", REG_BADRPT);
            if p.error return -1, false;
        } else {
            atom = rx_char_node(p, c);
        }
        if backref >= 0 {
            if backref >= RX_NPAREN || !p.pend[backref] { rx_seterr(p, REG_ESUBREG); return -1, false; }
            fatal("llvm::Regex: back-references (\\%) are not supported", backref);
        }
      case #char "{";   // okay as ordinary except if digit follows
        rx_require(p, !rx_more(p) || !rx_isdigit(rx_peek(p)), REG_BADRPT);
        if p.error return -1, false;
        atom = rx_char_node(p, c);
      case;
        atom = rx_char_node(p, c);
    }
    if !rx_more(p) return atom, true;
    c = rx_peek(p);
    if !(c == #char "*" || c == #char "+" || c == #char "?" || (c == #char "{" && rx_more2(p) && rx_isdigit(rx_peek2(p))))
        return atom, true;
    p.pos += 1;
    rx_require(p, !wascaret, REG_BADRPT);
    if p.error return -1, false;
    rep := rx_node(p, .REPEAT);
    array_add(*p.nodes[rep].kids, atom);
    if c == {
      case #char "*"; p.nodes[rep].min = 0; p.nodes[rep].max = RX_INFINITY;
      case #char "+"; p.nodes[rep].min = 1; p.nodes[rep].max = RX_INFINITY;
      case #char "?"; p.nodes[rep].min = 0; p.nodes[rep].max = 1;
      case #char "{";
        count := rx_p_count(p);
        if p.error return -1, false;
        count2: s32;
        if rx_eat(p, #char ",") {
            if rx_isdigit(rx_peek(p)) {
                count2 = rx_p_count(p);
                if p.error return -1, false;
                rx_require(p, count <= count2, REG_BADBR);
                if p.error return -1, false;
            } else count2 = RX_INFINITY;
        } else count2 = count;
        p.nodes[rep].min = count; p.nodes[rep].max = count2;
        if !rx_eat(p, #char "}") {   // error heuristics
            while rx_more(p) && rx_peek(p) != #char "}" p.pos += 1;
            rx_require(p, rx_more(p), REG_EBRACE);
            rx_seterr(p, REG_BADBR);
            return -1, false;
        }
        if count == 0 && count2 == 0 {   // repeat(): REP(0, 0) drops the operand
            atom = -1;
            if !rx_more(p) return -1, false;
            c = rx_peek(p);
            if !(c == #char "*" || c == #char "+" || c == #char "?" || (c == #char "{" && rx_more2(p) && rx_isdigit(rx_peek2(p))))
                return -1, false;
            rx_seterr(p, REG_BADRPT);
            return -1, false;
        }
    }
    if !rx_more(p) return rep, true;
    c = rx_peek(p);
    if !(c == #char "*" || c == #char "+" || c == #char "?" || (c == #char "{" && rx_more2(p) && rx_isdigit(rx_peek2(p))))
        return rep, true;
    rx_seterr(p, REG_BADRPT);
    return -1, false;
}

// p_count
rx_p_count :: (p: *Rx) -> s32 {
    count: s32 = 0; ndigits := 0;
    while rx_more(p) && rx_isdigit(rx_peek(p)) && count <= RX_DUPMAX {
        count = count * 10 + (rx_getnext(p) - #char "0");
        ndigits += 1;
    }
    rx_require(p, ndigits > 0 && count <= RX_DUPMAX, REG_BADBR);
    return count;
}

RX_CCLASSES :: struct { name: string; chars: string; }.[
    .{"alnum", "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"},
    .{"alpha", "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"},
    .{"blank", " \t"},
    .{"cntrl", "\x07\x08\t\n\x0b\x0c\r\x01\x02\x03\x04\x05\x06\x0e\x0f\x10\x11\x12\x13\x14\x15\x16\x17\x18\x19\x1a\x1b\x1c\x1d\x1e\x1f\x7f"},
    .{"digit", "0123456789"},
    .{"graph", "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~"},
    .{"lower", "abcdefghijklmnopqrstuvwxyz"},
    .{"print", "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ "},
    .{"punct", "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~"},
    .{"space", "\t\n\x0b\x0c\r "},
    .{"upper", "ABCDEFGHIJKLMNOPQRSTUVWXYZ"},
    .{"xdigit", "0123456789ABCDEFabcdef"},
];

RX_CNAMES :: struct { name: string; code: u8; }.[
    .{"NUL", 0}, .{"SOH", 1}, .{"STX", 2}, .{"ETX", 3}, .{"EOT", 4}, .{"ENQ", 5}, .{"ACK", 6}, .{"BEL", 7}, .{"alert", 7}, .{"BS", 8}, .{"backspace", 8}, .{"HT", 9}, .{"tab", 9}, .{"LF", 10}, .{"newline", 10}, .{"VT", 11}, .{"vertical-tab", 11}, .{"FF", 12}, .{"form-feed", 12}, .{"CR", 13}, .{"carriage-return", 13}, .{"SO", 14}, .{"SI", 15}, .{"DLE", 16}, .{"DC1", 17}, .{"DC2", 18}, .{"DC3", 19}, .{"DC4", 20}, .{"NAK", 21}, .{"SYN", 22}, .{"ETB", 23}, .{"CAN", 24}, .{"EM", 25}, .{"SUB", 26}, .{"ESC", 27}, .{"IS4", 28}, .{"FS", 28}, .{"IS3", 29}, .{"GS", 29}, .{"IS2", 30}, .{"RS", 30}, .{"IS1", 31}, .{"US", 31}, .{"space", 32}, .{"exclamation-mark", 33}, .{"quotation-mark", 34}, .{"number-sign", 35}, .{"dollar-sign", 36}, .{"percent-sign", 37}, .{"ampersand", 38}, .{"apostrophe", 39}, .{"left-parenthesis", 40}, .{"right-parenthesis", 41}, .{"asterisk", 42}, .{"plus-sign", 43}, .{"comma", 44}, .{"hyphen", 45}, .{"hyphen-minus", 45}, .{"period", 46}, .{"full-stop", 46}, .{"slash", 47}, .{"solidus", 47}, .{"zero", 48}, .{"one", 49}, .{"two", 50}, .{"three", 51}, .{"four", 52}, .{"five", 53}, .{"six", 54}, .{"seven", 55}, .{"eight", 56}, .{"nine", 57}, .{"colon", 58}, .{"semicolon", 59}, .{"less-than-sign", 60}, .{"equals-sign", 61}, .{"greater-than-sign", 62}, .{"question-mark", 63}, .{"commercial-at", 64}, .{"left-square-bracket", 91}, .{"backslash", 92}, .{"reverse-solidus", 92}, .{"right-square-bracket", 93}, .{"circumflex", 94}, .{"circumflex-accent", 94}, .{"underscore", 95}, .{"low-line", 95}, .{"grave-accent", 96}, .{"left-brace", 123}, .{"left-curly-bracket", 123}, .{"vertical-line", 124}, .{"right-brace", 125}, .{"right-curly-bracket", 125}, .{"tilde", 126}, .{"DEL", 127},
];

// p_bracket
rx_p_bracket :: (p: *Rx) -> s32 {
    // Dept of Truly Sickening Special-Case Kludges
    if p.end - p.pos > 5 {
        rest := slice(p.pat, p.pos, 6);
        if rest == "[:<:]]" || rest == "[:>:]]" fatal("llvm::Regex: the word-boundary brackets [[:<:]] / [[:>:]] are not supported");
    }
    set: [256] bool;
    invert := false;
    if rx_eat(p, #char "^") invert = true;
    if rx_eat(p, #char "]") set[#char "]"] = true;
    else if rx_eat(p, #char "-") set[#char "-"] = true;
    while rx_more(p) && rx_peek(p) != #char "]" && !rx_seetwo(p, #char "-", #char "]") {
        rx_p_b_term(p, *set);
        if p.error return -1;
    }
    if rx_eat(p, #char "-") set[#char "-"] = true;
    rx_musteat(p, #char "]", REG_EBRACK);
    if p.error return -1;
    if invert for i: 0..255 set[i] = !set[i];
    array_add(*p.sets, set);
    n := rx_node(p, .SET);
    p.nodes[n].set = cast(s32) p.sets.count - 1;
    return n;
}

// p_b_term
rx_p_b_term :: (p: *Rx, set: *[256] bool) {
    c: u8 = 0;
    pk := ifx rx_more(p) then rx_peek(p) else 0;
    if pk == #char "[" c = ifx rx_more2(p) then rx_peek2(p) else 0;
    else if pk == #char "-" { rx_seterr(p, REG_ERANGE); return; }
    if c == #char ":" {   // character class
        p.pos += 2;
        rx_require(p, rx_more(p), REG_EBRACK); if p.error return;
        c = rx_peek(p);
        rx_require(p, c != #char "-" && c != #char "]", REG_ECTYPE); if p.error return;
        sp := p.pos;
        while rx_more(p) && rx_isalpha(rx_peek(p)) p.pos += 1;
        name := slice(p.pat, sp, p.pos - sp);
        found := -1;
        for RX_CCLASSES if it.name == name { found = it_index; break; }
        if found < 0 { rx_seterr(p, REG_ECTYPE); return; }
        for cast([] u8) RX_CCLASSES[found].chars set.*[it] = true;
        rx_require(p, rx_more(p), REG_EBRACK); if p.error return;
        rx_require(p, rx_eattwo(p, #char ":", #char "]"), REG_ECTYPE);
    } else if c == #char "=" {   // equivalence class
        p.pos += 2;
        rx_require(p, rx_more(p), REG_EBRACK); if p.error return;
        c = rx_peek(p);
        rx_require(p, c != #char "-" && c != #char "]", REG_ECOLLATE); if p.error return;
        e := rx_p_b_coll_elem(p, #char "=");
        if p.error return;
        set.*[e] = true;
        rx_require(p, rx_more(p), REG_EBRACK); if p.error return;
        rx_require(p, rx_eattwo(p, #char "=", #char "]"), REG_ECOLLATE);
    } else {   // symbol, ordinary character, or range
        start := rx_p_b_symbol(p);
        if p.error return;
        finish := start;
        if rx_see(p, #char "-") && rx_more2(p) && rx_peek2(p) != #char "]" {
            p.pos += 1;
            if rx_eat(p, #char "-") finish = #char "-";
            else { finish = rx_p_b_symbol(p); if p.error return; }
        }
        // `char` is signed: bytes >= 0x80 compare below ASCII
        s := cast(s32) cast,no_check(s8) start; f := cast(s32) cast,no_check(s8) finish;
        rx_require(p, s <= f, REG_ERANGE); if p.error return;
        for i: s..f set.*[cast,no_check(u8) i] = true;
    }
}

// p_b_symbol
rx_p_b_symbol :: (p: *Rx) -> u8 {
    rx_require(p, rx_more(p), REG_EBRACK); if p.error return 0;
    if !rx_eattwo(p, #char "[", #char ".") return rx_getnext(p);
    v := rx_p_b_coll_elem(p, #char ".");
    if p.error return 0;
    rx_require(p, rx_eattwo(p, #char ".", #char "]"), REG_ECOLLATE);
    return v;
}

// p_b_coll_elem
rx_p_b_coll_elem :: (p: *Rx, endc: u8) -> u8 {
    sp := p.pos;
    while rx_more(p) && !rx_seetwo(p, endc, #char "]") p.pos += 1;
    if !rx_more(p) { rx_seterr(p, REG_EBRACK); return 0; }
    name := slice(p.pat, sp, p.pos - sp);
    for RX_CNAMES if it.name == name return it.code;
    if name.count == 1 return name[0];
    rx_seterr(p, REG_ECOLLATE);
    return 0;
}

// ---------------------------------------------------------------- Thompson NFA

rx_new_state :: (p: *Rx, kind: Rx_State_Kind, out1: s32 = -1, out2: s32 = -1) -> s32 {
    s: Rx_State; s.kind = kind; s.out1 = out1; s.out2 = out2;
    array_add(*p.states, s);
    return cast(s32) p.states.count - 1;
}

// Build states for node n that continue to `next`; returns the entry state.
rx_build :: (p: *Rx, n: s32, next: s32) -> s32 {
    node := *p.nodes[n];
    if node.kind == {
      case .CHAR; s := rx_new_state(p, .CHAR, next); p.states[s].c = node.c; return s;
      case .ANY; return rx_new_state(p, .ANY, next);
      case .SET; s := rx_new_state(p, .SET, next); p.states[s].set = node.set; return s;
      case .BOL; return rx_new_state(p, .BOL, next);
      case .EOL; return rx_new_state(p, .EOL, next);
      case .EMPTY_GROUP; return next;
      case .CAT;
        cur := next;
        kids := node.kids;
        for < kids cur = rx_build(p, it, cur);
        return cur;
      case .ALT;
        kids := node.kids;
        entry := rx_build(p, kids[kids.count - 1], next);
        for < k: 0..kids.count - 2 {
            e := rx_build(p, kids[k], next);
            entry = rx_new_state(p, .SPLIT, e, entry);
        }
        return entry;
      case .REPEAT;
        kid := node.kids[0];
        mn := node.min; mx := node.max;
        cur := next;
        if mx == RX_INFINITY {
            // x* : a loop
            loop := rx_new_state(p, .SPLIT, -1, next);
            body := rx_build(p, kid, loop);
            p.states[loop].out1 = body;
            cur = loop;
        } else {
            for 1..mx - mn {
                body := rx_build(p, kid, cur);
                cur = rx_new_state(p, .SPLIT, body, next);
            }
        }
        for 1..mn cur = rx_build(p, kid, cur);
        return cur;
    }
    return next;
}

// Regex::match(String): does any substring match?
rx_match :: (rx: *Rx, s: string) -> bool {
    assert(rx.error == 0);
    n := rx.states.count;
    cur := NewArray(n, bool,, temp);
    nxt := NewArray(n, bool,, temp);
    stack: [..] s32; stack.allocator = temp;
    add :: (rx: *Rx, set: [] bool, st: s32, pos: s64, len: s64, stack: *[..] s32) -> bool {
        array_add(stack, st);
        while stack.count {
            x := pop(stack);
            if x < 0 || set[x] continue;
            set[x] = true;
            k := rx.states[x];
            if k.kind == {
              case .MATCH; return true;
              case .SPLIT; array_add(stack, k.out2); array_add(stack, k.out1);
              case .EPS; array_add(stack, k.out1);
              case .BOL; if pos == 0 array_add(stack, k.out1);
              case .EOL; if pos == len array_add(stack, k.out1);
            }
        }
        return false;
    }
    for pos: 0..s.count {
        if add(rx, cur, rx.start, pos, s.count, *stack) return true;
        if pos == s.count break;
        ch := s[pos];
        for i: 0..n-1 nxt[i] = false;
        for i: 0..n-1 {
            if !cur[i] continue;
            st := rx.states[i];
            ok := false;
            if st.kind == .CHAR ok = st.c == ch;
            else if st.kind == .ANY ok = true;
            else if st.kind == .SET ok = rx.sets[st.set][ch];
            if ok && add(rx, nxt, st.out1, pos + 1, s.count, *stack) return true;
        }
        t := cur; cur = nxt; nxt = t;
    }
    return false;
}
