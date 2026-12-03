// llvm::rustDemangle: a port of llvm/lib/Demangle/RustDemangle.cpp (Rust v0 symbols, RFC 2603). Like LLVM's, the
// demangler prints while it parses; a back reference re-parses from an earlier position (with `print` on) and
// LLVM's callable argument of demangleBackref is the Drs_Backref kind switched on in drs_backref.

Drs :: struct {   // RustDemangle.cpp's Demangler
    max_recursion_level: u64 = 500;
    recursion_level: u64;
    bound_lifetimes: u64;
    input: string;
    position: u64;
    print: bool;
    error: bool;
    out: [..] u8;
}

Drs_Basic :: enum u8 {
    BOOL; CHAR; I8; I16; I32; I64; I128; ISIZE; U8; U16; U32; U64; U128; USIZE; F32; F64; STR; PLACEHOLDER; UNIT;
    VARIADIC; NEVER;
}

Drs_Backref :: enum u8 { PATH; TYPE; CONST; }

llvm_rust_demangle :: (mangled: string) -> (string, bool) {
    if mangled.count == 0 || !begins_with(mangled, "_R") return "", false;
    d: Drs;
    d.out.allocator = temp;
    if !drs_demangle(*d, mangled) return "", false;
    r: string; r.data = d.out.data; r.count = d.out.count;
    return r, true;
}

drs_is_digit :: (c: u8) -> bool { return c >= #char "0" && c <= #char "9"; }
drs_is_hex_digit :: (c: u8) -> bool { return (c >= #char "0" && c <= #char "9") || (c >= #char "a" && c <= #char "f"); }
drs_is_lower :: (c: u8) -> bool { return c >= #char "a" && c <= #char "z"; }
drs_is_upper :: (c: u8) -> bool { return c >= #char "A" && c <= #char "Z"; }
drs_is_valid :: (c: u8) -> bool { return drs_is_digit(c) || drs_is_lower(c) || drs_is_upper(c) || c == #char "_"; }

// <symbol-name> = "_R" <path> [<instantiating-crate>]
drs_demangle :: (d: *Drs, mangled_in: string) -> bool {
    d.position = 0; d.error = false; d.print = true; d.recursion_level = 0; d.bound_lifetimes = 0;
    if !begins_with(mangled_in, "_R") { d.error = true; return false; }
    mangled := slice(mangled_in, 2, mangled_in.count - 2);
    dot := find_index_from_left(mangled, #char ".");
    d.input = ifx dot < 0 then mangled else slice(mangled, 0, dot);
    drs_demangle_path(d, false);
    if d.position != cast(u64) d.input.count {
        save := d.print; d.print = false;
        drs_demangle_path(d, false);
        d.print = save;
    }
    if d.position != cast(u64) d.input.count d.error = true;
    if dot >= 0 {
        drs_print(d, " (");
        drs_print(d, slice(mangled, dot, mangled.count - dot));
        drs_print(d, ")");
    }
    return !d.error;
}

drs_backref :: (d: *Drs, which: Drs_Backref, in_type := false, leave_open := false) -> bool {
    backref := drs_parse_base62_number(d);
    if d.error || backref >= d.position { d.error = true; return false; }
    if !d.print return false;
    save := d.position;
    d.position = backref;
    is_open := false;
    if which == {
      case .PATH; is_open = drs_demangle_path(d, in_type, leave_open);
      case .TYPE; drs_demangle_type(d);
      case .CONST; drs_demangle_const(d);
    }
    d.position = save;
    return is_open;
}

// <path> = "C" <identifier> | "M" <impl-path> <type> | "X" <impl-path> <type> <path> | "Y" <type> <path>
//        | "N" <ns> <path> <identifier> | "I" <path> {<generic-arg>} "E" | <backref>
drs_demangle_path :: (d: *Drs, in_type: bool, leave_open := false) -> bool {
    if d.error || d.recursion_level >= d.max_recursion_level { d.error = true; return false; }
    d.recursion_level += 1;
    defer d.recursion_level -= 1;
    c := drs_consume(d);
    if c == {
      case #char "C";
        drs_parse_optional_base62_number(d, #char "s");
        name, puny := drs_parse_identifier(d);
        drs_print_identifier(d, name, puny);
      case #char "M";
        drs_demangle_impl_path(d, in_type);
        drs_print(d, "<"); drs_demangle_type(d); drs_print(d, ">");
      case #char "X";
        drs_demangle_impl_path(d, in_type);
        drs_print(d, "<"); drs_demangle_type(d); drs_print(d, " as "); drs_demangle_path(d, true); drs_print(d, ">");
      case #char "Y";
        drs_print(d, "<"); drs_demangle_type(d); drs_print(d, " as "); drs_demangle_path(d, true); drs_print(d, ">");
      case #char "N";
        ns := drs_consume(d);
        if !drs_is_lower(ns) && !drs_is_upper(ns) { d.error = true; return false; }
        drs_demangle_path(d, in_type);
        disambiguator := drs_parse_optional_base62_number(d, #char "s");
        name, puny := drs_parse_identifier(d);
        if drs_is_upper(ns) {
            drs_print(d, "::{");
            if ns == #char "C" drs_print(d, "closure");
            else if ns == #char "S" drs_print(d, "shim");
            else drs_print_char(d, ns);
            if name.count { drs_print(d, ":"); drs_print_identifier(d, name, puny); }
            drs_print_char(d, #char "#");
            drs_print_decimal(d, disambiguator);
            drs_print_char(d, #char "}");
        } else {
            if name.count { drs_print(d, "::"); drs_print_identifier(d, name, puny); }
        }
      case #char "I";
        drs_demangle_path(d, in_type);
        if !in_type drs_print(d, "::");
        drs_print(d, "<");
        i := 0;
        while !d.error && !drs_consume_if(d, #char "E") {
            if i > 0 drs_print(d, ", ");
            drs_demangle_generic_arg(d);
            i += 1;
        }
        if leave_open return true;
        drs_print(d, ">");
      case #char "B";
        return drs_backref(d, .PATH, in_type, leave_open);
      case;
        d.error = true;
    }
    return false;
}

// <impl-path> = [<disambiguator>] <path>
drs_demangle_impl_path :: (d: *Drs, in_type: bool) {
    save := d.print; d.print = false;
    drs_parse_optional_base62_number(d, #char "s");
    drs_demangle_path(d, in_type);
    d.print = save;
}

// <generic-arg> = <lifetime> | <type> | "K" <const>
drs_demangle_generic_arg :: (d: *Drs) {
    if drs_consume_if(d, #char "L") drs_print_lifetime(d, drs_parse_base62_number(d));
    else if drs_consume_if(d, #char "K") drs_demangle_const(d);
    else drs_demangle_type(d);
}

drs_parse_basic_type :: (c: u8) -> (bool, Drs_Basic) {
    if c == {
      case #char "a"; return true, .I8;
      case #char "b"; return true, .BOOL;
      case #char "c"; return true, .CHAR;
      case #char "d"; return true, .F64;
      case #char "e"; return true, .STR;
      case #char "f"; return true, .F32;
      case #char "h"; return true, .U8;
      case #char "i"; return true, .ISIZE;
      case #char "j"; return true, .USIZE;
      case #char "l"; return true, .I32;
      case #char "m"; return true, .U32;
      case #char "n"; return true, .I128;
      case #char "o"; return true, .U128;
      case #char "p"; return true, .PLACEHOLDER;
      case #char "s"; return true, .I16;
      case #char "t"; return true, .U16;
      case #char "u"; return true, .UNIT;
      case #char "v"; return true, .VARIADIC;
      case #char "x"; return true, .I64;
      case #char "y"; return true, .U64;
      case #char "z"; return true, .NEVER;
    }
    return false, .BOOL;
}

drs_print_basic_type :: (d: *Drs, t: Drs_Basic) {
    s := "";
    if #complete t == {
      case .BOOL; s = "bool";
      case .CHAR; s = "char";
      case .I8; s = "i8";
      case .I16; s = "i16";
      case .I32; s = "i32";
      case .I64; s = "i64";
      case .I128; s = "i128";
      case .ISIZE; s = "isize";
      case .U8; s = "u8";
      case .U16; s = "u16";
      case .U32; s = "u32";
      case .U64; s = "u64";
      case .U128; s = "u128";
      case .USIZE; s = "usize";
      case .F32; s = "f32";
      case .F64; s = "f64";
      case .STR; s = "str";
      case .PLACEHOLDER; s = "_";
      case .UNIT; s = "()";
      case .VARIADIC; s = "...";
      case .NEVER; s = "!";
    }
    drs_print(d, s);
}

// <type> = <basic-type> | <path> | "A" <type> <const> | "S" <type> | "T" {<type>} "E" | "R" [<lifetime>] <type>
//        | "Q" [<lifetime>] <type> | "P" <type> | "O" <type> | "F" <fn-sig> | "D" <dyn-bounds> <lifetime> | <backref>
drs_demangle_type :: (d: *Drs) {
    if d.error || d.recursion_level >= d.max_recursion_level { d.error = true; return; }
    d.recursion_level += 1;
    defer d.recursion_level -= 1;
    start := d.position;
    c := drs_consume(d);
    is_basic, t := drs_parse_basic_type(c);
    if is_basic { drs_print_basic_type(d, t); return; }
    if c == {
      case #char "A";
        drs_print(d, "["); drs_demangle_type(d); drs_print(d, "; "); drs_demangle_const(d); drs_print(d, "]");
      case #char "S";
        drs_print(d, "["); drs_demangle_type(d); drs_print(d, "]");
      case #char "T";
        drs_print(d, "(");
        i := 0;
        while !d.error && !drs_consume_if(d, #char "E") {
            if i > 0 drs_print(d, ", ");
            drs_demangle_type(d);
            i += 1;
        }
        if i == 1 drs_print(d, ",");
        drs_print(d, ")");
      case #char "R"; #through;
      case #char "Q";
        drs_print_char(d, #char "&");
        if drs_consume_if(d, #char "L") {
            lifetime := drs_parse_base62_number(d);
            if lifetime { drs_print_lifetime(d, lifetime); drs_print_char(d, #char " "); }
        }
        if c == #char "Q" drs_print(d, "mut ");
        drs_demangle_type(d);
      case #char "P"; drs_print(d, "*const "); drs_demangle_type(d);
      case #char "O"; drs_print(d, "*mut "); drs_demangle_type(d);
      case #char "F"; drs_demangle_fn_sig(d);
      case #char "D";
        drs_demangle_dyn_bounds(d);
        if drs_consume_if(d, #char "L") {
            lifetime := drs_parse_base62_number(d);
            if lifetime { drs_print(d, " + "); drs_print_lifetime(d, lifetime); }
        } else {
            d.error = true;
        }
      case #char "B"; drs_backref(d, .TYPE);
      case;
        d.position = start;
        drs_demangle_path(d, true);
    }
}

// <fn-sig> := [<binder>] ["U"] ["K" <abi>] {<type>} "E" <type>
drs_demangle_fn_sig :: (d: *Drs) {
    save_bound := d.bound_lifetimes;
    defer d.bound_lifetimes = save_bound;
    drs_demangle_optional_binder(d);
    if drs_consume_if(d, #char "U") drs_print(d, "unsafe ");
    if drs_consume_if(d, #char "K") {
        drs_print(d, "extern \"");
        if drs_consume_if(d, #char "C") {
            drs_print(d, "C");
        } else {
            name, puny := drs_parse_identifier(d);
            if puny d.error = true;
            for i: 0..name.count - 1 {
                c := name[i];
                if c == #char "_" c = #char "-";
                drs_print_char(d, c);
            }
        }
        drs_print(d, "\" ");
    }
    drs_print(d, "fn(");
    i := 0;
    while !d.error && !drs_consume_if(d, #char "E") {
        if i > 0 drs_print(d, ", ");
        drs_demangle_type(d);
        i += 1;
    }
    drs_print(d, ")");
    if drs_consume_if(d, #char "u") {
        // the unit return type is not printed
    } else {
        drs_print(d, " -> ");
        drs_demangle_type(d);
    }
}

// <dyn-bounds> = [<binder>] {<dyn-trait>} "E"
drs_demangle_dyn_bounds :: (d: *Drs) {
    save_bound := d.bound_lifetimes;
    defer d.bound_lifetimes = save_bound;
    drs_print(d, "dyn ");
    drs_demangle_optional_binder(d);
    i := 0;
    while !d.error && !drs_consume_if(d, #char "E") {
        if i > 0 drs_print(d, " + ");
        drs_demangle_dyn_trait(d);
        i += 1;
    }
}

// <dyn-trait> = <path> {<dyn-trait-assoc-binding>}; <dyn-trait-assoc-binding> = "p" <undisambiguated-identifier> <type>
drs_demangle_dyn_trait :: (d: *Drs) {
    is_open := drs_demangle_path(d, true, true);
    while !d.error && drs_consume_if(d, #char "p") {
        if !is_open { is_open = true; drs_print_char(d, #char "<"); }
        else drs_print(d, ", ");
        name := drs_parse_identifier(d);
        drs_print(d, name);
        drs_print(d, " = ");
        drs_demangle_type(d);
    }
    if is_open drs_print(d, ">");
}

// <binder> = "G" <base-62-number>
drs_demangle_optional_binder :: (d: *Drs) {
    binder := drs_parse_optional_base62_number(d, #char "G");
    if d.error || binder == 0 return;
    if binder >= cast(u64) d.input.count - d.bound_lifetimes { d.error = true; return; }
    drs_print(d, "for<");
    for i: 0..binder - 1 {
        d.bound_lifetimes += 1;
        if i > 0 drs_print(d, ", ");
        drs_print_lifetime(d, 1);
    }
    drs_print(d, "> ");
}

// <const> = <basic-type> <const-data> | "p" | <backref>
drs_demangle_const :: (d: *Drs) {
    if d.error || d.recursion_level >= d.max_recursion_level { d.error = true; return; }
    d.recursion_level += 1;
    defer d.recursion_level -= 1;
    c := drs_consume(d);
    is_basic, t := drs_parse_basic_type(c);
    if is_basic {
        if t == {
          case .I8; #through; case .I16; #through; case .I32; #through; case .I64; #through; case .I128; #through;
          case .ISIZE; #through; case .U8; #through; case .U16; #through; case .U32; #through; case .U64; #through;
          case .U128; #through; case .USIZE;
            drs_demangle_const_int(d);
          case .BOOL; drs_demangle_const_bool(d);
          case .CHAR; drs_demangle_const_char(d);
          case .PLACEHOLDER; drs_print_char(d, #char "_");
          case; d.error = true;
        }
    } else if c == #char "B" {
        drs_backref(d, .CONST);
    } else {
        d.error = true;
    }
}

// <const-data> = ["n"] <hex-number>
drs_demangle_const_int :: (d: *Drs) {
    if drs_consume_if(d, #char "n") drs_print_char(d, #char "-");
    value, digits := drs_parse_hex_number(d);
    if digits.count <= 16 drs_print_decimal(d, value);
    else { drs_print(d, "0x"); drs_print(d, digits); }
}

drs_demangle_const_bool :: (d: *Drs) {
    _, digits := drs_parse_hex_number(d);
    if digits == "0" drs_print(d, "false");
    else if digits == "1" drs_print(d, "true");
    else d.error = true;
}

drs_demangle_const_char :: (d: *Drs) {
    cp, digits := drs_parse_hex_number(d);
    if d.error || digits.count > 6 { d.error = true; return; }
    drs_print(d, "'");
    if cp == {
      case #char "\t"; drs_print(d, "\\t");
      case #char "\r"; drs_print(d, "\\r");
      case #char "\n"; drs_print(d, "\\n");
      case #char "\\"; drs_print(d, "\\\\");
      case #char "\""; drs_print(d, "\"");
      case #char "'"; drs_print(d, "\\'");
      case;
        if 0x20 <= cp && cp <= 0x7e drs_print_char(d, cast(u8) cp);
        else { drs_print(d, "\\u{"); drs_print(d, digits); drs_print_char(d, #char "}"); }
    }
    drs_print_char(d, #char "'");
}

// <undisambiguated-identifier> = ["u"] <decimal-number> ["_"] <bytes>
drs_parse_identifier :: (d: *Drs) -> (string, bool) {
    punycode := drs_consume_if(d, #char "u");
    bytes := drs_parse_decimal_number(d);
    drs_consume_if(d, #char "_");
    if d.error || bytes > cast(u64) d.input.count - d.position { d.error = true; return "", false; }
    s := slice(d.input, cast(s64) d.position, cast(s64) bytes);
    d.position += bytes;
    for i: 0..s.count - 1 if !drs_is_valid(s[i]) { d.error = true; return "", false; }
    return s, punycode;
}

drs_parse_optional_base62_number :: (d: *Drs, tag: u8) -> u64 {
    if !drs_consume_if(d, tag) return 0;
    n := drs_parse_base62_number(d);
    if d.error || !drs_add_assign(d, *n, 1) return 0;
    return n;
}

// <base-62-number> = {<0-9a-zA-Z>} "_"
drs_parse_base62_number :: (d: *Drs) -> u64 {
    if drs_consume_if(d, #char "_") return 0;
    value: u64 = 0;
    while true {
        digit: u64;
        c := drs_consume(d);
        if c == #char "_" break;
        else if drs_is_digit(c) digit = cast(u64) (c - #char "0");
        else if drs_is_lower(c) digit = 10 + cast(u64) (c - #char "a");
        else if drs_is_upper(c) digit = 36 + cast(u64) (c - #char "A");
        else { d.error = true; return 0; }
        if !drs_mul_assign(d, *value, 62) return 0;
        if !drs_add_assign(d, *value, digit) return 0;
    }
    if !drs_add_assign(d, *value, 1) return 0;
    return value;
}

// <decimal-number> = "0" | <1-9> {<0-9>}
drs_parse_decimal_number :: (d: *Drs) -> u64 {
    c := drs_look(d);
    if !drs_is_digit(c) { d.error = true; return 0; }
    if c == #char "0" { drs_consume(d); return 0; }
    value: u64 = 0;
    while drs_is_digit(drs_look(d)) {
        if !drs_mul_assign(d, *value, 10) { d.error = true; return 0; }
        dg := cast(u64) (drs_consume(d) - #char "0");
        if !drs_add_assign(d, *value, dg) return 0;
    }
    return value;
}

// <hex-number> = "0_" | <1-9a-f> {<0-9a-f>} "_"; the value is unspecified (wraps) beyond 16 digits
drs_parse_hex_number :: (d: *Drs) -> (u64, string) {
    start := d.position;
    value: u64 = 0;
    if !drs_is_hex_digit(drs_look(d)) d.error = true;
    if drs_consume_if(d, #char "0") {
        if !drs_consume_if(d, #char "_") d.error = true;
    } else {
        while !d.error && !drs_consume_if(d, #char "_") {
            c := drs_consume(d);
            value = value << 4;
            if drs_is_digit(c) value += cast(u64) (c - #char "0");
            else if c >= #char "a" && c <= #char "f" value += 10 + cast(u64) (c - #char "a");
            else d.error = true;
        }
    }
    if d.error return 0, "";
    e := d.position - 1;
    return value, slice(d.input, cast(s64) start, cast(s64) (e - start));
}

drs_print_char :: (d: *Drs, c: u8) { if d.error || !d.print return; array_add(*d.out, c); }
drs_print :: (d: *Drs, s: string) { if d.error || !d.print return; for i: 0..s.count - 1 array_add(*d.out, s[i]); }
drs_print_decimal :: (d: *Drs, n: u64) { if d.error || !d.print return; drs_print(d, tprint("%", n)); }

// An index 0 is an erased lifetime; others are De Bruijn indices into the enclosing binders.
drs_print_lifetime :: (d: *Drs, index: u64) {
    if index == 0 { drs_print(d, "'_"); return; }
    if index - 1 >= d.bound_lifetimes { d.error = true; return; }
    depth := d.bound_lifetimes - index;
    drs_print_char(d, #char "'");
    if depth < 26 drs_print_char(d, cast(u8) (#char "a" + depth));
    else { drs_print_char(d, #char "z"); drs_print_decimal(d, depth - 26 + 1); }
}

drs_decode_punycode_digit :: (c: u8) -> (bool, u64) {
    if drs_is_lower(c) return true, cast(u64) (c - #char "a");
    if drs_is_digit(c) return true, 26 + cast(u64) (c - #char "0");
    return false, 0;
}

drs_encode_utf8 :: (cp: u64, o: *[4] u8) -> bool {
    if 0xD800 <= cp && cp <= 0xDFFF return false;
    if cp <= 0x7F { o.*[0] = cast(u8) cp; return true; }
    if cp <= 0x7FF {
        o.*[0] = cast(u8) (0xC0 | ((cp >> 6) & 0x3F)); o.*[1] = cast(u8) (0x80 | (cp & 0x3F)); return true;
    }
    if cp <= 0xFFFF {
        o.*[0] = cast(u8) (0xE0 | (cp >> 12)); o.*[1] = cast(u8) (0x80 | ((cp >> 6) & 0x3F));
        o.*[2] = cast(u8) (0x80 | (cp & 0x3F)); return true;
    }
    if cp <= 0x10FFFF {
        o.*[0] = cast(u8) (0xF0 | (cp >> 18)); o.*[1] = cast(u8) (0x80 | ((cp >> 12) & 0x3F));
        o.*[2] = cast(u8) (0x80 | ((cp >> 6) & 0x3F)); o.*[3] = cast(u8) (0x80 | (cp & 0x3F)); return true;
    }
    return false;
}

// decodePunycode: code points are kept in 4-byte, zero-padded slots while decoding, then the zeros are removed
drs_decode_punycode :: (input: string, out: *[..] u8) -> bool {
    output_size := out.count;
    input_idx := 0;
    delimiter := -1;
    for i: 0..input.count - 1 if input[i] == #char "_" delimiter = i;
    if delimiter >= 0 {
        while input_idx != delimiter {
            c := input[input_idx];
            if !drs_is_valid(c) return false;
            array_add(out, c); array_add(out, 0); array_add(out, 0); array_add(out, 0);
            input_idx += 1;
        }
        input_idx += 1;
    }
    BASE :: cast(u64) 36; SKEW :: cast(u64) 38; TMIN :: cast(u64) 1; TMAX :: cast(u64) 26;
    bias: u64 = 72; n: u64 = 0x80; damp: u64 = 700;
    MAX :: 0xFFFF_FFFF_FFFF_FFFF;
    i: u64 = 0;
    while input_idx != input.count {
        old_i := i;
        w: u64 = 1;
        k := BASE;
        while true {
            if input_idx == input.count return false;
            c := input[input_idx]; input_idx += 1;
            ok, digit := drs_decode_punycode_digit(c);
            if !ok return false;
            if digit > (MAX - i) / w return false;
            i += digit * w;
            t: u64;
            if k <= bias t = TMIN;
            else if k >= bias + TMAX t = TMAX;
            else t = k - bias;
            if digit < t break;
            if w > MAX / (BASE - t) return false;
            w *= BASE - t;
            k += BASE;
        }
        num_points := cast(u64) (out.count - output_size) / 4 + 1;
        // Adapt
        delta := (i - old_i) / damp;
        delta += delta / num_points;
        damp = 2;
        kk: u64 = 0;
        while delta > (BASE - TMIN) * TMAX / 2 { delta /= BASE - TMIN; kk += BASE; }
        bias = kk + (((BASE - TMIN + 1) * delta) / (delta + SKEW));
        if i / num_points > MAX - n return false;
        n += i / num_points;
        i = i % num_points;
        utf8: [4] u8;
        if !drs_encode_utf8(n, *utf8) return false;
        at := output_size + cast(s64) i * 4;
        old := out.count;
        array_resize(out, old + 4, initialize = false);
        for < j: at..old - 1 out.*[j + 4] = out.*[j];
        for j: 0..3 out.*[at + j] = utf8[j];
        i += 1;
    }
    // removeNullBytes
    w := output_size;
    for j: output_size..out.count - 1 if out.*[j] != 0 { out.*[w] = out.*[j]; w += 1; }
    out.count = w;
    return true;
}

drs_print_identifier :: (d: *Drs, name: string, punycode: bool) {
    if d.error || !d.print return;
    if punycode { if !drs_decode_punycode(name, *d.out) d.error = true; }
    else drs_print(d, name);
}

drs_look :: (d: *Drs) -> u8 {
    if d.error || d.position >= cast(u64) d.input.count return 0;
    return d.input[d.position];
}

drs_consume :: (d: *Drs) -> u8 {
    if d.error || d.position >= cast(u64) d.input.count { d.error = true; return 0; }
    c := d.input[d.position];
    d.position += 1;
    return c;
}

drs_consume_if :: (d: *Drs, c: u8) -> bool {
    if d.error || d.position >= cast(u64) d.input.count || d.input[d.position] != c return false;
    d.position += 1;
    return true;
}

drs_add_assign :: (d: *Drs, a: *u64, b: u64) -> bool {
    if a.* > 0xFFFF_FFFF_FFFF_FFFF - b { d.error = true; return false; }
    a.* += b;
    return true;
}

drs_mul_assign :: (d: *Drs, a: *u64, b: u64) -> bool {
    if b != 0 && a.* > 0xFFFF_FFFF_FFFF_FFFF / b { d.error = true; return false; }
    a.* *= b;
    return true;
}
