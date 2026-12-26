// The coroutine frame's debug info. Ports from llvm/lib/Transforms/Coroutines/CoroFrame.cpp: cacheDIVar,
// solveTypeName, solveDIType, buildFrameDebugInfo; with the DIBuilder pieces they use (llvm/lib/IR/DIBuilder.cpp:
// createStructType, createMemberType, createPointerType, createBasicType, createArrayType, getOrCreateSubrange,
// createAutoVariable, replaceArrays) and DISubprogram::retainNodes.
import std;
import ir;
import irutil;
import instinfo;
import dinfo;
import datalayout;
import coro_base;
import coro_shape;
import coro_spill;
import coro_layout;

let FD_TAG_ARRAY: i64 = 0x01;
let FD_TAG_MEMBER: i64 = 0x0d;
let FD_TAG_POINTER: i64 = 0x0f;
let FD_TAG_STRUCT: i64 = 0x13;
let FD_ATE_FLOAT: i64 = 4;
let FD_ATE_SIGNED: i64 = 5;
let FD_ATE_UNSIGNED_CHAR: i64 = 8;
let FD_FLAG_ARTIFICIAL: i64 = 64;

fn fd_slots(kind: i64, out: i32[>..<]&) { out.clear(); for k in dik_count[kind] as i64 { out.push(-1); } }
fn fd_set(ops: i32[>..<]&, kind: i64, name: const u8[:], m: i32) { ops[di_field_index(kind, name)] = m; }
fn fd_set_int(ops: i32[>..<]&, kind: i64, name: const u8[:], v: i64) {
    // integer fields equal to their default stay unset (dinfo.goose)
    let k = di_field_index(kind, name);
    let f = di_fields[dik_start[kind] as i64 + k];
    if f.has_default != 0 && f.def == v { return; }
    // 'U' (unsigned-or-metadata) and 'I' fields hold an integer as ConstantAsMetadata(i64)
    if f.ty == 'U' as u8 || f.ty == 'I' as u8 { if v != 0 { ops[k] = md_value(c_int(T_I64, v)); } return; }
    ops[k] = md_int(v);
}
fn fd_str(s: const u8[:]) -> i32 { if s.len == 0 { -1 } else { md_string(s) } }

// DIBuilder::createBasicType(Name, SizeInBits, Encoding, Flags)
fn fd_basic_type(name: const u8[:], size: i64, enc: i64, flags: i64) -> i32 {
    var ops: i32[>..<] = [];
    fd_slots(DIK_BASICTYPE, ops);
    fd_set(ops, DIK_BASICTYPE, "name", fd_str(name));
    fd_set_int(ops, DIK_BASICTYPE, "size", size);
    fd_set_int(ops, DIK_BASICTYPE, "encoding", enc);
    fd_set_int(ops, DIK_BASICTYPE, "flags", flags);
    return md_get(MK_DI, DIK_BASICTYPE as i32, ops, false);
}
// DIBuilder::createPointerType(nullptr, SizeInBits, AlignInBits, nullopt, Name)
fn fd_pointer_type(size: i64, align: i64, name: const u8[:]) -> i32 {
    var ops: i32[>..<] = [];
    fd_slots(DIK_DERIVEDTYPE, ops);
    fd_set_int(ops, DIK_DERIVEDTYPE, "tag", FD_TAG_POINTER);
    fd_set(ops, DIK_DERIVEDTYPE, "name", fd_str(name));
    fd_set_int(ops, DIK_DERIVEDTYPE, "size", size);
    fd_set_int(ops, DIK_DERIVEDTYPE, "align", align);
    return md_get(MK_DI, DIK_DERIVEDTYPE as i32, ops, false);
}
// DIBuilder::createMemberType(Scope, Name, File, LineNo, Size, Align, Offset, Flags, Ty)
fn fd_member_type(scope: i32, name: const u8[:], file: i32, line: i64, size: i64, align: i64, off: i64, flags: i64, ty: i32) -> i32 {
    var ops: i32[>..<] = [];
    fd_slots(DIK_DERIVEDTYPE, ops);
    fd_set_int(ops, DIK_DERIVEDTYPE, "tag", FD_TAG_MEMBER);
    fd_set(ops, DIK_DERIVEDTYPE, "name", fd_str(name));
    fd_set(ops, DIK_DERIVEDTYPE, "file", file);
    fd_set_int(ops, DIK_DERIVEDTYPE, "line", line);
    fd_set(ops, DIK_DERIVEDTYPE, "scope", scope);
    fd_set(ops, DIK_DERIVEDTYPE, "baseType", ty);
    fd_set_int(ops, DIK_DERIVEDTYPE, "size", size);
    fd_set_int(ops, DIK_DERIVEDTYPE, "align", align);
    fd_set_int(ops, DIK_DERIVEDTYPE, "offset", off);
    fd_set_int(ops, DIK_DERIVEDTYPE, "flags", flags);
    return md_get(MK_DI, DIK_DERIVEDTYPE as i32, ops, false);
}
// DIBuilder::createStructType(Scope, Name, File, Line, Size, Align, Flags, nullptr, {}): scope = the non-CU scope
fn fd_struct_type(scope: i32, name: const u8[:], file: i32, line: i64, size: i64, align: i64, flags: i64) -> i32 {
    var ops: i32[>..<] = [];
    fd_slots(DIK_COMPOSITETYPE, ops);
    fd_set_int(ops, DIK_COMPOSITETYPE, "tag", FD_TAG_STRUCT);
    fd_set(ops, DIK_COMPOSITETYPE, "name", fd_str(name));
    fd_set(ops, DIK_COMPOSITETYPE, "file", file);
    fd_set_int(ops, DIK_COMPOSITETYPE, "line", line);
    if scope >= 0 && !(mds[scope].kind == MK_DI && di_kind(scope) == DIK_COMPILEUNIT) { fd_set(ops, DIK_COMPOSITETYPE, "scope", scope); }
    fd_set_int(ops, DIK_COMPOSITETYPE, "size", size);
    fd_set_int(ops, DIK_COMPOSITETYPE, "align", align);
    fd_set_int(ops, DIK_COMPOSITETYPE, "flags", flags);
    return md_get(MK_DI, DIK_COMPOSITETYPE as i32, ops, false);
}
// DIBuilder::replaceArrays(T, Elements): the uniqued node changes in place (re-uniqued, same identity)
fn fd_replace_elements(t: i32, elems: const i32[:]) {
    let tup = md_get(MK_TUPLE, -1, elems, false);
    let k = di_field_index(DIK_COMPOSITETYPE, "elements");
    md_ops[mds[t].ops + k] = tup;
    var ops: i32[>..<] = [];
    for j in mds[t].nops as i64 { ops.push(md_op(t, j)); }
    mds[t].hash = md_hash(MK_DI, mds[t].extra, ops);
    md_rebuild_tab();
}
// DIBuilder::createArrayType(Size, AlignInBits, Ty, {getOrCreateSubrange(0, Count)})
fn fd_array_type(size: i64, align: i64, ty: i32, count: i64) -> i32 {
    var sops: i32[>..<] = [];
    fd_slots(DIK_SUBRANGE, sops);
    fd_set(sops, DIK_SUBRANGE, "count", md_value(c_int(T_I64, count)));
    fd_set(sops, DIK_SUBRANGE, "lowerBound", md_value(c_int(T_I64, 0)));
    let sr = md_get(MK_DI, DIK_SUBRANGE as i32, sops, false);
    var ops: i32[>..<] = [];
    fd_slots(DIK_COMPOSITETYPE, ops);
    fd_set_int(ops, DIK_COMPOSITETYPE, "tag", FD_TAG_ARRAY);
    fd_set(ops, DIK_COMPOSITETYPE, "baseType", ty);
    fd_set_int(ops, DIK_COMPOSITETYPE, "size", size);
    fd_set_int(ops, DIK_COMPOSITETYPE, "align", align);
    fd_set(ops, DIK_COMPOSITETYPE, "elements", md_get(MK_TUPLE, -1, [sr], false));
    return md_get(MK_DI, DIK_COMPOSITETYPE as i32, ops, false);
}
fn fd_type_size(t: i32) -> i64 {
    if t < 0 { return 0; }
    let m = di_slot(t, "size");
    if m < 0 { return 0; }
    if mds[m].kind == MK_VALUE { return cint_lo(mds[m].extra) as i64; }
    return md_int_val(m);
}
fn fd_type_align(t: i32) -> i64 { if t < 0 { 0 } else { di_int(t, "align") } }
fn fd_type_name(t: i32) -> const u8[:] { if t < 0 { "" } else { di_str(t, "name") } }

// solveTypeName(Ty)
fn fd_solve_type_name(t: i32, out: u8[>..]&) {
    out.clear();
    let k = types[t].kind;
    if k == TK_INT { out.append(str("__int_", types[t].n)); return; }
    if k == TK_FLOAT { out.append("__float_"); return; }
    if k == TK_DOUBLE { out.append("__double_"); return; }
    if k == TK_HALF || k == TK_BFLOAT || k == TK_X86_FP80 || k == TK_FP128 || k == TK_PPC_FP128 { out.append("__floating_type_"); return; }
    if k == TK_PTR { out.append("PointerType"); return; }
    if k == TK_STRUCT {
        if types[t].name < 0 { out.append("__LiteralStructType_"); return; }
        for c in sbytes(types[t].name) { out.push(if c == '.' || c == ':' { '_' as u8 } else { c }); }
        return;
    }
    out.append("UnknownType");
}

var fd_tcache_ty: i32[>..<];
var fd_tcache_di: i32[>..<];

// solveTypeName as an MDString id (-1 = empty)
fn fd_type_name_md(t: i32) -> i32 {
    var name: u8[>..] = [];
    fd_solve_type_name(t, name);
    return fd_str(name);
}
fn fd_struct_type_m(scope: i32, nm: i32, file: i32, line: i64, size: i64, align: i64, flags: i64) -> i32 {
    var ops: i32[>..<] = [];
    fd_slots(DIK_COMPOSITETYPE, ops);
    fd_set_int(ops, DIK_COMPOSITETYPE, "tag", FD_TAG_STRUCT);
    fd_set(ops, DIK_COMPOSITETYPE, "name", nm);
    fd_set(ops, DIK_COMPOSITETYPE, "file", file);
    fd_set_int(ops, DIK_COMPOSITETYPE, "line", line);
    if scope >= 0 && !(mds[scope].kind == MK_DI && di_kind(scope) == DIK_COMPILEUNIT) { fd_set(ops, DIK_COMPOSITETYPE, "scope", scope); }
    fd_set_int(ops, DIK_COMPOSITETYPE, "size", size);
    fd_set_int(ops, DIK_COMPOSITETYPE, "align", align);
    fd_set_int(ops, DIK_COMPOSITETYPE, "flags", flags);
    return md_get(MK_DI, DIK_COMPOSITETYPE as i32, ops, false);
}
fn fd_member_type_m(scope: i32, nm: i32, file: i32, line: i64, size: i64, align: i64, off: i64, flags: i64, ty: i32) -> i32 {
    var ops: i32[>..<] = [];
    fd_slots(DIK_DERIVEDTYPE, ops);
    fd_set_int(ops, DIK_DERIVEDTYPE, "tag", FD_TAG_MEMBER);
    fd_set(ops, DIK_DERIVEDTYPE, "name", nm);
    fd_set(ops, DIK_DERIVEDTYPE, "file", file);
    fd_set_int(ops, DIK_DERIVEDTYPE, "line", line);
    fd_set(ops, DIK_DERIVEDTYPE, "scope", scope);
    fd_set(ops, DIK_DERIVEDTYPE, "baseType", ty);
    fd_set_int(ops, DIK_DERIVEDTYPE, "size", size);
    fd_set_int(ops, DIK_DERIVEDTYPE, "align", align);
    fd_set_int(ops, DIK_DERIVEDTYPE, "offset", off);
    fd_set_int(ops, DIK_DERIVEDTYPE, "flags", flags);
    return md_get(MK_DI, DIK_DERIVEDTYPE as i32, ops, false);
}

// solveDIType(Builder, Ty, Layout, Scope, LineNum, DITypeCache)
recursive fn fd_solve_di_type(t: i32, scope: i32, line: i64) -> i32 {
    for k in fd_tcache_ty.len { if fd_tcache_ty[k] == t { return fd_tcache_di[k]; } }
    let nm = fd_type_name_md(t);
    let k = types[t].kind;
    var r: i32 = -1;
    if k == TK_STRUCT {
        let st = fd_struct_type_m(scope, nm, di_slot(scope, "file"), line, dl_size_bits(t), dl_align(t, false) * 8, FD_FLAG_ARTIFICIAL);
        let n = types[t].cnt;
        let mark = fd_stack.len;
        for j in n {
            let et = ints[types[t].a + j];
            let dt = fd_solve_di_type(et, st, line);
            let mt = fd_member_type_m(st, di_slot(dt, "name"), di_slot(st, "file"), line, fd_type_size(dt), fd_type_align(dt),
                                      dl_struct_offset(t, j) * 8, FD_FLAG_ARTIFICIAL, dt);
            fd_stack.push(mt);
        }
        fd_replace_elements(st, fd_stack[mark..]);
        fd_stack.resize(mark);
        r = st;
    } else {
        r = fd_solve_leaf(t, nm);
    }
    fd_tcache_ty.push(t);
    fd_tcache_di.push(r);
    return r;
}
fn fd_solve_leaf(t: i32, nm: i32) -> i32 {
    let name: const u8[:] = if nm >= 0 { sbytes(mds[nm].extra) } else { "" };
    let k = types[t].kind;
    if k == TK_INT { return fd_basic_type(name, types[t].n as i64, FD_ATE_SIGNED, FD_FLAG_ARTIFICIAL); }
    if k == TK_FLOAT || k == TK_DOUBLE || k == TK_HALF || k == TK_BFLOAT || k == TK_X86_FP80 || k == TK_FP128 || k == TK_PPC_FP128 {
        return fd_basic_type(name, dl_size_bits(t), FD_ATE_FLOAT, FD_FLAG_ARTIFICIAL);
    }
    if k == TK_PTR { return fd_pointer_type(dl_size_bits(t), dl_align(t, true) * 8, name); }
    var size = dl_size_bits(t);
    let ch = fd_basic_type(name, 8, FD_ATE_UNSIGNED_CHAR, FD_FLAG_ARTIFICIAL);
    if size <= 8 { return ch; }
    if size % 8 != 0 { size = size + 8 - size % 8; }
    return fd_array_type(size, dl_align(t, false), ch, size / 8);
}
var fd_stack: i32[>..<];

// cacheDIVar: the first declare (or declare_value) record with an empty expression of each frame value
fn fd_cached_var(v: i32) -> i32 {
    var all: i32[>..<] = [];
    find_dbg_users(v, all);
    for r in all {
        if dbgrecs[r].kind as i64 == DR_DECLARE && diexpr_nelems_fd(dbgrecs[r].expr) == 0 { return dbgrecs[r].dvar; }
    }
    for r in all {
        if dbgrecs[r].kind as i64 == DR_DECLARE_VALUE && diexpr_nelems_fd(dbgrecs[r].expr) == 0 { return dbgrecs[r].dvar; }
    }
    return -1;
}
fn diexpr_nelems_fd(e: i32) -> i64 { if e < 0 { 0 } else { mds[e].nops as i64 } }

// buildFrameDebugInfo(F, Shape, FrameData)
fn cor_build_frame_debug_info(f: i32) {
    let dis = dinfo_func_subprogram(f);
    if dis < 0 { return; }
    let cu = di_slot(dis, "unit");
    if cu < 0 { return; }
    let lang = di_int(cu, "language");
    let cpp = lang == 4 || lang == 0x19 || lang == 0x1a || lang == 0x21 || lang == 0x2a || lang == 0x2b;
    if !cpp || di_int(cu, "emissionKind") != 1 { return; }
    let dfile = di_slot(dis, "file");
    let line = di_int(dis, "line");
    let fty = fd_struct_type(cu, str(val_name(f), ".coro_frame_ty"), dfile, line, cs_frame_size * 8, cs_frame_align * 8, FD_FLAG_ARTIFICIAL);
    fd_tcache_ty.clear(); fd_tcache_di.clear();
    var elems: i32[>..<] = [];
    var unknown: i64 = 0;
    // the switch ABI header fields
    let psize = dl_ptr(0).bits;
    let palign = dl_ptr(0).abi * 8;
    let diptr = fd_pointer_type(psize, 0, "");
    elems.push(fd_member_type(fty, "__resume_fn", dfile, line, psize, palign, 0, FD_FLAG_ARTIFICIAL, diptr));
    elems.push(fd_member_type(fty, "__destroy_fn", dfile, line, psize, palign, cs_sw_destroy_off * 8, FD_FLAG_ARTIFICIAL, diptr));
    let isz = dl_size_bits(cs_sw_index_ty);
    let ibt = fd_basic_type("__coro_index", if isz < 8 { 8 } else { isz }, FD_ATE_UNSIGNED_CHAR, 0);
    elems.push(fd_member_type(fty, "__coro_index", dfile, line, isz, cs_sw_index_align * 8, cs_sw_index_off * 8, FD_FLAG_ARTIFICIAL, ibt));
    var defs: i32[>..<] = [];
    for d in sp_defs { defs.push(d); }
    for a in ai_allocas { defs.push(a); }
    var nm: u8[>..] = [];
    for v in defs {
        let off = fd_get(fd_off, v);
        let al = fd_get(fd_align, v);
        var dity: i32 = -1;
        nm.clear();
        let dv = fd_cached_var(v);
        if dv >= 0 {
            nm.append(di_str(dv, "name"));
            dity = di_slot(dv, "type");
        } else {
            let t: i32 = if is_inst(v) && iop(v) == OP_ALLOCA { insts[inst_of(v)].ty2 } else { vals[v].ty };
            dity = fd_solve_di_type(t, fty, line);
            nm.append(fd_type_name(dity));
            nm.append(str("_", unknown));
            unknown++;
        }
        let size = if is_inst(v) && iop(v) == OP_ALLOCA { cor_alloca_size(v) * 8 } else { dl_size_bits(vals[v].ty) };
        elems.push(fd_member_type(fty, nm, dfile, line, size, al * 8, off * 8, FD_FLAG_ARTIFICIAL, dity));
    }
    fd_replace_elements(fty, elems);
    // createAutoVariable(DIS, "__coro_frame", DFile, LineNum, FrameDITy, true, FlagArtificial)
    var vops: i32[>..<] = [];
    fd_slots(DIK_LOCALVARIABLE, vops);
    fd_set(vops, DIK_LOCALVARIABLE, "scope", dis);
    fd_set(vops, DIK_LOCALVARIABLE, "name", md_string("__coro_frame"));
    fd_set(vops, DIK_LOCALVARIABLE, "file", dfile);
    fd_set_int(vops, DIK_LOCALVARIABLE, "line", line);
    fd_set(vops, DIK_LOCALVARIABLE, "type", fty);
    fd_set_int(vops, DIK_LOCALVARIABLE, "flags", FD_FLAG_ARTIFICIAL);
    let fvar = md_get(MK_DI, DIK_LOCALVARIABLE as i32, vops, false);
    // DIS->retainNodes({FrameDIVar})
    let ri = di_field_index(DIK_SUBPROGRAM, "retainedNodes");
    let old = md_op(dis, ri);
    var rn: i32[>..<] = [];
    if old >= 0 { for k in mds[old].nops as i64 { rn.push(md_op(old, k)); } }
    rn.push(fvar);
    md_ops[mds[dis].ops + ri] = md_get(MK_TUPLE, -1, rn, false);
    // DILocation::get(LineNum, 1, DIS)
    var lops: i32[>..<] = [];
    fd_slots(DIK_LOCATION, lops);
    fd_set_int(lops, DIK_LOCATION, "line", line);
    fd_set_int(lops, DIK_LOCATION, "column", 1);
    fd_set(lops, DIK_LOCATION, "scope", dis);
    let loc = md_get(MK_DI, DIK_LOCATION as i32, lops, false);
    let r = new_dbgrec(DR_DECLARE);
    dbgrecs[r].dvar = fvar;
    dbgrecs[r].expr = md_get(MK_DIEXPR, -1, [], false);
    dbgrecs[r].dl = loc;
    dbgrecs[r].loc = md_value(cs_frame_ptr);
    dbg_track_new(r);
    let bb, pos, head = cs_insert_pt_after_frame_ptr();
    marker_absorb(bb, pos, r, head);
}
