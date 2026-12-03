// llvm::dlangDemangle: a port of llvm/lib/Demangle/DLangDemangle.cpp. LLVM threads a std::string_view `Mangled`
// through every routine and signals an error by setting it to {} (a null view); every view is a suffix of the
// mangled name (a back reference is a `const char *`, so its view runs to the terminating NUL). Here a view is the
// start offset into `str` with -1 for the null view.

Ddl :: struct {   // DLangDemangle.cpp's Demangler
    str: string;
    last_backref: s64;
}

DDL_NULL :: -1;

llvm_dlang_demangle :: (mangled: string) -> (string, bool) {
    if mangled.count == 0 || !begins_with(mangled, "_D") return "", false;
    out: [..] u8; out.allocator = temp;
    if mangled == "_Dmain" {
        ddl_put(*out, "D main");
    } else {
        d: Ddl; d.str = mangled; d.last_backref = mangled.count;
        m := 0;
        ddl_parse_mangle(*d, *out, *m);
        // `M == nullptr || *M != '\0'`: the whole name must have been consumed
        if m == DDL_NULL || m != mangled.count return "", false;
    }
    if out.count == 0 return "", false;
    r: string; r.data = out.data; r.count = out.count;
    return r, true;
}

ddl_put :: (out: *[..] u8, s: string) { for i: 0..s.count - 1 array_add(out, s[i]); }
ddl_empty :: (d: *Ddl, m: s64) -> bool { return m == DDL_NULL || m >= d.str.count; }
ddl_len :: (d: *Ddl, m: s64) -> s64 { return ifx m == DDL_NULL then 0 else d.str.count - m; }
ddl_isdigit :: (c: u8) -> bool { return c >= #char "0" && c <= #char "9"; }
ddl_isalpha :: (c: u8) -> bool { return (c >= #char "a" && c <= #char "z") || (c >= #char "A" && c <= #char "Z"); }
ddl_starts_with :: (d: *Ddl, m: s64, s: string) -> bool {
    if m == DDL_NULL || ddl_len(d, m) < s.count return false;
    return slice(d.str, m, s.count) == s;
}

// <number> ::= <digit>+ (at most UINT_MAX, and must be followed by something)
ddl_decode_number :: (d: *Ddl, m: *s64, ret: *u64) {
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return; }
    if !ddl_isdigit(d.str[m.*]) { m.* = DDL_NULL; return; }
    val: u64 = 0;
    while true {
        digit := cast(u64) (d.str[m.*] - #char "0");
        if val > (0xFFFF_FFFF - digit) / 10 { m.* = DDL_NULL; return; }
        val = val * 10 + digit;
        m.* += 1;
        if ddl_empty(d, m.*) || !ddl_isdigit(d.str[m.*]) break;
    }
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return; }
    ret.* = val;
}

// <backref-pos> ::= [A-Z]* [a-z]  (base 26)
ddl_decode_backref_pos :: (d: *Ddl, m: *s64, ret: *s64) -> bool {
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return false; }
    val: u64 = 0;
    while !ddl_empty(d, m.*) && ddl_isalpha(d.str[m.*]) {
        if val > (cast(u64) 0xFFFF_FFFF_FFFF_FFFF - 25) / 26 break;
        val *= 26;
        c := d.str[m.*];
        if c >= #char "a" && c <= #char "z" {
            val += cast(u64) (c - #char "a");
            if cast,no_check(s64) val <= 0 break;
            ret.* = cast,no_check(s64) val;
            m.* += 1;
            return true;
        }
        val += cast(u64) (c - #char "A");
        m.* += 1;
    }
    m.* = DDL_NULL;
    return false;
}

// <backref> ::= Q <backref-pos>; the result is the view starting <backref-pos> bytes before the Q
ddl_decode_backref :: (d: *Ddl, m: *s64, ret: *s64) -> bool {
    ret.* = DDL_NULL;
    qpos := m.*;
    m.* += 1;
    ref_pos: s64;
    if !ddl_decode_backref_pos(d, m, *ref_pos) { m.* = DDL_NULL; return false; }
    if ref_pos > qpos { m.* = DDL_NULL; return false; }
    ret.* = qpos - ref_pos;
    return true;
}

ddl_parse_symbol_backref :: (d: *Ddl, out: *[..] u8, m: *s64) {
    len: u64;
    backref: s64;
    if !ddl_decode_backref(d, m, *backref) { m.* = DDL_NULL; return; }
    ddl_decode_number(d, *backref, *len);
    if ddl_empty(d, backref) || cast(u64) ddl_len(d, backref) < len { m.* = DDL_NULL; return; }
    ddl_parse_lname(d, out, *backref, len);
    if ddl_empty(d, backref) m.* = DDL_NULL;
}

ddl_parse_type_backref :: (d: *Ddl, out: *[..] u8, m: *s64) {
    // a type back reference must point before the start of the type that is being demangled (no recursion)
    if m.* >= d.last_backref { m.* = DDL_NULL; return; }
    save_ref_pos := d.last_backref;
    d.last_backref = m.*;
    backref: s64;
    if !ddl_decode_backref(d, m, *backref) { m.* = DDL_NULL; return; }
    if ddl_empty(d, backref) { m.* = DDL_NULL; return; }
    if !ddl_parse_type(d, out, *backref) m.* = DDL_NULL;
    d.last_backref = save_ref_pos;
    if ddl_empty(d, backref) m.* = DDL_NULL;
}

ddl_is_symbol_name :: (d: *Ddl, m_in: s64) -> bool {
    m := m_in;
    qref := m;
    if ddl_isdigit(d.str[m]) return true;
    if d.str[m] != #char "Q" return false;
    m += 1;
    ret: s64;
    valid := ddl_decode_backref_pos(d, *m, *ret);
    if !valid || ret > qref return false;
    return ddl_isdigit(d.str[qref - ret]);
}

// <mangled-name> ::= _D <qualified-name> <type-function-no-return>?
ddl_parse_mangle :: (d: *Ddl, out: *[..] u8, m: *s64) {
    m.* += 2;
    ddl_parse_qualified(d, out, m);
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return; }
    if d.str[m.*] == #char "Z" {
        m.* += 1;
    } else {
        type_buf: [..] u8; type_buf.allocator = temp;
        if !ddl_parse_type(d, *type_buf, m) {
            m.* = DDL_NULL;
        } else if type_buf.count > 0 {
            old := out.count;
            array_resize(out, old + type_buf.count + 1, initialize = false);
            for < j: 0..old - 1 out.*[j + type_buf.count + 1] = out.*[j];
            for j: 0..type_buf.count - 1 out.*[j] = type_buf[j];
            out.*[type_buf.count] = #char " ";
        }
    }
}

// <qualified-name> ::= <symbol-name> | <symbol-name> <qualified-name>
ddl_parse_qualified :: (d: *Ddl, out: *[..] u8, m: *s64) {
    not_first := false;
    while true {
        if !ddl_empty(d, m.*) && d.str[m.*] == #char "0" {
            // skip over anonymous symbols
            while !ddl_empty(d, m.*) && d.str[m.*] == #char "0" m.* += 1;
        } else {
            if not_first array_add(out, #char ".");
            not_first = true;
            ddl_parse_identifier(d, out, m);
        }
        if !(!ddl_empty(d, m.*) && ddl_is_symbol_name(d, m.*)) break;
    }
}

// <symbol-name> ::= <lname> | <template-instance-name>
ddl_parse_identifier :: (d: *Ddl, out: *[..] u8, m: *s64) {
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return; }
    if d.str[m.*] == #char "Q" { ddl_parse_symbol_backref(d, out, m); return; }
    len: u64;
    ddl_decode_number(d, m, *len);
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return; }
    if !len || cast(u64) ddl_len(d, m.*) < len { m.* = DDL_NULL; return; }
    // a compiler-generated name __S<number> (a local symbol) is skipped
    if len >= 4 && ddl_starts_with(d, m.*, "__S") {
        suffix_len := cast(u64) ddl_len(d, m.*) - len;
        p := m.* + 3;
        while cast(u64) ddl_len(d, p) > suffix_len && ddl_isdigit(d.str[p]) p += 1;
        if cast(u64) ddl_len(d, p) == suffix_len {
            m.* += cast(s64) len;
            ddl_parse_identifier(d, out, m);
            return;
        }
    }
    ddl_parse_lname(d, out, m, len);
}

ddl_parse_type :: (d: *Ddl, out: *[..] u8, m: *s64) -> bool {
    if ddl_empty(d, m.*) { m.* = DDL_NULL; return false; }
    c := d.str[m.*];
    s := "";
    if c == {
      case #char "i"; s = "int";
      case #char "v"; s = "void";
      case #char "a"; s = "char";
      case #char "b"; s = "bool";
      case #char "c"; s = "creal";
      case #char "d"; s = "double";
      case #char "e"; s = "real";
      case #char "f"; s = "float";
      case #char "g"; s = "byte";
      case #char "h"; s = "ubyte";
      case #char "j"; s = "ireal";
      case #char "k"; s = "uint";
      case #char "l"; s = "long";
      case #char "m"; s = "ulong";
      case #char "n"; m.* += 1; return true;   // typeof(null), no output
      case #char "o"; s = "ifloat";
      case #char "p"; s = "idouble";
      case #char "q"; s = "cfloat";
      case #char "r"; s = "cdouble";
      case #char "s"; s = "short";
      case #char "t"; s = "ushort";
      case #char "u"; s = "wchar";
      case #char "w"; s = "dchar";
      case #char "z";
        if ddl_len(d, m.*) < 2 { m.* = DDL_NULL; return false; }
        if d.str[m.* + 1] == #char "i" { m.* += 2; ddl_put(out, "cent"); return true; }
        if d.str[m.* + 1] == #char "k" { m.* += 2; ddl_put(out, "ucent"); return true; }
        m.* = DDL_NULL; return false;
      case #char "N";
        if ddl_len(d, m.*) < 2 { m.* = DDL_NULL; return false; }
        if d.str[m.* + 1] == #char "n" { m.* += 2; ddl_put(out, "noreturn"); return true; }
        m.* = DDL_NULL; return false;
      case #char "Q";
        ddl_parse_type_backref(d, out, m);
        return true;
      case;
        m.* = DDL_NULL; return false;
    }
    m.* += 1;
    ddl_put(out, s);
    return true;
}

// <lname> ::= <number> <name>; a few special names print as a prefix replacing the '.' printed before them
ddl_parse_lname :: (d: *Ddl, out: *[..] u8, m: *s64, len: u64) {
    special := "";
    if len == {
      case 6;
        if ddl_starts_with(d, m.*, "__initZ") special = "initializer for ";
        else if ddl_starts_with(d, m.*, "__vtblZ") special = "vtable for ";
      case 7; if ddl_starts_with(d, m.*, "__ClassZ") special = "ClassInfo for ";
      case 11; if ddl_starts_with(d, m.*, "__InterfaceZ") special = "Interface for ";
      case 12; if ddl_starts_with(d, m.*, "__ModuleInfoZ") special = "ModuleInfo for ";
    }
    if special.count {
        old := out.count;
        array_resize(out, old + special.count, initialize = false);
        for < j: 0..old - 1 out.*[j + special.count] = out.*[j];
        for j: 0..special.count - 1 out.*[j] = special[j];
        out.count -= 1;
        m.* += cast(s64) len;
        return;
    }
    if m.* != DDL_NULL {
        n := min(cast(s64) len, ddl_len(d, m.*));
        ddl_put(out, slice(d.str, m.*, n));
        m.* += n;   // remove_prefix: len never exceeds the view here
    }
}
