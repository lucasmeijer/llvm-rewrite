// Vector Function ABI variants of calls. Ports llvm/lib/IR/VFABIDemangler.cpp (tryDemangleForVFABI,
// getVectorVariantNames) and VFDatabase from llvm/include/llvm/Analysis/VectorUtils.h (getMappings,
// hasMaskedVariant, getVectorizedFunction).
//
// Demangled VFInfos live in the vfi_* tables; callers bracket their use with vfi_mark / vfi_release.
import std;
import ir;
import irutil;
import instinfo;

// VFISAKind
let VFISA_ADVSIMD: u8 = 0; let VFISA_SVE: u8 = 1; let VFISA_RVV: u8 = 2; let VFISA_SSE: u8 = 3;
let VFISA_AVX: u8 = 4; let VFISA_AVX2: u8 = 5; let VFISA_AVX512: u8 = 6; let VFISA_LLVM: u8 = 7;
let VFISA_UNKNOWN: u8 = 8;

// VFParamKind
let VFP_VECTOR: u8 = 0; let VFP_LINEAR: u8 = 1; let VFP_LINEAR_REF: u8 = 2; let VFP_LINEAR_VAL: u8 = 3;
let VFP_LINEAR_UVAL: u8 = 4; let VFP_LINEAR_POS: u8 = 5; let VFP_LINEAR_VAL_POS: u8 = 6;
let VFP_LINEAR_REF_POS: u8 = 7; let VFP_LINEAR_UVAL_POS: u8 = 8; let VFP_UNIFORM: u8 = 9;
let VFP_GLOBAL_PREDICATE: u8 = 10;

struct VFParam { pos: i32, kind: u8, step: i64, align: u64 }
// VFInfo: Shape (VF, Parameters), ScalarName, VectorName, ISA
struct VFInfo { vf: i64, scalable: bool, p_at: i32, p_n: i32, scalar_name: i32, vector_name: i32, isa: u8 }

var vfi_tab: VFInfo[>..<];
var vfi_params: VFParam[>..<];

fn vfi_mark() -> i64 { (vfi_tab.len << 32) | vfi_params.len }
fn vfi_release(m: i64) {
    let nt = m >> 32;
    let np = m & 0xFFFFFFFF;
    while vfi_tab.len > nt { vfi_tab.pop(); }
    while vfi_params.len > np { vfi_params.pop(); }
}

fn vfi_param(info: i32, k: i64) -> VFParam { vfi_params[vfi_tab[info].p_at + k] }
fn vfi_nparams(info: i32) -> i64 { vfi_tab[info].p_n as i64 }
// VFInfo::isMasked
fn vfi_is_masked(info: i32) -> bool {
    let n = vfi_nparams(info);
    return n > 0 && vfi_param(info, n - 1).kind == VFP_GLOBAL_PREDICATE;
}

// Module::getFunction(Name)
fn vfi_module_function(name: i32) -> i32 {
    let v = symtab_lookup(modules[cur_module].symtab, name);
    if v >= 0 && vals[v].kind == VK_FUNC { return v; }
    return -1;
}
fn vfi_vector_function(info: i32) -> i32 { vfi_module_function(vfi_tab[info].vector_name) }

// ---------------------------------------------------------------------------------------------
// The demangler. A parse cursor is a (string, position) pair.

struct VFCur { s: const u8[:], p: i64 }

fn vfc_empty(c: VFCur&) -> bool { c.p >= c.s.len }
fn vfc_consume(c: VFCur&, tok: const u8[:]) -> bool {
    if c.s.len - c.p < tok.len { return false; }
    for k in tok.len { if c.s[c.p + k] != tok[k] { return false; } }
    c.p += tok.len;
    return true;
}
// StringRef::consumeInteger(10, unsigned): false (and no change) when there are no digits or on overflow
fn vfc_consume_unsigned(c: VFCur&, out: u64&) -> bool {
    var p = c.p;
    var v: u64 = 0;
    while p < c.s.len && c.s[p] >= '0' && c.s[p] <= '9' {
        let d = (c.s[p] - '0') as u64;
        if v > (0xFFFFFFFFFFFFFFFF - d) / 10 { return false; }
        v = v * 10 + d;
        p++;
    }
    if p == c.p { return false; }
    c.p = p;
    out = v;
    return true;
}
// consumeInteger into an `unsigned` (getAsUnsignedInteger, then the range check of the narrower type)
fn vfc_consume_u32(c: VFCur&, out: i64&) -> bool {
    let save = c.p;
    var v: u64 = 0;
    if !vfc_consume_unsigned(c, v) { return false; }
    if v > 0xFFFFFFFF { c.p = save; return false; }
    out = v as i64;
    return true;
}
// consumeInteger into an `int` (consumeSignedInteger, then the range check of int)
fn vfc_consume_i32(c: VFCur&, out: i64&) -> bool {
    let save = c.p;
    let neg = vfc_consume(c, "-");
    var v: u64 = 0;
    if !vfc_consume_unsigned(c, v) { c.p = save; return false; }
    if neg {
        if v > 0x8000000000000000 { c.p = save; return false; }
        let sv = 0 - (v as i64);
        if sv < -2147483648 { c.p = save; return false; }
        out = sv;
    } else {
        if v > 0x7FFFFFFFFFFFFFFF || v > 2147483647 { c.p = save; return false; }
        out = v as i64;
    }
    return true;
}

// ParseRet
let VFR_OK: i64 = 0; let VFR_NONE: i64 = 1; let VFR_ERROR: i64 = 2;

fn vf_param_kind_from_string(tok: const u8[:]) -> u8 {
    if tok == "v" { return VFP_VECTOR; }
    if tok == "l" { return VFP_LINEAR; }
    if tok == "R" { return VFP_LINEAR_REF; }
    if tok == "L" { return VFP_LINEAR_VAL; }
    if tok == "U" { return VFP_LINEAR_UVAL; }
    if tok == "ls" { return VFP_LINEAR_POS; }
    if tok == "Ls" { return VFP_LINEAR_VAL_POS; }
    if tok == "Rs" { return VFP_LINEAR_REF_POS; }
    if tok == "Us" { return VFP_LINEAR_UVAL_POS; }
    if tok == "u" { return VFP_UNIFORM; }
    fatal("internal: VFABI: This fuction should be invoken only on parameters that have a textual representation");
}

// tryParseParameter(ParseString, PKind, StepOrPos)
fn vf_try_parse_parameter(c: VFCur&, kind: u8&, step: i64&) -> i64 {
    if vfc_consume(c, "v") { kind = VFP_VECTOR; step = 0; return VFR_OK; }
    if vfc_consume(c, "u") { kind = VFP_UNIFORM; step = 0; return VFR_OK; }
    // tryParseLinearWithRuntimeStep
    for tok in ["ls", "Rs", "Ls", "Us"] {
        if vfc_consume(c, tok) {
            kind = vf_param_kind_from_string(tok);
            if !vfc_consume_i32(c, step) { return VFR_ERROR; }
            return VFR_OK;
        }
    }
    // tryParseLinearWithCompileTimeStep
    for tok in ["l", "R", "L", "U"] {
        if vfc_consume(c, tok) {
            kind = vf_param_kind_from_string(tok);
            let negate = vfc_consume(c, "n");
            if !vfc_consume_i32(c, step) { step = 1; }
            if negate { step = (0 - step) as i32 as i64; }
            return VFR_OK;
        }
    }
    return VFR_NONE;
}

// tryParseAlign(ParseString, Alignment)
fn vf_try_parse_align(c: VFCur&, al: u64&) -> i64 {
    if vfc_consume(c, "a") {
        var v: u64 = 0;
        if !vfc_consume_unsigned(c, v) { return VFR_ERROR; }
        if v == 0 || (v & (v - 1)) != 0 { return VFR_ERROR; }
        al = v;
        return VFR_OK;
    }
    return VFR_NONE;
}

// getElementCountForTy(ISA, Ty): the known minimum of the scalable count, 0 for none
fn vf_element_count_for_ty(t: i32) -> i64 {
    let k = types[t].kind;
    if (k == TK_INT && ty_bits(t) == 64) || k == TK_DOUBLE || k == TK_PTR { return 2; }
    if (k == TK_INT && ty_bits(t) == 32) || k == TK_FLOAT { return 4; }
    if (k == TK_INT && ty_bits(t) == 16) || k == TK_HALF || k == TK_BFLOAT { return 8; }
    if k == TK_INT && ty_bits(t) == 8 { return 16; }
    return 0;
}

// getScalableECFromSignature(Signature, ISA, Params): 0 for none
fn vf_scalable_ec_from_signature(fty: i32, p_at: i64, p_n: i64) -> i64 {
    var min_ec: i64 = 0xFFFFFFFF;
    for k in p_n {
        let p = vfi_params[p_at + k];
        if p.kind == VFP_VECTOR {
            let ec = vf_element_count_for_ty(ty_fn_param(fty, p.pos as i64));
            if ec == 0 { return 0; }
            if ec < min_ec { min_ec = ec; }
        }
    }
    let rt = ty_fn_ret(fty);
    if rt != T_VOID {
        var cts: i32[>..<] = [];
        if ty_is_struct(rt) {
            // isUnpackedStructLiteral
            if (types[rt].flags & TF_NAMED) != 0 || (types[rt].flags & TF_PACKED) != 0 { return 0; }
            for k in ty_count(rt) { cts.push(ty_field(rt, k)); }
        } else {
            cts.push(rt);
        }
        for t in cts {
            let ec = vf_element_count_for_ty(t);
            if ec == 0 { return 0; }
            if ec < min_ec { min_ec = ec; }
        }
    }
    if min_ec < 0xFFFFFFFF { return min_ec; }
    return 0;
}

// VFABI::tryDemangleForVFABI(MangledName, FTy): the new VFInfo, or -1
fn vf_try_demangle(mangled: const u8[:], fty: i32) -> i32 {
    var c = VFCur { s: mangled, p: 0 };
    if !vfc_consume(c, "_ZGV") { return -1; }
    // tryParseISA
    if vfc_empty(c) { return -1; }
    var isa = VFISA_UNKNOWN;
    if vfc_consume(c, "_LLVM_") {
        isa = VFISA_LLVM;
    } else {
        let ch = c.s[c.p];
        if ch == 'n' { isa = VFISA_ADVSIMD; }
        else if ch == 's' { isa = VFISA_SVE; }
        else if ch == 'r' { isa = VFISA_RVV; }
        else if ch == 'b' { isa = VFISA_SSE; }
        else if ch == 'c' { isa = VFISA_AVX; }
        else if ch == 'd' { isa = VFISA_AVX2; }
        else if ch == 'e' { isa = VFISA_AVX512; }
        c.p++;
    }
    // tryParseMask
    var masked = false;
    if vfc_consume(c, "M") { masked = true; }
    else if vfc_consume(c, "N") { masked = false; }
    else { return -1; }
    // tryParseVLEN
    var vf: i64 = 0;
    var scalable = false;
    if vfc_consume(c, "x") {
        if isa != VFISA_SVE && isa != VFISA_RVV { return -1; }
        scalable = true;
    } else {
        if !vfc_consume_u32(c, vf) { return -1; }
        if vf == 0 { return -1; }
    }
    let p_at = vfi_params.len;
    var found = VFR_OK;
    while found == VFR_OK {
        let pos = vfi_params.len - p_at;
        var kind: u8 = VFP_VECTOR;
        var step: i64 = 0;
        found = vf_try_parse_parameter(c, kind, step);
        if found == VFR_ERROR { vfi_release_params(p_at); return -1; }
        if found == VFR_OK {
            var al: u64 = 1;
            if vf_try_parse_align(c, al) == VFR_ERROR { vfi_release_params(p_at); return -1; }
            vfi_params.push(VFParam { pos: pos as i32, kind: kind, step: step, align: al });
        }
    }
    let np = vfi_params.len - p_at;
    if np == 0 || np != ty_fn_nparams(fty) { vfi_release_params(p_at); return -1; }
    if scalable {
        vf = vf_scalable_ec_from_signature(fty, p_at, np);
        if vf == 0 { vfi_release_params(p_at); return -1; }
    }
    if !vfc_consume(c, "_") { vfi_release_params(p_at); return -1; }
    let s0 = c.p;
    while c.p < c.s.len && c.s[c.p] != '(' { c.p++; }
    if c.p == s0 { vfi_release_params(p_at); return -1; }
    let scalar_name = intern(c.s[s0..c.p]);
    var vector_name = intern(mangled);
    if vfc_consume(c, "(") {
        if c.s[c.s.len - 1] != ')' { vfi_release_params(p_at); return -1; }
        if c.s.len - 1 == c.p { vfi_release_params(p_at); return -1; }
        vector_name = intern(c.s[c.p..c.s.len - 1]);
    }
    if isa == VFISA_LLVM && sbytes(vector_name) == mangled { vfi_release_params(p_at); return -1; }
    if masked { vfi_params.push(VFParam { pos: np as i32, kind: VFP_GLOBAL_PREDICATE, step: 0, align: 1 }); }
    let id = vfi_tab.len as i32;
    vfi_tab.push(VFInfo { vf: vf, scalable: scalable, p_at: p_at as i32, p_n: (vfi_params.len - p_at) as i32,
                          scalar_name: scalar_name, vector_name: vector_name, isa: isa });
    return id;
}
fn vfi_release_params(p_at: i64) { while vfi_params.len > p_at { vfi_params.pop(); } }

// CI.getFnAttr("vector-function-abi-variant").getValueAsString(): the call site's attribute, else the callee's
fn vf_mappings_attr(ci: i32) -> const u8[:] {
    var a = aset_find_str(alist_fn(insts[inst_of(ci)].attrs), "vector-function-abi-variant");
    if a < 0 {
        let c = cb_callee(ci);
        if c >= 0 && vals[c].kind == VK_FUNC { a = aset_find_str(alist_fn(func_attrs(c)), "vector-function-abi-variant"); }
    }
    if a < 0 || attrs[a].sval < 0 { return ""; }
    return sbytes(attrs[a].sval);
}

// VFABI::getVectorVariantNames(CI, VariantMappings): interned names, in first-occurrence order
fn vf_vector_variant_names(ci: i32, out: i32[>..<]&) {
    let s = vf_mappings_attr(ci);
    if s.len == 0 { return; }
    let fty = insts[inst_of(ci)].ty2;
    var seen: i32[>..<] = [];
    var st: i64 = 0;
    var k: i64 = 0;
    while k <= s.len {
        if k == s.len || s[k] == ',' {
            let nm = intern(s[st..k]);
            var dup = false;
            for x in seen { if x == nm { dup = true; break; } }
            if !dup {
                seen.push(nm);
                let m = vfi_mark();
                let info = vf_try_demangle(sbytes(nm), fty);
                let ok = info >= 0 && vfi_vector_function(info) >= 0;
                vfi_release(m);
                if ok { out.push(nm); }
            }
            st = k + 1;
        }
        k++;
    }
}

// VFDatabase::getMappings(CI): pushes the VFInfo ids
fn vf_get_mappings(ci: i32, out: i32[>..<]&) {
    let f = called_function(ci);
    if f < 0 { return; }
    let scalar_name = vals[f].name;
    var names: i32[>..<] = [];
    vf_vector_variant_names(ci, names);
    let fty = insts[inst_of(ci)].ty2;
    for nm in names {
        let m = vfi_mark();
        let info = vf_try_demangle(sbytes(nm), fty);
        if info >= 0 && vfi_tab[info].scalar_name == scalar_name {
            if vfi_vector_function(info) < 0 { fatal("internal: VFDatabase: Vector function is missing."); }
            out.push(info);
        } else {
            vfi_release(m);
        }
    }
}

// !VFDatabase::getMappings(CI).empty()
fn vf_has_mappings(ci: i32) -> bool {
    if !is_inst(ci) || iop(ci) != OP_CALL { return false; }
    let m = vfi_mark();
    var ms: i32[>..<] = [];
    vf_get_mappings(ci, ms);
    vfi_release(m);
    return ms.len != 0;
}

// VFDatabase::hasMaskedVariant(CI, VF); vf 0: any VF
fn vf_has_masked_variant(ci: i32, vf: i64) -> bool {
    let m = vfi_mark();
    var ms: i32[>..<] = [];
    vf_get_mappings(ci, ms);
    var r = false;
    for info in ms {
        if (vf == 0 || (vfi_tab[info].vf == vf && !vfi_tab[info].scalable)) && vfi_is_masked(info) { r = true; break; }
    }
    vfi_release(m);
    return r;
}

// VFDatabase(CI).getVectorizedFunction(VFShape::get(CI.getFunctionType(), VF, HasGlobalPred)) for a fixed VF:
// every parameter Vector, plus a trailing GlobalPredicate when masked
fn vf_vectorized_function(ci: i32, vf: i64, masked: bool) -> i32 {
    if vf == 1 && !masked { return called_function(ci); }
    let fty = insts[inst_of(ci)].ty2;
    let n = ty_fn_nparams(fty);
    let m = vfi_mark();
    var ms: i32[>..<] = [];
    vf_get_mappings(ci, ms);
    var r: i32 = -1;
    for info in ms {
        if vfi_tab[info].vf != vf || vfi_tab[info].scalable { continue; }
        let want = n + (if masked { 1 } else { 0 });
        if vfi_nparams(info) != want { continue; }
        var ok = true;
        for k in want {
            let p = vfi_param(info, k);
            let kind = if k == n { VFP_GLOBAL_PREDICATE } else { VFP_VECTOR };
            if p.pos as i64 != k || p.kind != kind || p.step != 0 || p.align != 1 { ok = false; break; }
        }
        if ok { r = vfi_vector_function(info); break; }
    }
    vfi_release(m);
    return r;
}
