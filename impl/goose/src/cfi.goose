// Control-flow integrity module passes of the LTO pipelines.
// Ports of:
//   llvm/lib/Transforms/IPO/CrossDSOCFI.cpp   (cross-dso-cfi: buildCFICheck)
//   llvm/lib/Transforms/IPO/GlobalSplit.cpp   (globalsplit: splitGlobal over the globals of type-tested modules)
// lto_passes.goose's entry points call these.
import std;
import os;
import ir;
import irutil;
import calls;
import instinfo;
import gen_iids;
import datalayout;
import vt;
import constfold;
import parser;
import autoupgrade;
import ipoutil;
import ipo_globals;
import inline_function;

fn cfi_fail(what: const u8[:]) {
    write_stderr(str("opt: ", what, " is not implemented yet in the Goose opt\n"));
    exit(1);
}

// Module::getOrInsertFunction(Name, RetTy, Params...): the existing function, or a new external declaration
// appended to the module
fn cfi_get_or_insert_function(m: i32, name: const u8[:], ret: i32, params: const i32[:]) -> i32 {
    let at = ints.len as i32;
    ints.push(ret);
    for p in params { ints.push(p); }
    let fty = ty_func_run(at, (params.len + 1) as i64, false);
    let f = symtab_lookup(modules[m].symtab, intern(name));
    if f >= 0 {
        if vals[f].kind != VK_FUNC || globs[glob_of(f)].vty != fty { cfi_fail(str("cross-dso-cfi: an existing @", name, " of another type")); }
        return f;
    }
    let nf = ig_new_function(m, fty, LK_EXTERNAL, 0);
    module_append_global(nf);
    set_name(nf, name);
    func_update_iid(nf);
    return nf;
}

// extractNumericTypeId: an i64 ConstantInt type id of a !type node (vtables in anonymous namespaces have none)
fn cfi_numeric_type_id(md: i32) -> i32 {
    if md < 0 || mds[md].nops < 2 { return -1; }
    let tm = md_op(md, 1);
    if tm < 0 || mds[tm].kind != MK_VALUE { return -1; }
    let c = mds[tm].extra;
    if vals[c].kind != VK_CINT || ty_bits(vals[c].ty) != 64 { return -1; }
    return c;
}

fn cfi_new_block(f: i32, name: const u8[:]) -> i32 {
    let b = new_block(-1);
    func_append_block(f, b);
    if name.len > 0 { set_name(b, name); }
    return b;
}
fn cfi_call(bb: i32, f: i32, argsv: const i32[:]) -> i32 {
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    block_append_inst(bb, iv);
    return iv;
}

// CrossDSOCFI::buildCFICheck
fn cfi_build_cfi_check(m: i32) {
    var ids: u64[>..<] = [];    // SetVector<uint64_t>
    let tk = md_kind_id("type");
    // M.global_objects(): functions, variables, ifuncs
    var lists: i32[3] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_ifunc];
    for l in 3 {
        var go = lists[l];
        while go >= 0 {
            let g = glob_of(go);
            for j in globs[g].nmd {
                if md_att[globs[g].md + 2 * j] != tk { continue; }
                let c = cfi_numeric_type_id(md_att[globs[g].md + 2 * j + 1]);
                if c >= 0 { cfi_set_add(ids, cint_lo(c)); }
            }
            go = globs[g].next;
        }
    }
    for nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "cfi.functions" { continue; }
        for j in nm.nops {
            let fm = md_ops[nm.ops + j];
            for k in 3..(mds[fm].nops as i64) {
                let c = cfi_numeric_type_id(md_op(fm, k));
                if c >= 0 { cfi_set_add(ids, cint_lo(c)); }
            }
        }
    }
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if starts_with(t, "arm") || starts_with(t, "thumb") { cfi_fail("cross-dso-cfi: ARM / Thumb targets (+thumb-mode)"); }
    let pt = ty_ptr(0);
    let f = cfi_get_or_insert_function(m, "__cfi_check", T_VOID, [T_I64, pt, pt]);
    // F->deleteBody(), then the 4096 alignment
    ig_delete_body(f);
    globs[glob_of(f)].align = 13;
    let a_id = func_arg(f, 0);
    let a_addr = func_arg(f, 1);
    let a_data = func_arg(f, 2);
    set_name(a_id, "CallSiteTypeId");
    set_name(a_addr, "Addr");
    set_name(a_data, "CFICheckFailData");
    let bb = cfi_new_block(f, "entry");
    let exit_bb = cfi_new_block(f, "exit");
    let trap_bb = cfi_new_block(f, "fail");
    globs[glob_of(f)].is_decl = 0;
    let fail_fn = cfi_get_or_insert_function(m, "__cfi_check_fail", T_VOID, [pt, pt]);
    cfi_call(trap_bb, fail_fn, [a_data, a_addr]);
    block_append_inst(trap_bb, create_inst(OP_BR, T_VOID, [exit_bb]));
    block_append_inst(exit_bb, create_inst(OP_RET, T_VOID, []));
    let si = create_inst(OP_SWITCH, T_VOID, [a_id, trap_bb]);
    // IRBuilder::CreateSwitch(Cond, Dest, NumCases): ReservedSpace 2 + NumCases
    let reserved = 2 + ids.len;
    grow_ops(si, 2 * reserved - 2);
    block_append_inst(bb, si);
    // createLikelyBranchWeights: (1 << 20) - 1 to 1
    let weights = md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, 1048575)), md_value(c_int(T_I32, 1))], false);
    let tt = au_get_declaration(IID_type_test as i64, []);
    for id in ids {
        let case_id = c_int(T_I64, id as! i64);
        let test_bb = cfi_new_block(f, "test");
        let test = cfi_call(test_bb, tt, [a_addr, get_md_as_value(md_value(case_id))]);
        let br = create_inst(OP_CONDBR, T_VOID, [test, exit_bb, trap_bb]);
        block_append_inst(test_bb, br);
        inst_set_md(br, MDK_PROF, weights);
        sw_add_case_raw(si, case_id, test_bb);
    }
}
fn cfi_set_add(xs: u64[>..<]&, v: u64) { for x in xs { if x == v { return; } } xs.push(v); }

// CrossDSOCFI::runOnModule
fn cross_dso_cfi_port(m: i32) -> bool {
    if !lto_module_flag_present(m, "Cross-DSO CFI") { return false; }
    cfi_build_cfi_check(m);
    return true;
}

fn lto_module_flag_present(m: i32, key: const u8[:]) -> bool {
    for nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for j in nm.nops {
            let f = md_ops[nm.ops + j];
            if f < 0 || mds[f].nops < 3 { continue; }
            let k = md_op(f, 1);
            if k >= 0 && mds[k].kind == MK_STRING && sbytes(mds[k].extra) == key { return true; }
        }
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// GlobalSplit

struct GsInfo { gep: i32, member: i64, rel: i64 }

// splitGlobal
fn gs_split_global(gv: i32) -> bool {
    if !gv_has_local_linkage(gv) { return false; }
    if nops(gv) == 0 || op(gv, 0) < 0 { return false; }
    let init = op(gv, 0);
    if vals[init].kind != VK_CSTRUCT { return false; }
    let sty = vals[init].ty as i32;
    let size = dl_struct_size(sty);
    let ne = types[sty].cnt;
    let iw = dl_ptr(ptr_as(vals[gv].ty as i32)).idx;
    let wmask: u64 = if iw >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (iw as u64)) - 1 };
    var infos: GsInfo[>..<] = [];
    var u = first_use(gv);
    while u >= 0 {
        let us = use_user(u);
        u = use_next(u);
        let is_gep = (vals[us].kind == VK_CEXPR && csts[vals[us].sub].op as i64 == OP_GEP) || (is_inst(us) && iop(us) == OP_GEP);
        if !is_gep { return false; }
        if vals[us].kind != VK_CEXPR || csts[vals[us].sub].inr < 0 { return false; }
        let ok, off0 = gep_accumulate_constant_offset(us);
        if !ok { return false; }
        let off = (off0 as! u64) & wmask;
        let ri = csts[vals[us].sub].inr;
        let lo = ((gep_inranges[2 * ri] as! u64) + off) & wmask;
        let hi = ((gep_inranges[2 * ri + 1] as! u64) + off) & wmask;
        // ConstantRange [lo, hi) contains off (a full range when lo == hi is not produced by inrange)
        let contains = if lo < hi { off >= lo && off < hi } else { off >= lo || off < hi };
        if !contains && hi != off { return false; }
        if lo >= size as u64 { return false; }
        var mi: i64 = 0;
        for q in ne { if dl_struct_offset(sty, q) as u64 <= lo { mi = q; } }
        let ms = dl_struct_offset(sty, mi) as u64;
        let me = if mi == ne - 1 { size as u64 } else { dl_struct_offset(sty, mi + 1) as u64 };
        if lo != ms || hi != me { return false; }
        infos.push(GsInfo { gep: us, member: mi, rel: ((off - ms) & wmask) as! i64 });
    }
    let tk = md_kind_id("type");
    let g = glob_of(gv);
    var types_md: i32[>..<] = [];
    for j in globs[g].nmd { if md_att[globs[g].md + 2 * j] == tk { types_md.push(md_att[globs[g].md + 2 * j + 1]); } }
    let vk = md_kind_id("vcall_visibility");
    let vcall = ig_get_md(gv, vk);
    var splits: i32[>..<] = [];
    for i in ne {
        let el = op(init, i);
        let sg = ig_new_gvar(globs[g].module, vals[el].ty as i32, globs[g].is_const != 0, LK_PRIVATE, el, 0, 0);
        module_append_global(sg);
        set_name(sg, str(val_name(gv), ".", i));
        splits.push(sg);
        let b = dl_struct_offset(sty, i) as u64;
        let e = if i == ne - 1 { size as u64 } else { dl_struct_offset(sty, i + 1) as u64 };
        for t in types_md {
            let bo = cint_lo(mds[md_op(t, 0)].extra);
            let attached = if bo == 0 { bo } else { bo - 1 };
            if attached < b || attached >= e { continue; }
            glob_add_md(sg, tk, md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, (bo - b) as! i64)), md_op(t, 1)], false));
        }
        if vcall >= 0 {
            // setVCallVisibilityMetadata(GV.getVCallVisibility())
            let v = cint_lo(mds[md_op(vcall, 0)].extra);
            glob_set_md(sg, vk, md_get(MK_TUPLE, -1, [md_value(c_int(T_I64, v as! i64))], false));
        }
    }
    let ity = ty_int(iw);
    for info in infos {
        let inb = (csts[vals[info.gep].sub].flags & GEP_INBOUNDS) != 0;
        let ng = ce_gep(T_I8, splits[info.member], [c_int(ity, info.rel)], if inb { GEP_INBOUNDS } else { 0 }, -1);
        rauw_with_constants(info.gep, ng);
    }
    if first_use(gv) >= 0 { rauw_with_constants(gv, c_poison(vals[gv].ty as i32)); }
    ig_erase_global(gv, false);
    return true;
}

// splitGlobals (the type-test check is done by the caller)
fn globalsplit_port(m: i32) -> bool {
    var changed = false;
    var gv = modules[m].first_gvar;
    while gv >= 0 {
        let next = globs[glob_of(gv)].next;
        if gs_split_global(gv) { changed = true; }
        gv = next;
    }
    return changed;
}
