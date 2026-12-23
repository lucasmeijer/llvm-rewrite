// Registration and dispatch of the passes outside the default pipelines (the L1.extra.* units; pass ids
// 1600..1999). passmgr.goose calls xp_parse_* while parsing a pipeline and xp_run_* for these ids, like
// misc_passes.goose does for 1400..1599. Parameter parsing follows llvm/lib/Passes/PassBuilder.cpp.
import std;
import ir;
import irutil;
import analyses;
import flags;
import scalarizer;
import scalarize_masked;

let XP_SCALARIZER = 1600;   // arg: bit 0 = variable-insert-extract, bit 1 = load-store, bits 8.. = min-bits
let XP_SCALARIZE_MASKED = 1601;

fn xp_params(name: const u8[:], base: const u8[:]) -> const u8[:] {
    if name.len <= base.len { return ""; }
    return name[base.len + 1..name.len - 1];
}
fn xp_param_name_is(name: const u8[:], base: const u8[:]) -> bool {
    if !starts_with(name, base) { return false; }
    let rest = name[base.len..];
    if rest.len == 0 { return true; }
    return rest[0] == '<' && rest[rest.len - 1] == '>';
}
fn xp_perr(msg: const u8[:]) {
    write_stderr(str("opt: ", msg, "\n"));
    exit(1);
}
fn xp_parse_uint(s: const u8[:]) -> i64, bool {
    // StringRef::getAsInteger(0, unsigned): decimal, 0x hex, 0 octal
    if s.len == 0 { return 0, false; }
    var radix: i64 = 10;
    var k: i64 = 0;
    if s.len > 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X') { radix = 16; k = 2; }
    else if s.len > 1 && s[0] == '0' { radix = 8; k = 1; }
    var v: i64 = 0;
    while k < s.len {
        let c = s[k];
        var d: i64 = -1;
        if c >= '0' && c <= '9' { d = (c - '0') as i64; }
        else if c >= 'a' && c <= 'f' { d = (c - 'a') as i64 + 10; }
        else if c >= 'A' && c <= 'F' { d = (c - 'A') as i64 + 10; }
        if d < 0 || d >= radix { return 0, false; }
        v = v * radix + d;
        if v > 0xFFFFFFFF { return 0, false; }
        k++;
    }
    return v, true;
}

// parseScalarizerOptions
fn xp_parse_scalarizer(ps: const u8[:]) -> i32 {
    var vie = true;
    var ls = false;
    var mb: i64 = 0;
    var st: i64 = 0;
    for j in 0..ps.len + 1 {
        if j < ps.len && ps[j] != ';' { continue; }
        var pn = ps[st..j];
        st = j + 1;
        if j == ps.len && pn.len == 0 { break; }
        if starts_with(pn, "min-bits=") {
            let v, ok = xp_parse_uint(pn[9..]);
            if !ok { xp_perr(str("invalid argument to Scalarizer pass min-bits parameter: '", pn[9..], "'")); }
            mb = v;
            continue;
        }
        var en = true;
        if starts_with(pn, "no-") { en = false; pn = pn[3..]; }
        if pn == "load-store" { ls = en; }
        else if pn == "variable-insert-extract" { vie = en; }
        else { xp_perr(str("invalid Scalarizer pass parameter '", pn, "'")); }
    }
    if mb > 0x7FFFFF { xp_perr("Scalarizer min-bits above 2^23 is not supported in the Goose opt"); }
    var a: i32 = (mb as i32) << 8;
    if vie { a |= 1; }
    if ls { a |= 2; }
    return a;
}

// A function pass name -> (pass id, arg, required); pass id -1 if not ours.
fn xp_parse_function(name: const u8[:]) -> i32, i32, bool {
    if xp_param_name_is(name, "scalarizer") {
        return XP_SCALARIZER as i32, xp_parse_scalarizer(xp_params(name, "scalarizer")), false;
    }
    if name == "scalarize-masked-mem-intrin" { return XP_SCALARIZE_MASKED as i32, 0, false; }
    return -1, 0, false;
}

// A module pass name -> (pass id, arg, required); pass id -1 if not ours.
fn xp_parse_module(name: const u8[:]) -> i32, i32, bool {
    return -1, 0, false;
}

fn xp_is_ours(p: i64) -> bool { p >= 1600 && p < 2000 }

fn xp_class_name(p: i64) -> const u8[:] {
    return match p {
        XP_SCALARIZER => "ScalarizerPass",
        XP_SCALARIZE_MASKED => "ScalarizeMaskedMemIntrinPass",
        _ => "Pass",
    };
}

fn xp_run_function(p: i64, arg: i32, fv: i32) -> u32 {
    match p {
        XP_SCALARIZER => { return scalarizer_run(fv, (arg & 1) != 0, (arg & 2) != 0, (arg >> 8) as i64); },
        XP_SCALARIZE_MASKED => { return scalarize_masked_run(fv); },
        _ => { fatal("internal: unknown extra function pass id"); return PA_ALL; },
    }
}

// Returns the module pass's preserved set (PA_ALL = no change).
fn xp_run_module(p: i64, arg: i32, m: i32) -> u32 {
    match p {
        _ => { fatal("internal: unknown extra module pass id"); return PA_ALL; },
    }
}
