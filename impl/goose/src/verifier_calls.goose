// The IR Verifier: attributes, calls, inline asm, swifterror, musttail. Port of the corresponding parts of
// llvm/lib/IR/Verifier.cpp (verifyAttributeTypes, verifyParameterAttrs, verifyFunctionAttrs, visitCallBase,
// verifyMustTailCall, verifyInlineAsmCall, verifySwiftErrorValue, the intrinsic signature check of
// visitFunction). visitIntrinsicCall is in verifier_intr.goose.
import std;
import ir;
import irutil;
import calls;
import intrinsics;
import printer;
import flags;
import datalayout;
import gen_attrs;
import ic_calls;
import verifier;
import verifier_intr;
import verifier_sig;
import verifier_conv;

fn vf_has_attr_somewhere(al: i32, kind: i64) -> bool {
    for j in alists[al].n { if aset_has(alist_runs[alists[al].at + j], kind) { return true; } }
    return false;
}
fn vf_fn_str_attr(al: i32, key: const u8[:]) -> i32 {
    let s = alist_fn(al);
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        if attrs[a].kind == 0 && sbytes(attrs[a].skey) == key { return a; }
    }
    return -1;
}
fn vf_attr_sval(a: i32) -> const u8[:] { if attrs[a].sval >= 0 { sbytes(attrs[a].sval) } else { "" } }

// verifyAttributeTypes: StrBoolAttr values (the "should have an Argument" mismatch can't be represented here)
fn vf_verify_attribute_types(s: i32, v: i32) {
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        if attrs[a].kind != 0 { continue; }
        let key = sbytes(attrs[a].skey);
        var is_sb = false;
        for nm in ATTR_STRBOOL { if nm == key { is_sb = true; } }
        if !is_sb { continue; }
        let val = vf_attr_sval(a);
        if !(val.len == 0 || val == "true" || val == "false") {
            var msg: u8[>..] = [];
            msg.append("invalid value for '");
            msg.append(key);
            msg.append("' attribute: ");
            msg.append(val);
            vf_fail(msg);
        }
    }
}

fn vf_attr_msg(pre: const u8[:], a: i32, post: const u8[:]) -> u8[>..] {
    var m: u8[>..] = [];
    m.append(pre);
    let s = vf_attr_str(a);
    m.append(s);
    m.append(post);
    return m;
}

// verifyParameterAttrs
fn vf_verify_parameter_attrs(s: i32, ty: i32, v: i32) {
    if aset_n(s) == 0 { return; }
    vf_verify_attribute_types(s, v);
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        let kind = attrs[a].kind as i64;
        if kind != 0 && (ATTR_PROPS[kind] & 2) == 0 { vf_fail(vf_attr_msg("Attribute '", a, "' does not apply to parameters")); vf_wv(v); return; }
    }
    if aset_has(s, AK_ImmArg) {
        let cnt = aset_n(s) - (if aset_has(s, AK_Range) { 1 } else { 0 });
        if cnt != 1 { vf_fail("Attribute 'immarg' is incompatible with other attributes except the 'range' attribute"); vf_wv(v); return; }
    }
    var c = 0;
    if aset_has(s, AK_ByVal) { c++; }
    if aset_has(s, AK_InAlloca) { c++; }
    if aset_has(s, AK_Preallocated) { c++; }
    if aset_has(s, AK_StructRet) || aset_has(s, AK_InReg) { c++; }
    if aset_has(s, AK_Nest) { c++; }
    if aset_has(s, AK_ByRef) { c++; }
    if c > 1 { vf_fail("Attributes 'byval', 'inalloca', 'preallocated', 'inreg', 'nest', 'byref', and 'sret' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_InAlloca) && aset_has(s, AK_ReadOnly) { vf_fail("Attributes 'inalloca and readonly' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_StructRet) && aset_has(s, AK_Returned) { vf_fail("Attributes 'sret and returned' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_ZExt) && aset_has(s, AK_SExt) { vf_fail("Attributes 'zeroext and signext' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_ReadNone) && aset_has(s, AK_ReadOnly) { vf_fail("Attributes 'readnone and readonly' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_ReadNone) && aset_has(s, AK_WriteOnly) { vf_fail("Attributes 'readnone and writeonly' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_ReadOnly) && aset_has(s, AK_WriteOnly) { vf_fail("Attributes 'readonly and writeonly' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_NoInline) && aset_has(s, AK_AlwaysInline) { vf_fail("Attributes 'noinline and alwaysinline' are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_Writable) && aset_has(s, AK_ReadNone) { vf_fail("Attributes writable and readnone are incompatible!"); vf_wv(v); return; }
    if aset_has(s, AK_Writable) && aset_has(s, AK_ReadOnly) { vf_fail("Attributes writable and readonly are incompatible!"); vf_wv(v); return; }
    for k in aset_n(s) {
        let a = aset_attr(s, k);
        let kind = attrs[a].kind as i64;
        if kind != 0 && ic::attr_type_incompatible(ty, s, kind, 3) { vf_fail(vf_attr_msg("Attribute '", a, "' applied to incompatible type!")); vf_wv(v); return; }
    }
    if ty_kind(ty) == TK_PTR {
        let al = aset_find(s, AK_Alignment);
        if al >= 0 && attrs[al].i1 > ((1 as u64) << 32) { vf_fail("huge alignment values are unsupported"); vf_wv(v); return; }
        let tk: i64[] = [AK_ByVal, AK_ByRef, AK_InAlloca, AK_Preallocated];
        let tn: const u8[:][] = ["byval", "byref", "inalloca", "preallocated"];
        for j in 4 {
            let a = aset_find(s, tk[j]);
            if a < 0 { continue; }
            let t = attrs[a].ty;
            if !vf_ty_sized(t) { vf_fail(str("Attribute '", tn[j], "' does not support unsized types!")); vf_wv(v); return; }
            if j == 0 && vf_ty_contains_nonlocal_text(t) { vf_fail("'byval' argument has illegal target extension type"); vf_wv(v); return; }
            if dl_alloc_size(t) >= ((1 as i64) << 32) { vf_fail(str("huge '", tn[j], "' arguments are unsupported")); vf_wv(v); return; }
        }
    }
    let ini = aset_find(s, AK_Initializes);
    if ini >= 0 {
        let at = attrs[ini].i1 as! i64;
        let n = words[at] as! i64;
        if n == 0 { vf_fail("Attribute 'initializes' does not support empty list"); vf_wv(v); return; }
        // ConstantRangeList::isOrderedRanges: each range non-empty, sorted, non-overlapping, non-adjacent
        var ok = true;
        for j in n {
            let lo = words[at + 1 + 2 * j] as! i64;
            let hi = words[at + 2 + 2 * j] as! i64;
            if lo >= hi { ok = false; }
            if j > 0 && (words[at + 2 * j] as! i64) >= lo { ok = false; }
        }
        if !ok { vf_fail("Attribute 'initializes' does not support unordered ranges"); vf_wv(v); return; }
    }
    let nfp = aset_find(s, AK_NoFPClass);
    if nfp >= 0 {
        let val = attrs[nfp].i1;
        if val == 0 { vf_fail("Attribute 'nofpclass' must have at least one test bit set"); vf_wv(v); return; }
        if (val & ~(1023 as u64)) != 0 { vf_fail("Invalid value for 'nofpclass' test mask"); vf_wv(v); return; }
    }
    let rg = aset_find(s, AK_Range);
    if rg >= 0 {
        let bw = words[attrs[rg].i1 as! i64] as! i64;
        let st = ty_scalar(ty);
        if !(ty_is_int(st) && ty_bits(st) == bw) { vf_fail("Range bit width must match type bit width!"); vf_wv(v); return; }
    }
}

fn vf_check_unsigned_base10(al: i32, key: const u8[:], v: i32) {
    let a = vf_fn_str_attr(al, key);
    if a < 0 { return; }
    let s = vf_attr_sval(a);
    // StringRef::getAsInteger(10, unsigned): all digits, fits in 32 bits, not empty
    var ok = s.len > 0;
    var n: u64 = 0;
    for c in s {
        if c < '0' || c > '9' { ok = false; break; }
        n = n * 10 + ((c - '0') as u64);
        if n > 0xFFFFFFFF { ok = false; break; }
    }
    if !ok { vf_fail(str("\"", key, "\" takes an unsigned integer: ", s)); vf_wv(v); }
}

fn vf_is_pow2(x: u64) -> bool { x != 0 && (x & (x - 1)) == 0 }

fn vf_lossless_bitcast(a: i32, b: i32) -> bool {
    if a == b { return true; }
    if !vf_ty_first_class(a) || !vf_ty_first_class(b) { return false; }
    if ty_is_vector(a) && ty_is_vector(b) { return vf_ty_scalable(a) == vf_ty_scalable(b) && vf_prim_bits(a) == vf_prim_bits(b); }
    if ty_kind(a) == TK_FVEC && ty_kind(b) == TK_X86_AMX && vf_prim_bits(a) == 8192 { return true; }
    if ty_kind(a) == TK_X86_AMX && ty_kind(b) == TK_FVEC && vf_prim_bits(b) == 8192 { return true; }
    return false;
}

// verifyFunctionAttrs
fn vf_verify_function_attrs(ft: i32, al: i32, v: i32, is_intr: bool, is_asm: bool) {
    if al == 0 { return; }
    var saw_nest = false;
    var saw_returned = false;
    var saw_sret = false;
    var saw_self = false;
    var saw_async = false;
    var saw_error = false;
    let ra = alist_ret(al);
    for k in aset_n(ra) {
        let a = aset_attr(ra, k);
        let kind = attrs[a].kind as i64;
        if kind != 0 && (ATTR_PROPS[kind] & 4) == 0 { vf_fail(vf_attr_msg("Attribute '", a, "' does not apply to function return values")); vf_wv(v); return; }
    }
    let rt = ty_fn_ret(ft);
    vf_verify_parameter_attrs(ra, rt, v);
    let np = ty_fn_nparams(ft);
    for i in np {
        let ty = ty_fn_param(ft, i);
        let s = alist_param(al, i);
        if !is_intr {
            if aset_has(s, AK_ImmArg) { vf_fail("immarg attribute only applies to intrinsics"); vf_wv(v); return; }
            if !is_asm && aset_has(s, AK_ElementType) { vf_fail("Attribute 'elementtype' can only be applied to intrinsics and inline asm."); vf_wv(v); return; }
        }
        vf_verify_parameter_attrs(s, ty, v);
        if aset_has(s, AK_Nest) {
            if saw_nest { vf_fail("More than one parameter has attribute nest!"); vf_wv(v); return; }
            saw_nest = true;
        }
        if aset_has(s, AK_Returned) {
            if saw_returned { vf_fail("More than one parameter has attribute returned!"); vf_wv(v); return; }
            if !vf_lossless_bitcast(ty, rt) { vf_fail("Incompatible argument and return types for 'returned' attribute"); vf_wv(v); return; }
            saw_returned = true;
        }
        if aset_has(s, AK_StructRet) {
            if saw_sret { vf_fail("Cannot have multiple 'sret' parameters!"); vf_wv(v); return; }
            if !(i == 0 || i == 1) { vf_fail("Attribute 'sret' is not on first or second parameter!"); vf_wv(v); return; }
            saw_sret = true;
        }
        if aset_has(s, AK_SwiftSelf) {
            if saw_self { vf_fail("Cannot have multiple 'swiftself' parameters!"); vf_wv(v); return; }
            saw_self = true;
        }
        if aset_has(s, AK_SwiftAsync) {
            if saw_async { vf_fail("Cannot have multiple 'swiftasync' parameters!"); vf_wv(v); return; }
            saw_async = true;
        }
        if aset_has(s, AK_SwiftError) {
            if saw_error { vf_fail("Cannot have multiple 'swifterror' parameters!"); vf_wv(v); return; }
            saw_error = true;
        }
        if aset_has(s, AK_InAlloca) {
            if i != np - 1 { vf_fail("inalloca isn't on the last parameter!"); vf_wv(v); return; }
        }
    }
    let fs = alist_fn(al);
    if aset_n(fs) == 0 { return; }
    vf_verify_attribute_types(fs, v);
    for k in aset_n(fs) {
        let a = aset_attr(fs, k);
        let kind = attrs[a].kind as i64;
        if kind != 0 && (ATTR_PROPS[kind] & 1) == 0 { vf_fail(vf_attr_msg("Attribute '", a, "' does not apply to functions!")); vf_wv(v); return; }
    }
    if aset_has(fs, AK_NoInline) && aset_has(fs, AK_AlwaysInline) { vf_fail("Attributes 'noinline and alwaysinline' are incompatible!"); vf_wv(v); return; }
    if aset_has(fs, AK_OptimizeNone) {
        if !aset_has(fs, AK_NoInline) { vf_fail("Attribute 'optnone' requires 'noinline'!"); vf_wv(v); return; }
        if aset_has(fs, AK_OptimizeForSize) { vf_fail("Attributes 'optsize and optnone' are incompatible!"); vf_wv(v); return; }
        if aset_has(fs, AK_MinSize) { vf_fail("Attributes 'minsize and optnone' are incompatible!"); vf_wv(v); return; }
        if aset_has(fs, AK_OptimizeForDebugging) { vf_fail("Attributes 'optdebug and optnone' are incompatible!"); vf_wv(v); return; }
    }
    if aset_has(fs, AK_SanitizeRealtime) && aset_has(fs, AK_SanitizeRealtimeBlocking) {
        vf_fail("Attributes 'sanitize_realtime and sanitize_realtime_blocking' are incompatible!"); vf_wv(v); return;
    }
    if aset_has(fs, AK_OptimizeForDebugging) {
        if aset_has(fs, AK_OptimizeForSize) { vf_fail("Attributes 'optsize and optdebug' are incompatible!"); vf_wv(v); return; }
        if aset_has(fs, AK_MinSize) { vf_fail("Attributes 'minsize and optdebug' are incompatible!"); vf_wv(v); return; }
    }
    if vf_has_attr_somewhere(al, AK_Writable) {
        let me = aset_find(fs, AK_Memory);
        // getModRef(ArgMem) & Mod
        if me >= 0 && (me_get(attrs[me].i1, 0) & 2) == 0 { vf_fail("Attribute writable and memory without argmem: write are incompatible!"); vf_wv(v); return; }
    }
    if vf_fn_str_attr(al, "aarch64_pstate_sm_enabled") >= 0 && vf_fn_str_attr(al, "aarch64_pstate_sm_compatible") >= 0 {
        vf_fail("Attributes 'aarch64_pstate_sm_enabled and aarch64_pstate_sm_compatible' are incompatible!"); vf_wv(v); return;
    }
    let za: const u8[:][] = ["aarch64_new_za", "aarch64_in_za", "aarch64_inout_za", "aarch64_out_za", "aarch64_preserves_za", "aarch64_za_state_agnostic"];
    var nza = 0;
    for z in za { if vf_fn_str_attr(al, z) >= 0 { nza++; } }
    if nza > 1 { vf_fail("Attributes 'aarch64_new_za', 'aarch64_in_za', 'aarch64_out_za', 'aarch64_inout_za', 'aarch64_preserves_za' and 'aarch64_za_state_agnostic' are mutually exclusive"); vf_wv(v); return; }
    let zt: const u8[:][] = ["aarch64_new_zt0", "aarch64_in_zt0", "aarch64_inout_zt0", "aarch64_out_zt0", "aarch64_preserves_zt0", "aarch64_za_state_agnostic"];
    var nzt = 0;
    for z in zt { if vf_fn_str_attr(al, z) >= 0 { nzt++; } }
    if nzt > 1 { vf_fail("Attributes 'aarch64_new_zt0', 'aarch64_in_zt0', 'aarch64_out_zt0', 'aarch64_inout_zt0', 'aarch64_preserves_zt0' and 'aarch64_za_state_agnostic' are mutually exclusive"); vf_wv(v); return; }
    if aset_has(fs, AK_JumpTable) {
        if globs[glob_of(v)].unnamed != 2 { vf_fail("Attribute 'jumptable' requires 'unnamed_addr'"); vf_wv(v); return; }
    }
    let asz = aset_find(fs, AK_AllocSize);
    if asz >= 0 {
        let e = (attrs[asz].i1 >> 32) as! i64;
        let n = (attrs[asz].i1 & 0xFFFFFFFF) as! i64;
        if !vf_alloc_size_param(ft, "element size", e, v) { return; }
        if n != 0xFFFFFFFF && !vf_alloc_size_param(ft, "number of elements", n, v) { return; }
    }
    let ak = aset_find(fs, AK_AllocKind);
    if ak >= 0 {
        let kk = attrs[ak].i1;
        let t = kk & 7;
        if !(t == 1 || t == 2 || t == 4) { vf_fail("'allockind()' requires exactly one of alloc, realloc, and free"); }
        if t == 4 && (kk & (8 | 16 | 32)) != 0 { vf_fail("'allockind(\"free\")' doesn't allow uninitialized, zeroed, or aligned modifiers."); }
        if (kk & 24) == 24 { vf_fail("'allockind()' can't be both zeroed and uninitialized"); }
    }
    let avz = vf_fn_str_attr(al, "alloc-variant-zeroed");
    if avz >= 0 {
        let s = vf_attr_sval(avz);
        if s.len == 0 { vf_fail("'alloc-variant-zeroed' must not be empty"); return; }
        let var_f = symtab_lookup(modules[cur_module].symtab, intern(s));
        if var_f >= 0 && vals[var_f].kind == VK_FUNC {
            let val = globs[glob_of(var_f)].attrs;
            let fam = vf_fn_str_attr(al, "alloc-family");
            if fam >= 0 {
                let vfam = vf_fn_str_attr(val, "alloc-family");
                if !(vfam >= 0 && vf_attr_sval(vfam) == vf_attr_sval(fam)) { vf_fail("'alloc-variant-zeroed' must name a function belonging to the same 'alloc-family'"); return; }
            }
            let vak = aset_find(alist_fn(val), AK_AllocKind);
            if !(vak >= 0 && (attrs[vak].i1 & 16) != 0) { vf_fail("'alloc-variant-zeroed' must name a function with 'allockind(\"zeroed\")'"); return; }
            if ft != globs[glob_of(var_f)].vty { vf_fail("'alloc-variant-zeroed' must name a function with the same signature"); return; }
            if vals[v].kind == VK_FUNC && globs[glob_of(v)].cc != globs[glob_of(var_f)].cc { vf_fail("'alloc-variant-zeroed' must name a function with the same calling convention"); return; }
        }
    }
    let vs = aset_find(fs, AK_VScaleRange);
    if vs >= 0 {
        let mn = attrs[vs].i1 >> 32;
        let mx = attrs[vs].i1 & 0xFFFFFFFF;
        if mn == 0 { vf_fail("'vscale_range' minimum must be greater than 0"); vf_wv(v); }
        else if !vf_is_pow2(mn) { vf_fail("'vscale_range' minimum must be power-of-two value"); vf_wv(v); }
        if mx != 0 && mn > mx { vf_fail("'vscale_range' minimum cannot be greater than maximum"); vf_wv(v); }
        else if mx != 0 && !vf_is_pow2(mx) { vf_fail("'vscale_range' maximum must be power-of-two value"); vf_wv(v); }
    }
    let fp = vf_fn_str_attr(al, "frame-pointer");
    if fp >= 0 {
        let s = vf_attr_sval(fp);
        if !(s == "all" || s == "non-leaf" || s == "none" || s == "reserved" || s == "non-leaf-no-reserve") { vf_fail(str("invalid value for 'frame-pointer' attribute: ", s)); vf_wv(v); }
    }
    vf_check_unsigned_base10(al, "patchable-function-prefix", v);
    vf_check_unsigned_base10(al, "patchable-function-entry", v);
    let pfes = vf_fn_str_attr(al, "patchable-function-entry-section");
    if pfes >= 0 && vf_attr_sval(pfes).len == 0 { vf_fail("\"patchable-function-entry-section\" must not be empty"); return; }
    vf_check_unsigned_base10(al, "warn-stack-size", v);
    let sra = vf_fn_str_attr(al, "sign-return-address");
    if sra >= 0 {
        let s = vf_attr_sval(sra);
        if !(s == "none" || s == "all" || s == "non-leaf") { vf_fail(str("invalid value for 'sign-return-address' attribute: ", s)); vf_wv(v); }
    }
    let srk = vf_fn_str_attr(al, "sign-return-address-key");
    if srk >= 0 {
        let s = vf_attr_sval(srk);
        if !(s == "a_key" || s == "b_key") { vf_fail(str("invalid value for 'sign-return-address-key' attribute: ", s)); vf_wv(v); }
        if sra < 0 { vf_fail("'sign-return-address-key' present without `sign-return-address`"); }
    }
    let tfb: const u8[:][] = ["branch-target-enforcement", "branch-protection-pauth-lr", "guarded-control-stack"];
    for nm in tfb {
        let a = vf_fn_str_attr(al, nm);
        if a < 0 { continue; }
        let s = vf_attr_sval(a);
        if !(s.len == 0 || s == "true" || s == "false") { vf_fail(str("invalid value for '", nm, "' attribute: ", s)); vf_wv(v); }
    }
    let vfa = vf_fn_str_attr(al, "vector-function-abi-variant");
    if vfa >= 0 {
        let s = vf_attr_sval(vfa);
        if !vf_vfabi_demangles(s, ft) { vf_fail(str("invalid name for a VFABI variant: ", s)); vf_wv(v); }
    }
    let mf = vf_fn_str_attr(al, "modular-format");
    if mf >= 0 {
        let s = vf_attr_sval(mf);
        var parts: i64[>..<] = [];   // start, end pairs
        var st: i64 = 0;
        for j in s.len + 1 { if j == s.len || s[j] == ',' { parts.push(st); parts.push(j); st = j + 1; } }
        if parts.len / 2 < 5 { vf_fail("modular-format attribute requires at least 5 arguments"); vf_wv(v); return; }
        let ub = (np + (if ty_fn_vararg(ft) { 1 } else { 0 })) as u64;
        let ok1, fi = vf_parse_u32(s[parts[2]..parts[3]]);
        if !ok1 { vf_fail("modular-format attribute format string index is not an integer"); vf_wv(v); return; }
        if fi == 0 { vf_fail("modular-format attribute format string index must be greater than 0"); vf_wv(v); return; }
        if fi > ub { vf_fail("modular-format attribute format string index is out of bounds"); vf_wv(v); return; }
        let ok2, fa = vf_parse_u32(s[parts[4]..parts[5]]);
        if !ok2 { vf_fail("modular-format attribute first arg index is not an integer"); vf_wv(v); return; }
        if fa > ub { vf_fail("modular-format attribute first arg index is out of bounds"); vf_wv(v); return; }
        if parts[7] == parts[6] { vf_fail("modular-format attribute modular implementation function name cannot be empty"); vf_wv(v); return; }
        if parts[9] == parts[8] { vf_fail("modular-format attribute implementation name cannot be empty"); vf_wv(v); return; }
    }
    let tf = vf_fn_str_attr(al, "target-features");
    if tf >= 0 {
        let s = vf_attr_sval(tf);
        if s.len > 0 {
            var st: i64 = 0;
            for j in s.len + 1 {
                if j < s.len && s[j] != ',' { continue; }
                let f = s[st..j];
                st = j + 1;
                if f.len == 0 { vf_fail("target-features attribute should not contain an empty string"); }
                else if !(f[0] == '+' || f[0] == '-') { vf_fail(str("target feature '", f, "' must start with a '+' or '-'")); vf_wv(v); return; }
            }
        }
    }
}

fn vf_parse_u32(s: const u8[:]) -> bool, u64 {
    if s.len == 0 { return false, 0; }
    var n: u64 = 0;
    for c in s {
        if c < '0' || c > '9' { return false, 0; }
        n = n * 10 + ((c - '0') as u64);
        if n > 0xFFFFFFFF { return false, 0; }
    }
    return true, n;
}

fn vf_alloc_size_param(ft: i32, name: const u8[:], p: i64, v: i32) -> bool {
    if p >= ty_fn_nparams(ft) { vf_fail(str("'allocsize' ", name, " argument is out of bounds")); vf_wv(v); return false; }
    if !ty_is_int(ty_fn_param(ft, p)) { vf_fail(str("'allocsize' ", name, " argument must refer to an integer parameter")); vf_wv(v); return false; }
    return true;
}

// VFABI::tryDemangleForVFABI (only the shape checks: _ZGV<isa><mask><vlen><params>_<name>(<vectorname>))
fn vf_vfabi_demangles(s: const u8[:], ft: i32) -> bool {
    if !starts_with(s, "_ZGV") { return false; }
    var p: i64 = 4;
    if p >= s.len { return false; }
    // ISA: "_LLVM_" or one letter
    if starts_with(s[p..], "_LLVM_") { p += 6; }
    else {
        let c = s[p];
        if !(c == 'b' || c == 'c' || c == 'd' || c == 'e' || c == 'n' || c == 's' || c == 'r') { return false; }
        p++;
    }
    if p >= s.len || !(s[p] == 'M' || s[p] == 'N') { return false; }
    p++;
    if p >= s.len { return false; }
    if s[p] == 'x' { p++; }
    else {
        var d = 0;
        while p < s.len && s[p] >= '0' && s[p] <= '9' { p++; d++; }
        if d == 0 { return false; }
    }
    // parameters until '_'
    var nparams = 0;
    while p < s.len && s[p] != '_' {
        let c = s[p];
        if c == 'v' || c == 'u' { p++; nparams++; }
        else if c == 'l' || c == 'R' || c == 'L' || c == 'U' || c == 'l' { p++; if p < s.len && s[p] == 's' { p++; } while p < s.len && ((s[p] >= '0' && s[p] <= '9') || s[p] == 'n') { p++; } nparams++; }
        else if c == 'a' { p++; while p < s.len && s[p] >= '0' && s[p] <= '9' { p++; } }
        else { return false; }
    }
    if nparams == 0 { return false; }
    if p >= s.len { return false; }
    p++;
    // <scalarname>(<vectorname>) or <scalarname>
    let rest = s[p..];
    if rest.len == 0 { return false; }
    let lp = find(rest, "(");
    if lp >= 0 {
        if rest[rest.len - 1] != ')' || lp + 2 > rest.len - 1 { return false; }
        if lp == 0 { return false; }
    }
    if starts_with(s, "_ZGV_LLVM_") && lp < 0 { return false; }
    if nparams as i64 != ty_fn_nparams(ft) { return false; }
    return true;
}

// verifySwiftErrorValue. Returns false when a check failed.
fn vf_verify_swifterror_value(v: i32) -> bool {
    var u = vals[v].first_use;
    while u >= 0 {
        let user = uses[u].user;
        let ok = vals[user].kind == VK_INST && (iop(user) == OP_LOAD || iop(user) == OP_STORE || iop(user) == OP_CALL || iop(user) == OP_INVOKE);
        if !ok { vf_fail("swifterror value can only be loaded and stored from, or as a swifterror argument!"); vf_wv(v); vf_wv(user); return false; }
        if iop(user) == OP_STORE && op(user, 1) != v { vf_fail("swifterror value should be the second operand when used by stores"); vf_wv(v); vf_wv(user); return false; }
        if iop(user) == OP_CALL || iop(user) == OP_INVOKE {
            for i in cb_nargs(user) {
                if op(user, i) == v && !vf_param_has_attr(user, i, AK_SwiftError) {
                    vf_fail("swifterror value when used in a callsite should be marked with swifterror attribute"); vf_wv(v); vf_wv(user); return false;
                }
            }
        }
        u = uses[u].next;
    }
    return true;
}

// CallBase::paramHasAttr: on the call site, or on the called function's declaration
fn vf_param_has_attr(cb: i32, i: i64, kind: i64) -> bool {
    if aset_has(alist_param(insts[inst_of(cb)].attrs, i), kind) { return true; }
    let c = cb_callee(cb);
    if vals[c].kind == VK_FUNC && globs[glob_of(c)].vty == insts[inst_of(cb)].ty2 {
        if aset_has(alist_param(globs[glob_of(c)].attrs, i), kind) { return true; }
    }
    return false;
}
fn vf_param_attr(cb: i32, i: i64, kind: i64) -> i32 {
    let a = aset_find(alist_param(insts[inst_of(cb)].attrs, i), kind);
    if a >= 0 { return a; }
    let c = cb_callee(cb);
    if vals[c].kind == VK_FUNC && globs[glob_of(c)].vty == insts[inst_of(cb)].ty2 {
        return aset_find(alist_param(globs[glob_of(c)].attrs, i), kind);
    }
    return -1;
}
fn vf_fn_has_attr(cb: i32, kind: i64) -> bool {
    if aset_has(alist_fn(insts[inst_of(cb)].attrs), kind) { return true; }
    let c = cb_callee(cb);
    if vals[c].kind == VK_FUNC { return aset_has(alist_fn(globs[glob_of(c)].attrs), kind); }
    return false;
}

// CallBase::getCalledFunction: a Function with the call's function type
fn vf_called_function(cb: i32) -> i32 {
    let c = cb_callee(cb);
    if vals[c].kind == VK_FUNC && globs[glob_of(c)].vty == insts[inst_of(cb)].ty2 { return c; }
    return -1;
}
// CallBase::getIntrinsicID
// (the callee operand's intrinsic even when the call's function type differs)
fn vf_call_iid(cb: i32) -> i64 {
    let c = cb_callee(cb);
    if vals[c].kind != VK_FUNC { return 0; }
    return func_iid(c);
}

// Value::stripInBoundsOffsets (casts and inbounds GEPs)
fn vf_strip_inbounds(v0: i32) -> i32 {
    var v = v0;
    loop {
        let k = vals[v].kind;
        if k == VK_INST || k == VK_CEXPR {
            let o = if k == VK_CEXPR { csts[vals[v].sub].op as i64 } else { iop(v) };
            if o == OP_BITCAST || o == OP_ADDRSPACECAST { v = op(v, 0); continue; }
            if o == OP_GEP {
                let fl = if k == VK_CEXPR { csts[vals[v].sub].flags } else { insts[inst_of(v)].flags };
                if (fl & GEP_INBOUNDS) != 0 { v = op(v, 0); continue; }
            }
        }
        return v;
    }
}

// AllocaInst::isUsedWithInAlloca: bit 1 of the alloca's bits
fn vf_alloca_inalloca(a: i32) -> bool { (insts[inst_of(a)].bits & 1) != 0 }

// visitCallBase
fn vf_visit_call_base(cb: i32) {
    let x = insts[inst_of(cb)];
    let callee = cb_callee(cb);
    if !vf_ty_is_ptr(vals[callee].ty) { vf_fail("Called function must be a pointer!"); vf_wv(cb); return; }
    let ft = x.ty2;
    let na = cb_nargs(cb);
    let np = ty_fn_nparams(ft);
    if ty_fn_vararg(ft) {
        if na < np { vf_fail("Called function requires more parameters than were provided!"); vf_wv(cb); return; }
    } else {
        if na != np { vf_fail("Incorrect number of arguments passed to called function!"); vf_wv(cb); return; }
    }
    for i in np {
        if vals[op(cb, i)].ty != ty_fn_param(ft, i) { vf_fail("Call parameter type does not match function signature!"); vf_wv(op(cb, i)); vf_wt(ty_fn_param(ft, i)); vf_wv(cb); return; }
    }
    let al = x.attrs;
    if alists[al].n as i64 > na + 2 { vf_fail("Attribute after last parameter!"); vf_wv(cb); return; }
    let sc = vf_strip_casts(callee, false);
    let cf = if vals[sc].kind == VK_FUNC { sc } else { -1 };
    let is_intr = cf >= 0 && vf_is_intrinsic(cf);
    if is_intr && globs[glob_of(cf)].vty != ft { vf_fail("Intrinsic called with incompatible signature"); vf_wv(cb); return; }
    let cc = x.cc as i64;
    if cc == 104 || cc == 105 || cc == 124 || cc == 90 || cc == 96 || cc == 88 || cc == 93 || cc == 91 || cc == 95 || cc == 89 || cc == 87 || cc == 76 || cc == 71 {
        vf_fail("calling convention does not permit calls"); vf_wv(cb); return;
    }
    if !is_intr {
        if vf_ty_sized(ty_fn_ret(ft)) && dl_align(ty_fn_ret(ft), true) > ((1 as i64) << 32) { vf_fail("Incorrect alignment of return type to called function!"); vf_wv(cb); return; }
        for i in np {
            let t = ty_fn_param(ft, i);
            if vf_ty_sized(t) && dl_align(t, true) > ((1 as i64) << 32) { vf_fail("Incorrect alignment of argument passed to called function!"); vf_wv(cb); return; }
        }
    }
    let fs = alist_fn(al);
    if aset_has(fs, AK_Speculatable) {
        if !(cf >= 0 && aset_has(alist_fn(globs[glob_of(cf)].attrs), AK_Speculatable)) { vf_fail("speculatable attribute may not apply to call sites"); vf_wv(cb); return; }
    }
    if aset_has(fs, AK_Preallocated) {
        if val_name_is(vf_called_function(cb), "llvm.call.preallocated.arg") == false { vf_fail("preallocated as a call site attribute can only be on llvm.call.preallocated.arg"); return; }
    }
    if aset_has(fs, AK_DenormalFPEnv) { vf_fail("denormal_fpenv attribute may not apply to call sites"); vf_wv(cb); return; }
    let is_asm = vals[callee].kind == VK_INLINEASM;
    vf_verify_function_attrs(ft, al, cb, is_intr, is_asm);
    // inalloca: the last parameter's alloca must be used with inalloca
    if np > 0 && vf_param_has_attr(cb, np - 1, AK_InAlloca) {
        let a = vf_strip_inbounds(op(cb, np - 1));
        if vals[a].kind == VK_INST && iop(a) == OP_ALLOCA && !vf_alloca_inalloca(a) { vf_fail("inalloca argument for call has mismatched alloca"); vf_wv(a); vf_wv(cb); return; }
    }
    for i in np {
        if vf_param_has_attr(cb, i, AK_SwiftError) {
            let sa = op(cb, i);
            let a = vf_strip_inbounds(sa);
            if vals[a].kind == VK_INST && iop(a) == OP_ALLOCA {
                if (insts[inst_of(a)].bits & 2) == 0 { vf_fail("swifterror argument for call has mismatched alloca"); vf_wv(a); vf_wv(cb); return; }
                continue;
            }
            if vals[sa].kind != VK_ARG { vf_fail("swifterror argument should come from an alloca or parameter"); vf_wv(sa); vf_wv(cb); return; }
            let pf = args_parent[vals[sa].sub];
            if !aset_has(alist_param(globs[glob_of(pf)].attrs, args_no[vals[sa].sub] as i64), AK_SwiftError) {
                vf_fail("swifterror argument for call has mismatched parameter"); vf_wv(sa); vf_wv(cb); return;
            }
        }
        if aset_has(alist_param(al, i), AK_ImmArg) {
            if !(cf >= 0 && aset_has(alist_param(globs[glob_of(cf)].attrs, i), AK_ImmArg)) { vf_fail("immarg may not apply only to call sites"); vf_wv(op(cb, i)); vf_wv(cb); return; }
        }
        if vf_param_has_attr(cb, i, AK_ImmArg) {
            let av = op(cb, i);
            if !((vals[av].kind == VK_CINT || vals[av].kind == VK_CFP) && !ty_is_vector(vals[av].ty)) { vf_fail("immarg operand has non-immediate parameter"); vf_wv(av); vf_wv(cb); return; }
            let ra = vf_param_attr(cb, i, AK_Range);
            if ra >= 0 && vals[av].kind == VK_CINT {
                if !vf_range_attr_contains(ra, av) {
                    let wi = attrs[ra].i1 as! i64;
                    var m: u8[>..] = [];
                    m.append("immarg value ");
                    vf_append_apint(m, av, true);
                    m.append(" for arg ");
                    format(m, i);
                    m.append(" out of range [");
                    vf_append_apint(m, words[wi + 1] as! i32, true);
                    m.append(",");
                    vf_append_apint(m, words[wi + 2] as! i32, true);
                    m.append(")");
                    vf_fail(m); vf_wv(cb); return;
                }
            }
        }
        if vf_param_has_attr(cb, i, AK_Preallocated) {
            var has_ob = false;
            for k in cb_nbundles(cb) { if sbytes(cb_bundle_tag(cb, k)) == "preallocated" { has_ob = true; } }
            let must = iop(cb) == OP_CALL && x.pred == 2;
            if has_ob == must { vf_fail("preallocated operand either requires a preallocated bundle or the call to be musttail (but not both)"); vf_wv(op(cb, i)); vf_wv(cb); return; }
        }
    }
    if ty_fn_vararg(ft) {
        var saw_nest = false;
        var saw_ret = false;
        for i in np {
            if aset_has(alist_param(al, i), AK_Nest) { saw_nest = true; }
            if aset_has(alist_param(al, i), AK_Returned) { saw_ret = true; }
        }
        let iid = vf_call_iid(cb);
        for i in np..na {
            let t = vals[op(cb, i)].ty as i32;
            let s = alist_param(al, i);
            vf_verify_parameter_attrs(s, t, cb);
            if aset_has(s, AK_Nest) {
                if saw_nest { vf_fail("More than one parameter has attribute nest!"); vf_wv(cb); return; }
                saw_nest = true;
            }
            if aset_has(s, AK_Returned) {
                if saw_ret { vf_fail("More than one parameter has attribute returned!"); vf_wv(cb); return; }
                if !vf_lossless_bitcast(t, ty_fn_ret(ft)) { vf_fail("Incompatible argument and return types for 'returned' attribute"); vf_wv(cb); return; }
                saw_ret = true;
            }
            if !(iid != 0 && intr_name(iid) == "llvm.experimental.gc.statepoint") {
                if aset_has(s, AK_StructRet) { vf_fail("Attribute 'sret' cannot be used for vararg call arguments!"); vf_wv(cb); return; }
            }
            if aset_has(s, AK_InAlloca) {
                if i != na - 1 { vf_fail("inalloca isn't on the last argument!"); vf_wv(cb); return; }
            }
        }
    }
    if !is_intr {
        for i in np {
            let pt = ty_fn_param(ft, i);
            if ty_kind(pt) == TK_METADATA { vf_fail("Function has metadata parameter but isn't an intrinsic"); vf_wv(cb); return; }
            if vf_ty_is_token_like(pt) { vf_fail("Function has token parameter but isn't an intrinsic"); vf_wv(cb); return; }
        }
    }
    let called = vf_called_function(cb);
    if called < 0 {
        if vf_ty_is_token_like(ty_fn_ret(ft)) { vf_fail("Return type cannot be token for indirect call!"); return; }
        if ty_kind(ty_fn_ret(ft)) == TK_X86_AMX { vf_fail("Return type cannot be x86_amx for indirect call!"); return; }
    }
    let iid = vf_call_iid(cb);
    if iid != 0 { vf_visit_intrinsic_call(iid, cb); }
    if !vf_check_bundles(cb, called) { return; }
    // inlinable call without !dbg in a function with debug info
    if dinfo_func_subprogram(vf_cur_fn) >= 0 && called >= 0 && !vf_is_interposable(called) && !func_is_decl(called) && dinfo_func_subprogram(called) >= 0 {
        if vf_inst_md(cb, 0) < 0 { vf_fail_di("inlinable function call in a function with debug info must have a !dbg location"); vf_wv(cb); return; }
    }
    if is_asm { vf_verify_inline_asm_call(cb); }
    vf_conv_visit(cb);
    vf_visit_instruction(cb);
}

fn val_name_is(v: i32, s: const u8[:]) -> bool { v >= 0 && vals[v].name >= 0 && sbytes(vals[v].name) == s }

// ConstantRange::contains for a range attribute
fn vf_range_attr_contains(ra: i32, c: i32) -> bool {
    let wi = attrs[ra].i1 as! i64;
    let bw = words[wi] as! i64;
    if bw > 64 { return true; }
    let mask: u64 = if bw == 64 { 0 - (1 as u64) } else { ((1 as u64) << (bw as u64)) - 1 };
    let lo = cint_lo(words[wi + 1] as! i32) & mask;
    let hi = cint_lo(words[wi + 2] as! i32) & mask;
    let v = cint_lo(c) & mask;
    if lo == hi { return lo == mask; }
    return ((v - lo) & mask) < ((hi - lo) & mask);
}

// APInt printed by formatv("{}") (signed decimal)
fn vf_append_apint(m: u8[>..]&, c: i32, signed: bool) {
    let bw = ty_bits(ty_scalar(vals[c].ty));
    var v = cint_lo(c);
    if bw < 64 { v = v & (((1 as u64) << (bw as u64)) - 1); }
    if signed && bw <= 64 {
        let sv = if bw < 64 && ((v >> ((bw - 1) as u64)) & 1) != 0 { (v | ~(((1 as u64) << (bw as u64)) - 1)) as! i64 } else { v as! i64 };
        format(m, sv);
    } else {
        format_u64_dec(m, v);
    }
}

// The operand bundle checks of visitCallBase. Returns false when a check failed.
fn vf_check_bundles(cb: i32, called: i32) -> bool {
    var seen: i32[>..<] = [];
    var found_ptrauth = false;
    for k in cb_nbundles(cb) {
        let tag = sbytes(cb_bundle_tag(cb, k));
        let b = cb_bundle_begin(cb, k);
        let n = cb_bundle_count(cb, k);
        let names: const u8[:][] = ["deopt", "gc-transition", "funclet", "cfguardtarget", "ptrauth", "kcfi", "preallocated", "gc-live", "clang.arc.attachedcall"];
        var ti: i64 = -1;
        for nm, j in names { if nm == tag { ti = j as i64; } }
        if ti < 0 { continue; }
        var dup = false;
        for s in seen { if s as i64 == ti { dup = true; } }
        if dup {
            let msgs: const u8[:][] = ["Multiple deopt operand bundles", "Multiple gc-transition operand bundles", "Multiple funclet operand bundles",
                "Multiple CFGuardTarget operand bundles", "Multiple ptrauth operand bundles", "Multiple kcfi operand bundles",
                "Multiple preallocated operand bundles", "Multiple gc-live operand bundles", "Multiple \"clang.arc.attachedcall\" operand bundles"];
            vf_fail(msgs[ti]); vf_wv(cb); return false;
        }
        seen.push(ti as i32);
        if ti == 2 {
            if n != 1 { vf_fail("Expected exactly one funclet bundle operand"); vf_wv(cb); return false; }
            let p = op(cb, b);
            if !(vals[p].kind == VK_INST && (iop(p) == OP_CATCHPAD || iop(p) == OP_CLEANUPPAD)) { vf_fail("Funclet bundle operands should correspond to a FuncletPadInst"); vf_wv(cb); return false; }
        } else if ti == 3 {
            if n != 1 { vf_fail("Expected exactly one cfguardtarget bundle operand"); vf_wv(cb); return false; }
        } else if ti == 4 {
            found_ptrauth = true;
            if n != 2 { vf_fail("Expected exactly two ptrauth bundle operands"); vf_wv(cb); return false; }
            let k0 = op(cb, b);
            if !(vals[k0].kind == VK_CINT && ty_is_int(vals[k0].ty) && ty_bits(vals[k0].ty) == 32) { vf_fail("Ptrauth bundle key operand must be an i32 constant"); vf_wv(cb); return false; }
            let d = op(cb, b + 1);
            if !(ty_is_int(vals[d].ty) && ty_bits(vals[d].ty) == 64) { vf_fail("Ptrauth bundle discriminator operand must be an i64"); vf_wv(cb); return false; }
        } else if ti == 5 {
            if n != 1 { vf_fail("Expected exactly one kcfi bundle operand"); vf_wv(cb); return false; }
            let k0 = op(cb, b);
            if !(vals[k0].kind == VK_CINT && ty_is_int(vals[k0].ty) && ty_bits(vals[k0].ty) == 32) { vf_fail("Kcfi bundle operand must be an i32 constant"); vf_wv(cb); return false; }
        } else if ti == 6 {
            if n != 1 { vf_fail("Expected exactly one preallocated bundle operand"); vf_wv(cb); return false; }
            let inp = op(cb, b);
            var ok = vals[inp].kind == VK_INST && iop(inp) == OP_CALL;
            if ok { ok = val_name_is(vf_called_function(inp), "llvm.call.preallocated.setup"); }
            if !ok { vf_fail("\"preallocated\" argument must be a token from llvm.call.preallocated.setup"); vf_wv(cb); return false; }
        } else if ti == 8 {
            if !vf_verify_attached_call(cb, b, n) { return false; }
        }
    }
    if called >= 0 && found_ptrauth { vf_fail("Direct call cannot have a ptrauth bundle"); vf_wv(cb); return false; }
    return true;
}

fn vf_verify_attached_call(cb: i32, b: i64, n: i64) -> bool {
    let rt = ty_fn_ret(insts[inst_of(cb)].ty2);
    if !(vf_ty_is_ptr(rt) || (vf_fn_has_attr(cb, AK_NoReturn) && rt == T_VOID)) {
        vf_fail("a call with operand bundle \"clang.arc.attachedcall\" must call a function returning a pointer or a non-returning function that has a void return type"); vf_wv(cb); return false;
    }
    if !(n == 1 && vals[op(cb, b)].kind == VK_FUNC) { vf_fail("operand bundle \"clang.arc.attachedcall\" requires one function as an argument"); vf_wv(cb); return false; }
    let fnv = op(cb, b);
    let nm = val_name(fnv);
    var ok = false;
    if func_iid(fnv) != 0 {
        ok = nm == "llvm.objc.retainAutoreleasedReturnValue" || nm == "llvm.objc.claimAutoreleasedReturnValue" || nm == "llvm.objc.unsafeClaimAutoreleasedReturnValue";
    } else {
        ok = nm == "objc_retainAutoreleasedReturnValue" || nm == "objc_claimAutoreleasedReturnValue" || nm == "objc_unsafeClaimAutoreleasedReturnValue";
    }
    if !ok { vf_fail("invalid function argument"); vf_wv(cb); return false; }
    return true;
}

// visitCallInst + verifyMustTailCall
fn vf_visit_call_inst(ci: i32) {
    vf_visit_call_base(ci);
    if insts[inst_of(ci)].pred == 2 { vf_verify_musttail(ci); }
}

fn vf_abi_attrs(al: i32, i: i64, out: i32[>..<]&) {
    out.clear();
    let s = alist_param(al, i);
    let ks: i64[] = [AK_StructRet, AK_ByVal, AK_InAlloca, AK_InReg, AK_StackAlignment, AK_SwiftSelf, AK_SwiftAsync, AK_SwiftError, AK_Preallocated, AK_ByRef];
    for k in ks { let a = aset_find(s, k); if a >= 0 { out.push(a); } }
    if aset_has(s, AK_Alignment) && (aset_has(s, AK_ByVal) || aset_has(s, AK_ByRef)) { out.push(aset_find(s, AK_Alignment)); }
}

fn vf_tailcc_attrs(xs: const i32[:], ctx: const u8[:]) -> bool {
    let ks: i64[] = [AK_InAlloca, AK_InReg, AK_SwiftError, AK_Preallocated, AK_ByRef];
    let ns: const u8[:][] = ["inalloca", "inreg", "swifterror", "preallocated", "byref"];
    for j in 5 {
        for a in xs { if attrs[a].kind as i64 == ks[j] { vf_fail(str(ns[j], " attribute not allowed in ", ctx)); return false; } }
    }
    return true;
}

fn vf_verify_musttail(ci: i32) {
    let x = insts[inst_of(ci)];
    if vals[cb_callee(ci)].kind == VK_INLINEASM { vf_fail("cannot use musttail call with inline asm"); vf_wv(ci); return; }
    let f = vf_cur_fn;
    let crt = globs[glob_of(f)].vty;
    let cet = x.ty2;
    if ty_fn_vararg(crt) != ty_fn_vararg(cet) { vf_fail("cannot guarantee tail call due to mismatched varargs"); vf_wv(ci); return; }
    if ty_fn_ret(crt) != ty_fn_ret(cet) { vf_fail("cannot guarantee tail call due to mismatched return types"); vf_wv(ci); return; }
    if globs[glob_of(f)].cc != x.cc { vf_fail("cannot guarantee tail call due to mismatched calling conv"); vf_wv(ci); return; }
    let nx = inst_next(ci);
    if !(nx >= 0 && iop(nx) == OP_RET) { vf_fail("musttail call must precede a ret"); vf_wv(ci); return; }
    if nops(nx) > 0 {
        let rv = op(nx, 0);
        if !(rv == ci || vals[rv].kind == VK_UNDEF || vals[rv].kind == VK_POISON) { vf_fail("musttail call result must be returned"); vf_wv(nx); return; }
    }
    let cal = globs[glob_of(f)].attrs;
    let eal = x.attrs;
    var a: i32[>..<] = [];
    var b: i32[>..<] = [];
    let cc = x.cc as i64;
    if cc == CC_SWIFTTAIL || cc == CC_TAIL {
        let nm = if cc == CC_TAIL { "tailcc" } else { "swifttailcc" };
        for i in ty_fn_nparams(crt) { vf_abi_attrs(cal, i, a); if !vf_tailcc_attrs(a, str(nm, " musttail caller")) { return; } }
        for i in ty_fn_nparams(cet) { vf_abi_attrs(eal, i, a); if !vf_tailcc_attrs(a, str(nm, " musttail callee")) { return; } }
        if ty_fn_vararg(crt) { vf_fail(str("cannot guarantee ", nm, " tail call for varargs function")); return; }
        return;
    }
    if vf_call_iid(ci) == 0 {
        if ty_fn_nparams(crt) != ty_fn_nparams(cet) { vf_fail("cannot guarantee tail call due to mismatched parameter counts"); vf_wv(ci); return; }
        for i in ty_fn_nparams(crt) {
            if ty_fn_param(crt, i) != ty_fn_param(cet, i) { vf_fail("cannot guarantee tail call due to mismatched parameter types"); vf_wv(ci); return; }
        }
    }
    for i in ty_fn_nparams(crt) {
        vf_abi_attrs(cal, i, a);
        vf_abi_attrs(eal, i, b);
        var same = a.len == b.len;
        if same { for j in a.len { if a[j] != b[j] { same = false; } } }
        if !same { vf_fail("cannot guarantee tail call due to mismatched ABI impacting function attributes"); vf_wv(ci); vf_wv(op(ci, i)); return; }
    }
}

// verifyInlineAsmCall: InlineAsm::ParseConstraints, only what decides isLabel / hasArg / isIndirect.
fn vf_verify_inline_asm_call(cb: i32) {
    let a = asms[vals[cb_callee(cb)].sub];
    let cons = sbytes(a.cons);
    var argno: i64 = 0;
    var labels: i64 = 0;
    var st: i64 = 0;
    for j in cons.len + 1 {
        if j < cons.len && cons[j] != ',' { continue; }
        let c = cons[st..j];
        st = j + 1;
        if c.len == 0 { continue; }
        // type: '=' output, '!' label, '~' clobber, else input; '*' indirect
        var p: i64 = 0;
        var is_out = false;
        var is_label = false;
        var is_clobber = false;
        if c[0] == '~' { is_clobber = true; }
        else if c[0] == '=' { is_out = true; p = 1; }
        else if c[0] == '!' { is_label = true; p = 1; }
        var indirect = false;
        if p < c.len && c[p] == '*' { indirect = true; }
        if is_label { labels++; continue; }
        if is_clobber { continue; }
        // hasArg: inputs, and indirect outputs
        let has_arg = !is_out || indirect;
        if !has_arg { continue; }
        if indirect {
            if argno < cb_nargs(cb) {
                let av = op(cb, argno);
                if !vf_ty_is_ptr(vals[av].ty) { vf_fail("Operand for indirect constraint must have pointer type"); vf_wv(cb); return; }
                if vf_param_attr(cb, argno, AK_ElementType) < 0 { vf_fail("Operand for indirect constraint must have elementtype attribute"); vf_wv(cb); return; }
            }
        } else {
            if vf_param_has_attr(cb, argno, AK_ElementType) { vf_fail("Elementtype attribute can only be applied for indirect constraints"); vf_wv(cb); return; }
        }
        argno++;
    }
    if iop(cb) == OP_CALLBR {
        if labels != cb_nindirect(cb) { vf_fail("Number of label constraints does not match number of callbr dests"); vf_wv(cb); return; }
    } else {
        if labels != 0 { vf_fail("Label constraints can only be used with callbr"); vf_wv(cb); return; }
    }
}

// The intrinsic signature/name check at the end of visitFunction. Returns false when a check failed.
fn vf_check_intrinsic_signature(f: i32, iid: i64, ft: i32) -> bool {
    if !intr_signature_valid(iid, ft) {
        let msg = intr_signature_diag(iid, ft);
        if msg.len == 0 { fatal(str("verifier: intrinsic signature matchers disagree on ", val_name(f))); }
        vf_fail(msg);
        vf_wfunc_decl(f);
        return false;
    }
    var ov: i32[>..] = [];
    for t in otys { ov.push(t); }
    let want = intr_full_name(iid, ov);
    if want != val_name(f) {
        vf_fail(str("Intrinsic name not mangled correctly for type arguments! Should be: ", want));
        vf_wfunc_decl(f);
        return false;
    }
    return true;
}
