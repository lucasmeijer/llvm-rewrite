// The IR Verifier: metadata. Port of the metadata and debug-info parts of llvm/lib/IR/Verifier.cpp
// (visitNamedMDNode, visitMDNode, visitValueAsMetadata, visitMetadataAsValue, the visitDI* node checks,
// the instruction attachment checks of visitInstruction (!fpmath, !range, !prof, ...), the debug-record checks
// (visit(DbgVariableRecord), visit(DbgLabelRecord), verifyFragmentExpression, verifyFnArgs,
// verifyNotEntryValue), verifyCompileUnits) and DIExpression::isValid / getFragmentInfo / isEntryValue from
// llvm/lib/IR/DebugInfoMetadata.cpp.
import std;
import ir;
import irutil;
import calls;
import dinfo;
import printer;
import flags;
import datalayout;
import verifier;
import verifier_calls;
import parser;
import instinfo;
import apint;
import pm;
import verifier_tbaa;

var vf_cu_visited: i32[>..<];

fn vf_md_init() { vf_cu_visited.clear(); }

// ---------------------------------------------------------------------------------------------
// Generic metadata

fn vf_visit_named_md(k: i64) {
    let nm = named_mds[k];
    let name = sbytes(nm.name);
    if starts_with(name, "llvm.dbg.") && name != "llvm.dbg.cu" {
        vf_fail_di("unrecognized named metadata node in the llvm.dbg namespace");
        vf_write_named_md(k);
        return;
    }
    for i in nm.nops {
        let m = md_ops[nm.ops + i];
        if name == "llvm.dbg.cu" {
            if !vf_is_di(m, DIK_COMPILEUNIT) { vf_fail_di("invalid compile unit"); vf_write_named_md(k); vf_wm(m); return; }
        }
        if m < 0 { continue; }
        vf_visit_md_node(m, true);
    }
}

// Write(const NamedMDNode *): NMD->print(OS, MST)
fn vf_write_named_md(k: i64) {
    let nm = named_mds[k];
    vf_slots(-1);
    let mark = out.len;
    putc('!');
    put_md_ident(sbytes(nm.name));
    put(" = !{");
    for i in nm.nops {
        if i > 0 { put(", "); }
        put_md_operand(md_ops[nm.ops + i], false);
    }
    put("}\n\n");
    errbuf.append(out[mark..]);
    out.resize(mark);
    slots_reset_all();
}

fn vf_md_mark(m: i32) -> bool { vf_mark(vf_md_seen, m, vf_run) }

// visitMDNode (breadth-first worklist). allow_locs: AreDebugLocsAllowed::Yes
fn vf_visit_md_node(base: i32, allow_locs: bool) {
    if base < 0 || !md_is_node(base) { return; }
    if !vf_md_mark(base) { return; }
    var work: i32[>..<] = [];
    work.push(base);
    var h: i64 = 0;
    while h < work.len {
        let cur = work[h];
        h++;
        if mds[cur].kind == MK_DI { vf_visit_di_node(cur); }
        else if mds[cur].kind == MK_DIEXPR { vf_visit_di_expression(cur); }
        var opsv: i32[>..<] = [];
        vf_node_operands(cur, opsv);
        for o in opsv {
            if o < 0 { continue; }
            if vf_is_lam(o) { vf_fail("Invalid operand for global metadata!"); vf_wm(cur); vf_wm(o); return; }
            if vf_is_diloc(o) && !allow_locs { vf_fail_di("DILocation not allowed within this metadata node"); vf_wm(cur); vf_wm(o); return; }
            if md_is_node(o) {
                if vf_md_mark(o) { work.push(o); }
                continue;
            }
            if vf_is_vam(o) { vf_visit_value_as_md(o, -1); continue; }
        }
        // llvm.loop.estimated_trip_count
        if mds[cur].kind == MK_TUPLE && vf_nops(cur) > 0 && vf_op_is_str(cur, 0, "llvm.loop.estimated_trip_count") {
            if vf_nops(cur) != 2 { vf_fail("Expected two operands"); vf_wm(cur); return; }
            let c = md_op(cur, 1);
            if !(vf_is_cam(c) && ty_is_int(vals[mds[c].extra].ty) && ty_bits(vals[mds[c].extra].ty) <= 32) {
                vf_fail("Expected second operand to be an integer constant of type i32 or smaller"); vf_wm(cur); return;
            }
        }
    }
}

// MDNode::operands(): tuples in order, DI nodes in MDNode operand order (integers held as metadata are not
// operands unless they are ConstantAsMetadata fields)
fn vf_node_operands(m: i32, out_: i32[>..<]&) {
    let k = mds[m].kind;
    if k == MK_TUPLE { for i in mds[m].nops { out_.push(md_op(m, i)); } return; }
    if k == MK_DI { di_operands(m, out_); return; }
}

fn vf_visit_value_as_md(m: i32, f: i32) {
    let v = mds[m].extra;
    if v < 0 { vf_fail("Expected valid value"); vf_wm(m); return; }
    if ty_kind(vals[v].ty) == TK_METADATA { vf_fail("Unexpected metadata round-trip through values"); vf_wm(m); vf_wv(v); return; }
    if is_constant(v) { return; }
    if f < 0 { vf_fail("function-local metadata used outside a function"); vf_wm(m); return; }
    var af: i32 = -1;
    let k = vals[v].kind;
    if k == VK_INST { af = inst_func(v); }
    else if k == VK_BLOCK { af = block_func(v); }
    else if k == VK_ARG { af = args_parent[vals[v].sub]; }
    if af != f { vf_fail("function-local metadata used in wrong function"); vf_wm(m); return; }
}

// visitMetadataAsValue
fn vf_visit_md_as_value(m: i32, f: i32) {
    if md_is_node(m) { vf_visit_md_node(m, false); return; }
    if !vf_md_mark(m) { return; }
    if vf_is_vam(m) { vf_visit_value_as_md(m, f); }
    if mds[m].kind == MK_DIARGLIST { for i in mds[m].nops { vf_visit_value_as_md(md_op(m, i), f); } }
}

// ---------------------------------------------------------------------------------------------
// Debug-info nodes

let DW_TAG_array_type = 0x01;
let DW_TAG_class_type = 0x02;
let DW_TAG_enumeration_type = 0x04;
let DW_TAG_imported_declaration = 0x08;
let DW_TAG_member = 0x0d;
let DW_TAG_pointer_type = 0x0f;
let DW_TAG_reference_type = 0x10;
let DW_TAG_string_type = 0x12;
let DW_TAG_structure_type = 0x13;
let DW_TAG_typedef = 0x16;
let DW_TAG_union_type = 0x17;
let DW_TAG_variant = 0x19;
let DW_TAG_inheritance = 0x1c;
let DW_TAG_ptr_to_member_type = 0x1f;
let DW_TAG_set_type = 0x20;
let DW_TAG_subrange_type = 0x21;
let DW_TAG_base_type = 0x24;
let DW_TAG_const_type = 0x26;
let DW_TAG_friend = 0x2a;
let DW_TAG_namelist = 0x2b;
let DW_TAG_template_value_parameter = 0x30;
let DW_TAG_variant_part = 0x33;
let DW_TAG_variable = 0x34;
let DW_TAG_volatile_type = 0x35;
let DW_TAG_restrict_type = 0x37;
let DW_TAG_imported_module = 0x3a;
let DW_TAG_unspecified_type = 0x3b;
let DW_TAG_rvalue_reference_type = 0x42;
let DW_TAG_template_alias = 0x43;
let DW_TAG_atomic_type = 0x47;
let DW_TAG_immutable_type = 0x4b;
let DW_TAG_GNU_template_template_param = 0x4106;
let DW_TAG_GNU_template_parameter_pack = 0x4107;
let DW_TAG_LLVM_ptrauth_type = 0x4300;

let DIF_ARTIFICIAL: i64 = 64;
let DIF_VECTOR: i64 = 2048;
let DIF_STATIC_MEMBER: i64 = 4096;
let DIF_LVALUE_REF: i64 = 8192;
let DIF_RVALUE_REF: i64 = 16384;
let DIF_PASS_BY_VALUE: i64 = 4194304;
let DIF_PASS_BY_REF: i64 = 8388608;
let DIF_BIG_ENDIAN: i64 = 134217728;
let DIF_LITTLE_ENDIAN: i64 = 268435456;
let DIF_ALL_CALLS_DESCRIBED: i64 = 536870912;

fn vf_is_di_type(m: i32) -> bool {
    if m < 0 || mds[m].kind != MK_DI { return false; }
    let k = di_kind(m);
    return k == DIK_BASICTYPE || k == DIK_FIXEDPOINTTYPE || k == DIK_STRINGTYPE || k == DIK_DERIVEDTYPE ||
        k == DIK_COMPOSITETYPE || k == DIK_SUBROUTINETYPE || k == DIK_SUBRANGETYPE;
}
fn vf_is_type(m: i32) -> bool { m < 0 || vf_is_di_type(m) }
fn vf_is_di_scope(m: i32) -> bool {
    if m < 0 || mds[m].kind != MK_DI { return false; }
    let k = di_kind(m);
    return vf_is_di_type(m) || k == DIK_FILE || k == DIK_COMPILEUNIT || k == DIK_SUBPROGRAM || k == DIK_LEXICALBLOCK ||
        k == DIK_LEXICALBLOCKFILE || k == DIK_NAMESPACE || k == DIK_COMMONBLOCK || k == DIK_MODULE;
}
fn vf_is_scope(m: i32) -> bool { m < 0 || vf_is_di_scope(m) }
fn vf_is_dinode(m: i32) -> bool { m < 0 || (mds[m].kind == MK_DI && di_kind(m) != DIK_LOCATION && di_kind(m) != DIK_ASSIGNID) }
fn vf_is_variable(m: i32) -> bool { vf_is_di(m, DIK_LOCALVARIABLE) || vf_is_di(m, DIK_GLOBALVARIABLE) }
fn vf_is_expr(m: i32) -> bool { m >= 0 && mds[m].kind == MK_DIEXPR }
fn vf_is_cam_or_int(m: i32) -> bool { m >= 0 && (vf_is_cam(m) || mds[m].kind == MK_INTLIT) }
fn vf_ref_flags_conflict(f: i64) -> bool {
    return ((f & DIF_LVALUE_REF) != 0 && (f & DIF_RVALUE_REF) != 0) || ((f & DIF_PASS_BY_VALUE) != 0 && (f & DIF_PASS_BY_REF) != 0);
}
fn vf_tag(m: i32) -> i64 { vf_int(m, "tag") }
fn vf_sp_is_definition(m: i32) -> bool { (vf_int(m, "spFlags") & 8) != 0 }

fn vf_wmint(i: i64) { errs_int(i); errs("\n"); }

fn vf_visit_di_node(n: i32) {
    let k = di_kind(n);
    if k == DIK_LOCATION { vf_visit_di_location(n); }
    else if k == DIK_GENERIC { if vf_tag(n) == 0 { vf_fail_di("invalid tag"); vf_wm(n); } }
    else if k == DIK_SUBRANGETYPE { vf_visit_di_subrange_type(n); }
    else if k == DIK_SUBRANGE { vf_visit_di_subrange(n); }
    else if k == DIK_GENERICSUBRANGE { vf_visit_di_generic_subrange(n); }
    else if k == DIK_ENUMERATOR { }
    else if k == DIK_BASICTYPE { vf_visit_di_basic_type(n); }
    else if k == DIK_FIXEDPOINTTYPE { vf_visit_di_fixed_point_type(n); }
    else if k == DIK_STRINGTYPE {
        let _ = vf_visit_di_type(n);
        if vf_tag(n) != DW_TAG_string_type { vf_fail_di("invalid tag"); vf_wm(n); return; }
    }
    else if k == DIK_DERIVEDTYPE { vf_visit_di_derived_type(n); }
    else if k == DIK_COMPOSITETYPE { vf_visit_di_composite_type(n); }
    else if k == DIK_SUBROUTINETYPE { vf_visit_di_subroutine_type(n); }
    else if k == DIK_FILE { vf_visit_di_file(n); }
    else if k == DIK_COMPILEUNIT { vf_visit_di_compile_unit(n); }
    else if k == DIK_SUBPROGRAM { vf_visit_di_subprogram(n); }
    else if k == DIK_LEXICALBLOCK {
        let _ = vf_visit_di_lexical_block_base(n);
        if vf_int(n, "line") == 0 && vf_int(n, "column") != 0 { vf_fail_di("cannot have column info without line info"); vf_wm(n); return; }
    }
    else if k == DIK_LEXICALBLOCKFILE { vf_visit_di_lexical_block_base(n); }
    else if k == DIK_COMMONBLOCK {
        let s = vf_slot(n, "scope");
        if s >= 0 && !vf_is_di_scope(s) { vf_fail_di("invalid scope ref"); vf_wm(n); vf_wm(s); return; }
        let d = vf_slot(n, "declaration");
        if d >= 0 && !vf_is_di(d, DIK_GLOBALVARIABLE) { vf_fail_di("invalid declaration"); vf_wm(n); vf_wm(d); return; }
    }
    else if k == DIK_NAMESPACE {
        let s = vf_slot(n, "scope");
        if s >= 0 && !vf_is_di_scope(s) { vf_fail_di("invalid scope ref"); vf_wm(n); vf_wm(s); return; }
    }
    else if k == DIK_MACRO {
        let t = vf_int(n, "type");
        if !(t == 1 || t == 2) { vf_fail_di("invalid macinfo type"); vf_wm(n); return; }
        if vf_str(n, "name").len == 0 { vf_fail_di("anonymous macro"); vf_wm(n); return; }
    }
    else if k == DIK_MACROFILE {
        if vf_int(n, "type") != 3 { vf_fail_di("invalid macinfo type"); vf_wm(n); return; }
        let f = vf_slot(n, "file");
        if f >= 0 && !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return; }
        let a = vf_slot(n, "nodes");
        if a >= 0 {
            if !vf_is_tuple(a) { vf_fail_di("invalid macro list"); vf_wm(n); vf_wm(a); return; }
            for i in vf_nops(a) {
                let o = md_op(a, i);
                if !(vf_is_di(o, DIK_MACRO) || vf_is_di(o, DIK_MACROFILE)) { vf_fail_di("invalid macro ref"); vf_wm(n); vf_wm(o); return; }
            }
        }
    }
    else if k == DIK_MODULE {
        if vf_str(n, "name").len == 0 { vf_fail_di("anonymous module"); vf_wm(n); return; }
    }
    else if k == DIK_TEMPLATETYPEPARAM {
        let t = vf_slot(n, "type");
        if !vf_is_type(t) { vf_fail_di("invalid type ref"); vf_wm(n); vf_wm(t); return; }
    }
    else if k == DIK_TEMPLATEVALUEPARAM {
        let t = vf_slot(n, "type");
        if !vf_is_type(t) { vf_fail_di("invalid type ref"); vf_wm(n); vf_wm(t); return; }
        let tg = vf_tag(n);
        if !(tg == DW_TAG_template_value_parameter || tg == DW_TAG_GNU_template_template_param || tg == DW_TAG_GNU_template_parameter_pack) {
            vf_fail_di("invalid tag"); vf_wm(n); return;
        }
    }
    else if k == DIK_GLOBALVARIABLE { vf_visit_di_global_variable(n); }
    else if k == DIK_LOCALVARIABLE { vf_visit_di_local_variable(n); }
    else if k == DIK_ASSIGNID {
        if mds[n].nops != 0 { vf_fail_di("DIAssignID has no arguments"); vf_wm(n); return; }
        if mds[n].distinct == 0 { vf_fail_di("DIAssignID must be distinct"); vf_wm(n); return; }
    }
    else if k == DIK_LABEL {
        let s = vf_slot(n, "scope");
        if s >= 0 && !vf_is_di_scope(s) { vf_fail_di("invalid scope"); vf_wm(n); vf_wm(s); return; }
        let f = vf_slot(n, "file");
        if f >= 0 && !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return; }
        if !(s >= 0 && vf_is_local_scope(s)) { vf_fail_di("label requires a valid scope"); vf_wm(n); vf_wm(s); return; }
    }
    else if k == DIK_GLOBALVAREXPR { vf_visit_di_gve(n); }
    else if k == DIK_OBJCPROPERTY {
        let t = vf_slot(n, "type");
        if t >= 0 && !vf_is_type(t) { vf_fail_di("invalid type ref"); vf_wm(n); vf_wm(t); return; }
        let f = vf_slot(n, "file");
        if f >= 0 && !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return; }
    }
    else if k == DIK_IMPORTEDENTITY {
        let tg = vf_tag(n);
        if !(tg == DW_TAG_imported_module || tg == DW_TAG_imported_declaration) { vf_fail_di("invalid tag"); vf_wm(n); return; }
        let s = vf_slot(n, "scope");
        if s >= 0 && !vf_is_di_scope(s) { vf_fail_di("invalid scope for imported entity"); vf_wm(n); vf_wm(s); return; }
        let e = vf_slot(n, "entity");
        if !vf_is_dinode(e) { vf_fail_di("invalid imported entity"); vf_wm(n); vf_wm(e); return; }
    }
}

fn vf_visit_di_location(n: i32) {
    let s = vf_slot(n, "scope");
    if !(s >= 0 && vf_is_local_scope(s)) { vf_fail_di("location requires a valid scope"); vf_wm(n); vf_wm(s); return; }
    let ia = vf_slot(n, "inlinedAt");
    if ia >= 0 && !vf_is_diloc(ia) { vf_fail_di("inlined-at should be a location"); vf_wm(n); vf_wm(ia); return; }
    if vf_is_di(s, DIK_SUBPROGRAM) && !vf_sp_is_definition(s) { vf_fail_di("scope points into the type hierarchy"); vf_wm(n); return; }
}

// visitDIScope
fn vf_visit_di_scope(n: i32) -> bool {
    let f = vf_slot(n, "file");
    if f >= 0 && !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return false; }
    return true;
}

// visitDIType. Returns false when a check failed.
fn vf_visit_di_type(n: i32) -> bool {
    let s = vf_slot(n, "scope");
    if !vf_is_scope(s) { vf_fail_di("invalid scope"); vf_wm(n); vf_wm(s); return false; }
    let _ = vf_visit_di_scope(n);
    let line = vf_int(n, "line");
    if !(vf_slot(n, "file") >= 0 || line == 0) { vf_fail_di("line specified with no file"); vf_wm(n); vf_wmint(line); return false; }
    return true;
}

fn vf_bound_ok(b: i32, allow_derived: bool) -> bool {
    return b < 0 || vf_is_cam_or_int(b) || vf_is_variable(b) || vf_is_expr(b) || (allow_derived && vf_is_di(b, DIK_DERIVEDTYPE));
}

fn vf_visit_di_subrange_type(n: i32) {
    let _ = vf_visit_di_type(n);
    let bt = vf_slot(n, "baseType");
    if !(bt < 0 || vf_is_type(bt)) { vf_fail_di("BaseType must be a type"); return; }
    if !vf_bound_ok(vf_slot(n, "lowerBound"), true) { vf_fail_di("LowerBound must be signed constant or DIVariable or DIExpression or DIDerivedType"); vf_wm(n); return; }
    if !vf_bound_ok(vf_slot(n, "upperBound"), true) { vf_fail_di("UpperBound must be signed constant or DIVariable or DIExpression or DIDerivedType"); vf_wm(n); return; }
    if !vf_bound_ok(vf_slot(n, "stride"), false) { vf_fail_di("Stride must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    if !vf_bound_ok(vf_slot(n, "bias"), false) { vf_fail_di("Bias must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    let sz = vf_slot(n, "size");
    if !(sz < 0 || vf_is_cam_or_int(sz)) { vf_fail_di("SizeInBits must be a constant"); return; }
}

fn vf_visit_di_subrange(n: i32) {
    let cnt = vf_slot(n, "count");
    let ub = vf_slot(n, "upperBound");
    if cnt >= 0 && ub >= 0 { vf_fail_di("Subrange can have any one of count or upperBound"); vf_wm(n); return; }
    if !vf_bound_ok(cnt, false) { vf_fail_di("Count must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    if cnt >= 0 && vf_is_cam(cnt) && vals[mds[cnt].extra].kind == VK_CINT && cint_sext(mds[cnt].extra) < -1 { vf_fail_di("invalid subrange count"); vf_wm(n); return; }
    if !vf_bound_ok(vf_slot(n, "lowerBound"), false) { vf_fail_di("LowerBound must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    if !vf_bound_ok(ub, false) { vf_fail_di("UpperBound must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    if !vf_bound_ok(vf_slot(n, "stride"), false) { vf_fail_di("Stride must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
}

fn vf_gbound_ok(b: i32) -> bool { b < 0 || vf_is_variable(b) || vf_is_expr(b) }

fn vf_visit_di_generic_subrange(n: i32) {
    let cnt = vf_slot(n, "count");
    let ub = vf_slot(n, "upperBound");
    if cnt >= 0 && ub >= 0 { vf_fail_di("GenericSubrange can have any one of count or upperBound"); vf_wm(n); return; }
    if !vf_gbound_ok(cnt) { vf_fail_di("Count must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    let lb = vf_slot(n, "lowerBound");
    if lb < 0 { vf_fail_di("GenericSubrange must contain lowerBound"); vf_wm(n); return; }
    if !vf_gbound_ok(lb) { vf_fail_di("LowerBound must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    if !vf_gbound_ok(ub) { vf_fail_di("UpperBound must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
    let st = vf_slot(n, "stride");
    if st < 0 { vf_fail_di("GenericSubrange must contain stride"); vf_wm(n); return; }
    if !vf_gbound_ok(st) { vf_fail_di("Stride must be signed constant or DIVariable or DIExpression"); vf_wm(n); return; }
}

fn vf_visit_di_basic_type(n: i32) -> bool {
    let _ = vf_visit_di_type(n);
    let tg = vf_tag(n);
    if !(tg == DW_TAG_base_type || tg == DW_TAG_unspecified_type || tg == DW_TAG_string_type) { vf_fail_di("invalid tag"); vf_wm(n); return false; }
    let sz = vf_slot(n, "size");
    if !(sz < 0 || vf_is_cam_or_int(sz)) { vf_fail_di("SizeInBits must be a constant"); return false; }
    return true;
}

fn vf_visit_di_fixed_point_type(n: i32) {
    let _ = vf_visit_di_basic_type(n);
    if vf_tag(n) != DW_TAG_base_type { vf_fail_di("invalid tag"); vf_wm(n); return; }
    let enc = vf_int(n, "encoding");
    // DW_ATE_signed_fixed 0x0d, DW_ATE_unsigned_fixed 0x0e
    if !(enc == 0x0d || enc == 0x0e) { vf_fail_di("invalid encoding"); vf_wm(n); return; }
    let kind = vf_int(n, "kind");
    if !(kind == 0 || kind == 1 || kind == 2) { vf_fail_di("invalid kind"); vf_wm(n); return; }
    if kind == 2 && vf_int(n, "factor") != 0 { vf_fail_di("factor should be 0 for rationals"); vf_wm(n); return; }
    if kind != 2 && (vf_has(n, "numerator") || vf_has(n, "denominator")) {
        if vf_int(n, "numerator") != 0 || vf_int(n, "denominator") != 0 { vf_fail_di("numerator and denominator should be 0 for non-rationals"); vf_wm(n); return; }
    }
}

fn vf_visit_di_derived_type(n: i32) {
    let _ = vf_visit_di_type(n);
    let tg = vf_tag(n);
    let fl = vf_int(n, "flags");
    let ok = tg == DW_TAG_typedef || tg == DW_TAG_pointer_type || tg == DW_TAG_ptr_to_member_type || tg == DW_TAG_reference_type ||
        tg == DW_TAG_rvalue_reference_type || tg == DW_TAG_const_type || tg == DW_TAG_immutable_type || tg == DW_TAG_volatile_type ||
        tg == DW_TAG_restrict_type || tg == DW_TAG_atomic_type || tg == DW_TAG_LLVM_ptrauth_type || tg == DW_TAG_member ||
        (tg == DW_TAG_variable && (fl & DIF_STATIC_MEMBER) != 0) || tg == DW_TAG_inheritance || tg == DW_TAG_friend ||
        tg == DW_TAG_set_type || tg == DW_TAG_template_alias;
    if !ok { vf_fail_di("invalid tag"); vf_wm(n); return; }
    let ed = vf_slot(n, "extraData");
    if tg == DW_TAG_ptr_to_member_type {
        if !vf_is_type(ed) { vf_fail_di("invalid pointer to member type"); vf_wm(n); vf_wm(ed); return; }
    } else if tg == DW_TAG_template_alias {
        if !(ed < 0 || vf_is_tuple(ed)) { vf_fail_di("invalid template parameters"); vf_wm(n); vf_wm(ed); return; }
    } else if tg == DW_TAG_inheritance || tg == DW_TAG_member || tg == DW_TAG_variable {
        var valid = ed < 0 || vf_is_cam(ed) || vf_is_string(ed) || vf_is_di(ed, DIK_OBJCPROPERTY);
        if !valid && vf_is_tuple(ed) { valid = vf_nops(ed) == 1 && vf_is_cam(md_op(ed, 0)); }
        if !valid { vf_fail_di("extraData must be ConstantAsMetadata, MDString, DIObjCProperty, or MDTuple with single ConstantAsMetadata operand"); vf_wm(n); vf_wm(ed); return; }
    }
    let bt = vf_slot(n, "baseType");
    if tg == DW_TAG_set_type && bt >= 0 {
        var ok2 = false;
        if vf_is_di(bt, DIK_COMPOSITETYPE) { ok2 = vf_tag(bt) == DW_TAG_enumeration_type; }
        else if vf_is_di(bt, DIK_SUBRANGETYPE) { ok2 = true; }
        else if vf_is_di(bt, DIK_BASICTYPE) {
            let e = vf_int(bt, "encoding");
            // DW_ATE_unsigned 8, signed 5, unsigned_char 8? (0x08), signed_char 0x06, boolean 0x02
            ok2 = e == 0x08 || e == 0x05 || e == 0x06 || e == 0x02 || e == 0x07 && false;
            if e == 0x08 || e == 0x05 || e == 0x06 || e == 0x02 { ok2 = true; }
            if e == 0x07 { ok2 = true; }
        }
        if !ok2 { vf_fail_di("invalid set base type"); vf_wm(n); vf_wm(bt); return; }
    }
    if !vf_is_type(bt) { vf_fail_di("invalid base type"); vf_wm(n); vf_wm(bt); return; }
    if vf_has(n, "dwarfAddressSpace") {
        if !(tg == DW_TAG_pointer_type || tg == DW_TAG_reference_type || tg == DW_TAG_rvalue_reference_type) {
            vf_fail_di("DWARF address space only applies to pointer or reference types"); vf_wm(n); return;
        }
    }
    let sz = vf_slot(n, "size");
    if !(sz < 0 || vf_is_cam_or_int(sz) || vf_is_variable(sz) || vf_is_expr(sz)) { vf_fail_di("SizeInBits must be a constant or DIVariable or DIExpression"); return; }
}

fn vf_visit_template_params(n: i32, p: i32) -> bool {
    if !vf_is_tuple(p) { vf_fail_di("invalid template params"); vf_wm(n); vf_wm(p); return false; }
    for i in vf_nops(p) {
        let o = md_op(p, i);
        if !(vf_is_di(o, DIK_TEMPLATETYPEPARAM) || vf_is_di(o, DIK_TEMPLATEVALUEPARAM)) { vf_fail_di("invalid template parameter"); vf_wm(n); vf_wm(p); vf_wm(o); return false; }
    }
    return true;
}

fn vf_visit_di_composite_type(n: i32) {
    let _ = vf_visit_di_type(n);
    let tg = vf_tag(n);
    if !(tg == DW_TAG_array_type || tg == DW_TAG_structure_type || tg == DW_TAG_union_type || tg == DW_TAG_enumeration_type ||
         tg == DW_TAG_class_type || tg == DW_TAG_variant_part || tg == DW_TAG_variant || tg == DW_TAG_namelist) {
        vf_fail_di("invalid tag"); vf_wm(n); return;
    }
    let bt = vf_slot(n, "baseType");
    if !vf_is_type(bt) { vf_fail_di("invalid base type"); vf_wm(n); vf_wm(bt); return; }
    let el = vf_slot(n, "elements");
    if !(el < 0 || vf_is_tuple(el)) { vf_fail_di("invalid composite elements"); vf_wm(n); vf_wm(el); return; }
    let vh = vf_slot(n, "vtableHolder");
    if !vf_is_type(vh) { vf_fail_di("invalid vtable holder"); vf_wm(n); vf_wm(vh); return; }
    let fl = vf_int(n, "flags");
    if vf_ref_flags_conflict(fl) { vf_fail_di("invalid reference flags"); vf_wm(n); return; }
    if (fl & 16) != 0 { vf_fail_di("DIBlockByRefStruct on DICompositeType is no longer supported"); vf_wm(n); return; }
    if el >= 0 && vf_is_tuple(el) {
        for i in vf_nops(el) { if md_op(el, i) < 0 { vf_fail_di("DISubprogram contains null entry in `elements` field"); vf_wm(n); return; } }
    }
    if (fl & DIF_VECTOR) != 0 {
        var ok = el >= 0 && vf_is_tuple(el) && vf_nops(el) == 1;
        if ok {
            let e = md_op(el, 0);
            ok = vf_is_di(e, DIK_SUBRANGE) || vf_is_di(e, DIK_SUBRANGETYPE) || (e >= 0 && mds[e].kind == MK_DI && di_field_index(di_kind(e), "tag") >= 0 && vf_tag(e) == DW_TAG_subrange_type);
        }
        if !ok { vf_fail_di("invalid vector, expected one element of type subrange"); vf_wm(n); return; }
    }
    let tp = vf_slot(n, "templateParams");
    if tp >= 0 { let _ = vf_visit_template_params(n, tp); }
    let d = vf_slot(n, "discriminator");
    if d >= 0 && !(vf_is_di(d, DIK_DERIVEDTYPE) && tg == DW_TAG_variant_part) { vf_fail_di("discriminator can only appear on variant part"); return; }
    if vf_slot(n, "dataLocation") >= 0 && tg != DW_TAG_array_type { vf_fail_di("dataLocation can only appear in array type"); return; }
    if vf_slot(n, "associated") >= 0 && tg != DW_TAG_array_type { vf_fail_di("associated can only appear in array type"); return; }
    if vf_slot(n, "allocated") >= 0 && tg != DW_TAG_array_type { vf_fail_di("allocated can only appear in array type"); return; }
    if vf_slot(n, "rank") >= 0 && tg != DW_TAG_array_type { vf_fail_di("rank can only appear in array type"); return; }
    if tg == DW_TAG_array_type && bt < 0 { vf_fail_di("array types must have a base type"); vf_wm(n); return; }
    let sz = vf_slot(n, "size");
    if !(sz < 0 || vf_is_cam_or_int(sz) || vf_is_variable(sz) || vf_is_expr(sz)) { vf_fail_di("SizeInBits must be a constant or DIVariable or DIExpression"); return; }
}

fn vf_visit_di_subroutine_type(n: i32) {
    let _ = vf_visit_di_type(n);
    let ts = vf_slot(n, "types");
    if ts >= 0 {
        if !vf_is_tuple(ts) { vf_fail_di("invalid composite elements"); vf_wm(n); vf_wm(ts); return; }
        for i in vf_nops(ts) {
            let t = md_op(ts, i);
            if !vf_is_type(t) { vf_fail_di("invalid subroutine type ref"); vf_wm(n); vf_wm(ts); vf_wm(t); return; }
        }
    }
    if vf_ref_flags_conflict(vf_int(n, "flags")) { vf_fail_di("invalid reference flags"); vf_wm(n); return; }
}

fn vf_is_hex(c: u8) -> bool { (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F') }

fn vf_visit_di_file(n: i32) {
    if !vf_has(n, "checksumkind") { return; }
    let ck = vf_int(n, "checksumkind");
    if ck > 3 { vf_fail_di("invalid checksum kind"); vf_wm(n); return; }
    let size: i64 = if ck == 1 { 32 } else if ck == 2 { 40 } else { 64 };
    let v = vf_str(n, "checksum");
    if v.len != size { vf_fail_di("invalid checksum length"); vf_wm(n); return; }
    for c in v { if !vf_is_hex(c) { vf_fail_di("invalid checksum"); vf_wm(n); return; } }
}

fn vf_visit_di_compile_unit(n: i32) {
    if mds[n].distinct == 0 { vf_fail_di("compile units must be distinct"); vf_wm(n); return; }
    let f = vf_slot(n, "file");
    if !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return; }
    if vf_str(f, "filename").len == 0 { vf_fail_di("invalid filename"); vf_wm(n); vf_wm(f); return; }
    if vf_int(n, "emissionKind") > 3 { vf_fail_di("invalid emission kind"); vf_wm(n); return; }
    let en = vf_slot(n, "enums");
    if en >= 0 {
        if !vf_is_tuple(en) { vf_fail_di("invalid enum list"); vf_wm(n); vf_wm(en); return; }
        for i in vf_nops(en) {
            let o = md_op(en, i);
            if !(vf_is_di(o, DIK_COMPOSITETYPE) && vf_tag(o) == DW_TAG_enumeration_type) { vf_fail_di("invalid enum type"); vf_wm(n); vf_wm(en); vf_wm(o); return; }
            let s = vf_slot(o, "scope");
            if s >= 0 && vf_is_local_scope(s) { vf_fail_di("function-local enum in a DICompileUnit's enum list"); vf_wm(n); vf_wm(en); vf_wm(o); return; }
        }
    }
    let rt = vf_slot(n, "retainedTypes");
    if rt >= 0 {
        if !vf_is_tuple(rt) { vf_fail_di("invalid retained type list"); vf_wm(n); vf_wm(rt); return; }
        for i in vf_nops(rt) {
            let o = md_op(rt, i);
            if !(o >= 0 && (vf_is_di_type(o) || (vf_is_di(o, DIK_SUBPROGRAM) && !vf_sp_is_definition(o)))) { vf_fail_di("invalid retained type"); vf_wm(n); vf_wm(o); return; }
        }
    }
    let gl = vf_slot(n, "globals");
    if gl >= 0 {
        if !vf_is_tuple(gl) { vf_fail_di("invalid global variable list"); vf_wm(n); vf_wm(gl); return; }
        for i in vf_nops(gl) {
            let o = md_op(gl, i);
            if !vf_is_di(o, DIK_GLOBALVAREXPR) { vf_fail_di("invalid global variable ref"); vf_wm(n); vf_wm(o); return; }
            let gvar = vf_slot(o, "var");
            if gvar >= 0 && mds[gvar].kind == MK_DI && di_field_index(di_kind(gvar), "scope") >= 0 {
                let s = vf_slot(gvar, "scope");
                if s >= 0 && vf_is_local_scope(s) { vf_fail_di("function-local variables are not allowed in a DICompileUnit's global variables list"); vf_wm(n); vf_wm(o); return; }
            }
        }
    }
    let im = vf_slot(n, "imports");
    if im >= 0 {
        if !vf_is_tuple(im) { vf_fail_di("invalid imported entity list"); vf_wm(n); vf_wm(im); return; }
        for i in vf_nops(im) {
            let o = md_op(im, i);
            if !vf_is_di(o, DIK_IMPORTEDENTITY) { vf_fail_di("invalid imported entity ref"); vf_wm(n); vf_wm(o); return; }
            let s = vf_slot(o, "scope");
            if s >= 0 && vf_is_local_scope(s) { vf_fail_di("function-local imports are not allowed in a DICompileUnit's imported entities list"); vf_wm(n); vf_wm(o); return; }
        }
    }
    let mc = vf_slot(n, "macros");
    if mc >= 0 {
        if !vf_is_tuple(mc) { vf_fail_di("invalid macro list"); vf_wm(n); vf_wm(mc); return; }
        for i in vf_nops(mc) {
            let o = md_op(mc, i);
            if !(vf_is_di(o, DIK_MACRO) || vf_is_di(o, DIK_MACROFILE)) { vf_fail_di("invalid macro ref"); vf_wm(n); vf_wm(o); return; }
        }
    }
    for c in vf_cu_visited { if c == n { return; } }
    vf_cu_visited.push(n);
}

// DISubprogram::getRawRetainedNodeScope
fn vf_retained_node_scope(m: i32) -> i32 {
    let k = di_kind(m);
    if k == DIK_LOCALVARIABLE || k == DIK_LABEL || k == DIK_IMPORTEDENTITY { return vf_slot(m, "scope"); }
    if k == DIK_GLOBALVAREXPR {
        let v = vf_slot(m, "var");
        if v >= 0 && mds[v].kind == MK_DI && di_field_index(di_kind(v), "scope") >= 0 { return vf_slot(v, "scope"); }
        return -1;
    }
    if vf_is_di_type(m) { return vf_slot(m, "scope"); }
    return -1;
}

fn vf_visit_di_subprogram(n: i32) {
    let s = vf_slot(n, "scope");
    if !vf_is_scope(s) { vf_fail_di("invalid scope"); vf_wm(n); vf_wm(s); return; }
    let f = vf_slot(n, "file");
    if f >= 0 {
        if !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return; }
    } else {
        let line = vf_int(n, "line");
        if line != 0 { vf_fail_di("line specified with no file"); vf_wm(n); vf_wmint(line); return; }
    }
    let t = vf_slot(n, "type");
    if t < 0 { vf_fail_di("DISubprogram requires a non-null type"); vf_wm(n); return; }
    if !vf_is_di(t, DIK_SUBROUTINETYPE) { vf_fail_di("invalid subroutine type"); vf_wm(n); vf_wm(t); return; }
    let ct = vf_slot(n, "containingType");
    if !vf_is_type(ct) { vf_fail_di("invalid containing type"); vf_wm(n); vf_wm(ct); return; }
    let tp = vf_slot(n, "templateParams");
    if tp >= 0 { let _ = vf_visit_template_params(n, tp); }
    let d = vf_slot(n, "declaration");
    if d >= 0 && !(vf_is_di(d, DIK_SUBPROGRAM) && !vf_sp_is_definition(d)) { vf_fail_di("invalid subprogram declaration"); vf_wm(n); vf_wm(d); return; }
    let rn = vf_slot(n, "retainedNodes");
    if rn >= 0 {
        if !vf_is_tuple(rn) { vf_fail_di("invalid retained nodes list"); vf_wm(n); vf_wm(rn); return; }
        var args: i32[>..<] = [];   // (arg number, variable)
        for i in vf_nops(rn) {
            let o = md_op(rn, i);
            if o < 0 { vf_fail_di("nullptr in retained nodes"); vf_wm(n); vf_wm(rn); return; }
            let ok = mds[o].kind == MK_DI && (di_kind(o) == DIK_LOCALVARIABLE || di_kind(o) == DIK_LABEL || di_kind(o) == DIK_IMPORTEDENTITY ||
                vf_is_di_type(o) || di_kind(o) == DIK_GLOBALVAREXPR);
            if !ok { vf_fail_di("invalid retained nodes, expected DILocalVariable, DILabel, DIImportedEntity, DIType or DIGlobalVariableExpression"); vf_wm(n); vf_wm(rn); vf_wm(o); return; }
            let rs = vf_retained_node_scope(o);
            if !(rs >= 0 && vf_is_local_scope(rs)) { vf_fail_di("invalid retained nodes, retained node is not local"); vf_wm(n); vf_wm(rn); vf_wm(o); return; }
            let rsp = vf_scope_subprogram(rs);
            if rsp != n {
                let unit = if rsp >= 0 { vf_slot(rsp, "unit") } else { -1 };
                vf_fail_di("invalid retained nodes, retained node does not belong to subprogram"); vf_wm(n); vf_wm(rn); vf_wm(o); vf_wm(rs); vf_wm(rsp); vf_wm(unit); return;
            }
            if di_kind(o) != DIK_LOCALVARIABLE { continue; }
            let an = vf_int(o, "arg");
            if an != 0 {
                var prev: i32 = -1;
                for j in args.len / 2 { if args[2 * j] as i64 == an { prev = args[2 * j + 1]; } }
                if prev < 0 { args.push(an as i32); args.push(o); }
                else if prev != o {
                    vf_fail_di("invalid retained nodes, more than one local variable with the same argument index"); vf_wm(n); vf_wm(vf_slot(n, "unit")); vf_wm(rn); vf_wm(o); vf_wm(prev); return;
                }
            }
        }
    }
    if vf_ref_flags_conflict(vf_int(n, "flags")) { vf_fail_di("invalid reference flags"); vf_wm(n); return; }
    let unit = vf_slot(n, "unit");
    if vf_sp_is_definition(n) {
        if mds[n].distinct == 0 { vf_fail_di("subprogram definitions must be distinct"); vf_wm(n); return; }
        if unit < 0 { vf_fail_di("subprogram definitions must have a compile unit"); vf_wm(n); return; }
        if !vf_is_di(unit, DIK_COMPILEUNIT) { vf_fail_di("invalid unit type"); vf_wm(n); vf_wm(unit); return; }
        let ct = vf_slot(n, "scope");
        if odr_uniquing_types && vf_is_di(ct, DIK_COMPOSITETYPE) && vf_str(ct, "identifier") != "" && vf_slot(n, "declaration") < 0 {
            vf_fail_di("definition subprograms cannot be nested within DICompositeType when enabling ODR"); vf_wm(n); return;
        }
    } else {
        if unit >= 0 { vf_fail_di("subprogram declarations must not have a compile unit"); vf_wm(n); return; }
        if d >= 0 { vf_fail_di("subprogram declaration must not have a declaration field"); return; }
    }
    let tt = vf_slot(n, "thrownTypes");
    if tt >= 0 {
        if !vf_is_tuple(tt) { vf_fail_di("invalid thrown types list"); vf_wm(n); vf_wm(tt); return; }
        for i in vf_nops(tt) {
            let o = md_op(tt, i);
            if !(o >= 0 && vf_is_di_type(o)) { vf_fail_di("invalid thrown type"); vf_wm(n); vf_wm(tt); vf_wm(o); return; }
        }
    }
    if (vf_int(n, "flags") & DIF_ALL_CALLS_DESCRIBED) != 0 && !vf_sp_is_definition(n) { vf_fail_di("DIFlagAllCallsDescribed must be attached to a definition"); return; }
}

fn vf_visit_di_lexical_block_base(n: i32) -> bool {
    let s = vf_slot(n, "scope");
    if !(s >= 0 && vf_is_local_scope(s)) { vf_fail_di("invalid local scope"); vf_wm(n); vf_wm(s); return false; }
    if vf_is_di(s, DIK_SUBPROGRAM) && !vf_sp_is_definition(s) { vf_fail_di("scope points into the type hierarchy"); vf_wm(n); return false; }
    return true;
}

fn vf_visit_di_variable(n: i32) -> bool {
    let s = vf_slot(n, "scope");
    if s >= 0 && !vf_is_di_scope(s) { vf_fail_di("invalid scope"); vf_wm(n); vf_wm(s); return false; }
    let f = vf_slot(n, "file");
    if f >= 0 && !vf_is_di(f, DIK_FILE) { vf_fail_di("invalid file"); vf_wm(n); vf_wm(f); return false; }
    return true;
}

fn vf_visit_di_global_variable(n: i32) {
    let _ = vf_visit_di_variable(n);
    let t = vf_slot(n, "type");
    if !vf_is_type(t) { vf_fail_di("invalid type ref"); vf_wm(n); vf_wm(t); return; }
    if vf_int(n, "isDefinition") != 0 && t < 0 { vf_fail_di("missing global variable type"); vf_wm(n); return; }
    let mem = vf_slot(n, "declaration");
    if mem >= 0 && !vf_is_di(mem, DIK_DERIVEDTYPE) { vf_fail_di("invalid static data member declaration"); vf_wm(n); vf_wm(mem); return; }
}

fn vf_visit_di_local_variable(n: i32) {
    let _ = vf_visit_di_variable(n);
    let t = vf_slot(n, "type");
    if !vf_is_type(t) { vf_fail_di("invalid type ref"); vf_wm(n); vf_wm(t); return; }
    let s = vf_slot(n, "scope");
    if !(s >= 0 && vf_is_local_scope(s)) { vf_fail_di("local variable requires a valid scope"); vf_wm(n); vf_wm(s); return; }
    if t >= 0 && vf_is_di(t, DIK_SUBROUTINETYPE) { vf_fail_di("invalid type"); vf_wm(n); vf_wm(t); return; }
}

fn vf_visit_di_expression(n: i32) {
    if !vf_diexpr_valid(n) { vf_fail_di("invalid expression"); vf_wm(n); return; }
}

fn vf_visit_di_gve(n: i32) {
    let v = vf_slot(n, "var");
    if v < 0 { vf_fail_di("missing variable"); return; }
    if vf_is_di(v, DIK_GLOBALVARIABLE) { vf_visit_di_global_variable(v); }
    let e = vf_slot(n, "expr");
    if vf_is_expr(e) {
        vf_visit_di_expression(e);
        let has, off, size = vf_diexpr_fragment(e);
        if has { vf_verify_fragment(v, off, size, n, -1); }
    }
}

// ---------------------------------------------------------------------------------------------
// DIExpression helpers (DebugInfoMetadata.cpp)

fn vf_de_n(e: i32) -> i64 { mds[e].nops as i64 }
fn vf_de_el(e: i32, k: i64) -> i64 { md_int_val(md_op(e, k)) }

fn vf_diexpr_valid(e: i32) -> bool {
    let n = vf_de_n(e);
    var i: i64 = 0;
    while i < n {
        let o = vf_de_el(e, i);
        let sz = diexpr_op_size(o);
        if i + sz > n { return false; }
        if (o >= 0x50 && o <= 0x6f) || (o >= 0x70 && o <= 0x8f) { return true; }
        if o == 0x1000 { return i + sz == n; }
        if o == 0x9f {
            if i + sz != n {
                if vf_de_el(e, i + sz) != 0x1000 { return false; }
            }
        } else if o == 0x16 {
            if n == 1 { return false; }
        } else if o == 0x1003 {
            var first: i64 = 0;
            if vf_de_el(e, 0) == 0x1005 && n > 1 && vf_de_el(e, 1) == 0 { first = diexpr_op_size(0x1005); }
            return i == first && i + 1 < n && vf_de_el(e, i + 1) == 1;
        } else {
            let okops: i64[] = [0x1004, 0x1001, 0x1005, 0x1002, 0x1006, 0x1007, 0x10, 0x23, 0x22, 0x1c, 0x1e, 0x1b, 0x1d, 0x21, 0x1a, 0x27,
                0x24, 0x25, 0x26, 0x06, 0x94, 0x18, 0x30, 0x20, 0x12, 0x90, 0x92, 0x97, 0x14, 0x17, 0x11, 0x29, 0x2e, 0x2b, 0x2a, 0x2d, 0x2c, 0x1f, 0x19];
            var ok = false;
            for x in okops { if x == o { ok = true; } }
            if !ok { return false; }
        }
        i += sz;
    }
    return true;
}

// getFragmentInfo: (has, offset, size) of a trailing DW_OP_LLVM_fragment
fn vf_diexpr_fragment(e: i32) -> bool, i64, i64 {
    let n = vf_de_n(e);
    var i: i64 = 0;
    while i < n {
        let o = vf_de_el(e, i);
        let sz = diexpr_op_size(o);
        if i + sz > n { return false, 0, 0; }
        if o == 0x1000 { return true, vf_de_el(e, i + 1), vf_de_el(e, i + 2); }
        i += sz;
    }
    return false, 0, 0;
}

// DIExpression::isEntryValue
fn vf_diexpr_is_entry_value(e: i32) -> bool {
    let n = vf_de_n(e);
    if n == 0 { return false; }
    if vf_de_el(e, 0) == 0x1003 { return true; }
    if n >= 3 && vf_de_el(e, 0) == 0x1005 && vf_de_el(e, 1) == 0 && vf_de_el(e, 2) == 0x1003 { return true; }
    return false;
}

// DIVariable::getSizeInBits (the type's size, following derived types without size)
fn vf_var_size_bits(v: i32) -> bool, i64 {
    var t = vf_slot(v, "type");
    var gcount = 0;
    while t >= 0 && gcount < 1000 {
        gcount++;
        if !vf_is_di_type(t) { return false, 0; }
        let sz = vf_slot(t, "size");
        if sz >= 0 {
            if mds[sz].kind == MK_INTLIT { let s = md_int_val(sz); if s != 0 { return true, s; } }
            else if vf_is_cam(sz) && vals[mds[sz].extra].kind == VK_CINT { let s = cint_sext(mds[sz].extra); if s != 0 { return true, s; } }
            else { return false, 0; }
        }
        if vf_is_di(t, DIK_DERIVEDTYPE) {
            let tg = vf_tag(t);
            if tg == DW_TAG_typedef || tg == DW_TAG_const_type || tg == DW_TAG_volatile_type || tg == DW_TAG_restrict_type ||
               tg == DW_TAG_atomic_type || tg == DW_TAG_immutable_type || tg == DW_TAG_member || tg == DW_TAG_template_alias {
                t = vf_slot(t, "baseType");
                continue;
            }
        }
        return false, 0;
    }
    return false, 0;
}

// verifyFragmentExpression(V, Fragment, Desc): desc is metadata (dm) or a debug record (dr)
fn vf_verify_fragment(v: i32, off: i64, size: i64, dm: i32, dr: i32) {
    let has, vs = vf_var_size_bits(v);
    if !has { return; }
    if size + off > vs { vf_fail_di("fragment is larger than or outside of variable"); vf_wdesc(dm, dr); vf_wm(v); return; }
    if size == vs { vf_fail_di("fragment covers entire variable"); vf_wdesc(dm, dr); vf_wm(v); return; }
}
fn vf_wdesc(dm: i32, dr: i32) { if dr >= 0 { vf_wdr(dr); } else { vf_wm(dm); } }

// Write(const DbgRecord *): DR->print(OS, MST, false)
fn vf_wdr(r: i32) {
    let iv = dbgrecs[r].owner;
    let fv = if iv >= 0 { inst_func(iv) } else { vf_cur_fn };
    vf_slots(fv);
    let mark = out.len;
    put_dbgrec(r);
    var end = out.len;
    while end > mark && out[end - 1] == '\n' { end--; }
    errbuf.append(out[mark..end]);
    out.resize(mark);
    errs("\n");
    slots_reset_all();
}

// ---------------------------------------------------------------------------------------------
// Debug records

fn vf_visit_dbg_records(iv: i32) {
    var r = inst_first_dbg(iv);
    if r >= 0 && iop(iv) == OP_PHI { vf_fail_di("PHI Node must not have any attached DbgRecords"); vf_wv(iv); return; }
    while r >= 0 {
        let x = dbgrecs[r];
        if vf_is_diloc(x.dl) { vf_visit_md_node(x.dl, true); }
        if x.kind as i64 == DR_LABEL { vf_visit_dbg_label(r); }
        else {
            vf_visit_dbg_var(r);
            vf_verify_fragment_dvr(r);
            vf_verify_not_entry_value(r);
        }
        r = dbgrecs[r].next;
    }
}

recursive fn vf_sp_of(scope: i32) -> i32 {
    if scope < 0 { return -1; }
    if vf_is_di(scope, DIK_SUBPROGRAM) { return scope; }
    if vf_is_di(scope, DIK_LEXICALBLOCK) || vf_is_di(scope, DIK_LEXICALBLOCKFILE) { return vf_sp_of(vf_slot(scope, "scope")); }
    return -1;
}

fn vf_visit_dbg_label(r: i32) {
    let x = dbgrecs[r];
    let bb = if x.owner >= 0 { inst_parent(x.owner) } else { -1 };
    let f = vf_cur_fn;
    if !vf_is_di(x.dvar, DIK_LABEL) { vf_fail_di("invalid #dbg_label intrinsic variable"); vf_wdr(r); vf_wm(x.dvar); return; }
    if x.dl >= 0 && !vf_is_diloc(x.dl) { return; }
    if x.dl < 0 { vf_fail_di("#dbg_label record requires a !dbg attachment"); vf_wdr(r); vf_wv(bb); vf_wv(f); return; }
    let lsp = vf_sp_of(vf_slot(x.dvar, "scope"));
    let dsp = vf_sp_of(vf_slot(x.dl, "scope"));
    if lsp < 0 || dsp < 0 { return; }
    if lsp != dsp {
        vf_fail_di("mismatched subprogram between #dbg_label label and !dbg attachment");
        vf_wdr(r); vf_wv(bb); vf_wv(f); vf_wm(x.dvar); vf_wm(lsp); vf_wm(x.dl); vf_wm(dsp); return;
    }
}

fn vf_rec_type_name(k: i64) -> const u8[:] {
    if k == DR_VALUE { return "value"; }
    if k == DR_DECLARE { return "declare"; }
    if k == DR_DECLARE_VALUE { return "declare_value"; }
    if k == DR_ASSIGN { return "assign"; }
    return "any";
}

fn vf_visit_dbg_var(r: i32) {
    let x = dbgrecs[r];
    let bb = inst_parent(x.owner);
    let f = vf_cur_fn;
    let md = x.loc;
    let okloc = md >= 0 && (vf_is_vam(md) || mds[md].kind == MK_DIARGLIST || (md_is_node(md) && mds[md].nops == 0));
    if !okloc { vf_fail_di("invalid #dbg record address/value"); vf_wdr(r); vf_wm(md); vf_wv(bb); vf_wv(f); return; }
    if vf_is_vam(md) {
        vf_visit_value_as_md(md, f);
        if x.kind as i64 == DR_DECLARE {
            let t = vals[mds[md].extra].ty as i32;
            if !(vf_ty_is_ptr(t) || ty_is_int(t)) { vf_fail_di("location of #dbg_declare must be a pointer or int"); vf_wdr(r); vf_wm(md); vf_wv(bb); vf_wv(f); return; }
        }
    } else if mds[md].kind == MK_DIARGLIST {
        for i in mds[md].nops { vf_visit_value_as_md(md_op(md, i), f); }
    }
    if !vf_is_di(x.dvar, DIK_LOCALVARIABLE) { vf_fail_di("invalid #dbg record variable"); vf_wdr(r); vf_wm(x.dvar); vf_wv(bb); vf_wv(f); return; }
    vf_visit_md_node(x.dvar, false);
    if !vf_is_expr(x.expr) { vf_fail_di("invalid #dbg record expression"); vf_wdr(r); vf_wm(x.expr); vf_wv(bb); vf_wv(f); return; }
    vf_visit_md_node(x.expr, false);
    if x.kind as i64 == DR_ASSIGN {
        if !vf_is_di(x.aid, DIK_ASSIGNID) { vf_fail_di("invalid #dbg_assign DIAssignID"); vf_wdr(r); vf_wm(x.aid); vf_wv(bb); vf_wv(f); return; }
        vf_visit_md_node(x.aid, false);
        let ra = x.addr;
        if !(vf_is_vam(ra) || (ra >= 0 && md_is_node(ra) && mds[ra].nops == 0)) { vf_fail_di("invalid #dbg_assign address"); vf_wdr(r); vf_wm(ra); vf_wv(bb); vf_wv(f); return; }
        if vf_is_vam(ra) { vf_visit_value_as_md(ra, f); }
        if !vf_is_expr(x.aexpr) { vf_fail_di("invalid #dbg_assign address expression"); vf_wdr(r); vf_wm(x.aexpr); vf_wv(bb); vf_wv(f); return; }
        vf_visit_md_node(x.aexpr, false);
    }
    let var_ = x.dvar;
    let vt = vf_slot(var_, "type");
    if !vf_is_type(vt) { vf_fail_di("invalid type ref"); vf_wm(var_); vf_wm(vt); vf_wv(bb); vf_wv(f); return; }
    if !vf_is_diloc(x.dl) { vf_fail_di("invalid #dbg record DILocation"); vf_wdr(r); vf_wm(x.dl); vf_wv(bb); vf_wv(f); return; }
    let vsp = vf_sp_of(vf_slot(var_, "scope"));
    let lsp = vf_sp_of(vf_slot(x.dl, "scope"));
    if vsp < 0 || lsp < 0 { return; }
    if vsp != lsp {
        vf_fail_di("mismatched subprogram between #dbg record variable and DILocation");
        vf_wdr(r); vf_wv(bb); vf_wv(f); vf_wm(var_); vf_wm(vsp); vf_wm(x.dl); vf_wm(lsp); vf_wv(bb); vf_wv(f); return;
    }
    vf_verify_fn_args(r);
}

fn vf_verify_fn_args(r: i32) {
    if !vf_has_debug_info { return; }
    let x = dbgrecs[r];
    if vf_slot(x.dl, "inlinedAt") >= 0 { return; }
    let an = vf_int(x.dvar, "arg");
    if an == 0 { return; }
    while vf_debug_fn_args.len < an { vf_debug_fn_args.push(-1); }
    let prev = vf_debug_fn_args[an - 1];
    vf_debug_fn_args[an - 1] = x.dvar;
    if !(prev < 0 || prev == x.dvar) { vf_fail_di("conflicting debug info for argument"); vf_wdr(r); vf_wm(prev); vf_wm(x.dvar); return; }
}

fn vf_verify_fragment_dvr(r: i32) {
    let x = dbgrecs[r];
    if !vf_is_di(x.dvar, DIK_LOCALVARIABLE) || !vf_is_expr(x.expr) || !vf_diexpr_valid(x.expr) { return; }
    let has, off, size = vf_diexpr_fragment(x.expr);
    if !has { return; }
    if (vf_int(x.dvar, "flags") & DIF_ARTIFICIAL) != 0 { return; }
    vf_verify_fragment(x.dvar, off, size, -1, r);
}

fn vf_verify_not_entry_value(r: i32) {
    let x = dbgrecs[r];
    if !vf_is_expr(x.expr) || !vf_diexpr_valid(x.expr) { return; }
    if vf_is_vam(x.loc) {
        let v = mds[x.loc].extra;
        if vals[v].kind == VK_UNDEF || vals[v].kind == VK_POISON { return; }
        if vals[v].kind == VK_ARG {
            let pf = args_parent[vals[v].sub];
            if aset_has(alist_param(globs[glob_of(pf)].attrs, args_no[vals[v].sub] as i64), AK_SwiftAsync) { return; }
        }
    }
    if vf_diexpr_is_entry_value(x.expr) { vf_fail_di("Entry values are only allowed in MIR unless they target a swiftasync Argument"); vf_wdr(r); return; }
}

fn vf_verify_compile_units() {
    if odr_uniquing_types { return; }
    let k = vf_named_md("llvm.dbg.cu");
    for cu in vf_cu_visited {
        var listed = false;
        if k >= 0 { let nm = named_mds[k]; for i in nm.nops { if md_ops[nm.ops + i] == cu { listed = true; } } }
        if !listed { vf_fail_di("DICompileUnit not listed in llvm.dbg.cu"); vf_wm(cu); return; }
    }
    vf_cu_visited.clear();
}

// ---------------------------------------------------------------------------------------------
// Instruction attachments (the metadata part of visitInstruction). Returns false when a check failed.

fn vf_visit_inst_metadata(iv: i32) -> bool {
    let o = iop(iv);
    let t = vals[iv].ty as i32;
    let fpm = vf_inst_md(iv, md_kind_id("fpmath"));
    if fpm >= 0 {
        if !is_fp_math_type(t) { vf_fail("fpmath requires a floating point result!"); vf_wv(iv); return false; }
        if vf_nops(fpm) != 1 { vf_fail("fpmath takes one operand!"); vf_wv(iv); return false; }
        let c = vf_md_cfp(md_op(fpm, 0));
        if c >= 0 {
            if vals[c].ty != T_FLOAT { vf_fail("fpmath accuracy must have float type"); vf_wv(iv); return false; }
            // isFiniteNonZero && !isNegative: float bits in lo
            let b = cint_lo(c) & 0xFFFFFFFF;
            let exp = (b >> 23) & 0xFF;
            let ok = (b >> 31) == 0 && exp != 0xFF && (b & 0x7FFFFFFF) != 0;
            if !ok { vf_fail("fpmath accuracy not a positive number!"); vf_wv(iv); return false; }
        } else { vf_fail("invalid fpmath accuracy!"); vf_wv(iv); return false; }
    }
    let rg = vf_inst_md(iv, md_kind_id("range"));
    if rg >= 0 {
        if !(o == OP_LOAD || o == OP_CALL || o == OP_INVOKE) { vf_fail("Ranges are only for loads, calls and invokes!"); vf_wv(iv); return false; }
        let b0 = vf_broken;
        vf_broken = false;
        vf_verify_range_like(iv, rg, t, 0);
        let bad = vf_broken;
        vf_broken = vf_broken || b0;
        if bad { return false; }
    }
    let nfc = vf_inst_md(iv, md_kind_id("nofpclass"));
    if nfc >= 0 {
        if o != OP_LOAD { vf_fail("nofpclass is only for loads"); vf_wv(iv); return false; }
        if !is_fp_math_type(t) { vf_fail("nofpclass only applies to floating-point typed loads"); vf_wv(iv); return false; }
        if vf_nops(nfc) != 1 { vf_fail("nofpclass must have exactly one entry"); vf_wm(nfc); return false; }
        let c = vf_md_cint(md_op(nfc, 0));
        if !(c >= 0 && ty_bits(vals[c].ty) == 32) { vf_fail("nofpclass entry must be a constant i32"); vf_wm(nfc); return false; }
        let v = cint_lo(c) & 0xFFFFFFFF;
        if v == 0 { vf_fail("'nofpclass' must have at least one test bit set"); vf_wm(nfc); vf_wv(iv); return false; }
        if (v & ~(1023 as u64)) != 0 { vf_fail("Invalid value for 'nofpclass' test mask"); vf_wm(nfc); vf_wv(iv); return false; }
    }
    let nas = vf_inst_md(iv, md_kind_id("noalias.addrspace"));
    if nas >= 0 {
        if !(o == OP_LOAD || o == OP_STORE || o == OP_ATOMICRMW || o == OP_CMPXCHG || o == OP_CALL) { vf_fail("noalias.addrspace are only for memory operations!"); vf_wv(iv); return false; }
        let b0 = vf_broken;
        vf_broken = false;
        vf_verify_range_like(iv, nas, t, 2);
        let bad = vf_broken;
        vf_broken = vf_broken || b0;
        if bad { return false; }
    }
    if vf_inst_md(iv, md_kind_id("invariant.group")) >= 0 {
        if !(o == OP_LOAD || o == OP_STORE) { vf_fail("invariant.group metadata is only for loads and stores"); vf_wv(iv); return false; }
    }
    if vf_inst_md(iv, md_kind_id("invariant.load")) >= 0 {
        var ok = o == OP_LOAD;
        if !ok && o == OP_CALL && vf_is_intrinsic_call(iv) { ok = vf_call_only_reads_memory(iv); }
        if !ok { vf_fail("invariant.load metadata is only for loads and readonly intrinsic calls"); vf_wv(iv); return false; }
    }
    let nn = vf_inst_md(iv, md_kind_id("nonnull"));
    if nn >= 0 {
        if !vf_ty_is_ptr(t) { vf_fail("nonnull applies only to pointer types"); vf_wv(iv); return false; }
        if o != OP_LOAD { vf_fail("nonnull applies only to load instructions, use attributes for calls or invokes"); vf_wv(iv); return false; }
        if vf_nops(nn) != 0 { vf_fail("nonnull metadata must be empty"); vf_wv(iv); return false; }
    }
    let nu = vf_inst_md(iv, md_kind_id("noundef"));
    if nu >= 0 {
        if o != OP_LOAD { vf_fail("noundef applies only to load instructions"); vf_wv(iv); return false; }
        if vf_nops(nu) != 0 { vf_fail("noundef metadata must be empty"); vf_wv(iv); return false; }
    }
    let dr = vf_inst_md(iv, md_kind_id("dereferenceable"));
    if dr >= 0 { let _ = vf_visit_deref_md(iv, dr); }
    let dn = vf_inst_md(iv, md_kind_id("dereferenceable_or_null"));
    if dn >= 0 { let _ = vf_visit_deref_md(iv, dn); }
    let nf = vf_inst_md(iv, md_kind_id("nofree"));
    // visitNofreeMetadata (its own visit method)
    if nf >= 0 {
        if !vf_ty_is_ptr(t) { vf_fail("nofree applies only to pointer types"); vf_wv(iv); }
        else if o != OP_INTTOPTR { vf_fail("nofree applies only to inttoptr instruction"); vf_wv(iv); }
        else if vf_nops(nf) != 0 { vf_fail("nofree metadata must be empty"); vf_wv(iv); }
    }
    let tb = vf_inst_md(iv, md_kind_id("tbaa"));
    if tb >= 0 { let _ = vf_visit_tbaa(iv, tb); }
    let na = vf_inst_md(iv, md_kind_id("noalias"));
    if na >= 0 { let _ = vf_visit_alias_scope_list(na); }
    let asc = vf_inst_md(iv, md_kind_id("alias.scope"));
    if asc >= 0 { let _ = vf_visit_alias_scope_list(asc); }
    let ag = vf_inst_md(iv, md_kind_id("llvm.access.group"));
    if ag >= 0 { let _ = vf_visit_access_group(ag); }
    let al = vf_inst_md(iv, md_kind_id("align"));
    if al >= 0 {
        if !vf_ty_is_ptr(t) { vf_fail("align applies only to pointer types"); vf_wv(iv); return false; }
        if o != OP_LOAD { vf_fail("align applies only to load instructions, use attributes for calls or invokes"); vf_wv(iv); return false; }
        if vf_nops(al) != 1 { vf_fail("align takes one operand!"); vf_wv(iv); return false; }
        let c = vf_md_cint(md_op(al, 0));
        if !(c >= 0 && ty_bits(vals[c].ty) == 64) { vf_fail("align metadata value must be an i64!"); vf_wv(iv); return false; }
        let a = cint_lo(c);
        if !(a != 0 && (a & (a - 1)) == 0) { vf_fail("align metadata value must be a power of 2!"); vf_wv(iv); return false; }
        if a > ((1 as u64) << 32) { vf_fail("alignment is larger that implementation defined limit"); vf_wv(iv); return false; }
    }
    let pr = vf_inst_md(iv, md_kind_id("prof"));
    if pr >= 0 { let _ = vf_visit_prof_md(iv, pr); }
    let mp = vf_inst_md(iv, md_kind_id("memprof"));
    if mp >= 0 { let _ = vf_visit_memprof(iv, mp); }
    let cs = vf_inst_md(iv, md_kind_id("callsite"));
    // visitCallsiteMetadata (its own visit method: a failed check returns from it only)
    if cs >= 0 {
        if !is_call_base_op(o) { vf_fail("!callsite metadata should only exist on calls"); vf_wv(iv); }
        else { let _ = vf_visit_call_stack(cs); }
    }
    let ct = vf_inst_md(iv, md_kind_id("callee_type"));
    if ct >= 0 { let _ = vf_visit_callee_type(iv, ct); }
    let aid = vf_inst_md(iv, md_kind_id("DIAssignID"));
    if aid >= 0 {
        let ok = o == OP_ALLOCA || o == OP_STORE || (o == OP_CALL && vf_is_intrinsic_call(iv));
        if !ok { vf_fail_di("!DIAssignID attached to unexpected instruction kind"); vf_wv(iv); vf_wm(aid); }
    }
    let mm = vf_inst_md(iv, md_kind_id("mmra"));
    if mm >= 0 { let _ = vf_visit_mmra(iv, mm); }
    let an = vf_inst_md(iv, md_kind_id("annotation"));
    if an >= 0 { let _ = vf_visit_annotation(an); }
    let cap = vf_inst_md(iv, md_kind_id("captures"));
    if cap >= 0 { let _ = vf_visit_captures(iv, cap); }
    let at = vf_inst_md(iv, md_kind_id("alloc_token"));
    if at >= 0 { let _ = vf_visit_alloc_token(iv, at); }
    let ih = vf_inst_md(iv, md_kind_id("inline_history"));
    if ih >= 0 { let _ = vf_visit_inline_history(iv, ih); }
    let mch = vf_inst_md(iv, md_kind_id("mem.cache_hint"));
    if mch >= 0 { let _ = vf_visit_mem_cache_hint(iv, mch); }
    let lanes = vf_inst_md(iv, md_kind_id("amdgpu.expected.active.lanes"));
    if lanes >= 0 {
        if vf_nops(lanes) != 1 { vf_fail("!amdgpu.expected.active.lanes must have exactly one operand"); vf_wv(iv); vf_wm(lanes); return false; }
        let c = vf_md_cint(md_op(lanes, 0));
        if !(c >= 0 && ty_bits(vals[c].ty) == 32) { vf_fail("!amdgpu.expected.active.lanes operand must be an i32 constant"); vf_wv(iv); vf_wm(lanes); return false; }
    }
    let dl = vf_inst_md(iv, 0);
    if dl >= 0 {
        if !vf_is_diloc(dl) { vf_fail_di("invalid !dbg metadata attachment"); vf_wv(iv); vf_wm(dl); return false; }
        vf_visit_md_node(dl, true);
        if vf_int(dl, "atomGroup") != 0 {
            let sp = vf_scope_subprogram(vf_slot(dl, "scope"));
            if sp >= 0 && vf_int(sp, "keyInstructions") == 0 {
                vf_fail_di("DbgLoc uses atomGroup but DISubprogram doesn't have Key Instructions enabled"); vf_wm(dl); vf_wm(sp); return false;
            }
        }
    }
    let ii = inst_of(iv);
    let kloop = md_kind_id("llvm.loop");
    for j in insts[ii].nmd {
        let kind = md_att[insts[ii].md + 2 * j];
        vf_visit_md_node(md_att[insts[ii].md + 2 * j + 1], kind == 0 || kind == kloop);
    }
    return true;
}

fn vf_is_intrinsic_call(iv: i32) -> bool { let f = vf_called_function(iv); return f >= 0 && vf_is_intrinsic(f); }

// CallBase::onlyReadsMemory: memory(read) or readnone / readonly on the call or callee
fn vf_call_only_reads_memory(iv: i32) -> bool {
    let a = aset_find(alist_fn(insts[inst_of(iv)].attrs), AK_Memory);
    var me: u64 = me_all(3);
    if a >= 0 { me = attrs[a].i1; }
    let f = vf_called_function(iv);
    if f >= 0 {
        let b = aset_find(alist_fn(globs[glob_of(f)].attrs), AK_Memory);
        if b >= 0 { me = me & attrs[b].i1; }
    }
    for l in 6 { if (me_get(me, l) & 2) != 0 { return false; } }
    return true;
}

fn vf_visit_deref_md(iv: i32, m: i32) -> bool {
    if !vf_ty_is_ptr(vals[iv].ty) { vf_fail("dereferenceable, dereferenceable_or_null apply only to pointer types"); vf_wv(iv); return false; }
    if !(iop(iv) == OP_LOAD || iop(iv) == OP_INTTOPTR) { vf_fail("dereferenceable, dereferenceable_or_null apply only to load and inttoptr instructions, use attributes for calls or invokes"); vf_wv(iv); return false; }
    if vf_nops(m) != 1 { vf_fail("dereferenceable, dereferenceable_or_null take one operand!"); vf_wv(iv); return false; }
    let c = vf_md_cint(md_op(m, 0));
    if !(c >= 0 && ty_bits(vals[c].ty) == 64) { vf_fail("dereferenceable, dereferenceable_or_null metadata value must be an i64!"); vf_wv(iv); return false; }
    return true;
}

fn vf_visit_alias_scope(m: i32) -> bool {
    let n = vf_nops(m);
    if !(n >= 2 && n <= 3) { vf_fail("scope must have two or three operands"); vf_wm(m); return false; }
    if !(md_op(m, 0) == m || vf_is_string(md_op(m, 0))) { vf_fail("first scope operand must be self-referential or string"); vf_wm(m); return false; }
    if n == 3 && !vf_is_string(md_op(m, 2)) { vf_fail("third scope operand must be string (if used)"); vf_wm(m); return false; }
    let d = md_op(m, 1);
    if !vf_is_node(d) { vf_fail("second scope operand must be MDNode"); vf_wm(m); return false; }
    let nd = vf_nops(d);
    if !(nd >= 1 && nd <= 2) { vf_fail("domain must have one or two operands"); vf_wm(d); return false; }
    if !(md_op(d, 0) == d || vf_is_string(md_op(d, 0))) { vf_fail("first domain operand must be self-referential or string"); vf_wm(d); return false; }
    if nd == 2 && !vf_is_string(md_op(d, 1)) { vf_fail("second domain operand must be string (if used)"); vf_wm(d); return false; }
    return true;
}
fn vf_visit_alias_scope_list(m: i32) -> bool {
    for i in vf_nops(m) {
        let o = md_op(m, i);
        if !vf_is_node(o) { vf_fail("scope list must consist of MDNodes"); vf_wm(m); return false; }
        let _ = vf_visit_alias_scope(o);
    }
    return true;
}
fn vf_valid_access_scope(m: i32) -> bool { vf_nops(m) == 0 && mds[m].distinct != 0 }
fn vf_visit_access_group(m: i32) -> bool {
    if vf_valid_access_scope(m) { return true; }
    for i in vf_nops(m) {
        let o = md_op(m, i);
        if !vf_is_node(o) { vf_fail("Access scope list must consist of MDNodes"); vf_wm(m); return false; }
        if !vf_valid_access_scope(o) { vf_fail("Access scope list contains invalid access scope"); vf_wm(m); return false; }
    }
    return true;
}

fn vf_visit_call_stack(m: i32) -> bool {
    if vf_nops(m) < 1 { vf_fail("call stack metadata should have at least 1 operand"); vf_wm(m); return false; }
    for i in vf_nops(m) {
        let o = md_op(m, i);
        if vf_md_cint(o) < 0 { vf_fail("call stack metadata operand should be constant integer"); vf_wm(o); return false; }
    }
    return true;
}

fn vf_visit_memprof(iv: i32, m: i32) -> bool {
    if !is_call_base_op(iop(iv)) { vf_fail("!memprof metadata should only exist on calls"); vf_wv(iv); return false; }
    if vf_inst_md(iv, md_kind_id("callsite")) < 0 { vf_fail("!memprof metadata requires !callsite metadata"); vf_wv(iv); vf_wm(m); return false; }
    if vf_nops(m) < 1 { vf_fail("!memprof annotations should have at least 1 metadata operand (MemInfoBlock)"); vf_wm(m); return false; }
    for i in vf_nops(m) {
        let mib = md_op(m, i);
        if vf_nops(mib) < 2 { vf_fail("Each !memprof MemInfoBlock should have at least 2 operands"); vf_wm(mib); return false; }
        if md_op(mib, 0) < 0 { vf_fail("!memprof MemInfoBlock first operand should not be null"); vf_wm(mib); return false; }
        if !vf_is_node(md_op(mib, 0)) { vf_fail("!memprof MemInfoBlock first operand should be an MDNode"); vf_wm(mib); return false; }
        let _ = vf_visit_call_stack(md_op(mib, 0));
        if !vf_is_string(md_op(mib, 1)) { vf_fail("!memprof MemInfoBlock second operand should be an MDString"); vf_wm(mib); return false; }
        for j in 2..vf_nops(mib) {
            let on = md_op(mib, j);
            if !vf_is_node(on) { vf_fail("Not all !memprof MemInfoBlock operands 2 to N are MDNode"); vf_wm(mib); return false; }
            if vf_nops(on) != 2 { vf_fail("Not all !memprof MemInfoBlock operands 2 to N are MDNode with 2 operands"); vf_wm(mib); return false; }
            for q in 2 { if vf_md_cint(md_op(on, q)) < 0 { vf_fail("Not all !memprof MemInfoBlock operands 2 to N are MDNode with ConstantInt operands"); vf_wm(mib); return false; } }
        }
    }
    return true;
}

fn vf_visit_callee_type(iv: i32, m: i32) -> bool {
    if !is_call_base_op(iop(iv)) { vf_fail("!callee_type metadata should only exist on calls"); vf_wv(iv); return false; }
    for i in vf_nops(m) {
        let o = md_op(m, i);
        if !vf_is_node(o) { vf_fail("The callee_type metadata must be a list of callgraph metadata nodes"); vf_wm(o); return false; }
        if vf_nops(o) != 1 { vf_fail("Well-formed generalized callgraph metadata must contain exactly one operand"); vf_wm(o); return false; }
        if !vf_is_string(md_op(o, 0)) { vf_fail("The operand of callgraph metadata for functions must be an MDString"); vf_wm(o); return false; }
        let s = vf_mdstr(md_op(o, 0));
        if !(s.len >= 12 && s[s.len - 12..] == ".generalized") { vf_fail("Only generalized callgraph metadata can be part of the callee_type metadata list"); vf_wm(o); return false; }
    }
    return true;
}

// MMRAMetadata::isTagMD: a tuple of two MDStrings
fn vf_is_mmra_tag(m: i32) -> bool { vf_is_tuple(m) && vf_nops(m) == 2 && vf_is_string(md_op(m, 0)) && vf_is_string(md_op(m, 1)) }

fn vf_visit_mmra(iv: i32, m: i32) -> bool {
    // canInstructionHaveMMRAs: fences, atomics, loads/stores, calls that may read or write memory
    let o = iop(iv);
    let ok = o == OP_FENCE || o == OP_LOAD || o == OP_STORE || o == OP_CMPXCHG || o == OP_ATOMICRMW ||
        (is_call_base_op(o) && (inst_may_read_or_write_memory(iv) || !me_none(call_memory_effects(iv))));
    if !ok { vf_fail("!mmra metadata attached to unexpected instruction kind"); vf_wv(iv); vf_wm(m); return false; }
    if vf_is_mmra_tag(m) { return true; }
    if !vf_is_tuple(m) { vf_fail("!mmra expected to be a metadata tuple"); vf_wv(iv); vf_wm(m); return false; }
    for i in vf_nops(m) {
        if !vf_is_mmra_tag(md_op(m, i)) { vf_fail("!mmra metadata tuple operand is not an MMRA tag"); vf_wv(iv); vf_wm(md_op(m, i)); return false; }
    }
    return true;
}

fn vf_visit_annotation(m: i32) -> bool {
    if !vf_is_tuple(m) { vf_fail("annotation must be a tuple"); return false; }
    if vf_nops(m) < 1 { vf_fail("annotation must have at least one operand"); return false; }
    for i in vf_nops(m) {
        let o = md_op(m, i);
        var tos = vf_is_tuple(o);
        if tos { for j in vf_nops(o) { if !vf_is_string(md_op(o, j)) { tos = false; } } }
        if !(vf_is_string(o) || tos) { vf_fail("operands must be a string or a tuple of strings"); return false; }
    }
    return true;
}

fn vf_visit_captures(iv: i32, m: i32) -> bool {
    if iop(iv) != OP_STORE { vf_fail("!captures metadata can only be applied to store instructions"); vf_wv(iv); return false; }
    if !vf_ty_is_ptr(vals[op(iv, 0)].ty) { vf_fail("!captures metadata can only be applied to store with value operand of pointer type"); vf_wv(iv); return false; }
    if vf_nops(m) == 0 { vf_fail("!captures metadata cannot be empty"); vf_wv(iv); return false; }
    for i in vf_nops(m) {
        let o = md_op(m, i);
        if !vf_is_string(o) { vf_fail("!captures metadata must be a list of strings"); vf_wv(iv); return false; }
        let s = vf_mdstr(o);
        if !(s == "address_is_null" || s == "address" || s == "read_provenance" || s == "provenance") { vf_fail("invalid entry in !captures metadata"); vf_wv(iv); vf_wm(o); return false; }
    }
    return true;
}

// visitProfMetadata
fn vf_visit_prof_md(iv: i32, m: i32) -> bool {
    let o = iop(iv);
    var expected: i64 = 0;
    if o == OP_CONDBR { expected = 2; }
    else if o == OP_SWITCH { expected = (nops(iv) - 2) / 2 + 1; }
    else if o == OP_CALL { expected = 1; }
    else if o == OP_INDIRECTBR { expected = nops(iv) - 1; }
    else if o == OP_SELECT { expected = 2; }
    else if o == OP_CALLBR { expected = 1 + cb_nindirect(iv); }
    if vf_nops(m) < 1 { vf_fail("!prof annotations should have at least 1 operand"); vf_wm(m); return false; }
    let o0 = md_op(m, 0);
    if o0 < 0 { vf_fail("first operand should not be null"); vf_wm(m); return false; }
    if !vf_is_string(o0) { vf_fail("expected string with name of the !prof annotation"); vf_wm(m); return false; }
    let pn = vf_mdstr(o0);
    if pn == "unknown" {
        if !(expected != 0 || o == OP_INVOKE) { vf_fail("'unknown' !prof should only appear on instructions on which 'branch_weights' would"); vf_wm(m); return false; }
        return vf_verify_unknown_prof(m);
    }
    if vf_nops(m) < 2 { vf_fail("!prof annotations should have no less than 2 operands"); vf_wm(m); return false; }
    if pn == "branch_weights" {
        let off: i64 = if vf_op_is_str(m, 1, "expected") { 2 } else { 1 };
        let nbw = vf_nops(m) - off;
        if o == OP_INVOKE {
            if !(nbw == 1 || nbw == 2) { vf_fail("Wrong number of InvokeInst branch_weights operands"); vf_wm(m); return false; }
        } else {
            if expected == 0 { vf_fail("!prof branch_weights are not allowed for this instruction"); vf_wm(m); }
            if nbw != expected { vf_fail("Wrong number of operands"); vf_wm(m); return false; }
        }
        for i in off..vf_nops(m) {
            let x = md_op(m, i);
            if x < 0 { vf_fail("second operand should not be null"); vf_wm(m); return false; }
            if vf_md_cint(x) < 0 { vf_fail("!prof brunch_weights operand is not a const int"); return false; }
        }
    } else if pn == "VP" {
        // isValueProfileMD: at least 3 operands, "VP" tag
        if vf_nops(m) < 3 { vf_fail("invalid value profiling metadata"); vf_wm(m); return false; }
        let kc = vf_md_cint(md_op(m, 1));
        if kc < 0 { vf_fail("VP !prof missing kind argument"); vf_wm(m); return false; }
        let kind = cint_lo(kc);
        if kind > 2 { vf_fail("Invalid VP !prof kind"); vf_wm(m); return false; }
        if vf_nops(m) % 2 != 1 { vf_fail("VP !prof should have an even number of arguments after 'VP'"); vf_wm(m); return false; }
        if (kind == 0 || kind == 1) && !is_call_base_op(o) { vf_fail("VP !prof indirect call or memop size expected to be applied to CallBase instructions only"); vf_wm(m); return false; }
        var seen: u64[>..<] = [];
        var i: i64 = 3;
        while i < vf_nops(m) {
            let pv = vf_md_cint(md_op(m, i));
            if pv < 0 { vf_fail("VP !prof value operand is not a const int"); vf_wm(m); return false; }
            let x = cint_lo(pv);
            for s in seen { if s == x { vf_fail("VP !prof should not have duplicate profile values"); vf_wm(m); return false; } }
            seen.push(x);
            i += 2;
        }
    } else {
        vf_fail("expected either branch_weights or VP profile name"); vf_wm(m);
    }
    return true;
}

// visitAllocTokenMetadata
fn vf_visit_alloc_token(iv: i32, at: i32) -> bool {
    if !is_call_base_op(iop(iv)) { vf_fail("!alloc_token should only exist on calls"); vf_wv(iv); return false; }
    if vf_nops(at) != 2 { vf_fail("!alloc_token must have 2 operands"); vf_wm(at); return false; }
    if !vf_is_string(md_op(at, 0)) { vf_fail("expected string"); vf_wm(at); return false; }
    if vf_md_cint(md_op(at, 1)) < 0 { vf_fail("expected integer constant"); vf_wm(at); return false; }
    return true;
}

// visitInlineHistoryMetadata
fn vf_visit_inline_history(iv: i32, ih: i32) -> bool {
    if !is_call_base_op(iop(iv)) { vf_fail("!inline_history should only exist on calls"); vf_wv(iv); return false; }
    for i in vf_nops(ih) {
        let x = md_op(ih, i);
        if x < 0 { continue; }
        if !(vf_is_vam(x) && vals[vf_strip_casts(mds[x].extra, true)].kind == VK_FUNC) { vf_fail("!inline_history operands must be functions or null"); vf_wm(ih); return false; }
    }
    return true;
}

// visitMemCacheHintMetadata
fn vf_visit_mem_cache_hint(iv: i32, md: i32) -> bool {
    if !inst_may_read_or_write_memory(iv) { vf_fail("!mem.cache_hint is only valid on memory operations"); vf_wv(iv); return false; }
    let n = vf_nops(md);
    if n % 2 != 0 { vf_fail("!mem.cache_hint must have even number of operands (operand_no, hint_node pairs)"); vf_wm(md); return false; }
    let is_cb = is_call_base_op(iop(iv));
    if is_cb && vf_call_iid(iv) == 0 { vf_fail("!mem.cache_hint is not supported on non-intrinsic calls"); vf_wv(iv); return false; }
    let nopnds = if is_cb { cb_nargs(iv) } else { nops(iv) };
    var seen: u64[>..<] = [];
    var last: i64 = -1;
    var j: i64 = 0;
    while j + 1 < n {
        let c = vf_md_cint(md_op(md, j));
        if c < 0 { vf_fail("!mem.cache_hint must alternate between i32 operand numbers and metadata hint nodes"); vf_wm(md); return false; }
        let mark = ap_mark();
        let neg = ap_is_neg(ci_ap(c));
        ap_release(mark);
        if neg { vf_fail("!mem.cache_hint operand number must be non-negative"); vf_wm(md); return false; }
        let opno = cint_lo(c);
        if !(opno < (nopnds as u64)) { vf_fail("!mem.cache_hint operand number is out of range"); vf_wv(iv); return false; }
        let opv = op(iv, opno as! i64);
        if !vf_ty_is_ptr_or_ptrvec(vals[opv].ty) { vf_fail("!mem.cache_hint operand number must refer to a pointer operand"); vf_wv(iv); return false; }
        var inserted = true;
        for x in seen { if x == opno { inserted = false; } }
        if inserted { seen.push(opno); }
        if !inserted { vf_fail("!mem.cache_hint contains duplicate operand number"); vf_wm(md); return false; }
        if !(last < 0 || opno > (last as u64)) { vf_fail("!mem.cache_hint operand numbers must be in increasing order"); vf_wm(md); return false; }
        last = opno as! i64;
        let node = md_op(md, j + 1);
        if !(node >= 0 && md_is_node(node)) { vf_fail("!mem.cache_hint must alternate between i32 operand numbers and metadata hint nodes"); vf_wm(md); return false; }
        let nn = vf_nops(node);
        if nn % 2 != 0 { vf_fail("!mem.cache_hint hint node must have even number of operands (key-value pairs)"); vf_wm(node); return false; }
        var k: i64 = 0;
        while k + 1 < nn {
            let key = md_op(node, k);
            if !vf_is_string(key) { vf_fail("!mem.cache_hint key must be a string"); vf_wm(node); return false; }
            var dup = false;
            var q: i64 = 0;
            while q < k { if sbytes(mds[md_op(node, q)].extra) == sbytes(mds[key].extra) { dup = true; } q += 2; }
            if dup { vf_fail("!mem.cache_hint hint node contains duplicate key"); vf_wm(node); return false; }
            let v = md_op(node, k + 1);
            if !(vf_is_string(v) || vf_md_cint(v) >= 0) { vf_fail("!mem.cache_hint value must be a string or integer"); vf_wm(node); return false; }
            k += 2;
        }
        j += 2;
    }
    return true;
}
