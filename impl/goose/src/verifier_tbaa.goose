// The IR Verifier: TBAA access tags. Port of TBAAVerifier (llvm/lib/IR/Verifier.cpp: visitTBAAMetadata,
// verifyTBAABaseNode(Impl), isValidScalarTBAANode, getFieldNodeFromTBAABaseNode). The base-node and scalar-node
// caches live for one verify_module run, like the Verifier's TBAAVerifyHelper.
import std;
import ir;
import apint;
import pm;
import verifier;
import verifier_md;
import printer;
import constfold;

// TBAABaseNodes: node -> (invalid, bit width); TBAAScalarNodes: node -> valid
var vt_base_node: i32[>..];
var vt_base_invalid: bool[>..];
var vt_base_bits: i64[>..];
var vt_scalar_node: i32[>..];
var vt_scalar_ok: bool[>..];
var vt_visited: i32[>..];

fn vf_tbaa_reset_run() { vt_base_node.clear(); vt_base_invalid.clear(); vt_base_bits.clear(); vt_scalar_node.clear(); vt_scalar_ok.clear(); }

let VT_NO_BITS: i64 = 4294967295;   // ~0u

fn vt_is_node(m: i32) -> bool { m >= 0 && md_is_node(m) }
// mdconst::dyn_extract_or_null<ConstantInt>: the ConstantInt value id or -1
fn vt_cint(m: i32) -> i32 { if m >= 0 { vf_md_cint(m) } else { -1 } }
fn vt_wi(iv: i32) { if iv >= 0 { vf_wv(iv); } }
// Write(const APInt *): the signed value and a newline
fn vt_wap(a: AP) {
    if a.w == 1 { errs(if a.lo != 0 { "-1" } else { "0" }); errs("\n"); return; }
    let c = ap_to_cint(ty_int(a.w as i64), a);
    let mark = out.len;
    put_cint(c);
    errbuf.append(out[mark..]);
    out.resize(mark);
    errs("\n");
}

// verifyTBAABaseNode: (invalid, bit width)
fn vt_verify_base_node(iv: i32, b: i32, new_format: bool) -> bool, i64 {
    if mds[b].nops < 2 { vf_fail("Base nodes must have at least two operands"); vt_wi(iv); vf_wm(b); return true, VT_NO_BITS; }
    for x, i in vt_base_node { if x == b { return vt_base_invalid[i], vt_base_bits[i]; } }
    let inv, bits = vt_verify_base_node_impl(iv, b, new_format);
    vt_base_node.push(b); vt_base_invalid.push(inv); vt_base_bits.push(bits);
    return inv, bits;
}

fn vt_verify_base_node_impl(iv: i32, b: i32, new_format: bool) -> bool, i64 {
    let n = mds[b].nops as i64;
    if n == 2 {
        if vt_is_valid_scalar(b) { return false, 0; }
        return true, VT_NO_BITS;
    }
    if new_format {
        if n % 3 != 0 { vf_fail("Access tag nodes must have the number of operands that is a multiple of 3!"); vf_wm(b); return true, VT_NO_BITS; }
    } else {
        if n % 2 != 1 { vf_fail("Struct tag nodes must have an odd number of operands!"); vf_wm(b); return true, VT_NO_BITS; }
    }
    if new_format {
        if vt_cint(md_op(b, 1)) < 0 { vf_fail("Type size nodes must be constants!"); vt_wi(iv); vf_wm(b); return true, VT_NO_BITS; }
    }
    if !new_format && !vf_is_string(md_op(b, 0)) { vf_fail("Struct tag nodes have a string as their first operand"); vf_wm(b); return true, VT_NO_BITS; }
    var failed = false;
    var have_prev = false;
    var prev: i32 = -1;
    var bits: i64 = VT_NO_BITS;
    let first = if new_format { 3 } else { 1 };
    let per = if new_format { 3 } else { 2 };
    var idx: i64 = first;
    while idx < n {
        let fty = md_op(b, idx);
        let foff = md_op(b, idx + 1);
        if !vt_is_node(fty) { vf_fail("Incorrect field entry in struct type node!"); vt_wi(iv); vf_wm(b); failed = true; idx += per; continue; }
        let oc = vt_cint(foff);
        if oc < 0 { vf_fail("Offset entries must be constants!"); vt_wi(iv); vf_wm(b); failed = true; idx += per; continue; }
        let w = ty_bits(vals[oc].ty);
        if bits == VT_NO_BITS { bits = w; }
        if w != bits { vf_fail("Bitwidth between the offsets and struct type entries must match"); vt_wi(iv); vf_wm(b); failed = true; idx += per; continue; }
        let mark = ap_mark();
        let asc = !have_prev || ap_ule(ci_ap(prev), ci_ap(oc));
        ap_release(mark);
        if !asc { vf_fail("Offsets must be increasing!"); vt_wi(iv); vf_wm(b); failed = true; }
        have_prev = true;
        prev = oc;
        if new_format {
            if vt_cint(md_op(b, idx + 2)) < 0 { vf_fail("Member size entries must be constants!"); vt_wi(iv); vf_wm(b); failed = true; idx += per; continue; }
        }
        idx += per;
    }
    if failed { return true, VT_NO_BITS; }
    return false, bits;
}

fn vt_is_root(m: i32) -> bool { mds[m].nops < 2 }

recursive fn vt_is_scalar_impl(m: i32) -> bool {
    let n = mds[m].nops;
    if n != 2 && n != 3 { return false; }
    if !vf_is_string(md_op(m, 0)) { return false; }
    if n == 3 {
        let c = vt_cint(md_op(m, 2));
        if !(c >= 0 && cint_is_zero(c)) { return false; }
    }
    let p = md_op(m, 1);
    if !vt_is_node(p) { return false; }
    for x in vt_visited { if x == p { return false; } }
    vt_visited.push(p);
    return vt_is_root(p) || vt_is_scalar_impl(p);
}

fn vt_is_valid_scalar(m: i32) -> bool {
    for x, i in vt_scalar_node { if x == m { return vt_scalar_ok[i]; } }
    vt_visited.clear();
    let r = vt_is_scalar_impl(m);
    vt_scalar_node.push(m); vt_scalar_ok.push(r);
    return r;
}

// getFieldNodeFromTBAABaseNode: returns the field node (-1 = nullptr) and the updated offset
fn vt_field_node(iv: i32, b: i32, off: AP, new_format: bool) -> i32, AP {
    let n = mds[b].nops as i64;
    if n == 2 { return md_op(b, 1), off; }
    let first = if new_format { 3 } else { 1 };
    let per = if new_format { 3 } else { 2 };
    var idx: i64 = first;
    while idx < n {
        let oc = vt_cint(md_op(b, idx + 1));
        if ap_ugt(ci_ap(oc), off) {
            if idx == first {
                vf_fail("Could not find TBAA parent in struct type node"); vt_wi(iv); vf_wm(b); vt_wap(off);
                return -1, off;
            }
            let pidx = idx - per;
            let poc = vt_cint(md_op(b, pidx + 1));
            return md_op(b, pidx), ap_sub(off, ci_ap(poc));
        }
        idx += per;
    }
    let lidx = n - per;
    let loc = vt_cint(md_op(b, lidx + 1));
    return md_op(b, lidx), ap_sub(off, ci_ap(loc));
}

fn vt_is_new_format_type(t: i32) -> bool {
    if !vt_is_node(t) || mds[t].nops < 3 { return false; }
    return vt_is_node(md_op(t, 0));
}

// TBAAVerifier::visitTBAAMetadata (iv = -1 for llvm.errno.tbaa)
fn vf_visit_tbaa(iv: i32, md: i32) -> bool {
    let mark = ap_mark();
    let r = vf_visit_tbaa_impl(iv, md);
    ap_release(mark);
    return r;
}

fn vf_visit_tbaa_impl(iv: i32, md: i32) -> bool {
    let n = mds[md].nops as i64;
    if n <= 0 { vf_fail("TBAA metadata cannot have 0 operands"); vt_wi(iv); vf_wm(md); return false; }
    if iv >= 0 {
        let o = iop(iv);
        if !(o == OP_LOAD || o == OP_STORE || o == OP_CALL || o == OP_VAARG || o == OP_ATOMICRMW || o == OP_CMPXCHG) {
            vf_fail("This instruction shall not have a TBAA access tag!"); vt_wi(iv); return false;
        }
    }
    let struct_path = vt_is_node(md_op(md, 0)) && n >= 3;
    if !struct_path { vf_fail("Old-style TBAA is no longer allowed, use struct-path TBAA instead"); vt_wi(iv); return false; }
    var base = if vt_is_node(md_op(md, 0)) { md_op(md, 0) } else { -1 };
    let acc = if n > 1 && vt_is_node(md_op(md, 1)) { md_op(md, 1) } else { -1 };
    let new_format = vt_is_new_format_type(acc);
    if new_format {
        if !(n == 4 || n == 5) { vf_fail("Access tag metadata must have either 4 or 5 operands"); vt_wi(iv); vf_wm(md); return false; }
    } else {
        if !(n < 5) { vf_fail("Struct tag metadata must have either 3 or 4 operands"); vt_wi(iv); vf_wm(md); return false; }
    }
    if new_format {
        if vt_cint(md_op(md, 3)) < 0 { vf_fail("Access size field must be a constant"); vt_wi(iv); vf_wm(md); return false; }
    }
    let imm_op: i64 = if new_format { 4 } else { 3 };
    if n == imm_op + 1 {
        let c = vt_cint(md_op(md, imm_op));
        if c < 0 { vf_fail("Immutability tag on struct tag metadata must be a constant"); vt_wi(iv); vf_wm(md); return false; }
        let ok = cint_is_zero(c) || (ap_fits_u64(ci_ap(c)) && cint_lo(c) == 1);
        if !ok { vf_fail("Immutability part of the struct tag metadata must be either 0 or 1"); vt_wi(iv); vf_wm(md); return false; }
    }
    if !(base >= 0 && acc >= 0) {
        vf_fail("Malformed struct tag metadata: base and access-type should be non-null and point to Metadata nodes");
        vt_wi(iv); vf_wm(md); if base >= 0 { vf_wm(base); } if acc >= 0 { vf_wm(acc); }
        return false;
    }
    if !new_format {
        if !vt_is_valid_scalar(acc) { vf_fail("Access type node must be a valid scalar type"); vt_wi(iv); vf_wm(md); vf_wm(acc); return false; }
    }
    let oc = vt_cint(md_op(md, 2));
    if oc < 0 { vf_fail("Offset must be constant integer"); vt_wi(iv); vf_wm(md); return false; }
    var off = ci_ap(oc);
    var seen_acc = false;
    var path: i32[>..<] = [];
    while base >= 0 && !vt_is_root(base) {
        for x in path { if x == base { vf_fail("Cycle detected in struct path"); vt_wi(iv); vf_wm(md); return false; } }
        path.push(base);
        let inv, bits = vt_verify_base_node(iv, base, new_format);
        if inv { return false; }
        if base == acc { seen_acc = true; }
        if vt_is_valid_scalar(base) || base == acc {
            if !ap_is_zero(off) { vf_fail("Offset not zero at the point of scalar access"); vt_wi(iv); vf_wm(md); vt_wap(off); return false; }
        }
        let ow = off.w as i64;
        if !(bits == ow || (bits == 0 && ap_is_zero(off)) || (new_format && bits == VT_NO_BITS)) {
            vf_fail("Access bit-width not the same as description bit-width"); vt_wi(iv); vf_wm(md); vf_wint(bits); vf_wint(ow);
            return false;
        }
        if new_format && seen_acc { break; }
        let nb, noff = vt_field_node(iv, base, off, new_format);
        base = nb;
        off = noff;
    }
    if !seen_acc { vf_fail("Did not see access type in access path!"); vt_wi(iv); vf_wm(md); return false; }
    return true;
}
