// sys::path: port of the part of llvm/lib/Support/Path.cpp that passes use (find_first_component, filename_pos,
// root_dir_start, parent_path_end, root_name / has_root_name / root_path, filename, remove_filename, append, native,
// remove_dots) for the posix (win = false) and windows_backslash styles. No `native` style: callers pick one.
import std;

fn sp_is_sep(c: u8, win: bool) -> bool { c == '/' || (win && c == '\\') }
fn sp_pref_sep(win: bool) -> u8 { if win { '\\' } else { '/' } }
fn sp_find_sep(s: const u8[:], from: i64, win: bool) -> i64 {
    var i = from;
    while i < s.len { if sp_is_sep(s[i], win) { return i; } i++; }
    return -1;
}
fn sp_is_alpha(c: u8) -> bool { (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') }

// find_first_component: the length of the first component
fn sp_first_component_len(p: const u8[:], win: bool) -> i64 {
    if p.len == 0 { return 0; }
    if win && p.len >= 2 && sp_is_alpha(p[0]) && p[1] == ':' { return 2; }
    if p.len > 2 && sp_is_sep(p[0], win) && p[0] == p[1] && !sp_is_sep(p[2], win) {
        let e = sp_find_sep(p, 2, win);
        return if e < 0 { p.len } else { e };
    }
    if sp_is_sep(p[0], win) { return 1; }
    let e = sp_find_sep(p, 0, win);
    return if e < 0 { p.len } else { e };
}
fn sp_filename_pos(s: const u8[:], win: bool) -> i64 {
    if s.len > 0 && sp_is_sep(s[s.len - 1], win) { return s.len - 1; }
    var pos: i64 = -1;
    var i = s.len - 1;
    while i >= 0 { if sp_is_sep(s[i], win) { pos = i; break; } i--; }
    if win && pos < 0 {
        i = s.len - 1;
        while i >= 0 { if s[i] == ':' { pos = i; break; } i--; }
    }
    if pos < 0 || (pos == 1 && sp_is_sep(s[0], win)) { return 0; }
    return pos + 1;
}
fn sp_root_dir_start(s: const u8[:], win: bool) -> i64 {
    if win && s.len > 2 && s[1] == ':' && sp_is_sep(s[2], win) { return 2; }
    if s.len > 3 && sp_is_sep(s[0], win) && s[0] == s[1] && !sp_is_sep(s[2], win) { return sp_find_sep(s, 2, win); }
    if s.len > 0 && sp_is_sep(s[0], win) { return 0; }
    return -1;
}
fn sp_parent_path_end(p: const u8[:], win: bool) -> i64 {
    var end_pos = sp_filename_pos(p, win);
    let was_sep = p.len > 0 && sp_is_sep(p[end_pos], win);
    let root = sp_root_dir_start(p, win);
    while end_pos > 0 && (root < 0 || end_pos > root) && sp_is_sep(p[end_pos - 1], win) { end_pos--; }
    if end_pos == root && !was_sep { return root + 1; }
    return end_pos;
}
// root_name length (0 = none)
fn sp_root_name_len(p: const u8[:], win: bool) -> i64 {
    if p.len == 0 { return 0; }
    let n = sp_first_component_len(p, win);
    let has_net = n > 2 && sp_is_sep(p[0], win) && p[1] == p[0];
    let has_drive = win && n > 0 && p[n - 1] == ':';
    return if has_net || has_drive { n } else { 0 };
}
fn sp_has_root_name(p: const u8[:], win: bool) -> bool { sp_root_name_len(p, win) > 0 }
fn sp_root_path_len(p: const u8[:], win: bool) -> i64 {
    if p.len == 0 { return 0; }
    let n = sp_first_component_len(p, win);
    let has_net = n > 2 && sp_is_sep(p[0], win) && p[1] == p[0];
    let has_drive = win && n > 0 && p[n - 1] == ':';
    if has_net || has_drive {
        if n < p.len && sp_is_sep(p[n], win) { return n + 1; }
        return n;
    }
    if sp_is_sep(p[0], win) { return n; }
    return 0;
}
// filename: *rbegin(path)
fn sp_filename(p: const u8[:], win: bool) -> u8[] {
    let root = sp_root_dir_start(p, win);
    var end_pos = p.len;
    while end_pos > 0 && (end_pos - 1) != root && sp_is_sep(p[end_pos - 1], win) { end_pos--; }
    if p.len > 0 && sp_is_sep(p[p.len - 1], win) && (root < 0 || end_pos - 1 > root) { return str("."); }
    let st = sp_filename_pos(p[..end_pos], win);
    return str(p[st..end_pos]);
}
fn sp_remove_filename(p: const u8[:], win: bool) -> u8[] {
    let e = sp_parent_path_end(p, win);
    if e < 0 { return str(p); }
    return str(p[..e]);
}
// append(path, style, component)
fn sp_append(p: const u8[:], comp: const u8[:], win: bool) -> u8[] {
    if p.len > 0 && sp_is_sep(p[p.len - 1], win) {
        var loc: i64 = 0;
        while loc < comp.len && sp_is_sep(comp[loc], win) { loc++; }
        return str(p, comp[loc..]);
    }
    let comp_has_sep = comp.len > 0 && sp_is_sep(comp[0], win);
    if !comp_has_sep && !(p.len == 0 || sp_has_root_name(comp, win)) {
        var b: u8[>..] = [];
        b.append(p); b.push(sp_pref_sep(win)); b.append(comp);
        return str(b[..]);
    }
    return str(p, comp);
}
// native(path, style)
fn sp_native(p: const u8[:], win: bool) -> u8[] {
    var b: u8[>..] = [];
    b.append(p);
    if b.len == 0 { return str(b[..]); }
    if win {
        for i in b.len { if sp_is_sep(b[i], true) { b[i] = '\\'; } }
        if b[0] == '~' && (b.len == 1 || sp_is_sep(b[1], true)) { fatal("sys::path::native: expanding '~' (the home directory) is not supported"); }
    } else {
        for i in b.len { if b[i] == '\\' { b[i] = '/'; } }
    }
    return str(b[..]);
}
// remove_dots(path, remove_dot_dot, style)
fn sp_remove_dots(p: const u8[:], remove_dot_dot: bool, win: bool) -> u8[] {
    var needs_change = false;
    var cs: i64[>..<] = [];     // component (start, end) pairs in p
    let rl = sp_root_path_len(p, win);
    let absolute = rl > 0;
    var at = rl;
    let pref = sp_pref_sep(win);
    while at < p.len {
        var ns = sp_find_sep(p, at, win);
        if ns < 0 { ns = p.len; }
        let c0 = at;
        let c1 = ns;
        at = ns;
        if at < p.len {
            needs_change = needs_change || p[at] != pref;
            at++;
            needs_change = needs_change || at >= p.len;
        }
        let comp = p[c0..c1];
        if comp.len == 0 || comp == "." { needs_change = true; }
        else if remove_dot_dot && comp == ".." {
            needs_change = true;
            if cs.len > 0 && p[cs[cs.len - 2]..cs[cs.len - 1]] != ".." { cs.pop(); cs.pop(); }
            else if !absolute { cs.push(c0); cs.push(c1); }
        } else { cs.push(c0); cs.push(c1); }
    }
    let root = p[..rl];
    var buf: u8[>..] = [];
    if win { buf.append(sp_native(root, true)); } else { buf.append(root); }
    needs_change = needs_change || root != buf[..];
    if !needs_change { return str(p); }
    var out: u8[>..] = [];
    out.append(buf);
    var k: i64 = 0;
    while k < cs.len {
        if k > 0 { out.push(pref); }
        out.append(p[cs[k]..cs[k + 1]]);
        k += 2;
    }
    return str(out[..]);
}
