// Intrinsic auto-upgrade at the end of parsing. Port of the parts of llvm/lib/IR/AutoUpgrade.cpp that the
// corpus needs (UpgradeIntrinsicFunction / upgradeIntrinsicFunction1, UpgradeIntrinsicCall,
// UpgradeCallsToIntrinsic) and of LLParser::validateEndOfModule's intrinsic auto-declaration.
// Unported upgrade families (most llvm.x86.*, arm/aarch64/nvvm/amdgcn) fail loudly.
import std;
import os;
import ir;
import calls;
import intrinsics;
import datalayout;
import dinfo;
import constfold;
import autoupgrade_x86;
import autoupgrade_x86c;
import flags;
import verifier;

// ---------------------------------------------------------------------------------------------
// Small IR helpers

// Function::Create(FT, ExternalLinkage, Name, M): appended to the module; the name is uniqued.
fn au_create_function(name: const u8[:], fty: i32) -> i32 {
    // Function::Create(..., M->getDataLayout().getProgramAddressSpace())
    let f = new_glob(VK_FUNC, ty_ptr(dl_prog_as), -1, 0);
    let g = glob_of(f);
    globs[g].vty = fty;
    globs[g].addrspace = dl_prog_as as i32;
    globs[g].symtab = new_symtab();
    let np = ty_fn_nparams(fty);
    let at = ints.len as i32;
    for k in np { ints.push(-1); }
    globs[g].args = at;
    globs[g].nargs = np as i32;
    for k in np { ints[at + k] = new_arg(f, ty_fn_param(fty, k), k); }
    symtab_set_name(modules[cur_module].symtab, f, name, true);
    module_append_global(f);
    func_update_iid(f);
    // Function constructor: intrinsics get their attributes if the signature is valid
    let id = func_iid(f);
    if id != 0 && intr_signature_valid(id, fty) { globs[g].attrs = intr_attributes(id, fty); }
    return f;
}

fn au_rename(f: i32, name: const u8[:]) {
    set_name(f, name);
    func_update_iid(f);
}

// rename(F): F->setName(F->getName() + ".old")
fn au_rename_old(f: i32) {
    var nm: u8[>..] = [];
    nm.append(sbytes(vals[f].name));
    nm.append(".old");
    au_rename(f, nm);
}

fn au_erase_function(f: i32) {
    module_remove_global(f);
    let st = modules[cur_module].symtab;
    if vals[f].name >= 0 { symtab_remove(st, f); }
    vals[f].kind = VK_DEAD;
}

// getOrInsertIntrinsicDeclarationImpl
fn au_get_declaration(id: i64, ov: const i32[:]) -> i32 {
    let fty = intr_get_type(id, ov);
    let name = intr_full_name(id, ov);
    let st = modules[cur_module].symtab;
    let ex = symtab_lookup(st, intern(name));
    if ex >= 0 {
        if vals[ex].kind == VK_FUNC && globs[glob_of(ex)].vty == fty { return ex; }
        var nn: u8[>..] = [];
        nn.append(name);
        nn.append(".invalid");
        au_rename(ex, nn);
    }
    return au_create_function(name, fty);
}

// Intrinsic::remangleIntrinsicFunction: -1 if no change.
fn au_remangle(f: i32) -> i32 {
    let id = func_iid(f);
    let fty = globs[glob_of(f)].vty;
    if !intr_signature_valid(id, fty) { return -1; }
    var ov: i32[>..] = [];
    for t in otys { ov.push(t); }
    let want = intr_full_name(id, ov);
    if sbytes(vals[f].name) == want { return -1; }
    let st = modules[cur_module].symtab;
    var nf: i32 = -1;
    let ex = symtab_lookup(st, intern(want));
    if ex >= 0 {
        if vals[ex].kind == VK_FUNC && globs[glob_of(ex)].vty == fty { nf = ex; }
        else {
            var nn: u8[>..] = [];
            nn.append(want);
            nn.append(".renamed");
            au_rename(ex, nn);
        }
    }
    if nf < 0 { nf = au_get_declaration(id, ov); }
    globs[glob_of(nf)].cc = globs[glob_of(f)].cc;
    return nf;
}

fn au_param_type(f: i32, k: i64) -> i32 { ty_fn_param(globs[glob_of(f)].vty, k) }
fn au_ret_type(f: i32) -> i32 { ty_fn_ret(globs[glob_of(f)].vty) }
fn au_nparams(f: i32) -> i64 { ty_fn_nparams(globs[glob_of(f)].vty) }

// ---------------------------------------------------------------------------------------------
// upgradeIntrinsicFunction1 (subset). Returns (upgraded, NewFn or -1).

fn au_intr_id(name: const u8[:]) -> i64 {
    let id = intr_lookup(name);
    if id == 0 { fatal(str("internal: unknown intrinsic ", name)); }
    return id;
}

fn upgrade_intrinsic_function1(f: i32) -> bool, i32 {
    if vals[f].name < 0 { return false, -1; }
    let full = sbytes(vals[f].name);
    if !starts_with(full, "llvm.") || full.len == 5 { return false, -1; }
    var nmb: u8[>..] = [];
    nmb.append(full[5..]);
    let name: const u8[:] = nmb;
    let np = au_nparams(f);
    let c = name[0];
    if c == 'c' && np == 1 {
        if starts_with(name, "convert.") {
            // convertIntrinsicValidType: to.fp16 (fptrunc + bitcast) / from.fp16 (bitcast + fpext)
            let pt = au_param_type(f, 0);
            let r = au_ret_type(f);
            let hb = ty_bits(ty_scalar(r));
            if starts_with(name[8..], "to.fp16") && ty_is_fp(pt) && !ty_is_vector(pt) && ty_is_int(r) && ty_bits(r) == 16 { return true, -1; }
            if starts_with(name[8..], "from.fp16") && ty_is_int(pt) && ty_bits(pt) == 16 && ty_is_fp(r) && !ty_is_vector(r) && types[r].kind != TK_HALF { return true, -1; }
        }
        var id: i64 = 0;
        if starts_with(name, "ctlz.") { id = au_intr_id("llvm.ctlz"); }
        else if starts_with(name, "cttz.") { id = au_intr_id("llvm.cttz"); }
        if id != 0 {
            au_rename_old(f);
            let t = au_param_type(f, 0);
            return true, au_get_declaration(id, [t]);
        }
    }
    if c == 'c' && np == 2 && name == "coro.end" {
        au_rename_old(f);
        return true, au_get_declaration(au_intr_id("llvm.coro.end"), []);
    }
    if c == 'd' && starts_with(name, "dbg.") {
        let r = name[4..];
        if r == "addr" || r == "value" || r == "assign" || r == "declare" || r == "label" { return true, -1; }
    }
    if c == 'e' && starts_with(name, "experimental.vector.") {
        let rest = name[20..];
        if starts_with(rest, "extract.") && !starts_with(rest, "extract.last.active.") || starts_with(rest, "insert.") ||
           starts_with(rest, "reverse.") || starts_with(rest, "interleave2.") || starts_with(rest, "deinterleave2.") ||
           starts_with(rest, "partial.reduce.add") || starts_with(rest, "reduce.") || starts_with(rest, "splice") {
            fatal("llvm.experimental.vector.* upgrade is not supported yet");
        }
    }
    if c == 'e' && starts_with(name, "experimental.stepvector.") {
        au_rename_old(f);
        let r = au_ret_type(f);
        return true, au_get_declaration(au_intr_id("llvm.stepvector"), [r]);
    }
    if c == 'f' && starts_with(name, "flt.rounds") {
        au_rename_old(f);
        return true, au_get_declaration(au_intr_id("llvm.get.rounding"), []);
    }
    if c == 'i' && starts_with(name, "invariant.group.barrier") {
        let t = au_param_type(f, 0);
        au_rename_old(f);
        return true, au_get_declaration(au_intr_id("llvm.launder.invariant.group"), [t]);
    }
    if c == 'l' {
        let is_start = starts_with(name, "lifetime.start");
        let is_end = !is_start && starts_with(name, "lifetime.end");
        if is_start || is_end {
            let tail = if is_start { name[14..] } else { name[12..] };
            if np == 2 {
                let id = au_intr_id(if is_start { "llvm.lifetime.start" } else { "llvm.lifetime.end" });
                au_rename_old(f);
                let t = au_param_type(f, 1);
                return true, au_get_declaration(id, [t]);
            } else if np == 1 && tail == ".i64" {
                return true, -1;
            }
        }
    }
    if c == 'm' {
        var mid: i64 = 0;
        if starts_with(name, "memcpy.") { mid = au_intr_id("llvm.memcpy"); }
        else if starts_with(name, "memmove.") { mid = au_intr_id("llvm.memmove"); }
        if mid != 0 && np == 5 {
            au_rename_old(f);
            let a = au_param_type(f, 0);
            let b = au_param_type(f, 1);
            let l = au_param_type(f, 2);
            return true, au_get_declaration(mid, [a, b, l]);
        }
        if starts_with(name, "memset.") && np == 5 {
            au_rename_old(f);
            let a = au_param_type(f, 0);
            let l = au_param_type(f, 2);
            return true, au_get_declaration(au_intr_id("llvm.memset"), [a, l]);
        }
        var masked: i64 = 0;
        if starts_with(name, "masked.load") { masked = 1; }
        else if starts_with(name, "masked.gather") { masked = 2; }
        else if starts_with(name, "masked.store") { masked = 3; }
        else if starts_with(name, "masked.scatter") { masked = 4; }
        if masked != 0 && np == 4 {
            au_rename_old(f);
            if masked == 1 || masked == 2 {
                let id = au_intr_id(if masked == 1 { "llvm.masked.load" } else { "llvm.masked.gather" });
                let r = au_ret_type(f);
                let p = au_param_type(f, 0);
                return true, au_get_declaration(id, [r, p]);
            }
            let id = au_intr_id(if masked == 3 { "llvm.masked.store" } else { "llvm.masked.scatter" });
            let a = au_param_type(f, 0);
            let p = au_param_type(f, 1);
            return true, au_get_declaration(id, [a, p]);
        }
    }
    if c == 'o' && starts_with(name, "objectsize.") {
        if np == 2 || np == 3 {
            let r = au_ret_type(f);
            let p = au_param_type(f, 0);
            au_rename_old(f);
            return true, au_get_declaration(au_intr_id("llvm.objectsize"), [r, p]);
        }
    }
    if c == 'p' && starts_with(name, "ptr.annotation.") && np == 4 {
        let a = au_param_type(f, 0);
        let b = au_param_type(f, 1);
        au_rename_old(f);
        return true, au_get_declaration(au_intr_id("llvm.ptr.annotation"), [a, b]);
    }
    if c == 's' && name == "stackprotectorcheck" { return true, -1; }
    if c == 't' && name == "thread.pointer" {
        let r = au_ret_type(f);
        return true, au_get_declaration(au_intr_id("llvm.thread.pointer"), [r]);
    }
    if c == 'v' {
        if name == "var.annotation" && np == 4 {
            let a = au_param_type(f, 0);
            let b = au_param_type(f, 1);
            au_rename_old(f);
            return true, au_get_declaration(au_intr_id("llvm.var.annotation"), [a, b]);
        }
        if starts_with(name, "vector.splice") && !(starts_with(name, "vector.splice.left") || starts_with(name, "vector.splice.right")) {
            fatal("llvm.vector.splice upgrade is not supported yet");
        }
    }
    let id = func_iid(f);
    if c == 'x' && starts_with(name, "x86.") {
        // upgradeX86IntrinsicFunction
        let xn = name[4..];
        if x86_should_upgrade(xn) { return true, -1; }
        let up, nf = x86_upgrade_function(f, xn);
        if up { return true, nf; }
    }
    if c == 'a' && (starts_with(name, "arm.") || starts_with(name, "aarch64.") || starts_with(name, "amdgcn.")) {
        fatal(str("arm/aarch64/amdgcn intrinsic auto-upgrade is not supported (@", full, ")"));
    }
    if c == 'n' && starts_with(name, "nvvm.") { fatal(str("nvvm intrinsic auto-upgrade is not supported (@", full, ")")); }
    // named or packed struct return -> literal struct
    let rt = au_ret_type(f);
    if types[rt].kind == TK_STRUCT && ((types[rt].flags & TF_NAMED) != 0 || (types[rt].flags & TF_PACKED) != 0) && id != 0 {
        if intr_has_struct_return(id) {
            // replace the return type with the literal non-packed struct of the same elements
            let fty = globs[glob_of(f)].vty;
            let at = ints.len as i32;
            for k in types[rt].cnt { ints.push(ty_field(rt, k)); }
            let nst = ty_struct_run(at, types[rt].cnt, false);
            let fat = ints.len as i32;
            ints.push(nst);
            for k in ty_fn_nparams(fty) { ints.push(ty_fn_param(fty, k)); }
            let nft = ty_func_run(fat, ty_fn_nparams(fty) + 1, ty_fn_vararg(fty));
            var nm: u8[>..] = [];
            nm.append(sbytes(vals[f].name));
            au_rename_old(f);
            var nf = au_create_function(nm, nft);
            globs[glob_of(nf)].linkage = globs[glob_of(f)].linkage;
            let r = au_remangle(nf);
            if r >= 0 { nf = r; }
            return true, nf;
        }
    }
    let r = au_remangle(f);
    if r >= 0 { return true, r; }
    return false, -1;
}

// UpgradeIntrinsicFunction
fn upgrade_intrinsic_function(f: i32) -> bool, i32 {
    let up, nf = upgrade_intrinsic_function1(f);
    let g = if nf >= 0 { nf } else { f };
    let id = func_iid(g);
    if id != 0 && intr_signature_valid(id, globs[glob_of(g)].vty) {
        globs[glob_of(g)].attrs = intr_attributes(id, globs[glob_of(g)].vty);
    }
    return up, nf;
}

// ---------------------------------------------------------------------------------------------
// UpgradeIntrinsicCall

fn au_set_callee(ci: i32, nf: i32) { set_op(ci, nops(ci) - 1, nf); }

fn aset_with(s: i32, a: i32) -> i32 {
    var xs: i32[>..] = [];
    for k in aset_n(s) { let x = aset_attr(s, k); if attrs[x].kind != attrs[a].kind { xs.push(x); } }
    xs.push(a);
    return aset_get(xs);
}
fn aset_without(s: i32, kind: i64) -> i32 {
    var xs: i32[>..] = [];
    for k in aset_n(s) { let x = aset_attr(s, k); if attrs[x].kind as i64 != kind { xs.push(x); } }
    return aset_get(xs);
}
// set param k of an attribute list to set s
fn alist_set_param(l: i32, k: i64, s: i32) -> i32 {
    var xs: i32[>..] = [];
    xs.push(alist_fn(l));
    xs.push(alist_ret(l));
    let n = max(alists[l].n as i64 - 2, k + 1);
    for j in n { xs.push(if j == k { s } else { alist_param(l, j) }); }
    return alist_get(xs);
}

fn align_attr(a: i64) -> i32 { attr_int(AK_Alignment, a as u64) }

// IRBuilder::CreateCall at ci (inherits ci's !dbg and, for FP math calls, its fast-math flags).
fn au_create_call(ci: i32, nf: i32, argsv: const i32[:]) -> i32 {
    let fty = globs[glob_of(nf)].vty;
    let v = new_inst(OP_CALL, ty_fn_ret(fty), argsv.len + 1);
    for k in argsv.len { set_op(v, k, argsv[k]); }
    set_op(v, argsv.len, nf);
    let ii = inst_of(v);
    insts[ii].ty2 = fty;
    let oi = inst_of(ci);
    if au_is_fp_math(ty_fn_ret(fty)) && au_is_fp_math(vals[ci].ty) { insts[ii].fmf = insts[oi].fmf; }
    // debug location
    for k in insts[oi].nmd {
        if md_att[insts[oi].md + 2 * k] == 0 {
            let at = md_att.len as i32;
            md_att.push(0);
            md_att.push(md_att[insts[oi].md + 2 * k + 1]);
            insts[ii].md = at;
            insts[ii].nmd = 1;
        }
    }
    inst_insert_before(v, ci);
    return v;
}

fn au_is_fp_math(t: i32) -> bool {
    var s = t;
    while types[s].kind == TK_ARRAY { s = types[s].a; }
    if types[s].kind == TK_STRUCT {
        if types[s].cnt == 0 { return false; }
        let e = ints[types[s].a];
        for k in types[s].cnt { if ints[types[s].a + k] != e { return false; } }
        s = e;
    }
    return ty_is_fp(ty_scalar(s));
}

// NewCall->takeName(CI); CI->replaceAllUsesWith(NewCall); CI->eraseFromParent()
fn au_replace_call(ci: i32, nc: i32) {
    if vals[ci].name >= 0 {
        let st = symtab_for(ci);
        let nm = vals[ci].name;
        symtab_remove(st, ci);
        vals[ci].name = -1;
        vals[nc].name = nm;
        symtab_insert_raw(st, nc);
    }
    rauw(ci, nc);
        au_erase_inst(ci);
}

fn cint_zext(v: i32) -> u64 { cint_lo(v) }

fn upgrade_intrinsic_call(ci: i32, nf: i32) {
    let f = cb_callee(ci);
    if vals[f].kind != VK_FUNC { return; }
    if nf < 0 {
        let name = sbytes(vals[f].name);
        if starts_with(name, "llvm.x86.") {
            let rep = upgrade_x86_call(name[9..], ci);
            if rep >= 0 { rauw(ci, rep); }
            au_erase_inst(ci);
            return;
        }
        if starts_with(name, "llvm.convert.") {
            // upgradeConvertIntrinsicCall (IRBuilder with constant folding)
            let half = ty_simple(TK_HALF);
            var rep: i32 = -1;
            if starts_with(name[13..], "to.fp16") {
                let c = au_build_cast(ci, OP_FPTRUNC, op(ci, 0), half);
                rep = au_build_cast(ci, OP_BITCAST, c, vals[ci].ty);
            } else {
                let c = au_build_cast(ci, OP_BITCAST, op(ci, 0), half);
                rep = au_build_cast(ci, OP_FPEXT, c, vals[ci].ty);
            }
            rauw(ci, rep);
            au_erase_inst(ci);
            return;
        }
        if starts_with(name, "llvm.dbg.") {
            upgrade_dbg_intrinsic_to_record(name[9..], ci);
                        au_erase_inst(ci);
            return;
        }
        if name == "llvm.stackprotectorcheck" || name == "llvm.lifetime.start.i64" || name == "llvm.lifetime.end.i64" {
            au_erase_inst(ci);
            return;
        }
        fatal(str("intrinsic call upgrade for @", name, " is not supported yet"));
    }
    let id = func_iid(nf);
    let iname = intr_name(id);
    let nargs = cb_nargs(ci);
    if upgrade_x86_newfn_call(ci, nf) { return; }
    if iname == "llvm.coro.end" {
        var a: i32[>..] = [];
        for k in nargs { a.push(op(ci, k)); }
        a.push(c_simple(VK_CTOKENNONE, T_TOKEN));
        let nc = au_create_call(ci, nf, a);
        au_replace_call(ci, nc);
        return;
    }
    if iname == "llvm.ctlz" || iname == "llvm.cttz" {
        if nargs == 1 {
            let nc = au_create_call(ci, nf, [op(ci, 0), c_false()]);
            au_replace_call(ci, nc);
            return;
        }
    } else if iname == "llvm.objectsize" {
        let a2 = if nargs == 2 { c_false() } else { op(ci, 2) };
        let a3 = if nargs < 4 { c_false() } else { op(ci, 3) };
        let nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 1), a2, a3]);
        au_replace_call(ci, nc);
        return;
    } else if iname == "llvm.ptr.annotation" || iname == "llvm.var.annotation" {
        if nargs == 4 {
            let nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 1), op(ci, 2), op(ci, 3), c_null(T_PTR)]);
            au_replace_call(ci, nc);
            return;
        }
    } else if iname == "llvm.thread.pointer" {
        let nc = au_create_call(ci, nf, []);
        au_replace_call(ci, nc);
        return;
    } else if iname == "llvm.memcpy" || iname == "llvm.memmove" || iname == "llvm.memset" {
        if nargs == 5 {
            let nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 1), op(ci, 2), op(ci, 4)]);
            let ol = insts[inst_of(ci)].attrs;
            var l = alist_get([alist_fn(ol), alist_ret(ol), alist_param(ol, 0), alist_param(ol, 1), alist_param(ol, 2), alist_param(ol, 4)]);
            let a = cint_zext(op(ci, 3)) as i64;
            l = alist_set_param(l, 0, aset_without(alist_param(l, 0), AK_Alignment));
            if a != 0 { l = alist_set_param(l, 0, aset_with(alist_param(l, 0), align_attr(a))); }
            if iname != "llvm.memset" {
                l = alist_set_param(l, 1, aset_without(alist_param(l, 1), AK_Alignment));
                if a != 0 { l = alist_set_param(l, 1, aset_with(alist_param(l, 1), align_attr(a))); }
            }
            insts[inst_of(nc)].attrs = l;
            au_replace_call(ci, nc);
            return;
        }
    } else if iname == "llvm.masked.load" || iname == "llvm.masked.gather" || iname == "llvm.masked.store" || iname == "llvm.masked.scatter" {
        if nargs == 4 {
            var nc: i32 = -1;
            var al: i64 = 0;
            if iname == "llvm.masked.load" {
                al = cint_zext(op(ci, 1)) as i64;
                if al == 0 { fatal("Invalid zero alignment argument"); }
                nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 2), op(ci, 3)]);
            } else if iname == "llvm.masked.gather" {
                al = cint_zext(op(ci, 1)) as i64;
                if al == 0 { al = dl_align(ty_scalar(vals[ci].ty), true); }
                nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 2), op(ci, 3)]);
            } else if iname == "llvm.masked.store" {
                al = cint_zext(op(ci, 2)) as i64;
                if al == 0 { fatal("Invalid zero alignment argument"); }
                nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 1), op(ci, 3)]);
            } else {
                al = cint_zext(op(ci, 2)) as i64;
                if al == 0 { al = dl_align(ty_scalar(vals[op(ci, 0)].ty), true); }
                nc = au_create_call(ci, nf, [op(ci, 0), op(ci, 1), op(ci, 3)]);
            }
            let pk: i64 = if iname == "llvm.masked.load" || iname == "llvm.masked.gather" { 0 } else { 1 };
            insts[inst_of(nc)].attrs = alist_set_param(0, pk, aset_get([align_attr(al)]));
            // copyMetadata (all attachments) and the tail call kind
            insts[inst_of(nc)].md = insts[inst_of(ci)].md;
            insts[inst_of(nc)].nmd = insts[inst_of(ci)].nmd;
            insts[inst_of(nc)].pred = insts[inst_of(ci)].pred;
            au_replace_call(ci, nc);
            return;
        }
    } else if iname == "llvm.lifetime.start" || iname == "llvm.lifetime.end" {
        if nargs == 2 {
            var p = op(ci, 1);
            p = strip_pointer_casts(p);
            if vals[p].kind == VK_INST && iop(p) == OP_ALLOCA {
                let lid = au_intr_id(iname);
                let d = au_get_declaration(lid, [vals[p].ty as i32]);
                let nc = au_create_call(ci, d, [p]);
                au_replace_call(ci, nc);
                return;
            }
            au_erase_inst(ci);
            return;
        }
    }
    // DefaultCase
    if f == nf { return; }
    if insts[inst_of(ci)].ty2 == globs[glob_of(nf)].vty { au_set_callee(ci, nf); return; }
    let ost = vals[ci].ty;
    if types[ost].kind == TK_STRUCT {
        // upgrade from a named to a literal struct return
        var a: i32[>..] = [];
        for k in nargs { a.push(op(ci, k)); }
        let nc = au_create_call(ci, nf, a);
        insts[inst_of(nc)].attrs = insts[inst_of(ci)].attrs;
        var res = c_poison(ost);
        for k in types[ost].cnt {
            let e = au_create_aggop(ci, OP_EXTRACTVALUE, ty_field(vals[nc].ty, k), nc, -1, k);
            res = au_create_aggop(ci, OP_INSERTVALUE, ost, res, e, k);
        }
        rauw(ci, res);
        au_erase_inst(ci);
        return;
    }
    fatal(str("intrinsic call upgrade to @", sbytes(vals[nf].name), " with a different type is not supported yet"));
}

// Value::stripPointerCasts (PSK_ZeroIndicesAndAliases... without aliases): bitcast, addrspacecast, all-zero GEPs.
fn strip_pointer_casts(v0: i32) -> i32 {
    var v = v0;
    loop {
        let k = vals[v].kind;
        if k == VK_INST {
            let o = iop(v);
            if o == OP_BITCAST || o == OP_ADDRSPACECAST { v = op(v, 0); continue; }
            if o == OP_GEP {
                var allz = true;
                for j in 1..nops(v) { let x = op(v, j); if !(vals[x].kind == VK_CINT && cint_is_zero(x)) { allz = false; } }
                if allz { v = op(v, 0); continue; }
            }
        } else if k == VK_CEXPR {
            let o = csts[vals[v].sub].op as i64;
            if o == OP_BITCAST || o == OP_ADDRSPACECAST { v = op(v, 0); continue; }
        }
        return v;
    }
}

// UpgradeCallsToIntrinsic
// the declarations UpgradeCallsToIntrinsic created (by value id): their Function objects are allocated after the
// parse, where a freed old declaration's memory may be reused, so their address order is not the creation order
var au_new_decl: u8[>..];
fn au_is_new_decl(v: i32) -> bool { (v as i64) < au_new_decl.len && au_new_decl[v] != 0 }

fn upgrade_calls_to_intrinsic(f: i32) {
    let up, nf = upgrade_intrinsic_function(f);
    if !up { return; }
    if nf >= 0 && nf != f {
        while au_new_decl.len <= (nf as i64) { au_new_decl.push(0); }
        au_new_decl[nf] = 1;
    }
    var users: i32[>..] = [];
    var u = vals[f].first_use;
    while u >= 0 { users.push(uses[u].user); u = uses[u].next; }
    for ci in users {
        if vals[ci].kind == VK_INST && is_call_base_op(iop(ci)) { upgrade_intrinsic_call(ci, nf); }
    }
    if f != nf { au_erase_function(f); }
}

fn upgrade_module_intrinsics() {
    var f = modules[cur_module].first_func;
    while f >= 0 {
        let next = globs[glob_of(f)].next;
        upgrade_calls_to_intrinsic(f);
        f = next;
    }
}

// unwrapMAVMetadataOp / unwrapMAVOp
fn mav_md(ci: i32, k: i64) -> i32 {
    if k >= cb_nargs(ci) { return -1; }
    let a = op(ci, k);
    if vals[a].kind != VK_MDVAL { return -1; }
    return vals[a].sub;
}
fn mav_node(ci: i32, k: i64) -> i32 {
    let m = mav_md(ci, k);
    if m >= 0 && md_is_node(m) { return m; }
    return -1;
}

// upgradeDbgIntrinsicToDbgRecord
fn upgrade_dbg_intrinsic_to_record(kind: const u8[:], ci: i32) {
    var r: i32 = -1;
    if kind == "label" {
        r = new_dbgrec(DR_LABEL);
        dbgrecs[r].dvar = mav_node(ci, 0);
    } else if kind == "assign" {
        r = new_dbgrec(DR_ASSIGN);
        dbgrecs[r].loc = mav_md(ci, 0);
        dbgrecs[r].dvar = mav_node(ci, 1);
        dbgrecs[r].expr = mav_node(ci, 2);
        dbgrecs[r].aid = mav_node(ci, 3);
        dbgrecs[r].addr = mav_md(ci, 4);
        dbgrecs[r].aexpr = mav_node(ci, 5);
    } else if kind == "declare" {
        r = new_dbgrec(DR_DECLARE);
        dbgrecs[r].loc = mav_md(ci, 0);
        dbgrecs[r].dvar = mav_node(ci, 1);
        dbgrecs[r].expr = mav_node(ci, 2);
    } else if kind == "addr" {
        fatal("llvm.dbg.addr upgrade is not supported yet");
    } else if kind == "value" {
        var vo: i64 = 1;
        var eo: i64 = 2;
        if cb_nargs(ci) == 4 {
            let off = op(ci, 1);
            if !(is_constant(off) && is_null_value(off)) { return; }
            vo = 2;
            eo = 3;
        }
        r = new_dbgrec(DR_VALUE);
        dbgrecs[r].loc = mav_md(ci, 0);
        dbgrecs[r].dvar = mav_node(ci, vo);
        dbgrecs[r].expr = mav_node(ci, eo);
    } else {
        return;
    }
    // DebugLoc from the call's !dbg
    let ii = inst_of(ci);
    for k in insts[ii].nmd { if md_att[insts[ii].md + 2 * k] == 0 { dbgrecs[r].dl = md_att[insts[ii].md + 2 * k + 1]; } }
    inst_add_dbg(ci, r);
}

fn au_erase_inst(ci: i32) { dbg_records_to_next(ci); inst_erase(ci); }

// UpgradeModuleFlags (upgradePtrauthInitFiniArrays is AArch64-only and not ported).
fn upgrade_module_flags() {
    var mf: i64 = -1;
    for nm, k in named_mds { if nm.module == cur_module && sbytes(nm.name) == "llvm.module.flags" { mf = k; } }
    if mf < 0 { return; }
    var has_objc = false;
    var has_class_props = false;
    var has_swift = false;
    var swift_abi: i64 = 0;
    var swift_major: i64 = 0;
    var swift_minor: i64 = 0;
    for i in named_mds[mf].nops {
        let at = named_mds[mf].ops + i;
        let op = md_ops[at];
        if op < 0 || mds[op].nops != 3 { continue; }
        let id = md_op(op, 1);
        if id < 0 || mds[id].kind != MK_STRING { continue; }
        let s = sbytes(mds[id].extra);
        let b = md_op(op, 0);
        var beh: i64 = -1;
        if b >= 0 && mds[b].kind == MK_VALUE && vals[mds[b].extra].kind == VK_CINT { beh = cint_lo(mds[b].extra) as! i64; }
        var nb: i64 = -1;
        if s == "Objective-C Image Info Version" { has_objc = true; }
        if s == "Objective-C Class Properties" { has_class_props = true; }
        if s == "PIC Level" && (beh == 1 || beh == 7) { nb = 8; }
        if s == "PIE Level" && beh == 1 { nb = 7; }
        if (s == "branch-target-enforcement" || starts_with(s, "sign-return-address")) && beh == 1 { nb = 8; }
        if nb >= 0 {
            let nv = md_value(c_int(T_I32, nb));
            md_ops[at] = md_get(MK_TUPLE, -1, [nv, id, md_op(op, 2)], false);
        }
        // Objective-C Image Info Section: the spaces in the section name go
        if s == "Objective-C Image Info Section" {
            let v = md_op(md_ops[at], 2);
            if v >= 0 && mds[v].kind == MK_STRING {
                let vs = sbytes(mds[v].extra);
                var nv: u8[>..] = [];
                var parts = 1;
                for c in vs { if c == ' ' { parts++; } else { nv.push(c); } }
                if parts != 1 {
                    md_ops[at] = md_get(MK_TUPLE, -1, [md_op(md_ops[at], 0), md_op(md_ops[at], 1), md_string(nv)], false);
                }
            }
        }
        // Objective-C Garbage Collection: an i32 becomes an i8 (the high bits are the Swift version)
        if s == "Objective-C Garbage Collection" {
            let v = md_op(md_ops[at], 2);
            if v >= 0 && mds[v].kind == MK_VALUE {
                let c = mds[v].extra;
                if vals[c].ty as i32 == T_I8 { continue; }
                if vals[c].kind != VK_CINT { fatal("module flag 'Objective-C Garbage Collection' with a non-integer value"); }
                let val = (cint_lo(c) & 0xffffffff) as! i64;
                if (val & 0xff) != val {
                    has_swift = true;
                    swift_abi = (val & 0xff00) >> 8;
                    swift_major = (val & 0xff000000) >> 24;
                    swift_minor = (val & 0xff0000) >> 16;
                }
                md_ops[at] = md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, 1)), md_op(md_ops[at], 1), md_value(c_int(T_I8, val & 0xff))], false);
            }
        }
        if s == "amdgpu_code_object_version" {
            md_ops[at] = md_get(MK_TUPLE, -1, [md_op(md_ops[at], 0), md_string("amdhsa_code_object_version"), md_op(md_ops[at], 2)], false);
        }
    }
    if has_objc && !has_class_props { au_add_module_flag(mf, 4, "Objective-C Class Properties", c_int(T_I32, 0)); }
    if has_swift {
        au_add_module_flag(mf, 1, "Swift ABI Version", c_int(T_I32, swift_abi));
        au_add_module_flag(mf, 1, "Swift Major Version", c_int(T_I8, swift_major));
        au_add_module_flag(mf, 1, "Swift Minor Version", c_int(T_I8, swift_minor));
    }
}

// Module::addModuleFlag: append !{i32 behavior, !"key", value} to the named node nm (NamedMDNode::addOperand)
fn au_add_module_flag(nm: i64, behavior: i64, key: const u8[:], val: i32) {
    let flag = md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, behavior)), md_string(key), md_value(val)], false);
    let x = named_mds[nm];
    if (x.ops + x.nops) as i64 != md_ops.len {
        let at = md_ops.len as i32;
        for k in x.nops { md_ops.push(md_ops[x.ops + k]); }
        named_mds[nm].ops = at;
    }
    md_ops.push(flag);
    named_mds[nm].nops = x.nops + 1;
}

// UpgradeTBAANode on every instruction's !tbaa (LLParser's InstsWithTBAATag).
fn upgrade_tbaa_node(m: i32) -> i32 {
    if m < 0 || mds[m].kind != MK_TUPLE { return m; }
    let n = mds[m].nops as i64;
    if n == 0 { return m; }
    let o0 = md_op(m, 0);
    if o0 >= 0 && md_is_node(o0) && n >= 3 { return m; }
    let zero = md_value(c_int(T_I64, 0));
    if n == 3 {
        let st = md_get(MK_TUPLE, -1, [md_op(m, 0), md_op(m, 1)], false);
        return md_get(MK_TUPLE, -1, [st, st, zero, md_op(m, 2)], false);
    }
    return md_get(MK_TUPLE, -1, [m, m, zero], false);
}

fn upgrade_tbaa() {
    var f = modules[cur_module].first_func;
    while f >= 0 {
        var b = globs[glob_of(f)].first_block;
        while b >= 0 {
            var iv = blocks[block_of(b)].first;
            while iv >= 0 {
                let ii = inst_of(iv);
                for k in insts[ii].nmd {
                    let at = insts[ii].md + 2 * k;
                    if md_att[at] == 1 { md_att[at + 1] = upgrade_tbaa_node(md_att[at + 1]); }
                }
                iv = insts[ii].next;
            }
            b = blocks[block_of(b)].next;
        }
        f = globs[glob_of(f)].next;
    }
}

// UpgradeDebugInfo: without "Debug Info Version" 3 in llvm.module.flags, StripDebugInfo (DebugInfo.cpp).
fn upgrade_debug_info() {
    var version: i64 = 0;
    for nm in named_mds {
        if nm.module != cur_module || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for i in nm.nops {
            let op = md_ops[nm.ops + i];
            if op < 0 || mds[op].kind != MK_TUPLE || mds[op].nops < 3 { continue; }
            let id = md_op(op, 1);
            if id < 0 || mds[id].kind != MK_STRING || sbytes(mds[id].extra) != "Debug Info Version" { continue; }
            let v = md_op(op, 2);
            if v >= 0 && mds[v].kind == MK_VALUE && vals[mds[v].extra].kind == VK_CINT { version = cint_lo(mds[v].extra) as! i64; }
        }
    }
    if version == 3 {
        // verifyModule(M, &errs(), &BrokenDebugInfo)
        if verify_module(true) {
            errs("LLVM ERROR: Broken module found, compilation aborted!\n");
            write_stderr(errbuf);
            exit(1);
        }
        if !vf_broken_di { return; }
        // DiagnosticInfoIgnoringInvalidDebugMetadata (the Verifier printed its findings first)
        errs(str("warning: ignoring invalid debug info in ", sbytes(modules[cur_module].module_id), "\n"));
    }
    let modified = strip_debug_info();
    if modified && version != 3 {
        // DiagnosticInfoDebugMetadataVersion
        errs(str("warning: ignoring debug info with an invalid version (", version, ") in ", sbytes(modules[cur_module].module_id), "\n"));
    }
}

fn has_dbg_att(at: i32, n: i32) -> bool { for k in n { if md_att[at + 2 * k] == 0 { return true; } } return false; }

// The Verifier's debug-info checks that make UpgradeDebugInfo strip debug info (subset: inlinable calls
// without !dbg in a function with a subprogram).
fn debug_info_broken() -> bool {
    var broken = false;
    var f = modules[cur_module].first_func;
    while f >= 0 {
        let g = glob_of(f);
        if has_dbg_att(globs[g].md, globs[g].nmd) {
            var b = globs[g].first_block;
            while b >= 0 {
                var iv = blocks[block_of(b)].first;
                while iv >= 0 {
                    let ii = inst_of(iv);
                    if is_call_base_op(iop(iv)) {
                        let c = cb_callee(iv);
                        if vals[c].kind == VK_FUNC && globs[glob_of(c)].vty == insts[ii].ty2 {
                            let cg = glob_of(c);
                            let lk = globs[cg].linkage as i64;
                            let interposable = lk == LK_WEAK_ANY || lk == LK_LINKONCE_ANY || lk == LK_COMMON || lk == LK_EXTERN_WEAK;
                            if !interposable && globs[cg].is_decl == 0 && has_dbg_att(globs[cg].md, globs[cg].nmd) && !has_dbg_att(insts[ii].md, insts[ii].nmd) {
                                errs("inlinable function call in a function with debug info must have a !dbg location\n");
                                errs_inst_module_slots(iv, f);
                                errs("\n");
                                broken = true;
                            }
                        }
                    }
                    iv = insts[ii].next;
                }
                b = blocks[block_of(b)].next;
            }
        }
        f = globs[g].next;
    }
    return broken;
}

fn att_remove_kind(at: i32, n: i32, kind: i32) -> i32 {
    // compacts the run in place; returns the new count
    var w = 0;
    for k in n {
        if md_att[at + 2 * k] == kind { continue; }
        md_att[at + 2 * w] = md_att[at + 2 * k];
        md_att[at + 2 * w + 1] = md_att[at + 2 * k + 1];
        w++;
    }
    return w as i32;
}

fn is_dilocation(m: i32) -> bool { m >= 0 && mds[m].kind == MK_DI && di_kind(m) == DIK_LOCATION }

// stripDebugLocFromLoopID and its helpers (lib/IR/DebugInfo.cpp). The pointer sets are small lists.
var sl_visited: i32[>..];
var loop_map_from: i32[>..];
var loop_map_to: i32[>..];
var sl_reach: i32[>..];
var sl_all: i32[>..];
fn sl_has(set: const i32[:], m: i32) -> bool { for x in set { if x == m { return true; } } return false; }
fn sl_is_node(m: i32) -> bool { m >= 0 && md_is_node(m) }

recursive fn sl_di_reachable(m: i32) -> bool {
    if !sl_is_node(m) { return false; }
    if is_dilocation(m) || sl_has(sl_reach, m) { return true; }
    if sl_has(sl_visited, m) { return false; }
    sl_visited.push(m);
    for k in mds[m].nops {
        if sl_di_reachable(md_op(m, k)) { if !sl_has(sl_reach, m) { sl_reach.push(m); } }
    }
    return sl_has(sl_reach, m);
}

recursive fn sl_all_diloc(m: i32) -> bool {
    if !sl_is_node(m) { return false; }
    if is_dilocation(m) || sl_has(sl_all, m) { return true; }
    if !sl_has(sl_reach, m) { return false; }
    if sl_has(sl_visited, m) { return false; }
    sl_visited.push(m);
    for k in mds[m].nops {
        let o = md_op(m, k);
        if o == m { continue; }
        if !sl_all_diloc(o) { return false; }
    }
    sl_all.push(m);
    return true;
}

// stripLoopMDLoc; -1 = nullptr. Operand lists are built on sl_stk (recursion keeps it balanced).
var sl_stk: i32[>..];
recursive fn sl_strip(m: i32) -> i32 {
    if is_dilocation(m) || sl_has(sl_all, m) { return -1; }
    if !sl_has(sl_reach, m) { return m; }
    if !sl_is_node(m) { return m; }
    let mark = sl_stk.len;
    var self_ref = false;
    for i in mds[m].nops {
        let a = md_op(m, i);
        if a < 0 { sl_stk.push(-1); }
        else if a == m { self_ref = true; sl_stk.push(-1); }
        else { let na = sl_strip(a); if na >= 0 { sl_stk.push(na); } }
    }
    let n = sl_stk.len - mark;
    if n == 0 || (self_ref && n == 1) { sl_stk.resize(mark); return -1; }
    let r = md_get(mds[m].kind as i64, mds[m].extra, sl_stk[mark..], mds[m].distinct != 0);
    sl_stk.resize(mark);
    if self_ref { md_ops[mds[r].ops] = r; }
    return r;
}

// updateLoopMetadataDebugLocationsRecursive with stripLoopMDLoc as the updater
recursive fn sl_update_rec(m: i32) -> i32 {
    if m < 0 || mds[m].kind != MK_TUPLE || mds[m].nops < 1 { return m; }
    let o0 = md_op(m, 0);
    if o0 < 0 || mds[o0].kind != MK_STRING { return m; }
    let mark = sl_stk.len;
    sl_stk.push(o0);
    var updated = false;
    for k in 1..mds[m].nops {
        let o = md_op(m, k);
        if o < 0 { sl_stk.push(-1); continue; }
        let nm = sl_strip(sl_update_rec(o));
        if nm >= 0 { sl_stk.push(nm); }
        if nm != o { updated = true; }
    }
    if !updated { sl_stk.resize(mark); return m; }
    let r = md_get(MK_TUPLE, -1, sl_stk[mark..], false);
    sl_stk.resize(mark);
    return r;
}

fn strip_loop_id_locs(n: i32) -> i32 {
    if n < 0 || mds[n].kind != MK_TUPLE || mds[n].nops == 0 { return n; }
    sl_visited.clear(); sl_reach.clear(); sl_all.clear();
    sl_visited.push(n);
    var cnt = 0;
    for k in 1..mds[n].nops { if sl_di_reachable(md_op(n, k)) { cnt++; } }
    if cnt == 0 { return n; }
    sl_visited.clear();
    var all = true;
    for k in 1..mds[n].nops { if !sl_all_diloc(md_op(n, k)) { all = false; break; } }
    if all { return -1; }
    // updateLoopMetadataDebugLocationsImpl
    var opsv: i32[>..] = [];
    opsv.push(-1);
    for k in 1..mds[n].nops {
        let o = md_op(n, k);
        if o < 0 { opsv.push(-1); continue; }
        let nm = sl_strip(sl_update_rec(o));
        if nm >= 0 { opsv.push(nm); }
    }
    let r = md_get(MK_TUPLE, -1, opsv, true);
    md_ops[mds[r].ops] = r;
    return r;
}

// Returns StripDebugInfo's "Changed": named llvm.dbg.*/llvm.gcov metadata, a function's or global's !dbg, an
// instruction's debug location (not loop IDs, heapallocsite, DIAssignID or debug records).
fn strip_debug_info() -> bool {
    var changed = false;
    // named metadata llvm.dbg.* and llvm.gcov
    var w = 0;
    for k in named_mds.len {
        let nm = named_mds[k];
        let s = sbytes(nm.name);
        if nm.module == cur_module && (starts_with(s, "llvm.dbg.") || s == "llvm.gcov") { changed = true; continue; }
        named_mds[w] = nm;
        w++;
    }
    named_mds.resize(w);
    let k_heap = md_kind_id("heapallocsite");
    let k_assign = MDK_DIASSIGNID;
    let k_loop = MDK_LLVM_LOOP;
    var f = modules[cur_module].first_func;
    while f >= 0 {
        let g = glob_of(f);
        if has_dbg_att(globs[g].md, globs[g].nmd) { changed = true; }
        globs[g].nmd = att_remove_kind(globs[g].md, globs[g].nmd, 0);
        loop_map_from.clear(); loop_map_to.clear();
        var b = globs[g].first_block;
        while b >= 0 {
            var iv = blocks[block_of(b)].first;
            while iv >= 0 {
                let ii = inst_of(iv);
                if has_dbg_att(insts[ii].md, insts[ii].nmd) { changed = true; }
                var n = att_remove_kind(insts[ii].md, insts[ii].nmd, 0);
                n = att_remove_kind(insts[ii].md, n, k_heap);
                n = att_remove_kind(insts[ii].md, n, k_assign);
                for k in n {
                    let at = insts[ii].md + 2 * k;
                    if md_att[at] == k_loop {
                        // LoopIDsMap: one rewritten loop ID per original, per function
                        let lid = md_att[at + 1];
                        var found = false;
                        for j in loop_map_from.len { if loop_map_from[j] == lid { md_att[at + 1] = loop_map_to[j]; found = true; break; } }
                        if !found {
                            let nl = strip_loop_id_locs(lid);
                            loop_map_from.push(lid); loop_map_to.push(nl);
                            md_att[at + 1] = nl;
                        }
                    }
                }
                // a loop ID reduced to nothing is removed
                var w2 = 0;
                for k in n {
                    if md_att[insts[ii].md + 2 * k + 1] < 0 { continue; }
                    md_att[insts[ii].md + 2 * w2] = md_att[insts[ii].md + 2 * k];
                    md_att[insts[ii].md + 2 * w2 + 1] = md_att[insts[ii].md + 2 * k + 1];
                    w2++;
                }
                insts[ii].nmd = w2 as i32;
                if ii < inst_dbg.len { while inst_dbg[ii] >= 0 { dbg_delete_record(inst_dbg[ii]); } }
                iv = insts[ii].next;
            }
            b = blocks[block_of(b)].next;
        }
        f = globs[g].next;
    }
    var gv = modules[cur_module].first_gvar;
    while gv >= 0 {
        let g = glob_of(gv);
        if has_dbg_att(globs[g].md, globs[g].nmd) { changed = true; }
        globs[g].nmd = att_remove_kind(globs[g].md, globs[g].nmd, 0);
        gv = globs[g].next;
    }
    return changed;
}

// IRBuilder::CreateExtractValue / CreateInsertValue at ci (one index; inherits ci's !dbg)
fn au_create_aggop(ci: i32, opc: i64, ty: i32, agg: i32, val: i32, idx: i64) -> i32 {
    let n = if opc == OP_INSERTVALUE { 2 } else { 1 };
    let v = new_inst(opc, ty, n);
    set_op(v, 0, agg);
    if opc == OP_INSERTVALUE { set_op(v, 1, val); }
    let ii = inst_of(v);
    insts[ii].aux = ints.len as i32;
    insts[ii].naux = 1;
    ints.push(idx as i32);
    let oi = inst_of(ci);
    for k in insts[oi].nmd {
        if md_att[insts[oi].md + 2 * k] == 0 {
            let at = md_att.len as i32;
            md_att.push(0);
            md_att.push(md_att[insts[oi].md + 2 * k + 1]);
            insts[ii].md = at;
            insts[ii].nmd = 1;
        }
    }
    inst_insert_before(v, ci);
    return v;
}

// IRBuilder::CreateCast with the default ConstantFolder; otherwise a new cast before ci (with ci's !dbg)
fn au_build_cast(ci: i32, opc: i64, v: i32, ty: i32) -> i32 {
    if vals[v].ty == ty { return v; }
    if is_constant(v) {
        let f = if is_desirable_cast_op(opc) { ce_cast(opc, v, ty) } else { cf_cast(opc, v, ty) };
        if f >= 0 { return f; }
    }
    let n = new_inst(opc, ty, 1);
    set_op(n, 0, v);
    let oi = inst_of(ci);
    let ii = inst_of(n);
    for k in insts[oi].nmd {
        if md_att[insts[oi].md + 2 * k] == 0 {
            let at = md_att.len as i32;
            md_att.push(0);
            md_att.push(md_att[insts[oi].md + 2 * k + 1]);
            insts[ii].md = at;
            insts[ii].nmd = 1;
        }
    }
    inst_insert_before(n, ci);
    return n;
}

// ---------------------------------------------------------------------------------------------
// UpgradeNVVMAnnotations (AutoUpgrade.cpp): nvvm.annotations entries become function attributes and the
// ptx_kernel calling convention; the entries that were not upgraded stay.

fn nv_set_fn_attrs(f: i32, s: i32) {
    let g = glob_of(f);
    var xs: i32[>..] = [];
    let l = globs[g].attrs;
    xs.push(s);
    xs.push(alist_ret(l));
    for j in (alists[l].n as i64) - 2 { xs.push(alist_param(l, j)); }
    globs[g].attrs = alist_get(xs);
}
fn nv_fn_str(f: i32, key: const u8[:]) -> i32 {
    let s = alist_fn(globs[glob_of(f)].attrs);
    for k in aset_n(s) { let a = aset_attr(s, k); if attrs[a].kind == 0 && sbytes(attrs[a].skey) == key { return a; } }
    return -1;
}
// Function::addFnAttr(Kind, Value)
fn nv_add_fn_str(f: i32, key: const u8[:], val: const u8[:]) {
    let s = alist_fn(globs[glob_of(f)].attrs);
    var xs: i32[>..] = [];
    for k in aset_n(s) { let a = aset_attr(s, k); if attrs[a].kind == 0 && sbytes(attrs[a].skey) == key { continue; } xs.push(a); }
    xs.push(attr_str(key, val, true));
    nv_set_fn_attrs(f, aset_get(xs));
}
fn nv_md_zext(m: i32) -> u64 { cint_lo(mds[m].extra) }

// upgradeNVVMFnVectorAttr: Vect3 is kept as three ranges of one buffer
fn nv_fn_vector_attr(attr: const u8[:], dim: u8, f: i32, v: i32) {
    var buf: u8[>..] = [];
    var st: i64[3] = [0, 0, 0];
    var ln: i64[3] = [0, 0, 0];
    var dflt: bool[3] = [true, true, true];
    var length: i64 = 0;
    let a = nv_fn_str(f, attr);
    if a >= 0 {
        var s = if attrs[a].sval >= 0 { sbytes(attrs[a].sval) } else { "" };
        while length < 3 && s.len > 0 {
            var k: i64 = 0;
            while k < s.len && s[k] != ',' { k++; }
            var p = s[..k];
            while p.len > 0 && (p[0] == ' ' || p[0] == '\t') { p = p[1..]; }
            while p.len > 0 && (p[p.len - 1] == ' ' || p[p.len - 1] == '\t') { p = p[..p.len - 1]; }
            st[length] = buf.len; ln[length] = p.len; dflt[length] = false;
            buf.append(p);
            s = if k < s.len { s[k + 1..] } else { s[s.len..] };
            length++;
        }
    }
    let d = (dim - 'x') as i64;
    var vs: u8[>..] = [];
    format_u64_dec(vs, nv_md_zext(v));
    st[d] = buf.len; ln[d] = vs.len; dflt[d] = false;
    buf.append(vs);
    if d + 1 > length { length = d + 1; }
    var joined: u8[>..] = [];
    for i in length {
        if i > 0 { joined.push(','); }
        if dflt[i] { joined.push('1'); } else { joined.append(buf[st[i]..st[i] + ln[i]]); }
    }
    nv_add_fn_str(f, attr, joined);
}

fn nv_is_xyz(s: const u8[:]) -> bool { s == "x" || s == "y" || s == "z" }

// upgradeSingleNVVMAnnotation
fn nv_upgrade_single(gv: i32, k: const u8[:], v: i32) -> bool {
    if k == "kernel" {
        if cint_lo(mds[v].extra) != 0 { globs[glob_of(gv)].cc = 71; }   // CallingConv::PTX_Kernel
        return true;
    }
    if k == "align" {
        let pair = nv_md_zext(v);
        let idx = (pair >> 16) as! i64;
        let al = pair & 0xFFFF;
        // addAttributeAtIndex(Idx, alignstack): 0 = return, i + 1 = parameter i
        let g = glob_of(gv);
        let l = globs[g].attrs;
        let a = attr_int(AK_StackAlignment, al);
        if idx == 0 {
            var xs: i32[>..] = [];
            xs.push(alist_fn(l)); xs.push(aset_with(alist_ret(l), a));
            for j in (alists[l].n as i64) - 2 { xs.push(alist_param(l, j)); }
            globs[g].attrs = alist_get(xs);
        } else {
            globs[g].attrs = alist_set_param(l, idx - 1, aset_with(alist_param(l, idx - 1), a));
        }
        return true;
    }
    var vs: u8[>..] = [];
    if k == "maxclusterrank" || k == "cluster_max_blocks" { format_u64_dec(vs, nv_md_zext(v)); nv_add_fn_str(gv, "nvvm.maxclusterrank", vs); return true; }
    if k == "minctasm" { format_u64_dec(vs, nv_md_zext(v)); nv_add_fn_str(gv, "nvvm.minctasm", vs); return true; }
    if k == "maxnreg" { format_u64_dec(vs, nv_md_zext(v)); nv_add_fn_str(gv, "nvvm.maxnreg", vs); return true; }
    if starts_with(k, "maxntid") && nv_is_xyz(k[7..]) { nv_fn_vector_attr("nvvm.maxntid", k[7], gv, v); return true; }
    if starts_with(k, "reqntid") && nv_is_xyz(k[7..]) { nv_fn_vector_attr("nvvm.reqntid", k[7], gv, v); return true; }
    if starts_with(k, "cluster_dim_") && nv_is_xyz(k[12..]) { nv_fn_vector_attr("nvvm.cluster_dim", k[12], gv, v); return true; }
    if k == "grid_constant" {
        let a = attr_str("nvvm.grid_constant", "", false);
        let g = glob_of(gv);
        for j in mds[v].nops {
            let ix = (cint_lo(mds[md_op(v, j)].extra) as! i64) - 1;
            let l = globs[g].attrs;
            globs[g].attrs = alist_set_param(l, ix, nv_aset_with_str(alist_param(l, ix), a));
        }
        return true;
    }
    return false;
}
// AttributeSet::addAttribute for a string attribute (replaces the same key)
fn nv_aset_with_str(s: i32, a: i32) -> i32 {
    var xs: i32[>..] = [];
    for k in aset_n(s) { let x = aset_attr(s, k); if !(attrs[x].kind == 0 && attrs[x].skey == attrs[a].skey) { xs.push(x); } }
    xs.push(a);
    return aset_get(xs);
}

fn upgrade_nvvm_annotations() {
    var k: i64 = -1;
    for nm, i in named_mds { if nm.module == cur_module && sbytes(nm.name) == "nvvm.annotations" { k = i as i64; } }
    if k < 0 { return; }
    var nodes: i32[>..] = [];
    var seen: i32[>..] = [];
    let nm = named_mds[k];
    for i in nm.nops {
        let md = md_ops[nm.ops + i];
        var dup = false;
        for x in seen { if x == md { dup = true; } }
        if dup { continue; }
        seen.push(md);
        let o0 = md_op(md, 0);
        if !(o0 >= 0 && mds[o0].kind == MK_VALUE && is_global(mds[o0].extra)) { continue; }
        let gv = mds[o0].extra;
        var nops_: i32[>..] = [];
        nops_.push(o0);
        var j: i64 = 1;
        while j < mds[md].nops as i64 {
            let kk = md_op(md, j);
            let v = md_op(md, j + 1);
            if !nv_upgrade_single(gv, sbytes(mds[kk].extra), v) { nops_.push(kk); nops_.push(v); }
            j += 2;
        }
        if nops_.len > 1 { nodes.push(md_get(MK_TUPLE, -1, nops_, false)); }
    }
    // clearOperands + addOperand
    let at = md_ops.len as i32;
    for n in nodes { md_ops.push(n); }
    named_mds[k].ops = at;
    named_mds[k].nops = nodes.len as i32;
}
