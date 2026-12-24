// The part of the ModuleSummaryIndex that the LowerTypeTests / WholeProgramDevirt command-line test modes read and
// write (-lowertypetests-read-summary / -write-summary, -wholeprogramdevirt-read-summary / -write-summary), in its
// YAML form. Ports of:
//   llvm/include/llvm/IR/ModuleSummaryIndexYAML.h  (MappingTraits<ModuleSummaryIndex> and the traits it uses)
//   llvm/lib/Support/YAMLTraits.cpp  (yaml::Output: the state stack, newLineCheck, paddedKey, flow sequences with
//     the wrap column 70; needsQuotes / isNumeric of YAMLTraits.h; Input::keys() iterating a StringMap)
//   llvm/include/llvm/IR/ModuleSummaryIndex.h  (isGUIDLive, getTypeIdSummary, getOrInsertTypeIdSummary,
//     CfiFunctionIndex)
// The reader is a small block / flow YAML parser for the subset these files use (block mappings and sequences, flow
// sequences and mappings on one line, plain and single-quoted scalars, comments, `---` / `...`); anything else fails
// loudly, as do bitcode summaries. jai's module_summary.jai / summary_yaml_writer.jai were the map.
import std;
import os;
import ir;
import md5;
import scev;
import mergefunc;

fn sy_fatal(msg: const u8[:]) {
    write_stderr(str("opt: ", msg, "\n"));
    exit(1);
}

// ---------------------------------------------------------------------------------------------
// YAML tree: nodes (0 null, 1 scalar, 2 mapping, 3 sequence) with linked entries (key string id or -1, value)

let YK_NULL: u8 = 0;
let YK_SCALAR: u8 = 1;
let YK_MAP: u8 = 2;
let YK_SEQ: u8 = 3;
var yn_kind: u8[>..<];
var yn_str: i32[>..<];
var yn_first: i32[>..<];
var yn_last: i32[>..<];
var ye_key: i32[>..<];
var ye_val: i32[>..<];
var ye_next: i32[>..<];

// the lines of the document: indentation, text range in ys_text, line number
var ys_text: u8[>..];
var yl_indent: i64[>..<];
var yl_at: i64[>..<];
var yl_len: i64[>..<];
var yl_no: i64[>..<];
var ys_pos: i64 = 0;
var ys_file: u8[>..];
var ys_buf: u8[>..];

recursive fn ys_error(lineno: i64, msg: const u8[:]) {
    sy_fatal(str(ys_file, ": line ", lineno, ": YAML: ", msg));
}

recursive fn yn_new(k: u8) -> i32 {
    yn_kind.push(k);
    yn_str.push(-1);
    yn_first.push(-1);
    yn_last.push(-1);
    return (yn_kind.len - 1) as i32;
}
recursive fn yn_add(n: i32, key: i32, v: i32) {
    ye_key.push(key);
    ye_val.push(v);
    ye_next.push(-1);
    let e = (ye_key.len - 1) as i32;
    if yn_last[n] >= 0 { ye_next[yn_last[n]] = e; } else { yn_first[n] = e; }
    yn_last[n] = e;
}

fn ys_is_space(c: u8) -> bool { c == ' ' || c == '\t' || c == '\r' }
recursive fn ys_line(i: i64) -> const u8[:] { ys_text[yl_at[i]..yl_at[i] + yl_len[i]] }

// Strip a trailing `# comment` (a '#' at the start or after whitespace, outside quotes): the new length
fn ys_strip_comment(s: const u8[:]) -> i64 {
    var q: u8 = 0;
    for c, i in s {
        if q != 0 { if c == q { q = 0; } continue; }
        if c == '\'' || c == '"' { q = c; continue; }
        if c == '#' && (i == 0 || s[i - 1] == ' ' || s[i - 1] == '\t') { return i as i64; }
    }
    return s.len;
}
recursive fn ys_trim(s: const u8[:]) -> const u8[:] {
    var a: i64 = 0;
    var b = s.len;
    while a < b && ys_is_space(s[a]) { a++; }
    while b > a && ys_is_space(s[b - 1]) { b--; }
    return s[a..b];
}
// A scalar's value (single quotes: '' is a quote; double quotes without escapes) as a string id
recursive fn ys_unquote(s: const u8[:], lineno: i64) -> i32 {
    if s.len >= 2 && s[0] == '\'' && s[s.len - 1] == '\'' {
        ys_buf.clear();
        var i: i64 = 1;
        while i < s.len - 1 {
            if s[i] == '\'' && i + 1 < s.len - 1 && s[i + 1] == '\'' { ys_buf.push('\''); i += 2; continue; }
            ys_buf.push(s[i]);
            i++;
        }
        return intern(ys_buf);
    }
    if s.len >= 2 && s[0] == '"' && s[s.len - 1] == '"' {
        for c in s[1..s.len - 1] { if c == '\\' { ys_error(lineno, "escape sequences in double-quoted scalars are not supported"); } }
        return intern(s[1..s.len - 1]);
    }
    return intern(s);
}
// The ':' that ends a mapping key (followed by a space or the end), outside quotes and flow collections; -1 if none
recursive fn ys_key_colon(s: const u8[:]) -> i64 {
    var q: u8 = 0;
    var depth: i64 = 0;
    for c, i in s {
        if q != 0 { if c == q { q = 0; } continue; }
        if c == '\'' || c == '"' { q = c; continue; }
        if c == '[' || c == '{' { depth++; }
        if c == ']' || c == '}' { depth--; }
        if c == ':' && depth == 0 && (i + 1 == s.len || s[i + 1] == ' ') { return i as i64; }
    }
    return -1;
}
recursive fn ys_is_seq_item(t: const u8[:]) -> bool { t.len >= 1 && t[0] == '-' && (t.len == 1 || t[1] == ' ') }

// Flow collections: parsed from ys_fl (the line text) at ys_fp
var ys_fl: u8[>..];
var ys_fp: i64 = 0;
recursive fn ys_skip_ws() { while ys_fp < ys_fl.len && (ys_fl[ys_fp] == ' ' || ys_fl[ys_fp] == '\t') { ys_fp++; } }
// a flow scalar ends at ',', ']', '}' (and ':' for keys)
recursive fn ys_flow_scalar(lineno: i64, is_key: bool) -> i32 {
    ys_skip_ws();
    if ys_fp < ys_fl.len && (ys_fl[ys_fp] == '\'' || ys_fl[ys_fp] == '"') {
        let qc = ys_fl[ys_fp];
        var i = ys_fp + 1;
        while i < ys_fl.len && ys_fl[i] != qc { i++; }
        if i >= ys_fl.len { ys_error(lineno, "unterminated quoted scalar"); }
        let st = ys_fp;
        ys_fp = i + 1;
        return ys_unquote(ys_fl[st..i + 1], lineno);
    }
    var i = ys_fp;
    while i < ys_fl.len {
        let ch = ys_fl[i];
        if ch == ',' || ch == ']' || ch == '}' { break; }
        if is_key && ch == ':' { break; }
        i++;
    }
    let st = ys_fp;
    ys_fp = i;
    return intern(ys_trim(ys_fl[st..i]));
}
recursive fn ys_flow(lineno: i64) -> i32 {
    ys_skip_ws();
    let open = ys_fl[ys_fp];
    ys_fp++;
    let close: u8 = if open == '[' { ']' } else { '}' };
    let n = yn_new(if open == '[' { YK_SEQ } else { YK_MAP });
    loop {
        ys_skip_ws();
        if ys_fp >= ys_fl.len { ys_error(lineno, "unterminated flow collection (multi-line flow collections are not supported)"); }
        if ys_fl[ys_fp] == close { ys_fp++; break; }
        var key: i32 = -1;
        if open == '{' {
            key = ys_flow_scalar(lineno, true);
            ys_skip_ws();
            if ys_fp >= ys_fl.len || ys_fl[ys_fp] != ':' { ys_error(lineno, "expected ':' in a flow mapping"); }
            ys_fp++;
        }
        ys_skip_ws();
        var v: i32 = -1;
        if ys_fp < ys_fl.len && (ys_fl[ys_fp] == '[' || ys_fl[ys_fp] == '{') {
            v = ys_flow(lineno);
        } else {
            let t = ys_flow_scalar(lineno, false);
            let ts = sbytes(t);
            if ts.len == 0 || ts == "null" || ts == "~" { v = yn_new(YK_NULL); }
            else { v = yn_new(YK_SCALAR); yn_str[v] = t; }
        }
        yn_add(n, key, v);
        ys_skip_ws();
        if ys_fp < ys_fl.len && ys_fl[ys_fp] == ',' { ys_fp++; continue; }
        if ys_fp < ys_fl.len && ys_fl[ys_fp] == close { ys_fp++; break; }
        ys_error(lineno, "expected ',' or the end of a flow collection");
    }
    return n;
}

recursive fn ys_scalar(s0: const u8[:], lineno: i64) -> i32 {
    let s = ys_trim(s0);
    if s.len == 0 || s == "null" || s == "~" || s == "Null" || s == "NULL" { return yn_new(YK_NULL); }
    let c = s[0];
    if c == '[' || c == '{' {
        ys_fl.clear();
        ys_fl.append(s);
        ys_fp = 0;
        let n = ys_flow(lineno);
        if ys_trim(ys_fl[ys_fp..]).len > 0 { ys_error(lineno, "unexpected text after a flow collection"); }
        return n;
    }
    if c == '|' || c == '>' || c == '&' || c == '*' || c == '!' { ys_error(lineno, str("unsupported YAML construct '", s, "'")); }
    let n = yn_new(YK_SCALAR);
    yn_str[n] = ys_unquote(s, lineno);
    return n;
}

recursive fn ys_block(min_indent: i64) -> i32 {
    if ys_pos >= yl_indent.len { return yn_new(YK_NULL); }
    let ind = yl_indent[ys_pos];
    if ind < min_indent { return yn_new(YK_NULL); }
    if ys_is_seq_item(ys_line(ys_pos)) {
        let n = yn_new(YK_SEQ);
        while ys_pos < yl_indent.len {
            if yl_indent[ys_pos] != ind || !ys_is_seq_item(ys_line(ys_pos)) { break; }
            let lineno = yl_no[ys_pos];
            var k: i64 = 1;
            while k < yl_len[ys_pos] && ys_text[yl_at[ys_pos] + k] == ' ' { k++; }
            let rest_at = yl_at[ys_pos] + k;
            let rest_len = yl_len[ys_pos] - k;
            let rest = ys_text[rest_at..rest_at + rest_len];
            var item: i32 = -1;
            if rest_len == 0 {
                ys_pos++;
                item = ys_block(ind + 1);
            } else if ys_is_seq_item(rest) || ys_key_colon(rest) >= 0 {
                // the item's content continues as a block at the column of `rest`
                yl_indent[ys_pos] = ind + k;
                yl_at[ys_pos] = rest_at;
                yl_len[ys_pos] = rest_len;
                item = ys_block(ind + k);
            } else {
                ys_pos++;
                item = ys_scalar(rest, lineno);
            }
            yn_add(n, -1, item);
        }
        return n;
    }
    let c = ys_key_colon(ys_line(ys_pos));
    if c < 0 {
        if ys_pos + 1 < yl_indent.len && yl_indent[ys_pos + 1] > ind { ys_error(yl_no[ys_pos], "multi-line scalars are not supported"); }
        ys_pos++;
        return ys_scalar(ys_line(ys_pos - 1), yl_no[ys_pos - 1]);
    }
    let n = yn_new(YK_MAP);
    while ys_pos < yl_indent.len {
        let cur = ys_pos;
        if yl_indent[cur] < ind { break; }
        if yl_indent[cur] > ind { ys_error(yl_no[cur], "bad indentation"); }
        let text = ys_line(cur);
        if ys_is_seq_item(text) { break; }
        let cc = ys_key_colon(text);
        if cc < 0 { ys_error(yl_no[cur], "expected a mapping key"); }
        let key = ys_unquote(ys_trim(text[..cc]), yl_no[cur]);
        let vat = yl_at[cur] + cc + 1;
        let vlen = yl_len[cur] - cc - 1;
        ys_pos++;
        var v: i32 = -1;
        if ys_trim(ys_text[vat..vat + vlen]).len == 0 {
            if ys_pos < yl_indent.len && yl_indent[ys_pos] > ind { v = ys_block(ind + 1); }
            else if ys_pos < yl_indent.len && yl_indent[ys_pos] == ind && ys_is_seq_item(ys_line(ys_pos)) { v = ys_block(ind); }
            else { v = yn_new(YK_NULL); }
        } else {
            v = ys_scalar(ys_text[vat..vat + vlen], yl_no[cur]);
        }
        var e = yn_first[n];
        while e >= 0 { if ye_key[e] == key { ys_error(yl_no[cur], str("duplicated mapping key '", sbytes(key), "'")); } e = ye_next[e]; }
        yn_add(n, key, v);
    }
    return n;
}

fn ys_parse(path: const u8[:]) -> i32 {
    yn_kind.clear(); yn_str.clear(); yn_first.clear(); yn_last.clear();
    ye_key.clear(); ye_val.clear(); ye_next.clear();
    yl_indent.clear(); yl_at.clear(); yl_len.clear(); yl_no.clear();
    ys_pos = 0;
    ys_file.clear();
    ys_file.append(path);
    var lineno: i64 = 0;
    var docs = 0;
    var b: i64 = 0;
    while b < ys_text.len {
        lineno++;
        var e = b;
        while e < ys_text.len && ys_text[e] != '\n' { e++; }
        var len = e - b;
        if len > 0 && ys_text[b + len - 1] == '\r' { len--; }
        let line = ys_text[b..b + len];
        let start = b;
        b = e + 1;
        let tl = ys_trim(line);
        for c in line { if c == '\t' && tl.len > 0 && tl[0] != '#' { ys_error(lineno, "tabs are not supported"); } }
        let sl = ys_strip_comment(line);
        let s = line[..sl];
        if ys_trim(s).len == 0 { continue; }
        if starts_with(s, "---") {
            docs++;
            if docs > 1 { ys_error(lineno, "multiple documents are not supported"); }
            if ys_trim(s[3..]).len > 0 { ys_error(lineno, "content after '---' is not supported"); }
            continue;
        }
        if starts_with(s, "...") { break; }
        var ind: i64 = 0;
        while ind < s.len && s[ind] == ' ' { ind++; }
        let t = ys_trim(s[ind..]);
        // the trimmed text's offset in the line
        var a = ind;
        while a < s.len && ys_is_space(s[a]) { a++; }
        yl_indent.push(ind);
        yl_at.push(start + a);
        yl_len.push(t.len);
        yl_no.push(lineno);
    }
    if yl_indent.len == 0 { return yn_new(YK_NULL); }
    let root = ys_block(0);
    if ys_pos < yl_indent.len { ys_error(yl_no[ys_pos], "unexpected content"); }
    return root;
}

// ---------------------------------------------------------------------------------------------
// The index

// GlobalValueMap entries in insertion order (GUID -> index + 1 in sg_map)
var sg_guid: u64[>..<];
var sg_map = hm_new();
// GlobalValueSummaryYaml per summary
var ss_gv: i32[>..<];
var ss_linkage: u64[>..<];
var ss_vis: u64[>..<];
var ss_nei: bool[>..<];
var ss_live: bool[>..<];
var ss_local: bool[>..<];
var ss_cah: bool[>..<];
var ss_import: u64[>..<];
var ss_norename: bool[>..<];
var ss_alias: bool[>..<];
var ss_aliasee: u64[>..<];
var ss_aliasee_has: bool[>..<];      // fixAliaseeLinks found a summary for the aliasee
var ss_refs_at: i32[>..<];
var ss_refs_n: i32[>..<];
var ss_tt_at: i32[>..<];
var ss_tt_n: i32[>..<];
var ss_vc_at: i32[>..<];             // 4 vcall lists: TypeTestAssume, TypeCheckedLoad, and their Const forms
var ss_vc_n: i32[>..<];              // (4 entries per summary)
var su64: u64[>..<];                 // pool: refs, type tests, const vcall args
// VFuncId / ConstVCall pool
var sv_guid: u64[>..<];
var sv_off: u64[>..<];
var sv_args_at: i32[>..<];
var sv_nargs: i32[>..<];

// TypeIdMap (std::multimap by GUID; st_order keeps that order)
var st_name: i32[>..<];
var st_guid: u64[>..<];
var st_kind: u8[>..<];               // TypeTestResolution::Kind: Unsat, ByteArray, Inline, Single, AllOnes, Unknown
var st_smbw: u64[>..<];
var st_align: u64[>..<];
var st_sizem1: u64[>..<];
var st_bitmask: u64[>..<];
var st_inline: u64[>..<];
var st_order: i32[>..<];
let TTK_UNSAT: u8 = 0;
let TTK_BYTEARRAY: u8 = 1;
let TTK_INLINE: u8 = 2;
let TTK_SINGLE: u8 = 3;
let TTK_ALLONES: u8 = 4;
let TTK_UNKNOWN: u8 = 5;
// WPDRes entries (std::map by offset per type id)
var sw_tid: i32[>..<];
var sw_off: u64[>..<];
var sw_kind: u8[>..<];               // Indir, SingleImpl, BranchFunnel
var sw_name: i32[>..<];
let WRK_INDIR: u8 = 0;
let WRK_SINGLE_IMPL: u8 = 1;
let WRK_BRANCH_FUNNEL: u8 = 2;
// ResByArg entries (std::map by the argument vector per WPDRes)
var sb_w: i32[>..<];
var sb_args_at: i32[>..<];
var sb_nargs: i32[>..<];
var sb_kind: u8[>..<];               // Indir, UniformRetVal, UniqueRetVal, VirtualConstProp
var sb_info: u64[>..<];
var sb_byte: u64[>..<];
var sb_bit: u64[>..<];
let BAK_INDIR: u8 = 0;
let BAK_UNIFORM: u8 = 1;
let BAK_UNIQUE: u8 = 2;
let BAK_VCP: u8 = 3;

var sy_dead_stripping: bool = false;   // WithGlobalValueDeadStripping
var sy_cfi_def_name: i32[>..<];
var sy_cfi_def_guid: u64[>..<];
var sy_cfi_decl_name: i32[>..<];
var sy_cfi_decl_guid: u64[>..<];

fn sy_reset() {
    sg_guid.clear(); hm_clear(sg_map);
    ss_gv.clear(); ss_linkage.clear(); ss_vis.clear(); ss_nei.clear(); ss_live.clear(); ss_local.clear(); ss_cah.clear();
    ss_import.clear(); ss_norename.clear(); ss_alias.clear(); ss_aliasee.clear(); ss_aliasee_has.clear();
    ss_refs_at.clear(); ss_refs_n.clear(); ss_tt_at.clear(); ss_tt_n.clear(); ss_vc_at.clear(); ss_vc_n.clear();
    su64.clear(); sv_guid.clear(); sv_off.clear(); sv_args_at.clear(); sv_nargs.clear();
    st_name.clear(); st_guid.clear(); st_kind.clear(); st_smbw.clear(); st_align.clear(); st_sizem1.clear();
    st_bitmask.clear(); st_inline.clear(); st_order.clear();
    sw_tid.clear(); sw_off.clear(); sw_kind.clear(); sw_name.clear();
    sb_w.clear(); sb_args_at.clear(); sb_nargs.clear(); sb_kind.clear(); sb_info.clear(); sb_byte.clear(); sb_bit.clear();
    sy_dead_stripping = false;
    sy_cfi_def_name.clear(); sy_cfi_def_guid.clear(); sy_cfi_decl_name.clear(); sy_cfi_decl_guid.clear();
}

// GlobalValue::getGUIDAssumingExternalLinkage
fn sy_guid_of_name(s: const u8[:]) -> u64 {
    if s.len > 0 && s[0] == 1 { return md5_hash_u64(s[1..]); }
    return md5_hash_u64(s);
}
fn sy_gv_index(guid: u64) -> i64 { hm_get(sg_map, guid, 0) - 1 }
// GlobalValueMap.try_emplace(GUID): new entries at the end
fn sy_gv_get_or_insert(guid: u64) -> i64 {
    let k = sy_gv_index(guid);
    if k >= 0 { return k; }
    sg_guid.push(guid);
    hm_put(sg_map, guid, sg_guid.len as i64);
    return sg_guid.len - 1;
}
fn sy_gv_nsums(gi: i64) -> i64 { var n: i64 = 0; for g in ss_gv { if g as i64 == gi { n++; } } return n; }
// isGlobalValueLive
fn sy_summary_live(s: i64) -> bool { !sy_dead_stripping || ss_live[s] }
// isGUIDLive
fn sy_guid_live(guid: u64) -> bool {
    let k = sy_gv_index(guid);
    if k < 0 { return true; }
    var any = false;
    for g, s in ss_gv {
        if g as i64 != k { continue; }
        any = true;
        if sy_summary_live(s) { return true; }
    }
    return !any;
}

// getTypeIdSummary: an index into st_*, -1 if absent
fn sy_type_id_summary(name: const u8[:]) -> i64 {
    let g = sy_guid_of_name(name);
    let id = intern(name);
    for x, k in st_guid { if x == g && st_name[k] == id { return k; } }
    return -1;
}
fn sy_new_type_id(name: const u8[:]) -> i64 {
    st_name.push(intern(name));
    let g = sy_guid_of_name(name);
    st_guid.push(g);
    st_kind.push(TTK_UNKNOWN);
    st_smbw.push(0); st_align.push(0); st_sizem1.push(0); st_bitmask.push(0); st_inline.push(0);
    let k = (st_guid.len - 1) as i32;
    // std::multimap::insert: after the entries with an equal GUID
    var pos = st_order.len;
    for o, q in st_order { if st_guid[o] > g { pos = q; break; } }
    st_order.push(k);
    var i = st_order.len - 1;
    while i > pos { st_order[i] = st_order[i - 1]; i--; }
    st_order[pos] = k;
    return k as i64;
}
// getOrInsertTypeIdSummary
fn sy_get_or_insert_type_id(name: const u8[:]) -> i64 {
    let k = sy_type_id_summary(name);
    if k >= 0 { return k; }
    return sy_new_type_id(name);
}
// TypeIdSummary::WPDRes.find(Offset)
fn sy_wpd_res_find(t: i64, off: u64) -> i64 {
    for x, k in sw_tid { if x as i64 == t && sw_off[k] == off { return k; } }
    return -1;
}
// WPDRes[Offset]
fn sy_wpd_res(t: i64, off: u64) -> i64 {
    let k = sy_wpd_res_find(t, off);
    if k >= 0 { return k; }
    sw_tid.push(t as i32);
    sw_off.push(off);
    sw_kind.push(WRK_INDIR);
    sw_name.push(intern(""));
    return sw_tid.len - 1;
}
fn sy_args_eq(at: i32, n: i32, args: const u64[:]) -> bool {
    if n as i64 != args.len { return false; }
    for k in args.len { if su64[at as i64 + k] != args[k] { return false; } }
    return true;
}
// ResByArg.find(Args)
fn sy_by_arg_find(w: i64, args: const u64[:]) -> i64 {
    for x, k in sb_w { if x as i64 == w && sy_args_eq(sb_args_at[k], sb_nargs[k], args) { return k; } }
    return -1;
}
// ResByArg[Args]
fn sy_by_arg(w: i64, args: const u64[:]) -> i64 {
    let k = sy_by_arg_find(w, args);
    if k >= 0 { return k; }
    sb_w.push(w as i32);
    sb_args_at.push(su64.len as i32);
    sb_nargs.push(args.len as i32);
    for a in args { su64.push(a); }
    sb_kind.push(BAK_INDIR);
    sb_info.push(0); sb_byte.push(0); sb_bit.push(0);
    return sb_w.len - 1;
}
fn sy_by_arg_args(b: i64) -> const u64[:] {
    let a = sb_args_at[b] as i64;
    return su64[a..a + sb_nargs[b] as i64];
}

// CfiFunctionIndex::addSymbolWithThinLTOGUID: each (name, GUID) pair once
fn sy_cfi_add(decl: bool, name: const u8[:], guid: u64) {
    let id = intern(name);
    if decl {
        for x, k in sy_cfi_decl_name { if x == id && sy_cfi_decl_guid[k] == guid { return; } }
        sy_cfi_decl_name.push(id); sy_cfi_decl_guid.push(guid);
    } else {
        for x, k in sy_cfi_def_name { if x == id && sy_cfi_def_guid[k] == guid { return; } }
        sy_cfi_def_name.push(id); sy_cfi_def_guid.push(guid);
    }
}
// CfiFunctionIndex::contains(Name)
fn sy_cfi_contains(decl: bool, name: const u8[:]) -> bool {
    let id = intern(name);
    if decl { for x in sy_cfi_decl_name { if x == id { return true; } } }
    else { for x in sy_cfi_def_name { if x == id { return true; } } }
    return false;
}

// FunctionSummary::addTypeTest
fn sy_add_type_test(s: i64, guid: u64) {
    let at = su64.len as i32;
    for k in ss_tt_n[s] { su64.push(su64[ss_tt_at[s] as i64 + k]); }
    su64.push(guid);
    ss_tt_at[s] = at;
    ss_tt_n[s] = ss_tt_n[s] + 1;
}
fn sy_type_tests(s: i64) -> const u64[:] { let a = ss_tt_at[s] as i64; return su64[a..a + ss_tt_n[s] as i64]; }
fn sy_refs(s: i64) -> const u64[:] { let a = ss_refs_at[s] as i64; return su64[a..a + ss_refs_n[s] as i64]; }
fn sy_vc_args(v: i64) -> const u64[:] { let a = sv_args_at[v] as i64; return su64[a..a + sv_nargs[v] as i64]; }

// ---------------------------------------------------------------------------------------------
// YAML -> index

fn ys_get(n: i32, key: const u8[:]) -> i32 {
    if yn_kind[n] != YK_MAP { return -1; }
    let id = intern(key);
    var e = yn_first[n];
    while e >= 0 { if ye_key[e] == id { return ye_val[e]; } e = ye_next[e]; }
    return -1;
}
fn ys_check_keys(n: i32, allowed: const u8[:][:], what: const u8[:]) {
    if yn_kind[n] == YK_NULL { return; }
    if yn_kind[n] != YK_MAP { sy_fatal(str(ys_file, ": YAML: expected a mapping for ", what)); }
    var e = yn_first[n];
    while e >= 0 {
        let k = sbytes(ye_key[e]);
        var ok = false;
        for a in allowed { if a == k { ok = true; } }
        if !ok { sy_fatal(str(ys_file, ": YAML: unknown key '", k, "' in ", what)); }
        e = ye_next[e];
    }
}
fn ys_str(n: i32) -> const u8[:] {
    if n < 0 || yn_kind[n] == YK_NULL { return ""; }
    if yn_kind[n] != YK_SCALAR { sy_fatal(str(ys_file, ": YAML: expected a scalar")); }
    return sbytes(yn_str[n]);
}
// StringRef::getAsInteger(0, N) for unsigned: radix auto-detection (0x, 0b, 0o, a leading 0 is octal)
fn sy_parse_u64(s0: const u8[:]) -> bool, u64 {
    var s = s0;
    var radix: u64 = 10;
    if starts_with(s, "0x") || starts_with(s, "0X") { radix = 16; s = s[2..]; }
    else if starts_with(s, "0b") || starts_with(s, "0B") { radix = 2; s = s[2..]; }
    else if starts_with(s, "0o") { radix = 8; s = s[2..]; }
    else if s.len > 1 && s[0] == '0' { radix = 8; s = s[1..]; }
    if s.len == 0 { return false, 0; }
    var v: u64 = 0;
    for c in s {
        var d: u64 = 99;
        if c >= '0' && c <= '9' { d = (c - '0') as u64; }
        else if c >= 'a' && c <= 'z' { d = (c - 'a') as u64 + 10; }
        else if c >= 'A' && c <= 'Z' { d = (c - 'A') as u64 + 10; }
        if d >= radix { return false, 0; }
        let nv = v * radix + d;
        if nv / radix != v { return false, 0; }
        v = nv;
    }
    return true, v;
}
fn ys_u64(n: i32) -> u64 {
    if n < 0 { return 0; }
    let s = ys_str(n);
    let ok, v = sy_parse_u64(s);
    if !ok { sy_fatal(str(ys_file, ": YAML: invalid number '", s, "'")); }
    return v;
}
fn ys_bool(n: i32) -> bool {
    if n < 0 { return false; }
    let s = ys_str(n);
    if s == "true" || s == "True" || s == "TRUE" || s == "1" { return true; }
    if s == "false" || s == "False" || s == "FALSE" || s == "0" { return false; }
    sy_fatal(str(ys_file, ": YAML: invalid boolean '", s, "'"));
    return false;
}
fn ys_seq_first(n: i32) -> i32 {
    if n < 0 || yn_kind[n] == YK_NULL { return -1; }
    if yn_kind[n] != YK_SEQ { sy_fatal(str(ys_file, ": YAML: expected a sequence")); }
    return yn_first[n];
}
fn ys_enum(n: i32, names: const u8[:][:]) -> u8 {
    let s = ys_str(n);
    for x, k in names { if x == s { return k as u8; } }
    sy_fatal(str(ys_file, ": YAML: unknown enumerated scalar '", s, "'"));
    return 0;
}
let SY_TT_KINDS: const u8[:][] = ["Unsat", "ByteArray", "Inline", "Single", "AllOnes", "Unknown"];
let SY_WPD_KINDS: const u8[:][] = ["Indir", "SingleImpl", "BranchFunnel"];
let SY_BA_KINDS: const u8[:][] = ["Indir", "UniformRetVal", "UniqueRetVal", "VirtualConstProp"];

// The iteration order of a StringMap filled with the keys of mapping n in order (StringMap.cpp: xxh3_64bits
// truncated to 32 bits, linear probing from 16 buckets, doubling when more than 3/4 full): entries in that order
fn ys_stringmap_order(n: i32, out: i32[>..<]&) {
    var nb: u64 = 16;
    var table: i32[>..<] = [];
    var hashes: u32[>..<] = [];
    table.resize(nb as i64, -1);
    hashes.resize(nb as i64, 0);
    var cnt: u64 = 0;
    var e = yn_first[n];
    while e >= 0 {
        let h = (xxh3_64bits(sbytes(ye_key[e])) & 0xFFFFFFFF) as u32;
        var b = (h as u64) & (nb - 1);
        while table[b as i64] >= 0 { b = (b + 1) & (nb - 1); }
        table[b as i64] = e;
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
        e = ye_next[e];
    }
    out.clear();
    for v in table { if v >= 0 { out.push(v); } }
}

fn ys_vcalls(sn: i32, key: const u8[:], is_const: bool) -> i32, i32 {
    let at = sv_guid.len as i32;
    var r = ys_seq_first(ys_get(sn, key));
    while r >= 0 {
        let x = ye_val[r];
        var vf = x;
        if is_const {
            ys_check_keys(x, ["VFunc", "Args"], "a ConstVCall");
            vf = ys_get(x, "VFunc");
        }
        var g: u64 = 0;
        var o: u64 = 0;
        if vf >= 0 {
            ys_check_keys(vf, ["GUID", "Offset"], "a VFuncId");
            g = ys_u64(ys_get(vf, "GUID"));
            o = ys_u64(ys_get(vf, "Offset"));
        }
        sv_guid.push(g);
        sv_off.push(o);
        sv_args_at.push(su64.len as i32);
        var na: i32 = 0;
        if is_const {
            var a = ys_seq_first(ys_get(x, "Args"));
            while a >= 0 { su64.push(ys_u64(ye_val[a])); na++; a = ye_next[a]; }
        }
        sv_nargs.push(na);
        r = ye_next[r];
    }
    return at, (sv_guid.len as i32) - at;
}

// -*-read-summary: getModuleSummaryIndex (bitcode) is not supported, then yaml::Input >> *Summary
fn sy_read(path: const u8[:], option: const u8[:]) {
    sy_reset();
    ys_text.clear();
    if !read_file(path, ys_text) { sy_fatal(str(option, ": ", path, ": No such file or directory")); }
    if ys_text.len >= 4 && ((ys_text[0] == 0x42 && ys_text[1] == 0x43 && ys_text[2] == 0xC0 && ys_text[3] == 0xDE) ||
                             (ys_text[0] == 0xDE && ys_text[1] == 0xC0 && ys_text[2] == 0x17 && ys_text[3] == 0x0B)) {
        sy_fatal(str(option, ": ", path, ": bitcode summaries are not implemented yet in the Goose opt (only the YAML form)"));
    }
    let root = ys_parse(path);
    if yn_kind[root] == YK_NULL { return; }
    ys_check_keys(root, ["GlobalValueMap", "TypeIdMap", "WithGlobalValueDeadStripping", "CfiFunctionDefs", "CfiFunctionDecls"], "ModuleSummaryIndex");
    let gvm = ys_get(root, "GlobalValueMap");
    if gvm >= 0 && yn_kind[gvm] != YK_NULL {
        if yn_kind[gvm] != YK_MAP { sy_fatal(str(path, ": YAML: GlobalValueMap must be a mapping")); }
        var order: i32[>..<] = [];
        ys_stringmap_order(gvm, order);
        for e in order {
            let key = sbytes(ye_key[e]);
            let gok, guid = sy_parse_u64(key);
            if !gok { sy_fatal(str(path, ": YAML: key not an integer")); }
            let gi = sy_gv_get_or_insert(guid);
            var r = ys_seq_first(ye_val[e]);
            while r >= 0 {
                let sn = ye_val[r];
                ys_check_keys(sn, ["Linkage", "Visibility", "NotEligibleToImport", "Live", "Local", "CanAutoHide", "ImportType", "NoRenameOnPromotion", "Aliasee", "Refs", "TypeTests", "TypeTestAssumeVCalls", "TypeCheckedLoadVCalls", "TypeTestAssumeConstVCalls", "TypeCheckedLoadConstVCalls"], "a GlobalValueSummary");
                ss_gv.push(gi as i32);
                ss_linkage.push(ys_u64(ys_get(sn, "Linkage")));
                ss_vis.push(ys_u64(ys_get(sn, "Visibility")));
                ss_nei.push(ys_bool(ys_get(sn, "NotEligibleToImport")));
                ss_live.push(ys_bool(ys_get(sn, "Live")));
                ss_local.push(ys_bool(ys_get(sn, "Local")));
                ss_cah.push(ys_bool(ys_get(sn, "CanAutoHide")));
                ss_import.push(ys_u64(ys_get(sn, "ImportType")));
                ss_norename.push(ys_bool(ys_get(sn, "NoRenameOnPromotion")));
                let al = ys_get(sn, "Aliasee");
                let is_alias = al >= 0 && yn_kind[al] != YK_NULL;
                ss_alias.push(is_alias);
                ss_aliasee.push(if is_alias { ys_u64(al) } else { 0 });
                ss_aliasee_has.push(false);
                ss_refs_at.push(su64.len as i32);
                var nr: i32 = 0;
                ss_tt_at.push(su64.len as i32);
                ss_tt_n.push(0);
                if is_alias {
                    sy_gv_get_or_insert(ys_u64(al));
                    for q in 4 { ss_vc_at.push(sv_guid.len as i32); ss_vc_n.push(0); }
                    ss_refs_n.push(0);
                } else {
                    var x = ys_seq_first(ys_get(sn, "Refs"));
                    while x >= 0 { let g = ys_u64(ye_val[x]); su64.push(g); nr++; sy_gv_get_or_insert(g); x = ye_next[x]; }
                    ss_refs_n.push(nr);
                    let s = ss_gv.len - 1;
                    ss_tt_at[s] = su64.len as i32;
                    var nt: i32 = 0;
                    x = ys_seq_first(ys_get(sn, "TypeTests"));
                    while x >= 0 { su64.push(ys_u64(ye_val[x])); nt++; x = ye_next[x]; }
                    ss_tt_n[s] = nt;
                    let a0, n0 = ys_vcalls(sn, "TypeTestAssumeVCalls", false);
                    let a1, n1 = ys_vcalls(sn, "TypeCheckedLoadVCalls", false);
                    let a2, n2 = ys_vcalls(sn, "TypeTestAssumeConstVCalls", true);
                    let a3, n3 = ys_vcalls(sn, "TypeCheckedLoadConstVCalls", true);
                    ss_vc_at.push(a0); ss_vc_n.push(n0);
                    ss_vc_at.push(a1); ss_vc_n.push(n1);
                    ss_vc_at.push(a2); ss_vc_n.push(n2);
                    ss_vc_at.push(a3); ss_vc_n.push(n3);
                }
                r = ye_next[r];
            }
        }
        // fixAliaseeLinks
        for s in ss_gv.len {
            if !ss_alias[s] { continue; }
            let k = sy_gv_index(ss_aliasee[s]);
            ss_aliasee_has[s] = k >= 0 && sy_gv_nsums(k) > 0;
        }
    }
    let tim = ys_get(root, "TypeIdMap");
    if tim >= 0 && yn_kind[tim] != YK_NULL {
        if yn_kind[tim] != YK_MAP { sy_fatal(str(path, ": YAML: TypeIdMap must be a mapping")); }
        var e = yn_first[tim];
        while e >= 0 {
            let tn = ye_val[e];
            ys_check_keys(tn, ["TTRes", "WPDRes"], "a TypeIdSummary");
            let t = sy_new_type_id(sbytes(ye_key[e]));
            let tt = ys_get(tn, "TTRes");
            if tt >= 0 {
                ys_check_keys(tt, ["Kind", "SizeM1BitWidth", "AlignLog2", "SizeM1", "BitMask", "InlineBits"], "a TypeTestResolution");
                let k = ys_get(tt, "Kind");
                if k >= 0 { st_kind[t] = ys_enum(k, SY_TT_KINDS); }
                st_smbw[t] = ys_u64(ys_get(tt, "SizeM1BitWidth"));
                st_align[t] = ys_u64(ys_get(tt, "AlignLog2"));
                st_sizem1[t] = ys_u64(ys_get(tt, "SizeM1"));
                st_bitmask[t] = ys_u64(ys_get(tt, "BitMask")) & 0xFF;
                st_inline[t] = ys_u64(ys_get(tt, "InlineBits"));
            }
            let wr = ys_get(tn, "WPDRes");
            if wr >= 0 && yn_kind[wr] != YK_NULL {
                if yn_kind[wr] != YK_MAP { sy_fatal(str(path, ": YAML: WPDRes must be a mapping")); }
                var we = yn_first[wr];
                while we >= 0 {
                    let ook, off = sy_parse_u64(sbytes(ye_key[we]));
                    if !ook { sy_fatal(str(path, ": YAML: key not an integer")); }
                    let rn = ye_val[we];
                    ys_check_keys(rn, ["Kind", "SingleImplName", "ResByArg"], "a WholeProgramDevirtResolution");
                    let w = sy_wpd_res(t, off);
                    let k = ys_get(rn, "Kind");
                    if k >= 0 { sw_kind[w] = ys_enum(k, SY_WPD_KINDS); }
                    sw_name[w] = intern(ys_str(ys_get(rn, "SingleImplName")));
                    let rba = ys_get(rn, "ResByArg");
                    if rba >= 0 && yn_kind[rba] != YK_NULL {
                        if yn_kind[rba] != YK_MAP { sy_fatal(str(path, ": YAML: ResByArg must be a mapping")); }
                        var be = yn_first[rba];
                        while be >= 0 {
                            // the key: a comma-separated list of integers
                            var args: u64[>..<] = [];
                            let ks = sbytes(ye_key[be]);
                            var p: i64 = 0;
                            while p < ks.len {
                                var c = p;
                                while c < ks.len && ks[c] != ',' { c++; }
                                let vok, v = sy_parse_u64(ks[p..c]);
                                if !vok { sy_fatal(str(path, ": YAML: key not an integer")); }
                                args.push(v);
                                p = c + 1;
                            }
                            let an = ye_val[be];
                            ys_check_keys(an, ["Kind", "Info", "Byte", "Bit"], "a ByArg resolution");
                            let b = sy_by_arg(w, args[..]);
                            let ak = ys_get(an, "Kind");
                            if ak >= 0 { sb_kind[b] = ys_enum(ak, SY_BA_KINDS); }
                            sb_info[b] = ys_u64(ys_get(an, "Info"));
                            sb_byte[b] = ys_u64(ys_get(an, "Byte")) & 0xFFFFFFFF;
                            sb_bit[b] = ys_u64(ys_get(an, "Bit")) & 0xFFFFFFFF;
                            be = ye_next[be];
                        }
                    }
                    we = ye_next[we];
                }
            }
            e = ye_next[e];
        }
    }
    sy_dead_stripping = ys_bool(ys_get(root, "WithGlobalValueDeadStripping"));
    for pass in 2 {
        var x = ys_seq_first(ys_get(root, if pass == 0 { "CfiFunctionDefs" } else { "CfiFunctionDecls" }));
        while x >= 0 {
            let en = ye_val[x];
            ys_check_keys(en, ["Name", "GUID"], "a CFI function");
            sy_cfi_add(pass == 1, ys_str(ys_get(en, "Name")), ys_u64(ys_get(en, "GUID")));
            x = ye_next[x];
        }
    }
}

// ---------------------------------------------------------------------------------------------
// index -> YAML (yaml::Output)

let YO_SEQ_FIRST: u8 = 0;
let YO_SEQ_OTHER: u8 = 1;
let YO_FLOW_FIRST: u8 = 2;
let YO_FLOW_OTHER: u8 = 3;
let YO_MAP_FIRST: u8 = 4;
let YO_MAP_OTHER: u8 = 5;
let YO_NL: i64 = -1;               // the "new line" padding
var yo_out: u8[>..];
var yo_col: i64 = 0;
var yo_pad: i64 = 0;               // spaces, or YO_NL
var yo_pad_before: i64 = 0;
var yo_stack: u8[>..<];
var yo_need_comma: bool = false;
var yo_flow_col: i64 = 0;

fn yo_in_seq(s: u8) -> bool { s == YO_SEQ_FIRST || s == YO_SEQ_OTHER }
fn yo_in_flow(s: u8) -> bool { s == YO_FLOW_FIRST || s == YO_FLOW_OTHER }
fn yo_top() -> u8 { yo_stack[yo_stack.len - 1] }
fn yo_set_top(s: u8) { yo_stack[yo_stack.len - 1] = s; }
fn yo_emit(s: const u8[:]) { yo_col += s.len; yo_out.append(s); }
fn yo_spaces(n: i64) { for k in n { yo_emit(" "); } }
// Output::output(S, MustQuote): 0 none, 1 single quotes
fn yo_emit_quoted(s: const u8[:], q: i64) {
    if q == 0 { yo_emit(s); return; }
    if q == 2 { sy_fatal(str("summary YAML: a string that needs double quotes (yaml::escape) is not implemented yet: '", s, "'")); }
    yo_emit("'");
    var i: i64 = 0;
    for c, j in s { if c == '\'' { yo_emit(s[i..j]); yo_emit("''"); i = j as i64 + 1; } }
    yo_emit(s[i..]);
    yo_emit("'");
}
// outputUpToEndOfLine
fn yo_up_to_eol(s: const u8[:]) {
    yo_emit(s);
    if yo_stack.len == 0 || !yo_in_flow(yo_top()) { yo_pad = YO_NL; }
}
// newLineCheck
fn yo_newline_check(empty_sequence: bool) {
    if yo_pad != YO_NL {
        yo_spaces(yo_pad);
        yo_pad = 0;
        return;
    }
    yo_out.push('\n');
    yo_col = 0;
    yo_pad = 0;
    if yo_stack.len == 0 || empty_sequence { return; }
    var indent = yo_stack.len - 1;
    var possibly_nested = false;
    var i = yo_stack.len - 1;
    if yo_in_seq(yo_stack[i]) { possibly_nested = true; indent++; }
    else if yo_stack[i] == YO_MAP_FIRST || yo_in_flow(yo_stack[i]) { possibly_nested = true; i--; }
    var dashes: i64 = 0;
    if possibly_nested {
        while i >= 0 {
            if !yo_in_seq(yo_stack[i]) { break; }
            dashes++;
            let st = yo_stack[i];
            i--;
            if st != YO_SEQ_FIRST { break; }
        }
    }
    var k = dashes;
    while k < indent { yo_emit("  "); k++; }
    for q in dashes { yo_emit("- "); }
}
// paddedKey
fn yo_padded_key(key: const u8[:]) {
    yo_emit_quoted(key, sy_needs_quotes(key, false));
    yo_emit(":");
    yo_pad = if key.len < 16 { 16 - key.len } else { 1 };
}
fn yo_begin_mapping() { yo_stack.push(YO_MAP_FIRST); yo_pad_before = yo_pad; yo_pad = YO_NL; }
fn yo_end_mapping() {
    if yo_top() == YO_MAP_FIRST {
        yo_pad = yo_pad_before;
        yo_newline_check(false);
        yo_emit("{}");
        yo_pad = YO_NL;
    }
    yo_stack.pop();
}
fn yo_key(key: const u8[:]) { yo_newline_check(false); yo_padded_key(key); }
fn yo_end_key() { if yo_top() == YO_MAP_FIRST { yo_set_top(YO_MAP_OTHER); } }
fn yo_begin_sequence() { yo_stack.push(YO_SEQ_FIRST); yo_pad_before = yo_pad; yo_pad = YO_NL; }
fn yo_end_sequence() {
    if yo_top() == YO_SEQ_FIRST {
        yo_pad = yo_pad_before;
        yo_newline_check(true);
        yo_emit("[]");
        yo_pad = YO_NL;
    }
    yo_stack.pop();
}
// postflightElement
fn yo_end_element() {
    if yo_top() == YO_SEQ_FIRST { yo_set_top(YO_SEQ_OTHER); }
    else if yo_top() == YO_FLOW_FIRST { yo_set_top(YO_FLOW_OTHER); }
}
// canElideEmptySequence
fn yo_can_elide_empty_sequence() -> bool {
    if yo_stack.len < 2 { return true; }
    if yo_top() != YO_MAP_FIRST { return true; }
    return !yo_in_seq(yo_stack[yo_stack.len - 2]);
}
// scalarString
fn yo_scalar(s: const u8[:], q: i64) {
    yo_newline_check(false);
    if s.len == 0 { yo_up_to_eol("''"); return; }
    yo_emit_quoted(s, q);
    yo_up_to_eol("");
}
fn yo_key_u64(key: const u8[:], v: u64) { yo_key(key); yo_scalar(str(v), 0); yo_end_key(); }
fn yo_key_bool(key: const u8[:], b: bool) { yo_key(key); yo_scalar(if b { "true" } else { "false" }, 0); yo_end_key(); }
fn yo_key_string(key: const u8[:], s: const u8[:]) { yo_key(key); yo_scalar(s, sy_needs_quotes(s, true)); yo_end_key(); }
// an enumeration (matchEnumScalar)
fn yo_key_enum(key: const u8[:], name: const u8[:]) { yo_key(key); yo_newline_check(false); yo_up_to_eol(name); yo_end_key(); }
// a std::vector<uint64_t> (a flow sequence)
fn yo_key_flow_u64s(key: const u8[:], xs: const u64[:]) {
    if xs.len == 0 && yo_can_elide_empty_sequence() { return; }
    yo_key(key);
    // beginFlowSequence
    yo_stack.push(YO_FLOW_FIRST);
    yo_newline_check(false);
    yo_flow_col = yo_col;
    yo_emit("[ ");
    yo_need_comma = false;
    for v in xs {
        // preflightFlowElement
        if yo_need_comma { yo_emit(", "); }
        if yo_col > 70 {
            yo_emit("\n");
            yo_spaces(yo_flow_col);
            yo_col = yo_flow_col;
            yo_emit("  ");
        }
        yo_scalar(str(v), 0);
        yo_need_comma = true;
        yo_end_element();
    }
    // endFlowSequence
    yo_stack.pop();
    yo_up_to_eol(" ]");
    yo_end_key();
}

fn sy_is_digit(c: u8) -> bool { c >= '0' && c <= '9' }
fn sy_is_xdigit(c: u8) -> bool { sy_is_digit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F') }
fn sy_skip_digits(s: const u8[:]) -> const u8[:] { var k: i64 = 0; while k < s.len && sy_is_digit(s[k]) { k++; } return s[k..]; }
// isNumeric (YAMLTraits.h)
fn sy_is_numeric(s0: const u8[:]) -> bool {
    var s = s0;
    if s.len == 0 || s == "+" || s == "-" { return false; }
    if s == ".nan" || s == ".NaN" || s == ".NAN" { return true; }
    let tail = if s[0] == '-' || s[0] == '+' { s[1..] } else { s };
    if tail == ".inf" || tail == ".Inf" || tail == ".INF" { return true; }
    if starts_with(s, "0o") {
        if s.len <= 2 { return false; }
        for c in s[2..] { if c < '0' || c > '7' { return false; } }
        return true;
    }
    if starts_with(s, "0x") {
        if s.len <= 2 { return false; }
        for c in s[2..] { if !sy_is_xdigit(c) { return false; } }
        return true;
    }
    s = tail;
    if starts_with(s, ".") && (s == "." || (s.len > 1 && !sy_is_digit(s[1]))) { return false; }
    if starts_with(s, "E") || starts_with(s, "e") { return false; }
    s = sy_skip_digits(s);
    if s.len == 0 { return true; }
    var found_dot = false;
    if s[0] == '.' { found_dot = true; s = s[1..]; }
    else if s[0] == 'e' || s[0] == 'E' { s = s[1..]; }
    else { return false; }
    if found_dot {
        s = sy_skip_digits(s);
        if s.len == 0 { return true; }
        if s[0] == 'e' || s[0] == 'E' { s = s[1..]; } else { return false; }
    }
    if s.len == 0 { return false; }
    if s[0] == '+' || s[0] == '-' { s = s[1..]; if s.len == 0 { return false; } }
    return sy_skip_digits(s).len == 0;
}
fn sy_is_alnum(c: u8) -> bool { sy_is_digit(c) || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') }
// needsQuotes: 0 none, 1 single, 2 double
fn sy_needs_quotes(s: const u8[:], force_preserve_as_string: bool) -> i64 {
    if s.len == 0 { return 1; }
    var q: i64 = 0;
    let c0 = s[0];
    let cl = s[s.len - 1];
    let sp0 = c0 == ' ' || c0 == '\t' || c0 == '\n' || c0 == '\r' || c0 == 0x0B || c0 == 0x0C;
    let spl = cl == ' ' || cl == '\t' || cl == '\n' || cl == '\r' || cl == 0x0B || cl == 0x0C;
    if sp0 || spl { q = 1; }
    if force_preserve_as_string {
        if s == "null" || s == "Null" || s == "NULL" || s == "~" { q = 1; }
        if s == "true" || s == "True" || s == "TRUE" || s == "false" || s == "False" || s == "FALSE" { q = 1; }
        if sy_is_numeric(s) { q = 1; }
    }
    let ind = "-?:\\,[]{}#&*!|>'\"%@`";
    for c in ind { if c0 == c { q = 1; } }
    for c in s {
        if sy_is_alnum(c) { continue; }
        if c == '_' || c == '-' || c == '^' || c == '.' || c == ',' || c == ' ' || c == 0x9 { continue; }
        if c == 0xA || c == 0xD || c == 0x7F { return 2; }
        if c <= 0x1F { return 2; }
        if (c & 0x80) != 0 { return 2; }
        q = 1;
    }
    return q;
}

fn sy_args_less(a: const u64[:], b: const u64[:]) -> bool {
    var k: i64 = 0;
    while k < a.len && k < b.len {
        if a[k] != b[k] { return a[k] < b[k]; }
        k++;
    }
    return a.len < b.len;
}
fn sy_str_less(a: const u8[:], b: const u8[:]) -> bool {
    var k: i64 = 0;
    while k < a.len && k < b.len {
        if a[k] != b[k] { return a[k] < b[k]; }
        k++;
    }
    return a.len < b.len;
}

fn yo_vcalls(key: const u8[:], s: i64, list: i64, is_const: bool) {
    let at = ss_vc_at[4 * s + list] as i64;
    let n = ss_vc_n[4 * s + list] as i64;
    if n == 0 && yo_can_elide_empty_sequence() { return; }
    yo_key(key);
    yo_begin_sequence();
    for k in n {
        let v = at + k;
        yo_begin_mapping();
        if is_const {
            yo_key("VFunc");
            yo_begin_mapping();
        }
        yo_key_u64("GUID", sv_guid[v]);
        yo_key_u64("Offset", sv_off[v]);
        if is_const {
            yo_end_mapping();
            yo_end_key();
            yo_key_flow_u64s("Args", sy_vc_args(v));
        }
        yo_end_mapping();
        yo_end_element();
    }
    yo_end_sequence();
    yo_end_key();
}

// yaml::Output << ModuleSummaryIndex; a ".bc" path asks for bitcode
fn sy_write(path: const u8[:], option: const u8[:]) {
    if ends_with(path, ".bc") { sy_fatal(str(option, ": ", path, ": writing a bitcode summary is not implemented yet in the Goose opt")); }
    yo_out.clear(); yo_col = 0; yo_pad = 0; yo_pad_before = 0; yo_stack.clear(); yo_need_comma = false;
    yo_up_to_eol("---");
    yo_begin_mapping();
    // GlobalValueMap: sortedRange (by GUID); function summaries and aliases with an aliasee
    yo_key("GlobalValueMap");
    yo_begin_mapping();
    var order: i64[>..<] = [];
    for k in sg_guid.len { order.push(k); }
    var a: i64 = 1;
    while a < order.len {
        let x = order[a];
        var b = a;
        while b > 0 && sg_guid[order[b - 1]] > sg_guid[x] { order[b] = order[b - 1]; b--; }
        order[b] = x;
        a++;
    }
    for gi in order {
        var any = false;
        for g, s in ss_gv { if g as i64 == gi && (!ss_alias[s] || ss_aliasee_has[s]) { any = true; } }
        if !any { continue; }
        yo_key(str(sg_guid[gi]));
        yo_begin_sequence();
        for g, s in ss_gv {
            if g as i64 != gi || (ss_alias[s] && !ss_aliasee_has[s]) { continue; }
            yo_begin_mapping();
            yo_key_u64("Linkage", ss_linkage[s]);
            yo_key_u64("Visibility", ss_vis[s]);
            yo_key_bool("NotEligibleToImport", ss_nei[s]);
            yo_key_bool("Live", ss_live[s]);
            yo_key_bool("Local", ss_local[s]);
            yo_key_bool("CanAutoHide", ss_cah[s]);
            yo_key_u64("ImportType", ss_import[s]);
            yo_key_bool("NoRenameOnPromotion", ss_norename[s]);
            if ss_alias[s] {
                yo_key_u64("Aliasee", ss_aliasee[s]);
            } else {
                yo_key_flow_u64s("Refs", sy_refs(s));
                yo_key_flow_u64s("TypeTests", sy_type_tests(s));
                yo_vcalls("TypeTestAssumeVCalls", s, 0, false);
                yo_vcalls("TypeCheckedLoadVCalls", s, 1, false);
                yo_vcalls("TypeTestAssumeConstVCalls", s, 2, true);
                yo_vcalls("TypeCheckedLoadConstVCalls", s, 3, true);
            }
            yo_end_mapping();
            yo_end_element();
        }
        yo_end_sequence();
        yo_end_key();
    }
    yo_end_mapping();
    yo_end_key();
    // TypeIdMap (multimap order)
    yo_key("TypeIdMap");
    yo_begin_mapping();
    for t in st_order {
        yo_key(sbytes(st_name[t]));
        yo_begin_mapping();
        yo_key("TTRes");
        yo_begin_mapping();
        yo_key_enum("Kind", SY_TT_KINDS[st_kind[t] as i64]);
        yo_key_u64("SizeM1BitWidth", st_smbw[t]);
        yo_key_u64("AlignLog2", st_align[t]);
        yo_key_u64("SizeM1", st_sizem1[t]);
        yo_key_u64("BitMask", st_bitmask[t]);
        yo_key_u64("InlineBits", st_inline[t]);
        yo_end_mapping();
        yo_end_key();
        yo_key("WPDRes");
        yo_begin_mapping();
        // std::map by offset
        var ws: i64[>..<] = [];
        for x, k in sw_tid { if x == t { ws.push(k); } }
        a = 1;
        while a < ws.len {
            let x = ws[a];
            var b = a;
            while b > 0 && sw_off[ws[b - 1]] > sw_off[x] { ws[b] = ws[b - 1]; b--; }
            ws[b] = x;
            a++;
        }
        for w in ws {
            yo_key(str(sw_off[w]));
            yo_begin_mapping();
            yo_key_enum("Kind", SY_WPD_KINDS[sw_kind[w] as i64]);
            yo_key_string("SingleImplName", sbytes(sw_name[w]));
            yo_key("ResByArg");
            yo_begin_mapping();
            var bs: i64[>..<] = [];
            for x, k in sb_w { if x as i64 == w { bs.push(k); } }
            a = 1;
            while a < bs.len {
                let x = bs[a];
                var b = a;
                while b > 0 && sy_args_less(sy_by_arg_args(x), sy_by_arg_args(bs[b - 1])) { bs[b] = bs[b - 1]; b--; }
                bs[b] = x;
                a++;
            }
            for bi in bs {
                var keyb: u8[>..] = [];
                for v, j in sy_by_arg_args(bi) { if j > 0 { keyb.push(','); } keyb.append(str(v)); }
                yo_key(keyb);
                yo_begin_mapping();
                yo_key_enum("Kind", SY_BA_KINDS[sb_kind[bi] as i64]);
                yo_key_u64("Info", sb_info[bi]);
                yo_key_u64("Byte", sb_byte[bi]);
                yo_key_u64("Bit", sb_bit[bi]);
                yo_end_mapping();
                yo_end_key();
            }
            yo_end_mapping();
            yo_end_key();
            yo_end_mapping();
            yo_end_key();
        }
        yo_end_mapping();
        yo_end_key();
        yo_end_mapping();
        yo_end_key();
    }
    yo_end_mapping();
    yo_end_key();
    yo_key_bool("WithGlobalValueDeadStripping", sy_dead_stripping);
    // CfiFunctionDefs / CfiFunctionDecls: getSortedSymbols ((name, GUID) pairs sorted)
    for pass in 2 {
        let n = if pass == 0 { sy_cfi_def_name.len } else { sy_cfi_decl_name.len };
        if n == 0 && yo_can_elide_empty_sequence() { continue; }
        var idx: i64[>..<] = [];
        for k in n { idx.push(k); }
        a = 1;
        while a < idx.len {
            let x = idx[a];
            var b = a;
            while b > 0 && sy_cfi_less(pass == 1, x, idx[b - 1]) { idx[b] = idx[b - 1]; b--; }
            idx[b] = x;
            a++;
        }
        yo_key(if pass == 0 { "CfiFunctionDefs" } else { "CfiFunctionDecls" });
        yo_begin_sequence();
        for k in idx {
            yo_begin_mapping();
            yo_key_string("Name", sbytes(if pass == 0 { sy_cfi_def_name[k] } else { sy_cfi_decl_name[k] }));
            yo_key_u64("GUID", if pass == 0 { sy_cfi_def_guid[k] } else { sy_cfi_decl_guid[k] });
            yo_end_mapping();
            yo_end_element();
        }
        yo_end_sequence();
        yo_end_key();
    }
    yo_end_mapping();
    yo_emit("\n...\n");
    if !write_file(path, yo_out) { sy_fatal(str(option, ": ", path, ": could not open the file for writing")); }
}
fn sy_cfi_less(decl: bool, a: i64, b: i64) -> bool {
    let na = sbytes(if decl { sy_cfi_decl_name[a] } else { sy_cfi_def_name[a] });
    let nb = sbytes(if decl { sy_cfi_decl_name[b] } else { sy_cfi_def_name[b] });
    if na != nb { return sy_str_less(na, nb); }
    let ga = if decl { sy_cfi_decl_guid[a] } else { sy_cfi_def_guid[a] };
    let gb = if decl { sy_cfi_decl_guid[b] } else { sy_cfi_def_guid[b] };
    return ga < gb;
}
