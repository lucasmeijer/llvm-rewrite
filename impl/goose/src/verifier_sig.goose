// The IR Verifier: the diagnostic of an intrinsic whose prototype does not match its .td description. Port of
// matchIntrinsicType / isSignatureValid with their messages (llvm/lib/IR/Intrinsics.cpp, the raw_ostream
// variant the Verifier calls). intrinsics.goose has the same matcher without messages (intr_signature_valid);
// this one runs only after that one failed, on the descriptor table intr_table() decoded.
import std;
import ir;
import intrinsics;
import printer;

var sg_msg: u8[>..];
var sg_otys: i32[>..];
// MatchPosition: is_ret, num, and the index stack (-1 = vector element, k >= 0 = struct element k)
var sg_is_ret: bool = false;
var sg_num: i64 = 0;
var sg_idx: i64[>..];
// DeferredChecks: type, descriptor position, and a copy of the MatchPosition
var sg_def_ty: i32[>..];
var sg_def_pos: i64[>..];
var sg_def_ret: bool[>..];
var sg_def_num: i64[>..];
var sg_def_idx_at: i64[>..];
var sg_def_idx_n: i64[>..];
var sg_def_idx: i64[>..];
var sg_mpos: i64 = 0;

fn sg_put(s: const u8[:]) { sg_msg.append(s); }
fn sg_put_int(x: i64) { sg_msg.append(str(x)); }
fn sg_put_ty(t: i32) { let s = type_str(t); sg_msg.append(s); }
// ElementCount's operator<<
fn sg_ec_str(t: i32) -> u8[>..] { str(if types[t].kind == TK_SVEC { "vscale x " } else { "" }, types[t].cnt as i64) }
fn sg_put_pos() {
    sg_put("intrinsic ");
    if sg_is_ret { sg_put("return"); } else { sg_put("argument "); sg_put_int(sg_num); }
    for x in sg_idx {
        if x >= 0 { sg_put(" struct element "); sg_put_int(x); } else { sg_put(" vector element"); }
    }
}
// PrintMsg(false, Expected[, OIdx]): returns true
fn sg_msg_type(ty: i32, expected: const u8[:], oidx: i64) -> bool {
    sg_put_pos();
    sg_put(" type");
    if oidx >= 0 { sg_put(" (overload type "); sg_put_int(oidx); sg_put(")"); }
    sg_put(" expected "); sg_put(expected); sg_put(", but got "); sg_put_ty(ty);
    return true;
}
// PrintMsgInvalidOverloadTy
fn sg_msg_bad_overload(qual: const u8[:], expected: const u8[:], oidx: i64) -> bool {
    sg_put_pos();
    sg_put(" is "); sg_put(qual); sg_put(" overload type "); sg_put_int(oidx);
    sg_put(", so overload type "); sg_put_int(oidx); sg_put(" expected "); sg_put(expected);
    sg_put(", but got "); sg_put_ty(sg_otys[oidx]);
    return true;
}
// PrintMsgInvalidDepType(false, ...): returns true
fn sg_msg_bad_dep(ty: i32, qual: const u8[:], expected: const u8[:], oidx: i64) -> bool {
    sg_put_pos();
    sg_put(" type ("); sg_put(qual); sg_put(" overload type "); sg_put_int(oidx); sg_put(") expected "); sg_put(expected);
    if qual != "matching" { sg_put(" (overload type "); sg_put_int(oidx); sg_put(" is "); sg_put_ty(sg_otys[oidx]); sg_put(")"); }
    sg_put(", but got "); sg_put_ty(ty);
    return true;
}
fn sg_defer(ty: i32, pos: i64) -> bool {
    sg_def_ty.push(ty);
    sg_def_pos.push(pos);
    sg_def_ret.push(sg_is_ret);
    sg_def_num.push(sg_num);
    sg_def_idx_at.push(sg_def_idx.len);
    sg_def_idx_n.push(sg_idx.len);
    for x in sg_idx { sg_def_idx.push(x); }
    return false;
}

recursive fn sg_match(ty: i32, is_deferred: bool) -> bool {
    if sg_mpos >= iitk.len {
        sg_put_pos();
        sg_put(" too many ");
        sg_put(if sg_is_ret { "returns" } else { "arguments" });
        return true;
    }
    let start = sg_mpos;
    let k = iitk[sg_mpos] as i64;
    let f = iitf[sg_mpos];
    let fb = iitb[sg_mpos] as i64;
    sg_mpos++;
    let tk = types[ty].kind;
    if k == IITD_VOID { return tk != TK_VOID && sg_msg_type(ty, "void", -1); }
    if k == IITD_MMX {
        let ok = tk == TK_FVEC && types[ty].cnt == 1 && ty_is_int(types[ty].a) && ty_bits(types[ty].a) == 64;
        return !ok && sg_msg_type(ty, "x86_mmx (<1 x i64>)", -1);
    }
    if k == IITD_AMX { return tk != TK_X86_AMX && sg_msg_type(ty, "x86_amx", -1); }
    if k == IITD_TOKEN { return tk != TK_TOKEN && sg_msg_type(ty, "token", -1); }
    if k == IITD_METADATA { return tk != TK_METADATA && sg_msg_type(ty, "metadata", -1); }
    if k == IITD_HALF { return tk != TK_HALF && sg_msg_type(ty, "half", -1); }
    if k == IITD_BFLOAT { return tk != TK_BFLOAT && sg_msg_type(ty, "bfloat", -1); }
    if k == IITD_FLOAT { return tk != TK_FLOAT && sg_msg_type(ty, "float", -1); }
    if k == IITD_DOUBLE { return tk != TK_DOUBLE && sg_msg_type(ty, "double", -1); }
    if k == IITD_QUAD { return tk != TK_FP128 && sg_msg_type(ty, "fp128", -1); }
    if k == IITD_PPCQUAD { return tk != TK_PPC_FP128 && sg_msg_type(ty, "ppc_fp128", -1); }
    if k == IITD_INTEGER { return !(tk == TK_INT && ty_bits(ty) == f) && sg_msg_type(ty, str("i", f), -1); }
    if k == IITD_SVCOUNT || k == IITD_EXTERNREF || k == IITD_FUNCREF {
        let nm = if k == IITD_SVCOUNT { "aarch64.svcount" } else if k == IITD_EXTERNREF { "wasm.externref" } else { "wasm.funcref" };
        let ok = tk == TK_TARGETEXT && sbytes(types[ty].name) == nm;
        return !ok && sg_msg_type(ty, nm, -1);
    }
    if k == IITD_VECTOR {
        let want_kind = if fb != 0 { TK_SVEC } else { TK_FVEC };
        if !(ty_is_vector(ty) && tk == want_kind && types[ty].cnt == f) {
            return sg_msg_type(ty, str(if fb != 0 { "vscale " } else { "" }, "vector with ", f, " elements"), -1);
        }
        let l = sg_idx.len;
        sg_idx.push(-1);
        let r = sg_match(types[ty].a, is_deferred);
        if !r { sg_idx.resize(l); }
        return r;
    }
    if k == IITD_POINTER {
        let ok = tk == TK_PTR && types[ty].n as i64 == f;
        if f == 0 { return !ok && sg_msg_type(ty, "ptr", -1); }
        return !ok && sg_msg_type(ty, str("ptr addrspace(", f, ")"), -1);
    }
    if k == IITD_STRUCT {
        if !(tk == TK_STRUCT && (types[ty].flags & TF_NAMED) == 0 && (types[ty].flags & TF_PACKED) == 0 && types[ty].cnt == f) {
            return sg_msg_type(ty, str("literal non-packed struct with ", f, " elements"), -1);
        }
        for j in types[ty].cnt {
            sg_idx.push(j as i64);
            if sg_match(ty_field(ty, j), is_deferred) { return true; }
            sg_idx.pop();
        }
        return false;
    }
    if k == IITD_OVERLOADED {
        let oidx = f & 0xFF;
        sg_otys.push(ty);
        let vc = (f >> 12) & 0xF;
        let ec = (f >> 8) & 0xF;
        var ok = true;
        if vc == 1 { ok = ty_is_vector(ty); } else if vc == 2 { ok = !ty_is_vector(ty); }
        let et = ty_scalar(ty);
        if ec == 1 { ok = ok && ty_is_int(et); }
        else if ec == 2 { ok = ok && ty_is_fp(et); }
        else if ec == 3 { ok = ok && types[et].kind == TK_PTR; }
        if ok { return false; }
        let vks: const u8[:][] = ["", "vector", "scalar"];
        let eks: const u8[:][] = ["", "integer", "fp", "pointer"];
        if ec == 0 { return sg_msg_type(ty, str("any ", vks[vc], " type"), oidx); }
        let ek = eks[ec];
        if vc == 0 { return sg_msg_type(ty, str("any ", ek, " or ", ek, " vector"), oidx); }
        if vc == 1 { return sg_msg_type(ty, str("any ", ek, " vector"), oidx); }
        return sg_msg_type(ty, str("any ", ek, " type"), oidx);
    }
    let oidx = f & 0xFF;
    if k == IITD_MATCH {
        if oidx >= sg_otys.len { return is_deferred || sg_defer(ty, start); }
        return ty != sg_otys[oidx] && sg_msg_bad_dep(ty, "matching", type_str(sg_otys[oidx]), oidx);
    }
    if k == IITD_EXTEND || k == IITD_TRUNC {
        if oidx >= sg_otys.len { return is_deferred || sg_defer(ty, start); }
        let ot = sg_otys[oidx];
        let q = if k == IITD_EXTEND { "extended" } else { "truncated" };
        if !ty_is_int(ty_scalar(ot)) { return sg_msg_bad_overload(q, "int or vector of int", oidx); }
        let nt = if k == IITD_EXTEND { ty_extended(ot) } else { ty_truncated(ot) };
        return ty != nt && sg_msg_bad_dep(ty, q, type_str(nt), oidx);
    }
    if k == IITD_ONENTH {
        let div = f >> 16;
        if oidx >= sg_otys.len { return is_deferred || sg_defer(ty, start); }
        let ot = sg_otys[oidx];
        let q = str("1/nth (n=", div, ") elements vector of");
        if !ty_is_vector(ot) { return sg_msg_bad_overload(q, "vector", oidx); }
        if types[ot].cnt % div != 0 { return sg_msg_bad_overload(q, str("vector with multiple of ", div, " elements"), oidx); }
        let ex = ty_one_nth(ot, div);
        return ex != ty && sg_msg_bad_dep(ty, q, type_str(ex), oidx);
    }
    if k == IITD_SAMEVECWIDTH {
        if oidx >= sg_otys.len {
            sg_mpos++;
            return is_deferred || sg_defer(ty, start);
        }
        let ov = sg_otys[oidx];
        let q = "same vector width of";
        if ty_is_vector(ov) && !ty_is_vector(ty) { return sg_msg_bad_dep(ty, q, "vector", oidx); }
        if !ty_is_vector(ov) && ty_is_vector(ty) { return sg_msg_bad_dep(ty, q, "scalar", oidx); }
        var et = ty;
        let l = sg_idx.len;
        if ty_is_vector(ty) {
            if !(types[ov].cnt == types[ty].cnt && types[ov].kind == types[ty].kind) {
                return sg_msg_bad_dep(ty, q, str("vector with ", sg_ec_str(ov), " elements"), oidx);
            }
            et = types[ty].a;
            sg_idx.push(-1);
        }
        let r = sg_match(et, is_deferred);
        if !r { sg_idx.resize(l); }
        return r;
    }
    if k == IITD_VECOFANYPTRS {
        let r = f >> 16;
        if r >= sg_otys.len {
            if is_deferred { return true; }
            sg_otys.push(ty);
            return sg_defer(ty, start);
        }
        if !is_deferred { sg_otys.push(ty); }
        let q = "vector of pointers to elements of";
        let rt = sg_otys[r];
        if !ty_is_vector(rt) { return sg_msg_bad_overload(q, "vector", r); }
        if !ty_is_vector(ty) { return sg_msg_bad_dep(ty, q, "vector", r); }
        let ok = types[ty].cnt == types[rt].cnt && types[ty].kind == types[rt].kind && types[types[ty].a].kind == TK_PTR;
        if ok { return false; }
        return sg_msg_bad_dep(ty, q, str("vector of pointers with ", sg_ec_str(rt), " elements"), r);
    }
    if k == IITD_VECELEMENT {
        if oidx >= sg_otys.len { return is_deferred || sg_defer(ty, start); }
        let ot = sg_otys[oidx];
        let q = "vector element of";
        if !ty_is_vector(ot) { return sg_msg_bad_overload(q, "vector", oidx); }
        return types[ot].a != ty && sg_msg_bad_dep(ty, q, type_str(types[ot].a), oidx);
    }
    if k == IITD_SUBDIVIDE2 || k == IITD_SUBDIVIDE4 {
        if oidx >= sg_otys.len { return is_deferred || sg_defer(ty, start); }
        let ot = sg_otys[oidx];
        let q = if k == IITD_SUBDIVIDE2 { "subdivided by 2 vector of" } else { "subdivided by 4 vector of" };
        if !ty_is_vector(ot) { return sg_msg_bad_overload(q, "vector", oidx); }
        let ex = ty_subdivided(ot, if k == IITD_SUBDIVIDE2 { 1 } else { 2 });
        return ex != ty && sg_msg_bad_dep(ty, q, type_str(ex), oidx);
    }
    if k == IITD_VECOFBITCASTS {
        if oidx >= sg_otys.len { return is_deferred || sg_defer(ty, start); }
        let ot = sg_otys[oidx];
        let q = "vector of bitcasts to int of";
        if !ty_is_vector(ot) { return sg_msg_bad_overload(q, "vector", oidx); }
        let ex = ty_vec_integer(ot);
        return ex != ty && sg_msg_bad_dep(ty, q, type_str(ex), oidx);
    }
    fatal("verifier: unhandled intrinsic descriptor");
    return true;
}

// isSignatureValid(FTy, ...) with the message: returns the message ("" when the signature is valid)
fn intr_signature_diag(id: i64, fty: i32) -> const u8[:] {
    sg_msg.clear(); sg_otys.clear(); sg_idx.clear();
    sg_def_ty.clear(); sg_def_pos.clear(); sg_def_ret.clear(); sg_def_num.clear();
    sg_def_idx_at.clear(); sg_def_idx_n.clear(); sg_def_idx.clear();
    let nargs, va = intr_table(id);
    sg_mpos = 0;
    sg_is_ret = true;
    sg_num = 0;
    if sg_match(ty_fn_ret(fty), false) { return sg_msg; }
    if ty_fn_nparams(fty) != nargs {
        sg_put(str("intrinsic has incorrect number of args. Expected ", nargs, ", but got ", ty_fn_nparams(fty)));
        return sg_msg;
    }
    sg_is_ret = false;
    for k in ty_fn_nparams(fty) {
        sg_num = k;
        sg_idx.clear();
        if sg_match(ty_fn_param(fty, k), false) { return sg_msg; }
    }
    let end = sg_mpos;
    var i = 0;
    while i < sg_def_ty.len {
        sg_mpos = sg_def_pos[i];
        sg_is_ret = sg_def_ret[i];
        sg_num = sg_def_num[i];
        sg_idx.clear();
        for j in sg_def_idx_n[i] { sg_idx.push(sg_def_idx[sg_def_idx_at[i] + j]); }
        if sg_match(sg_def_ty[i], true) { return sg_msg; }
        i++;
    }
    if end != iitk.len { sg_put("intrinsic has too few arguments!"); return sg_msg; }
    if ty_fn_vararg(fty) != va {
        if va { sg_put("intrinsic was not defined with variable arguments!"); }
        else { sg_put("intrinsic was defined with variable arguments!"); }
        return sg_msg;
    }
    return "";
}
