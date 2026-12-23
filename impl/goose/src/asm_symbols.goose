// The symbols module inline asm defines and uses, as ModuleSymbolTable::CollectAsmSymbols reports them.
// Ports of llvm/lib/Object/ModuleSymbolTable.cpp (CollectAsmSymbols) and llvm/lib/Object/RecordStreamer.cpp (the
// symbol states markDefined / markGlobal / markUsed). LLVM runs the target's assembly parser over the asm into a
// RecordStreamer; this is a scanner for the statements the corpus uses (labels, .globl / .global / .weak,
// .equ / .set, data directives, section and layout directives, instructions whose operands name symbols). Any
// other directive fails loudly.
import std;
import os;
import ir;

// RecordStreamer::State
let RS_NEVER_SEEN = 0;
let RS_GLOBAL = 1;
let RS_DEFINED = 2;
let RS_DEFINED_GLOBAL = 3;
let RS_DEFINED_WEAK = 4;
let RS_USED = 5;
let RS_UNDEFINED_WEAK = 6;

var as_names: i32[>..<];           // symbol string ids in first-seen order
var as_states: i64[>..<];

fn as_fail(what: const u8[:]) {
    write_stderr(str("opt: module inline asm: ", what, " is not implemented yet in the Goose opt\n"));
    exit(1);
}

fn as_sym(name: const u8[:]) -> i64 {
    let id = intern(name);
    for x, k in as_names { if x == id { return k; } }
    as_names.push(id);
    as_states.push(RS_NEVER_SEEN);
    return as_names.len - 1;
}
fn as_mark_defined(name: const u8[:]) {
    let k = as_sym(name);
    let s = as_states[k];
    if s == RS_DEFINED_GLOBAL || s == RS_GLOBAL { as_states[k] = RS_DEFINED_GLOBAL; }
    else if s == RS_NEVER_SEEN || s == RS_DEFINED || s == RS_USED { as_states[k] = RS_DEFINED; }
    else if s == RS_UNDEFINED_WEAK { as_states[k] = RS_DEFINED_WEAK; }
}
fn as_mark_global(name: const u8[:], weak: bool) {
    let k = as_sym(name);
    let s = as_states[k];
    if s == RS_DEFINED_GLOBAL || s == RS_DEFINED { as_states[k] = if weak { RS_DEFINED_WEAK } else { RS_DEFINED_GLOBAL }; }
    else if s == RS_NEVER_SEEN || s == RS_GLOBAL || s == RS_USED { as_states[k] = if weak { RS_UNDEFINED_WEAK } else { RS_GLOBAL }; }
}
fn as_mark_used(name: const u8[:]) {
    let k = as_sym(name);
    let s = as_states[k];
    if s == RS_NEVER_SEEN || s == RS_USED { as_states[k] = RS_USED; }
}

fn as_is_ident_start(c: u8) -> bool { (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || c == '.' }
fn as_is_ident_char(c: u8) -> bool { as_is_ident_start(c) || (c >= '0' && c <= '9') || c == '$' }
fn as_trim(s: const u8[:]) -> const u8[:] {
    var a: i64 = 0;
    var b = s.len;
    while a < b && (s[a] == ' ' || s[a] == '\t') { a++; }
    while b > a && (s[b - 1] == ' ' || s[b - 1] == '\t') { b--; }
    return s[a..b];
}

// visitUsedExpr over an operand / expression text: every symbol reference is used ('.' is the location
// counter, %reg a register, @variant a relocation specifier, numbers are numbers)
fn as_used_in_expr(e: const u8[:]) {
    var i: i64 = 0;
    while i < e.len {
        let c = e[i];
        if c == '"' { as_fail("a string in an expression"); }
        if c == '%' { i++; while i < e.len && as_is_ident_char(e[i]) { i++; } continue; }
        if c == '@' { i++; while i < e.len && as_is_ident_char(e[i]) { i++; } continue; }
        if c >= '0' && c <= '9' {
            let st = i;
            i++;
            while i < e.len && as_is_ident_char(e[i]) { i++; }
            // a local numeric label reference (1b / 1f); hex literals start with 0x
            let w = e[st..i];
            let hex = w.len > 1 && (w[1] == 'x' || w[1] == 'X');
            if !hex && (w[w.len - 1] == 'b' || w[w.len - 1] == 'f') { as_fail("numeric local labels"); }
            continue;
        }
        if as_is_ident_start(c) {
            let st = i;
            while i < e.len && as_is_ident_char(e[i]) { i++; }
            let w = e[st..i];
            if w != "." { as_mark_used(w); }
            continue;
        }
        i++;
    }
}

// The comma-separated operands of a directive
fn as_args(rest: const u8[:], out: i64[>..<]&) {
    out.clear();
    out.push(0);
    for c, k in rest { if c == ',' { out.push(k as i64); out.push(k as i64 + 1); } }
    out.push(rest.len);
}

fn as_directive(name: const u8[:], rest: const u8[:]) {
    if name == ".text" || name == ".data" || name == ".bss" || name == ".section" || name == ".previous" ||
       name == ".pushsection" || name == ".popsection" || name == ".align" || name == ".p2align" || name == ".balign" ||
       name == ".type" || name == ".size" || name == ".file" || name == ".ident" || name == ".ascii" ||
       name == ".asciz" || name == ".string" || name == ".zero" || name == ".skip" || name == ".hidden" ||
       name == ".protected" || name == ".internal" || name == ".local" || name == ".code64" || name == ".code32" {
        return;
    }
    if name == ".globl" || name == ".global" || name == ".weak" {
        var a: i64[>..<] = [];
        as_args(rest, a);
        var k: i64 = 0;
        while k < a.len { let w = as_trim(rest[a[k]..a[k + 1]]); if w.len > 0 { as_mark_global(w, name == ".weak"); } k += 2; }
        return;
    }
    if name == ".equ" || name == ".set" {
        let c = find(rest, ",");
        if c < 0 { as_fail(str("a ", name, " without a value")); }
        as_mark_defined(as_trim(rest[..c]));
        as_used_in_expr(rest[c + 1..]);
        return;
    }
    if name == ".quad" || name == ".long" || name == ".int" || name == ".short" || name == ".word" || name == ".byte" ||
       name == ".8byte" || name == ".4byte" || name == ".2byte" {
        as_used_in_expr(rest);
        return;
    }
    if name == ".comm" {
        let c = find(rest, ",");
        as_mark_defined(as_trim(if c < 0 { rest } else { rest[..c] }));
        return;
    }
    as_fail(str("the directive ", name));
}

// one statement (no ';', no comment)
fn as_statement(s0: const u8[:]) {
    var s = as_trim(s0);
    // labels
    loop {
        if s.len == 0 { return; }
        var i: i64 = 0;
        if !as_is_ident_start(s[0]) { break; }
        while i < s.len && as_is_ident_char(s[i]) { i++; }
        if i < s.len && s[i] == ':' {
            as_mark_defined(s[..i]);
            s = as_trim(s[i + 1..]);
            continue;
        }
        break;
    }
    if s.len == 0 { return; }
    if s[0] >= '0' && s[0] <= '9' { as_fail("numeric local labels"); }
    var e: i64 = 0;
    while e < s.len && s[e] != ' ' && s[e] != '\t' { e++; }
    let word = s[..e];
    let rest = as_trim(s[e..]);
    if word[0] == '.' { as_directive(word, rest); return; }
    if word == "lock" || word == "rep" || word == "repe" || word == "repz" || word == "repne" || word == "repnz" ||
       word == "notrack" || word == "data16" || word == "addr32" {
        as_fail("instruction prefixes");
    }
    // an instruction: emitInstruction visits its operands
    as_used_in_expr(rest);
}

// CollectAsmSymbols: (name, state) for every symbol the asm mentions
fn collect_asm_symbols(text: const u8[:]) {
    as_names.clear();
    as_states.clear();
    var b: i64 = 0;
    while b <= text.len {
        var e = b;
        while e < text.len && text[e] != '\n' { e++; }
        var line = text[b..e];
        let h = find(line, "#");
        if h >= 0 { line = line[..h]; }
        if find(line, "\"") >= 0 && find(line, ";") >= 0 { as_fail("a ';' next to a string"); }
        var p: i64 = 0;
        loop {
            let rel = find(line[p..], ";");
            if rel < 0 { as_statement(line[p..]); break; }
            as_statement(line[p..p + rel]);
            p = p + rel + 1;
        }
        b = e + 1;
    }
}
