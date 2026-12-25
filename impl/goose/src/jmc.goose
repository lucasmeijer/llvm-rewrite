// jmc-instrumenter: port of llvm/lib/CodeGen/JMCInstrumenter.cpp (runImpl, getFlagName, attachDebugInfo,
// createDefaultCheckFunction; JMCInstrumenterPass::run) with the DIBuilder calls it makes
// (llvm/lib/IR/DIBuilder.cpp: createBasicType, createGlobalVariableExpression, finalize) and djbHash.
// sys::path is sys_path.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import dinfo;
import debugify;
import sys_path;
import ipo_args;
import ipo_globals;
import inline_function;
import build_libcalls;
import ltt;
import wpd;
import loop_unroll;

fn jmc_dstr(m: i32, field: const u8[:]) -> const u8[:] {
    if m < 0 { return ""; }
    let s = di_slot(m, field);
    if s < 0 || mds[s].kind != MK_STRING { return ""; }
    return sbytes(mds[s].extra);
}
fn jmc_contains(s: const u8[:], c: u8) -> bool { for x in s { if x == c { return true; } } return false; }

// getFlagName(SP, UseX86FastCall)
fn jmc_flag_name(sp: i32, fastcall: bool) -> u8[] {
    let file = di_slot(sp, "file");
    let dir = jmc_dstr(file, "directory");
    let fname = jmc_dstr(file, "filename");
    let win = sp_has_root_name(dir, true) || jmc_contains(dir, '\\') || jmc_contains(fname, '\\');
    let p0 = sp_append(dir, fname, win);
    let p1 = sp_native(p0, win);
    let p = sp_remove_dots(p1, true, win);
    var suffix: u8[>..] = [];
    for c in sp_filename(p, win) { suffix.push(if c == '.' { '@' } else { c }); }
    let parent = sp_remove_filename(p, win);
    // djbHash
    var h: u32 = 5381;
    for c in parent { h = (h << 5) + h + (c as u32); }
    var hex: u8[>..] = [];
    var k: i64 = 7;
    while k >= 0 { hex.push("0123456789ABCDEF"[((h >> ((4 * k) as u32)) & 15) as i64]); k--; }
    return str(if fastcall { "_" } else { "__" }, hex[..], "_", suffix[..]);
}

// attachDebugInfo(GV, SP): DIBuilder(M, false, CU).createGlobalVariableExpression(...), then finalize
fn jmc_attach_debug_info(gv: i32, sp: i32) {
    let cu = di_slot(sp, "unit");
    if cu < 0 { fatal("internal: jmc-instrumenter: a subprogram without a unit"); }
    // createBasicType("unsigned char", 8, DW_ATE_unsigned_char, DIFlagArtificial)
    dbgify_slots_begin(DIK_BASICTYPE);
    dbgify_set_str(DIK_BASICTYPE, "name", "unsigned char");
    dbgify_set(DIK_BASICTYPE, "size", md_value(c_int(T_I64, 8)));
    dbgify_set_int(DIK_BASICTYPE, "encoding", 8);
    dbgify_set_int(DIK_BASICTYPE, "flags", 64);
    let dty = dbgify_node(DIK_BASICTYPE, false);
    // DIGlobalVariable::getDistinct(CU, Name, "", File, 0, Ty, IsLocalToUnit, isDefined)
    dbgify_slots_begin(DIK_GLOBALVARIABLE);
    dbgify_set_str(DIK_GLOBALVARIABLE, "name", val_name(gv));
    dbgify_set(DIK_GLOBALVARIABLE, "scope", cu);
    dbgify_set(DIK_GLOBALVARIABLE, "file", di_slot(sp, "file"));
    dbgify_set(DIK_GLOBALVARIABLE, "type", dty);
    dbgify_set_int(DIK_GLOBALVARIABLE, "isLocal", 1);
    dbgify_set_int(DIK_GLOBALVARIABLE, "isDefinition", 1);
    let dgv = dbgify_node(DIK_GLOBALVARIABLE, true);
    let empty: i32[0] = [];
    let gve = md_get(MK_DI, DIK_GLOBALVAREXPR as i32, [dgv, md_get(MK_DIEXPR, -1, empty[..], false)], false);
    glob_add_md(gv, 0, gve);
    // finalize: the CU's lists are rebuilt as uniqued tuples (globals gets the new expression)
    jmc_retuple(cu, "enums", -1);
    jmc_retuple(cu, "retainedTypes", -1);
    jmc_retuple(cu, "globals", gve);
    jmc_retuple(cu, "imports", -1);
    if di_slot(cu, "macros") >= 0 { jmc_retuple(cu, "macros", -1); }
}
// CUNode->replace<Field>(MDTuple::get(old elements (+ add))) when the list is not empty
fn jmc_retuple(cu: i32, field: const u8[:], add: i32) {
    let old = di_slot(cu, field);
    var ops: i32[>..<] = [];
    if old >= 0 {
        for k in mds[old].nops as i64 {
            let o = md_op(old, k);
            if field == "retainedTypes" && position(ops, o) >= 0 { continue; }   // RetainSet
            ops.push(o);
        }
    }
    if add >= 0 { ops.push(add); }
    if ops.len == 0 { return; }
    let t = md_get(MK_TUPLE, -1, ops, false);
    md_ops[mds[cu].ops as i64 + di_field_index(DIK_COMPILEUNIT, field)] = t;
}

fn jmc_check_fty() -> i32 { let ps: i32[1] = [ty_ptr(0)]; return ty_func_of(T_VOID, ps[..], false); }
fn jmc_add_fn_param_attr(f: i32, k: i64, kind: i64) {
    let g = glob_of(f);
    globs[g].attrs = alist_set_param(globs[g].attrs, k, aset_with(alist_param(globs[g].attrs, k), attr_enum(kind)));
}
fn jmc_add_call_param_attr(c: i32, k: i64, kind: i64) {
    let i = inst_of(c);
    insts[i].attrs = alist_set_param(insts[i].attrs, k, aset_with(alist_param(insts[i].attrs, k), attr_enum(kind)));
}
// createDefaultCheckFunction(M, UseX86FastCall)
fn jmc_create_default_check(m: i32, fastcall: bool) -> i32 {
    let f = ig_new_function(m, jmc_check_fty(), LK_EXTERNAL, 0);
    module_append_global(f);
    set_name(f, if fastcall { "_JustMyCode_Default" } else { "__JustMyCode_Default" });
    func_update_iid(f);
    globs[glob_of(f)].unnamed = 2;
    jmc_add_fn_param_attr(f, 0, AK_NoUndef);
    if fastcall { jmc_add_fn_param_attr(f, 0, AK_InReg); }
    let bb = create_block_after(f, -1, "");
    block_append_inst(bb, create_inst(OP_RET, T_VOID, []));
    globs[glob_of(f)].is_decl = 0;
    return f;
}

// JMCInstrumenterPass::run / runImpl(M)
fn jmc_run(m: i32) -> u32 {
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    let is_win = find(t, "windows") >= 0 || find(t, "win32") >= 0;
    let is_msvc = is_win && (find(t, "msvc") >= 0 || find(t, "-gnu") < 0 && find(t, "cygnus") < 0 && find(t, "itanium") < 0);
    let is_elf = !is_win && find(t, "darwin") < 0 && find(t, "apple") < 0 && find(t, "macos") < 0 && find(t, "ios") < 0 && find(t, "aix") < 0;
    if !is_elf && !is_msvc { fatal("jmc-instrumenter: Unsupported triple for JMC"); }
    let x86_32 = starts_with(t, "i386") || starts_with(t, "i486") || starts_with(t, "i586") || starts_with(t, "i686") || starts_with(t, "x86-") || t == "x86";
    let fastcall = is_msvc && x86_32;
    let section = if is_elf { ".data.just.my.code" } else { ".msvcjmc" };
    var check: i32 = -1;
    var sp_keys: i32[>..<] = [];
    var sp_flags: i32[>..<] = [];
    var changed = false;
    var fs: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 { fs.push(f); f = globs[glob_of(f)].next; }
    for fv in fs {
        if func_is_decl(fv) { continue; }
        let sp = func_subprogram(fv);
        if sp < 0 { continue; }
        var flag: i32 = -1;
        let p = position(sp_keys, sp);
        if p >= 0 { flag = sp_flags[p]; }
        else {
            let name = jmc_flag_name(sp, fastcall);
            // getOrInsertGlobal(FlagName, i8, ...)
            flag = symtab_lookup(modules[m].symtab, intern(name[..]));
            if flag < 0 {
                flag = ig_new_gvar(m, T_I8, false, LK_INTERNAL, c_int(T_I8, 1), 0, dl_globals_as);
                module_append_global(flag);
                set_name(flag, name[..]);
                let g = glob_of(flag);
                globs[g].section = intern(section);
                globs[g].align = 1;     // Align(1)
                globs[g].unnamed = 2;
                jmc_attach_debug_info(flag, sp);
            }
            sp_keys.push(sp);
            sp_flags.push(flag);
        }
        if check < 0 {
            let def = jmc_create_default_check(m, fastcall);
            if is_elf {
                set_name(def, "__CheckForDebuggerJustMyCode");
                ig_set_linkage(def, LK_WEAK_ANY);
                check = def;
            } else {
                if symtab_lookup(modules[m].symtab, intern("__CheckForDebuggerJustMyCode")) >= 0 { fatal("jmc-instrumenter: JMC instrument more than once?"); }
                let cf = module_get_or_insert_function("__CheckForDebuggerJustMyCode", jmc_check_fty(), 0);
                globs[glob_of(cf)].unnamed = 2;
                jmc_add_fn_param_attr(cf, 0, AK_NoUndef);
                if fastcall { globs[glob_of(cf)].cc = 65; jmc_add_fn_param_attr(cf, 0, AK_InReg); }
                check = cf;
                lt_append_to_used(m, "llvm.used", [def]);
                let c = wpd_get_or_insert_comdat(m, val_name(def));
                comdats[c].kind = 0;
                globs[glob_of(def)].comdat = c;
                let k = dbgify_named_md_get_or_insert(m, "llvm.linker.options");
                dbgify_named_md_add(k, md_get(MK_TUPLE, -1, [md_string(str("/alternatename:__CheckForDebuggerJustMyCode=", val_name(def)))], false));
            }
        }
        // CallInst::Create(FTy, Check, {Flag}, "", F.begin()->getFirstInsertionPt())
        let ci = create_inst(OP_CALL, T_VOID, [flag, check]);
        insts[inst_of(ci)].ty2 = jmc_check_fty();
        let entry = func_entry(fv);
        let pos = jmc_first_insertion_pt(entry);
        if pos < 0 { block_append_inst(entry, ci); } else { inst_insert_before_head(ci, pos); }
        jmc_add_call_param_attr(ci, 0, AK_NoUndef);
        if fastcall { insts[inst_of(ci)].cc = 65; jmc_add_call_param_attr(ci, 0, AK_InReg); }
        changed = true;
    }
    return if changed { PA_NONE } else { PA_ALL };
}
// BasicBlock::getFirstInsertionPt: past the phis and EH pads
fn jmc_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}
