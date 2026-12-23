// The IR Verifier. Port of llvm/lib/IR/Verifier.cpp (and the VerifierSupport printing of
// llvm/lib/IR/VerifierInternal.h): verifyModule / verifyFunction, the module, global, function, block and
// instruction checks with LLVM's messages. The metadata / debug-info checks are in verifier_md.goose, the call,
// attribute and intrinsic checks in verifier_calls.goose.
//
// One Verifier instance per verify_module() run, like LLVM's (the visited sets live for the whole run).
// Messages go to errbuf (opt flushes it to stderr), values and metadata are printed with a ModuleSlotTracker
// that numbers all metadata (ShouldInitializeAllMetadata), as VerifierSupport's MST does.
//
// Not ported yet (they never report anything): the AMDGPU-specific checks.
import std;
import os;
import ir;
import irutil;
import calls;
import intrinsics;
import dinfo;
import printer;
import flags;
import domtree;
import datalayout;
import gen_attrs;
import gen_cc;
import verifier_md;
import verifier_calls;
import verifier_intr;
import verifier_tbaa;
import verifier_eh;
import verifier_conv;
import gen_iids;
import constfold;

var vf_broken: bool = false;
var vf_broken_di: bool = false;
var vf_di_as_error: bool = true;
var vf_cur_fn: i32 = -1;           // function being verified (for printing local values), -1 at module level
var vf_run: i32 = 0;               // generation of the current verify_module run (visited sets)
var vf_fstamp: i32 = 0;            // generation of the current function (InstsInThisBlock: per block)
var vf_bstamp: i32 = 0;
var vf_in_block: i32[>..];         // value id -> vf_bstamp when visited in this block
var vf_cexpr_seen: i32[>..];       // value id -> vf_run (ConstantExprVisited)
var vf_gv_seen: i32[>..];          // value id -> vf_run (GlobalValueVisited)
var vf_md_seen: i32[>..];          // md id -> vf_run (MDNodes)
var vf_lpad_ty: i32 = -1;          // LandingPadResultTy
var vf_has_debug_info: bool = false;
var vf_sp_attached: i32[>..];      // md id -> function attached to (DISubprogramAttachments), with vf_sp_run
var vf_sp_run: i32[>..];
var vf_debug_fn_args: i32[>..<];   // DebugFnArgs
var vf_deopt_decls: i32[>..<];
var vf_mdk_dbg: i32 = 0;

// CallingConv.h
let CC_FAST = 8;
let CC_COLD = 9;
let CC_INTEL_OCL_BI = 77;
let CC_PTX_KERNEL = 71;
let CC_PTX_DEVICE = 72;
let CC_SPIR_KERNEL = 76;
let CC_X86_INTR = 83;
let CC_AMDGPU_VS = 87;
let CC_AMDGPU_GS = 88;
let CC_AMDGPU_PS = 89;
let CC_AMDGPU_CS = 90;
let CC_AMDGPU_KERNEL = 91;
let CC_AMDGPU_HS = 93;
let CC_AMDGPU_CS_CHAIN = 104;
let CC_AMDGPU_CS_CHAIN_PRESERVE = 105;
let CC_AMDGPU_GFX_WHOLE_WAVE = 124;
let CC_TAIL = 18;
let CC_SWIFTTAIL = 20;

fn vf_grow_val(xs: i32[>..]&, v: i32) { while xs.len <= v { xs.push(0); } }
fn vf_mark(xs: i32[>..]&, v: i32, stamp: i32) -> bool {
    // returns true if newly inserted
    while xs.len <= v { xs.push(0); }
    if xs[v] == stamp { return false; }
    xs[v] = stamp;
    return true;
}

// ---------------------------------------------------------------------------------------------
// VerifierSupport: CheckFailed / DebugInfoCheckFailed and Write(...)

fn vf_fail(msg: const u8[:]) {
    errs(msg);
    errs("\n");
    vf_broken = true;
}
fn vf_fail_di(msg: const u8[:]) {
    errs(msg);
    errs("\n");
    if vf_di_as_error { vf_broken = true; }
    vf_broken_di = true;
}

// Number module slots and every function's metadata (ModuleSlotTracker(&M), ShouldInitializeAllMetadata), then
// the function's locals (incorporateFunction).
fn vf_slots(fv: i32) {
    slots_reset_all();
    ensure_slot_arrays();
    mnext = 0;
    process_module(cur_module);
    type_finder(cur_module);
    slots_module_done = true;
    slots_md_mark = md_order.len;
    slots_as_mark = as_order.len;
    var f = modules[cur_module].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            let am = as_order.len;
            process_function(f);
            purge_function();
            while as_order.len > am { asslot[as_order[as_order.len - 1]] = -1; as_order.resize(as_order.len - 1); }
        }
        f = globs[glob_of(f)].next;
    }
    if fv >= 0 && !func_is_decl(fv) { process_function(fv); slots_fn = fv; }
}

fn vf_value_func(v: i32) -> i32 {
    let k = vals[v].kind;
    if k == VK_INST { return inst_func(v); }
    if k == VK_ARG { return args_parent[vals[v].sub]; }
    if k == VK_BLOCK { return block_func(v); }
    return vf_cur_fn;
}

// Write(const Value *): an instruction prints as `I.print(OS, MST)`, anything else as printAsOperand(OS, true).
fn vf_wv(v: i32) {
    if v < 0 { return; }
    let fv = vf_value_func(v);
    vf_slots(fv);
    let mark = out.len;
    if vals[v].kind == VK_INST {
        print_inst(v);
        if iop(v) == OP_CALL && is_gc_relocate(v) { print_gc_relocate_comment(v); }
        var end = out.len;
        if end > mark && out[end - 1] == '\n' { end--; }
        errbuf.append(out[mark..end]);
    } else {
        put_operand(v, true);
        errbuf.append(out[mark..]);
    }
    out.resize(mark);
    errs("\n");
    slots_reset_all();
}

// Write(const Metadata *): MD->print(OS, MST, &M)
fn vf_wm(m: i32) {
    if m < 0 { return; }
    vf_slots(vf_cur_fn);
    let mark = out.len;
    put_md_operand(m, true);
    if md_is_node(m) && mds[m].kind != MK_DIEXPR {
        put(" = ");
        put_md_body(m);
    }
    errbuf.append(out[mark..]);
    out.resize(mark);
    errs("\n");
    slots_reset_all();
}

// Write(Type *): ' ' << *T (no newline)
fn vf_wt(t: i32) {
    if t < 0 { return; }
    errs(" ");
    let s = type_str(t);
    errs(s);
    // Type::print: an identified struct also prints its body
    if ty_kind(t) == TK_STRUCT && (types[t].flags & TF_NAMED) != 0 {
        let mark = out.len;
        put(" = type ");
        put_struct_body(t);
        errbuf.append(out[mark..]);
        out.resize(mark);
    }
}

fn vf_wint(i: i64) { errs_int(i); errs("\n"); }

// Write(const Module *)
fn vf_wmod() { errs("; ModuleID = '"); errs(sbytes(modules[cur_module].module_id)); errs("'\n"); }

// Write(Printable(F.print(OS)))
fn vf_wfunc_decl(f: i32) {
    vf_slots(-1);
    let mark = out.len;
    print_function(f);
    errbuf.append(out[mark..]);
    out.resize(mark);
    slots_reset_all();
}

// Attribute::getAsString()
fn vf_attr_str(a: i32) -> u8[>..] {
    let mark = out.len;
    put_attr(a, false);
    var r: u8[>..] = [];
    r.append(out[mark..]);
    out.resize(mark);
    return r;
}

// ---------------------------------------------------------------------------------------------
// Small IR queries

fn vf_inst_md(iv: i32, kind: i32) -> i32 {
    let ii = inst_of(iv);
    for k in insts[ii].nmd { if md_att[insts[ii].md + 2 * k] == kind { return md_att[insts[ii].md + 2 * k + 1]; } }
    return -1;
}
fn vf_glob_md(gv: i32, kind: i32) -> i32 {
    let g = glob_of(gv);
    for k in globs[g].nmd { if md_att[globs[g].md + 2 * k] == kind { return md_att[globs[g].md + 2 * k + 1]; } }
    return -1;
}
fn vf_is_tuple(m: i32) -> bool { m >= 0 && mds[m].kind == MK_TUPLE }
fn vf_is_string(m: i32) -> bool { m >= 0 && mds[m].kind == MK_STRING }
fn vf_is_node(m: i32) -> bool { m >= 0 && md_is_node(m) }
fn vf_is_vam(m: i32) -> bool { m >= 0 && mds[m].kind == MK_VALUE }
fn vf_is_cam(m: i32) -> bool { m >= 0 && mds[m].kind == MK_VALUE && is_constant(mds[m].extra) }
fn vf_is_lam(m: i32) -> bool { m >= 0 && mds[m].kind == MK_VALUE && !is_constant(mds[m].extra) }
fn vf_nops(m: i32) -> i64 { mds[m].nops as i64 }
fn vf_mdstr(m: i32) -> const u8[:] { sbytes(mds[m].extra) }
fn vf_op_is_str(m: i32, k: i64, s: const u8[:]) -> bool {
    if k >= vf_nops(m) { return false; }
    let o = md_op(m, k);
    return vf_is_string(o) && vf_mdstr(o) == s;
}
// mdconst::dyn_extract<ConstantInt>
fn vf_md_cint(m: i32) -> i32 {
    if m < 0 || mds[m].kind != MK_VALUE { return -1; }
    let v = mds[m].extra;
    if vals[v].kind == VK_CINT { return v; }
    return -1;
}
fn vf_md_cfp(m: i32) -> i32 {
    if m < 0 || mds[m].kind != MK_VALUE { return -1; }
    let v = mds[m].extra;
    if vals[v].kind == VK_CFP { return v; }
    return -1;
}
fn vf_cint_zext(v: i32) -> u64 { cint_lo(v) }
fn vf_cint_bits(v: i32) -> i64 { ty_bits(ty_scalar(vals[v].ty)) }

fn vf_ty_is_int_or_intvec(t: i32) -> bool { ty_is_int(ty_scalar(t)) }
fn vf_ty_is_fp_or_fpvec(t: i32) -> bool { ty_is_fp(ty_scalar(t)) }
fn vf_ty_is_ptr_or_ptrvec(t: i32) -> bool { ty_kind(ty_scalar(t)) == TK_PTR }
fn vf_ty_is_ptr(t: i32) -> bool { ty_kind(t) == TK_PTR }
fn vf_ty_is_token_like(t: i32) -> bool {
    if ty_kind(t) == TK_TOKEN { return true; }
    if ty_kind(t) == TK_TARGETEXT {
        // TargetExtType::hasProperty(IsTokenLike) (Type.cpp getTargetTypeInfo): dx.* except dx.Padding, amdgpu.stridemark
        let nm = sbytes(types[t].name);
        return (starts_with(nm, "dx.") && nm != "dx.Padding") || nm == "amdgpu.stridemark";
    }
    return false;
}
fn vf_ty_first_class(t: i32) -> bool { let k = ty_kind(t); k != TK_FUNC && k != TK_VOID }
fn vf_ty_vec_count(t: i32) -> i64 { types[t].cnt }
fn vf_ty_scalable(t: i32) -> bool { ty_kind(t) == TK_SVEC }

// Type::isSized
recursive fn vf_ty_sized(t: i32) -> bool {
    let k = ty_kind(t);
    if k == TK_INT || k == TK_BYTE || ty_is_fp(t) || k == TK_PTR || k == TK_X86_AMX { return true; }
    if k == TK_ARRAY || k == TK_FVEC || k == TK_SVEC { return vf_ty_sized(ty_elem(t)); }
    if k == TK_STRUCT {
        if (types[t].flags & TF_OPAQUE) != 0 { return false; }
        for i in types[t].cnt { if !vf_ty_sized(ty_field(t, i)) { return false; } }
        return true;
    }
    if k == TK_TARGETEXT {
        let lt = target_layout_type(t);
        return lt >= 0 && lt != t && vf_ty_sized(lt);
    }
    return false;
}

// Type::isScalableTy
recursive fn vf_ty_scalable_any(t: i32) -> bool {
    let k = ty_kind(t);
    if k == TK_SVEC { return true; }
    if k == TK_ARRAY { return vf_ty_scalable_any(ty_elem(t)); }
    if k == TK_STRUCT && (types[t].flags & TF_OPAQUE) == 0 {
        for i in types[t].cnt { if vf_ty_scalable_any(ty_field(t, i)) { return true; } }
    }
    if k == TK_TARGETEXT { let lt = target_layout_type(t); return lt >= 0 && lt != t && vf_ty_scalable_any(lt); }
    return false;
}

fn vf_linkage(gv: i32) -> i64 { globs[glob_of(gv)].linkage as i64 }
fn vf_is_decl(gv: i32) -> bool {
    let k = vals[gv].kind;
    if k == VK_FUNC { return func_is_decl(gv); }
    if k == VK_GVAR { return nops(gv) == 0; }
    return false;
}
// GlobalValue::isDeclarationForLinker
fn vf_is_decl_for_linker(gv: i32) -> bool { vf_linkage(gv) == LK_AVAILABLE_EXTERNALLY || vf_is_decl(gv) }
fn vf_is_intrinsic(f: i32) -> bool { vals[f].kind == VK_FUNC && starts_with(val_name(f), "llvm.") }
fn vf_is_local_linkage(l: i64) -> bool { l == LK_INTERNAL || l == LK_PRIVATE }
// GlobalValue::isInterposable
fn vf_is_interposable(gv: i32) -> bool {
    let l = vf_linkage(gv);
    return l == LK_WEAK_ANY || l == LK_LINKONCE_ANY || l == LK_COMMON || l == LK_EXTERN_WEAK;
}

// Value::stripPointerCasts (bitcast/addrspacecast/zero GEPs of constants and instructions; no aliases)
fn vf_strip_casts(v0: i32, aliases: bool) -> i32 {
    var v = v0;
    loop {
        let k = vals[v].kind;
        if (k == VK_CEXPR || k == VK_INST) {
            let o = if k == VK_CEXPR { csts[vals[v].sub].op as i64 } else { iop(v) };
            if o == OP_BITCAST || o == OP_ADDRSPACECAST { v = op(v, 0); continue; }
            if o == OP_GEP {
                var all_zero = true;
                for i in 1..nops(v) { if !is_null_value(op(v, i)) { all_zero = false; } }
                if all_zero { v = op(v, 0); continue; }
            }
        }
        if aliases && k == VK_ALIAS && nops(v) > 0 { v = op(v, 0); continue; }
        return v;
    }
}

// ---------------------------------------------------------------------------------------------
// Module-level: visitGlobalValue, visitGlobalVariable, visitGlobalAlias, visitGlobalIFunc

fn vf_visit_global_value(gv: i32) {
    let g = glob_of(gv);
    let lk = vf_linkage(gv);
    // hasValidDeclarationLinkage: external or extern_weak
    if vf_is_decl(gv) && !(lk == LK_EXTERNAL || lk == LK_EXTERN_WEAK) {
        vf_fail("Global is external, but doesn't have external or weak linkage!"); vf_wv(gv); return;
    }
    let k = vals[gv].kind;
    if k == VK_FUNC || k == VK_GVAR {
        let assoc = vf_glob_md(gv, md_kind_id("associated"));
        if assoc >= 0 {
            if vf_nops(assoc) != 1 { vf_fail("associated metadata must have one operand"); vf_wv(gv); vf_wm(assoc); return; }
            let o = md_op(assoc, 0);
            if o < 0 { vf_fail("associated metadata must have a global value"); vf_wv(gv); vf_wm(assoc); return; }
            if !vf_is_vam(o) { vf_fail("associated metadata must be ValueAsMetadata"); vf_wv(gv); vf_wm(assoc); return; }
            let v = mds[o].extra;
            if !vf_ty_is_ptr(vals[v].ty) { vf_fail("associated value must be pointer typed"); vf_wv(gv); vf_wm(assoc); return; }
            let st = vf_strip_casts(v, true);
            if !is_constant(st) { vf_fail("associated metadata must point to a GlobalObject"); vf_wv(gv); vf_wv(st); return; }
            if st == gv { vf_fail("global values should not associate to themselves"); vf_wv(gv); vf_wm(assoc); return; }
        }
        let abs = vf_glob_md(gv, md_kind_id("absolute_symbol"));
        if abs >= 0 { vf_verify_range_like(gv, abs, ty_int(dl_ptr(types[vals[gv].ty].n as i64).bits), 1); }
        let kref = md_kind_id("implicit.ref");
        if vf_glob_md(gv, kref) >= 0 {
            if vf_is_decl(gv) { vf_fail("ref metadata must not be placed on a declaration"); vf_wv(gv); return; }
            for j in globs[g].nmd {
                if md_att[globs[g].md + 2 * j] != kref { continue; }
                let m = md_att[globs[g].md + 2 * j + 1];
                if vf_nops(m) != 1 { vf_fail("ref metadata must have one operand"); vf_wv(gv); vf_wm(m); return; }
                let o = md_op(m, 0);
                if !vf_is_vam(o) { vf_fail("ref metadata must be ValueAsMetadata"); vf_wv(gv); vf_wm(m); return; }
                let v = mds[o].extra;
                if !vf_ty_is_ptr(vals[v].ty) { vf_fail("ref value must be pointer typed"); vf_wv(gv); vf_wm(m); return; }
                let st = vf_strip_casts(v, true);
                if !is_constant(st) { vf_fail("ref metadata must point to a GlobalObject"); vf_wv(gv); vf_wv(st); return; }
                if st == gv { vf_fail("values should not reference themselves"); vf_wv(gv); vf_wm(m); return; }
            }
        }
        let props = vf_glob_md(gv, md_kind_id("elf_section_properties"));
        if props >= 0 {
            if vf_nops(props) != 2 { vf_fail("elf_section_properties metadata must have two operands"); vf_wv(gv); vf_wm(props); return; }
            let t0 = md_op(props, 0);
            if !vf_is_cam(t0) { vf_fail("type field must be ConstantAsMetadata"); vf_wv(gv); vf_wm(props); return; }
            if vf_md_cint(t0) < 0 { vf_fail("type field must be ConstantInt"); vf_wv(gv); vf_wm(props); return; }
            let e0 = md_op(props, 1);
            if !vf_is_cam(e0) { vf_fail("entsize field must be ConstantAsMetadata"); vf_wv(gv); vf_wm(props); return; }
            if vf_md_cint(e0) < 0 { vf_fail("entsize field must be ConstantInt"); vf_wv(gv); vf_wm(props); return; }
        }
    }
    if lk == LK_APPENDING && k != VK_GVAR { vf_fail("Only global variables can have appending linkage!"); vf_wv(gv); return; }
    if lk == LK_APPENDING {
        if !ty_is_array(globs[g].vty) { vf_fail("Only global arrays can have appending linkage!"); vf_wv(gv); return; }
    }
    if vf_is_decl_for_linker(gv) && globs[g].comdat >= 0 { vf_fail("Declaration may not be in a Comdat!"); vf_wv(gv); return; }
    // dll: 1 = dllimport, 2 = dllexport; vis: 0 default, 1 hidden, 2 protected
    if globs[g].dll == 2 && globs[g].vis == 1 {
        vf_fail("dllexport GlobalValue must have default or protected visibility"); vf_wv(gv); return;
    }
    if globs[g].dll == 1 {
        if globs[g].vis != 0 { vf_fail("dllimport GlobalValue must have default visibility"); vf_wv(gv); return; }
        if globs[g].dso_local != 0 { vf_fail("GlobalValue with DLLImport Storage is dso_local!"); vf_wv(gv); return; }
        if !((vf_is_decl(gv) && (lk == LK_EXTERNAL || lk == LK_EXTERN_WEAK)) || lk == LK_AVAILABLE_EXTERNALLY) {
            vf_fail("Global is marked as dllimport, but not external"); vf_wv(gv); return;
        }
    }
    // isImplicitDSOLocal: local linkage, or non-default visibility (not extern_weak)
    let implicit = vf_is_local_linkage(lk) || (globs[g].vis != 0 && lk != LK_EXTERN_WEAK);
    if implicit && globs[g].dso_local == 0 {
        vf_fail("GlobalValue with local linkage or non-default visibility must be dso_local!"); vf_wv(gv); return;
    }
    // forEachUser: users in another module (one module per run here: nothing to report)
}

fn vf_visit_global_variable(gv: i32) {
    let g = glob_of(gv);
    let gt = globs[g].vty;
    if globs[g].align != 0 && (globs[g].align as i64) - 1 > 32 { vf_fail("huge alignment values are unsupported"); vf_wv(gv); return; }
    let has_init = nops(gv) > 0;
    if has_init {
        let init = op(gv, 0);
        if vals[init].ty != gt { vf_fail("Global variable initializer type does not match global variable type!"); vf_wv(gv); return; }
        if !vf_ty_sized(vals[init].ty) { vf_fail("Global variable initializer must be sized"); vf_wv(gv); return; }
        vf_visit_cexprs(init);
        if vf_linkage(gv) == LK_COMMON {
            if !is_null_value(init) { vf_fail("'common' global must have a zero initializer!"); vf_wv(gv); return; }
            if globs[g].is_const != 0 { vf_fail("'common' global may not be marked constant!"); vf_wv(gv); return; }
            if globs[g].comdat >= 0 { vf_fail("'common' global may not be in a Comdat!"); vf_wv(gv); return; }
        }
    }
    let nm = val_name(gv);
    if nm == "llvm.global_ctors" || nm == "llvm.global_dtors" {
        if has_init && vf_linkage(gv) != LK_APPENDING { vf_fail("invalid linkage for intrinsic global variable"); vf_wv(gv); return; }
        if has_uses(gv) { vf_fail("invalid uses of intrinsic global variable"); vf_wv(gv); return; }
        if ty_is_array(gt) {
            let st = ty_elem(gt);
            let ok = ty_is_struct(st) && (types[st].cnt == 2 || types[st].cnt == 3) && ty_kind(ty_field(st, 0)) == TK_INT &&
                ty_bits(ty_field(st, 0)) == 32 && ty_field(st, 1) == ty_ptr(dl_prog_as as i64);
            if !ok { vf_fail("wrong type for intrinsic global variable"); vf_wv(gv); return; }
            if types[st].cnt != 3 { vf_fail("the third field of the element type is mandatory, specify ptr null to migrate from the obsoleted 2-field form"); return; }
            if ty_kind(ty_field(st, 2)) != TK_PTR { vf_fail("wrong type for intrinsic global variable"); vf_wv(gv); return; }
        }
        if has_init && vals[op(gv, 0)].kind == VK_CARRAY {
            let init = op(gv, 0);
            for i in nops(init) {
                let s = op(init, i);
                if vals[s].kind != VK_CSTRUCT || nops(s) != 3 { continue; }
                if vals[op(s, 1)].kind == VK_PTRAUTH { vf_fail("signing of ctors/dtors should be requested via module flags"); return; }
            }
        }
    }
    if nm == "llvm.used" || nm == "llvm.compiler.used" {
        if has_init && vf_linkage(gv) != LK_APPENDING { vf_fail("invalid linkage for intrinsic global variable"); vf_wv(gv); return; }
        if has_uses(gv) { vf_fail("invalid uses of intrinsic global variable"); vf_wv(gv); return; }
        if ty_is_array(gt) {
            if ty_kind(ty_elem(gt)) != TK_PTR { vf_fail("wrong type for intrinsic global variable"); vf_wv(gv); return; }
            if has_init {
                let init = op(gv, 0);
                if vals[init].kind != VK_CARRAY { vf_fail("wrong initializer for intrinsic global variable"); vf_wv(init); return; }
                for i in nops(init) {
                    let v = vf_strip_casts(op(init, i), false);
                    let vk = vals[v].kind;
                    if !(vk == VK_GVAR || vk == VK_FUNC || vk == VK_ALIAS) { vf_fail(str("invalid ", nm, " member")); vf_wv(v); return; }
                    if vals[v].name < 0 { vf_fail(str("members of ", nm, " must be named")); vf_wv(v); return; }
                }
            }
        }
    }
    // !dbg attachments
    for j in globs[g].nmd {
        if md_att[globs[g].md + 2 * j] != 0 { continue; }
        let m = md_att[globs[g].md + 2 * j + 1];
        if m >= 0 && mds[m].kind == MK_DI && di_kind(m) == DIK_GLOBALVAREXPR { vf_visit_di_gve(m); }
        else { vf_fail_di("!dbg attachment of global variable must be a DIGlobalVariableExpression"); return; }
    }
    if vf_ty_scalable_any(gt) { vf_fail("Globals cannot contain scalable types"); vf_wv(gv); return; }
    if vf_ty_contains_nonglobal_text(gt) { vf_fail(str("Global @", nm, " has illegal target extension type")); vf_wt(gt); return; }
    if vf_ty_sized(gt) {
        let bits = dl_ptr(globs[g].addrspace as i64).bits;
        let sz = dl_alloc_size(gt);
        if bits < 64 && (sz as u64) >= ((1 as u64) << (bits as u64)) {
            vf_fail("Global variable is too large to fit into the address space"); vf_wv(gv); vf_wt(gt); return;
        }
    }
    if !has_init { vf_visit_global_value(gv); return; }
    vf_visit_cexprs(op(gv, 0));
    vf_visit_global_value(gv);
}

// Type::containsNonGlobalTargetExtType / containsNonLocalTargetExtType: no target type here has those properties
// disallowed except the ones LLVM names (TargetExtType::CanBeGlobal / CanBeLocal).
recursive fn vf_ty_contains_text_prop(t: i32, global: bool) -> bool {
    let k = ty_kind(t);
    if k == TK_TARGETEXT {
        let nm = sbytes(types[t].name);
        // getTargetTypeInfo: "spirv.*" (CanBeGlobal not set), "aarch64.svcount" (scalable), "riscv.vector.tuple",
        // "amdgcn.named.barrier" (CanBeLocal not set)
        if global { return starts_with(nm, "spirv.") || nm == "aarch64.svcount" || nm == "riscv.vector.tuple" || nm == "amdgcn.named.barrier" && false; }
        return nm == "amdgcn.named.barrier";
    }
    if k == TK_ARRAY || k == TK_FVEC || k == TK_SVEC { return vf_ty_contains_text_prop(ty_elem(t), global); }
    if k == TK_STRUCT && (types[t].flags & TF_OPAQUE) == 0 {
        for i in types[t].cnt { if vf_ty_contains_text_prop(ty_field(t, i), global) { return true; } }
    }
    return false;
}
fn vf_ty_contains_nonglobal_text(t: i32) -> bool { vf_ty_contains_text_prop(t, true) }
fn vf_ty_contains_nonlocal_text(t: i32) -> bool { vf_ty_contains_text_prop(t, false) }

var vf_alias_visited: i32[>..<];

recursive fn vf_aliasee_sub(ga: i32, c: i32) -> bool {
    // returns false when a Check failed (stop)
    if vf_linkage(ga) == LK_AVAILABLE_EXTERNALLY {
        if !(is_global(c) && vf_linkage(c) == LK_AVAILABLE_EXTERNALLY) {
            vf_fail("available_externally alias must point to available_externally global value"); vf_wv(ga); return false;
        }
    }
    if is_global(c) {
        if vf_linkage(ga) != LK_AVAILABLE_EXTERNALLY {
            if vf_is_decl_for_linker(c) { vf_fail("Alias must point to a definition"); vf_wv(ga); return false; }
        }
        if vals[c].kind == VK_ALIAS {
            for x in vf_alias_visited { if x == c { vf_fail("Aliases cannot form a cycle"); vf_wv(ga); return false; } }
            vf_alias_visited.push(c);
            if vf_is_interposable(c) { vf_fail("Alias cannot point to an interposable alias"); vf_wv(ga); return false; }
        } else {
            return true;
        }
    }
    if vals[c].kind == VK_CEXPR { vf_visit_cexprs(c); }
    for i in nops(c) {
        let v = op(c, i);
        if vals[v].kind == VK_ALIAS { if nops(v) > 0 && !vf_aliasee_sub(ga, op(v, 0)) { return false; } }
        else if is_constant(v) { if !vf_aliasee_sub(ga, v) { return false; } }
    }
    return true;
}

fn vf_visit_global_alias(ga: i32) {
    let lk = vf_linkage(ga);
    // GlobalAlias::isValidLinkage: external, internal, private, weak, linkonce, available_externally
    let ok = lk == LK_EXTERNAL || lk == LK_INTERNAL || lk == LK_PRIVATE || lk == LK_WEAK_ANY || lk == LK_WEAK_ODR ||
        lk == LK_LINKONCE_ANY || lk == LK_LINKONCE_ODR || lk == LK_AVAILABLE_EXTERNALLY;
    if !ok { vf_fail("Alias should have private, internal, linkonce, weak, linkonce_odr, weak_odr, external, or available_externally linkage!"); vf_wv(ga); return; }
    if nops(ga) == 0 { vf_fail("Aliasee cannot be NULL!"); vf_wv(ga); return; }
    let a = op(ga, 0);
    if vals[ga].ty != vals[a].ty { vf_fail("Alias and aliasee types should match!"); vf_wv(ga); return; }
    if !(is_global(a) || vals[a].kind == VK_CEXPR) { vf_fail("Aliasee should be either GlobalValue or ConstantExpr"); vf_wv(ga); return; }
    vf_alias_visited.clear();
    vf_alias_visited.push(ga);
    if !vf_aliasee_sub(ga, a) { return; }
    vf_visit_global_value(ga);
}

fn vf_visit_global_ifunc(gi: i32) {
    vf_visit_global_value(gi);
    let g = glob_of(gi);
    for j in globs[g].nmd {
        let kind = md_att[globs[g].md + 2 * j];
        if kind == 0 { vf_fail_di("an ifunc may not have a !dbg attachment"); vf_wv(gi); return; }
        if kind == md_kind_id("prof") { vf_fail("an ifunc may not have a !prof attachment"); vf_wv(gi); return; }
        vf_visit_md_node(md_att[globs[g].md + 2 * j + 1], false);
    }
    let lk = vf_linkage(gi);
    let ok = lk == LK_EXTERNAL || lk == LK_INTERNAL || lk == LK_PRIVATE || lk == LK_WEAK_ANY || lk == LK_WEAK_ODR ||
        lk == LK_LINKONCE_ANY || lk == LK_LINKONCE_ODR;
    if !ok { vf_fail("IFunc should have private, internal, linkonce, weak, linkonce_odr, weak_odr, or external linkage!"); vf_wv(gi); return; }
    let r0 = op(gi, 0);
    let r = vf_strip_casts(r0, true);
    if vals[r].kind != VK_FUNC { vf_fail("IFunc must have a Function resolver"); vf_wv(gi); return; }
    if vf_is_decl_for_linker(r) { vf_fail("IFunc resolver must be a definition"); vf_wv(gi); return; }
    if ty_kind(ty_fn_ret(globs[glob_of(r)].vty)) != TK_PTR { vf_fail("IFunc resolver must return a pointer"); vf_wv(gi); return; }
    if vals[r0].ty != ty_ptr(globs[g].addrspace as i64) { vf_fail("IFunc resolver has incorrect type"); vf_wv(gi); return; }
}

// visitConstantExprsRecursively
fn vf_visit_cexprs(entry: i32) {
    if nops(entry) == 0 { return; }
    if !vf_mark(vf_cexpr_seen, entry, vf_run) { return; }
    var stack: i32[>..<] = [];
    stack.push(entry);
    while stack.len > 0 {
        let c = stack[stack.len - 1];
        stack.resize(stack.len - 1);
        let k = vals[c].kind;
        if k == VK_CEXPR {
            let o = csts[vals[c].sub].op as i64;
            if o == OP_BITCAST {
                // visitConstantExpr / visitConstantPtrAuth are visit methods: the walk goes on after a failure
                if !vf_cast_is_valid_bitcast(vals[op(c, 0)].ty, vals[c].ty) { vf_fail("Invalid bitcast"); vf_wv(c); }
            } else if o == OP_PTRTOADDR {
                let _ = vf_check_ptrtoaddr(vals[op(c, 0)].ty, vals[c].ty, c);
            }
        }
        if k == VK_PTRAUTH { let _ = vf_visit_ptrauth(c); }
        if is_global(c) { continue; }
        for i in nops(c) {
            let oc = op(c, i);
            if oc < 0 || !is_constant(oc) { continue; }
            if !vf_mark(vf_cexpr_seen, oc, vf_run) { continue; }
            stack.push(oc);
        }
    }
}

fn vf_visit_ptrauth(c: i32) -> bool {
    // ConstantPtrAuth operands: pointer, key, discriminator, address discriminator, deactivation symbol
    let p = op(c, 0);
    if !vf_ty_is_ptr(vals[p].ty) { vf_fail("signed ptrauth constant base pointer must have pointer type"); return false; }
    if vals[c].ty != vals[p].ty { vf_fail("signed ptrauth constant must have same type as its base pointer"); return false; }
    if vf_cint_bits(op(c, 1)) != 32 { vf_fail("signed ptrauth constant key must be i32 constant integer"); return false; }
    if !vf_ty_is_ptr(vals[op(c, 3)].ty) { vf_fail("signed ptrauth constant address discriminator must be a pointer"); return false; }
    if vf_cint_bits(op(c, 2)) != 64 { vf_fail("signed ptrauth constant discriminator must be i64 constant integer"); return false; }
    if nops(c) > 4 {
        let d = op(c, 4);
        if !vf_ty_is_ptr(vals[d].ty) { vf_fail("signed ptrauth constant deactivation symbol must be a pointer"); return false; }
        if !(is_global(d) || vals[d].kind == VK_CNULL) { vf_fail("signed ptrauth constant deactivation symbol must be a global value or null"); return false; }
    }
    return true;
}

// CastInst::castIsValid(BitCast, SrcTy, DstTy)
fn vf_cast_is_valid_bitcast(st: i32, dt: i32) -> bool {
    if !vf_ty_first_class(st) || !vf_ty_first_class(dt) { return false; }
    if ty_is_aggregate(st) || ty_is_aggregate(dt) { return false; }
    let sp = vf_ty_is_ptr(ty_scalar(st));
    let dp = vf_ty_is_ptr(ty_scalar(dt));
    let sbyte = ty_kind(ty_scalar(st)) == TK_BYTE;
    let dbyte = ty_kind(ty_scalar(dt)) == TK_BYTE;
    if (sp && dbyte) || (sbyte && dp) { return true; }
    if sp != dp { return false; }
    if !sp {
        // getPrimitiveSizeInBits: a TypeSize (scalable flag included)
        let ssc = vf_ty_scalable(st);
        let dsc = vf_ty_scalable(dt);
        return vf_prim_bits(st) == vf_prim_bits(dt) && (ssc == dsc || vf_prim_bits(st) == 0);
    }
    if types[ty_scalar(st)].n != types[ty_scalar(dt)].n { return false; }
    let sv = ty_is_vector(st);
    let dv = ty_is_vector(dt);
    if sv && dv { return types[st].cnt == types[dt].cnt && vf_ty_scalable(st) == vf_ty_scalable(dt); }
    if sv { return types[st].cnt == 1 && !vf_ty_scalable(st); }
    if dv { return types[dt].cnt == 1 && !vf_ty_scalable(dt); }
    return true;
}
recursive fn vf_prim_bits(t: i32) -> i64 {
    let k = ty_kind(t);
    if ty_is_vector(t) { return vf_prim_bits(ty_elem(t)) * types[t].cnt; }
    if k == TK_INT || k == TK_BYTE { return ty_bits(t); }
    if k == TK_HALF || k == TK_BFLOAT { return 16; }
    if k == TK_FLOAT { return 32; }
    if k == TK_DOUBLE { return 64; }
    if k == TK_X86_FP80 { return 80; }
    if k == TK_FP128 || k == TK_PPC_FP128 { return 128; }
    if k == TK_X86_AMX { return 8192; }
    return 0;
}

fn vf_check_ptrtoaddr(st: i32, dt: i32, v: i32) -> bool {
    if !vf_ty_is_ptr_or_ptrvec(st) { vf_fail("PtrToAddr source must be pointer"); vf_wv(v); return false; }
    if !vf_ty_is_int_or_intvec(dt) { vf_fail("PtrToAddr result must be integral"); vf_wv(v); return false; }
    if ty_is_vector(st) != ty_is_vector(dt) { vf_fail("PtrToAddr type mismatch"); vf_wv(v); return false; }
    if ty_is_vector(st) && (types[st].cnt != types[dt].cnt || vf_ty_scalable(st) != vf_ty_scalable(dt)) {
        vf_fail("PtrToAddr vector length mismatch"); vf_wv(v); return false;
    }
    let ab = dl_ptr(types[ty_scalar(st)].n as i64).idx;
    let at = ty_int(ab);
    let want = if ty_is_vector(st) { ty_vector(at, types[st].cnt, vf_ty_scalable(st)) } else { at };
    if want != dt { vf_fail("PtrToAddr result must be address width"); vf_wv(v); return false; }
    return true;
}

fn vf_visit_comdat() {
    // isOSBinFormatCOFF only (windows triples)
    let tt = modules[cur_module].triple;
    if tt < 0 { return; }
    let ts = sbytes(tt);
    if !(contains_bytes(ts, "windows") || contains_bytes(ts, "win32") || contains_bytes(ts, "mingw") || contains_bytes(ts, "cygwin")) { return; }
    if contains_bytes(ts, "-elf") || contains_bytes(ts, "macho") { return; }
    for c in comdats {
        let gv = symtab_lookup(modules[cur_module].symtab, c.name);
        if gv >= 0 && vf_linkage(gv) == LK_PRIVATE { vf_fail("comdat global value has private linkage"); vf_wv(gv); return; }
    }
}

fn contains_bytes(s: const u8[:], p: const u8[:]) -> bool { find(s, p) >= 0 }

fn vf_named_md(name: const u8[:]) -> i64 {
    for nm, i in named_mds { if nm.module == cur_module && sbytes(nm.name) == name { return i as i64; } }
    return -1;
}

fn vf_visit_module_idents(name: const u8[:], what: const u8[:]) {
    let k = vf_named_md(name);
    if k < 0 { return; }
    let nm = named_mds[k];
    for i in nm.nops {
        let n = md_ops[nm.ops + i];
        if vf_nops(n) != 1 { vf_fail(str("incorrect number of operands in ", what, " metadata")); vf_wm(n); return; }
        if !vf_is_string(md_op(n, 0)) {
            vf_fail(str("invalid value for ", what, " metadata entry operand(the operand should be a string)")); vf_wm(md_op(n, 0)); return;
        }
    }
}

fn vf_visit_module_errno_tbaa() {
    let k = vf_named_md("llvm.errno.tbaa");
    if k < 0 { return; }
    let nm = named_mds[k];
    if nm.nops < 1 {
        vf_fail("llvm.errno.tbaa must have at least one operand");
        vf_write_named_md(k);
        return;
    }
    for i in nm.nops { let _ = vf_visit_tbaa(-1, md_ops[nm.ops + i]); }
}

// ---------------------------------------------------------------------------------------------
// Module flags

fn vf_visit_module_flags() {
    let k = vf_named_md("llvm.module.flags");
    if k < 0 { return; }
    let nm = named_mds[k];
    var seen_ids: i32[>..<] = [];     // pairs (MDString, flag node)
    var reqs: i32[>..<] = [];
    var pauth_plat = false;
    var pauth_ver = false;
    var init_fini: u64 = 0;
    var init_fini_addr: u64 = 0;
    for i in nm.nops {
        let mdn = md_ops[nm.ops + i];
        vf_visit_module_flag(mdn, seen_ids, reqs);
        if vf_nops(mdn) != 3 { continue; }
        let fname = md_op(mdn, 1);
        if !vf_is_string(fname) { continue; }
        let s = vf_mdstr(fname);
        let names: const u8[:][] = ["aarch64-elf-pauthabi-platform", "aarch64-elf-pauthabi-version", "ptrauth-init-fini", "ptrauth-init-fini-address-discrimination"];
        for j in 4 {
            if s != names[j] { continue; }
            let c = vf_md_cint(md_op(mdn, 2));
            if c < 0 { vf_fail(str(names[j], ": module flag expects integer value")); break; }
            let v = cint_lo(c);
            if j == 0 { pauth_plat = true; } else if j == 1 { pauth_ver = true; } else if j == 2 { init_fini = v; } else { init_fini_addr = v; }
            break;
        }
    }
    if init_fini > 1 { vf_fail("ptrauth-init-fini must be 0 or 1"); return; }
    if init_fini_addr > 1 { vf_fail("ptrauth-init-fini-address-discrimination must be 0 or 1, if set"); return; }
    if init_fini_addr != 0 && init_fini == 0 { vf_fail("ptrauth-init-fini-address-discrimination module flag requires ptrauth-init-fini"); return; }
    if pauth_plat != pauth_ver { vf_fail("either both or no 'aarch64-elf-pauthabi-platform' and 'aarch64-elf-pauthabi-version' module flags must be present"); }
    for r in reqs {
        let flag = md_op(r, 0);
        let want = md_op(r, 1);
        var opn: i32 = -1;
        for j in seen_ids.len / 2 { if seen_ids[2 * j] == flag { opn = seen_ids[2 * j + 1]; break; } }
        if opn < 0 { vf_fail("invalid requirement on flag, flag is not present in module"); vf_wm(flag); continue; }
        if md_op(opn, 2) != want { vf_fail("invalid requirement on flag, flag does not have the required value"); vf_wm(flag); continue; }
    }
}

fn vf_visit_module_flag(opn: i32, seen_ids: i32[>..<]&, reqs: i32[>..<]&) {
    if vf_nops(opn) != 3 { vf_fail("incorrect number of operands in module flag"); vf_wm(opn); return; }
    // Module::isValidModFlagBehavior: ConstantInt in [Error=1, AppendUnique=6] plus Min=8? (ModFlagBehaviorFirstVal..LastVal)
    let b = md_op(opn, 0);
    let bc = vf_md_cint(b);
    var mfb: i64 = 0;
    if bc >= 0 && vf_cint_bits(bc) <= 64 { mfb = cint_lo(bc) as! i64; }
    let valid = bc >= 0 && mfb >= 1 && mfb <= 8;
    if !valid {
        if bc < 0 { vf_fail("invalid behavior operand in module flag (expected constant integer)"); vf_wm(b); return; }
        vf_fail("invalid behavior operand in module flag (unexpected constant)"); vf_wm(b); return;
    }
    let id = md_op(opn, 1);
    if !vf_is_string(id) { vf_fail("invalid ID operand in module flag (expected metadata string)"); vf_wm(id); return; }
    let v = md_op(opn, 2);
    // 1 Error, 2 Warning, 3 Require, 4 Override, 5 Append, 6 AppendUnique, 7 Max, 8 Min
    if mfb == 8 {
        let c = vf_md_cint(v);
        var nonneg = c >= 0;
        if c >= 0 { let bw = vf_cint_bits(c); if bw <= 64 { nonneg = ((cint_lo(c) >> ((bw - 1) as u64)) & 1) == 0; } }
        if !nonneg { vf_fail("invalid value for 'min' module flag (expected constant non-negative integer)"); vf_wm(v); return; }
    } else if mfb == 7 {
        if vf_md_cint(v) < 0 { vf_fail("invalid value for 'max' module flag (expected constant integer)"); vf_wm(v); return; }
    } else if mfb == 3 {
        if !(vf_is_node(v) && vf_nops(v) == 2) { vf_fail("invalid value for 'require' module flag (expected metadata pair)"); vf_wm(v); return; }
        if !vf_is_string(md_op(v, 0)) { vf_fail("invalid value for 'require' module flag (first value operand should be a string)"); vf_wm(md_op(v, 0)); return; }
        reqs.push(v);
    } else if mfb == 5 || mfb == 6 {
        if !vf_is_node(v) { vf_fail("invalid value for 'append'-type module flag (expected a metadata node)"); vf_wm(v); return; }
    }
    if mfb != 3 {
        for j in seen_ids.len / 2 {
            if seen_ids[2 * j] == id { vf_fail("module flag identifiers must be unique (or of 'require' type)"); vf_wm(id); return; }
        }
        seen_ids.push(id);
        seen_ids.push(opn);
    }
    let s = vf_mdstr(id);
    if s == "wchar_size" { if vf_md_cint(v) < 0 { vf_fail("wchar_size metadata requires constant integer argument"); return; } }
    if s == "Linker Options" { if vf_named_md("llvm.linker.options") < 0 { vf_fail("'Linker Options' named metadata no longer supported"); return; } }
    if s == "SemanticInterposition" { if vf_md_cint(v) < 0 { vf_fail("SemanticInterposition metadata requires constant integer argument"); return; } }
    if s == "CG Profile" {
        for j in vf_nops(v) { vf_visit_cg_profile_entry(md_op(v, j)); }
    }
}

fn vf_visit_cg_profile_entry(m: i32) {
    if !(vf_is_node(m) && vf_nops(m) == 3) { vf_fail("expected a MDNode triple"); vf_wm(m); return; }
    for j in 2 {
        let f = md_op(m, j);
        if f < 0 { continue; }
        if !(vf_is_vam(f) && vals[vf_strip_casts(mds[f].extra, false)].kind == VK_FUNC) { vf_fail("expected a Function or null"); vf_wm(f); return; }
    }
    let c = md_op(m, 2);
    if !(vf_is_cam(c) && ty_is_int(vals[mds[c].extra].ty)) { vf_fail("expected an integer constant"); vf_wm(c); return; }
}

// ---------------------------------------------------------------------------------------------
// Range-like metadata (!range, !absolute_symbol, !noalias.addrspace). kind: 0 range, 1 absolute_symbol, 2 noalias.addrspace

fn vf_verify_range_like(v: i32, rng: i32, ty: i32, kind: i64) {
    let mark = ap_mark();
    vf_verify_range_like_ap(v, rng, ty, kind);
    ap_release(mark);
}
fn vf_verify_range_like_ap(v: i32, rng: i32, ty: i32, kind: i64) {
    let n = vf_nops(rng);
    if n % 2 != 0 { vf_fail("Unfinished range!"); vf_wm(rng); return; }
    let nr = n / 2;
    if nr < 1 { vf_fail("It should have at least one range!"); vf_wm(rng); return; }
    var last_lo = ap_zero(1);
    var last_hi = ap_zero(1);
    for i in nr {
        let lo = vf_md_cint(md_op(rng, 2 * i));
        if lo < 0 { vf_fail("The lower limit must be an integer!"); return; }
        let hi = vf_md_cint(md_op(rng, 2 * i + 1));
        if hi < 0 { vf_fail("The upper limit must be an integer!"); return; }
        if vals[hi].ty != vals[lo].ty { vf_fail("Range pair types must match!"); vf_wv(v); return; }
        if kind == 2 {
            if !(ty_is_int(vals[hi].ty) && ty_bits(vals[hi].ty) == 32) { vf_fail("noalias.addrspace type must be i32!"); vf_wv(v); return; }
        } else {
            if vals[hi].ty != ty_scalar(ty) { vf_fail("Range types must match instruction type!"); vf_wv(v); return; }
        }
        let lv = ci_ap(lo);
        let hv = ci_ap(hi);
        let same = ap_eq(lv, hv);
        if same && !ap_is_all_ones(lv) && !ap_is_zero(lv) { vf_fail("The upper and lower limits cannot be the same value"); vf_wv(v); return; }
        // ConstantRange(Low, High): Low == High means full (max) or empty (min) set
        let empty = same && ap_is_zero(lv);
        let full = same && ap_is_all_ones(lv);
        if empty || (kind != 1 && full) { vf_fail("Range must not be empty!"); vf_wm(rng); return; }
        if i != 0 {
            if !vf_cr_disjoint(lv, hv, last_lo, last_hi) { vf_fail("Intervals are overlapping"); vf_wm(rng); return; }
            if !ap_sgt(lv, last_lo) { vf_fail("Intervals are not in order"); vf_wm(rng); return; }
            if ap_eq(hv, last_lo) || ap_eq(lv, last_hi) { vf_fail("Intervals are contiguous"); vf_wm(rng); return; }
        }
        last_lo = lv;
        last_hi = hv;
    }
    if nr > 2 {
        let fl = ci_ap(vf_md_cint(md_op(rng, 0)));
        let fh = ci_ap(vf_md_cint(md_op(rng, 1)));
        if !vf_cr_disjoint(fl, fh, last_lo, last_hi) { vf_fail("Intervals are overlapping"); vf_wm(rng); return; }
        if ap_eq(fh, last_lo) || ap_eq(fl, last_hi) { vf_fail("Intervals are contiguous"); vf_wm(rng); return; }
    }
}

// ConstantRange(a).intersectWith(ConstantRange(b)).isEmptySet() for two non-empty ranges [lo, hi) mod 2^bw
fn vf_cr_disjoint(alo: AP, ahi: AP, blo: AP, bhi: AP) -> bool {
    // a range contains x iff (x - lo) mod 2^n < (hi - lo) mod 2^n (full set when lo == hi)
    if ap_eq(alo, ahi) || ap_eq(blo, bhi) { return false; }
    // they intersect iff one's lower bound is in the other
    if ap_ult(ap_sub(blo, alo), ap_sub(ahi, alo)) { return false; }
    if ap_ult(ap_sub(alo, blo), ap_sub(bhi, blo)) { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Functions (visitFunction)

fn vf_visit_function(f: i32) {
    vf_visit_global_value(f);
    let g = glob_of(f);
    let ft = globs[g].vty;
    let nargs = func_nargs(f);
    if vf_linkage(f) == LK_COMMON { vf_fail("Functions may not have common linkage"); vf_wv(f); return; }
    if ty_fn_nparams(ft) != nargs { vf_fail("# formal arguments must match # of arguments for function type!"); vf_wv(f); vf_wt(ft); return; }
    let rt = ty_fn_ret(ft);
    if !(vf_ty_first_class(rt) || rt == T_VOID || ty_is_struct(rt)) { vf_fail("Functions cannot return aggregate values!"); vf_wv(f); return; }
    let al = globs[g].attrs;
    // hasStructRetAttr: sret on param 0 or 1
    let has_sret = aset_has(alist_param(al, 0), AK_StructRet) || aset_has(alist_param(al, 1), AK_StructRet);
    if has_sret && rt != T_VOID { vf_fail("Invalid struct return type!"); vf_wv(f); return; }
    if globs[g].align != 0 && (globs[g].align as i64) - 1 > 32 { vf_fail("huge alignment values are unsupported"); vf_wv(f); return; }
    if alists[al].n as i64 > ty_fn_nparams(ft) + 2 { vf_fail("Attribute after last parameter!"); vf_wv(f); return; }
    let is_intr = vf_is_intrinsic(f);
    vf_verify_function_attrs(ft, al, f, is_intr, false);
    if aset_has(alist_fn(al), AK_Builtin) { vf_fail("Attribute 'builtin' can only be applied to a callsite."); vf_wv(f); return; }
    for j in alists[al].n { if aset_has(alist_runs[alists[al].at + j], AK_ElementType) { vf_fail("Attribute 'elementtype' can only be applied to a callsite."); vf_wv(f); return; } }
    if aset_has(alist_fn(al), AK_Naked) {
        for j in nargs { let a = func_arg(f, j); if has_uses(a) { vf_fail("cannot use argument of naked function"); vf_wv(a); return; } }
    }
    let cc = globs[g].cc as i64;
    if !vf_check_cc(f, ft, al, cc) { return; }
    for j in nargs {
        let a = func_arg(f, j);
        let at = vals[a].ty as i32;
        if at != ty_fn_param(ft, j) { vf_fail("Argument value does not match function argument type!"); vf_wv(a); vf_wt(ty_fn_param(ft, j)); return; }
        if !vf_ty_first_class(at) { vf_fail("Function arguments must have first-class types!"); vf_wv(a); return; }
        if !is_intr {
            if ty_kind(at) == TK_METADATA { vf_fail("Function takes metadata but isn't an intrinsic"); vf_wv(a); vf_wv(f); return; }
            if vf_ty_is_token_like(at) { vf_fail("Function takes token but isn't an intrinsic"); vf_wv(a); vf_wv(f); return; }
            if ty_kind(at) == TK_X86_AMX { vf_fail("Function takes x86_amx but isn't an intrinsic"); vf_wv(a); vf_wv(f); return; }
        }
        if aset_has(alist_param(al, j), AK_SwiftError) { if !vf_verify_swifterror_value(a) { return; } }
    }
    if !is_intr {
        if vf_ty_is_token_like(rt) { vf_fail("Function returns a token but isn't an intrinsic"); vf_wv(f); return; }
        if ty_kind(rt) == TK_X86_AMX { vf_fail("Function returns a x86_amx but isn't an intrinsic"); vf_wv(f); return; }
    }
    if !vf_verify_function_metadata(f) { return; }
    let kprof = md_kind_id("prof");
    if func_is_decl(f) {
        for j in globs[g].nmd {
            let kind = md_att[globs[g].md + 2 * j];
            let m = md_att[globs[g].md + 2 * j + 1];
            if kind == 0 && mds[m].distinct != 0 { vf_fail_di("function declaration may only have a unique !dbg attachment"); vf_wv(f); return; }
            if kind == kprof { vf_fail("function declaration may not have a !prof attachment"); vf_wv(f); return; }
            vf_visit_md_node(m, true);
        }
        if globs[g].has_personality != 0 { vf_fail("Function declaration shouldn't have a personality routine"); vf_wv(f); return; }
    } else {
        if is_intr { vf_fail("llvm intrinsics cannot be defined!"); vf_wv(f); return; }
        let entry = func_entry(f);
        if pred_count(entry) != 0 { vf_fail("Entry block to function must not have predecessors!"); vf_wv(entry); return; }
        // blockaddress of the entry block used by a constant
        var u = vals[entry].first_use;
        while u >= 0 {
            let user = uses[u].user;
            if vals[user].kind == VK_BLOCKADDR && vf_cexpr_used(user) { vf_fail("blockaddress may not be used with the entry block!"); vf_wv(entry); return; }
            u = uses[u].next;
        }
        var ndbg = 0;
        var nprof = 0;
        var nkcfi = 0;
        let kkcfi = md_kind_id("kcfi_type");
        for j in globs[g].nmd {
            let kind = md_att[globs[g].md + 2 * j];
            let m = md_att[globs[g].md + 2 * j + 1];
            var allow = false;
            if kind == 0 {
                ndbg++;
                if ndbg != 1 { vf_fail_di("function must have a single !dbg attachment"); vf_wv(f); vf_wm(m); return; }
                if !(mds[m].kind == MK_DI && di_kind(m) == DIK_SUBPROGRAM) { vf_fail_di("function !dbg attachment must be a subprogram"); vf_wv(f); vf_wm(m); return; }
                if mds[m].distinct == 0 { vf_fail_di("function definition may only have a distinct !dbg attachment"); vf_wv(f); return; }
                while vf_sp_attached.len <= m { vf_sp_attached.push(-1); vf_sp_run.push(0); }
                if vf_sp_run[m] == vf_run && vf_sp_attached[m] != f { vf_fail_di("DISubprogram attached to more than one function"); vf_wm(m); vf_wv(f); return; }
                vf_sp_run[m] = vf_run;
                vf_sp_attached[m] = f;
                allow = true;
            } else if kind == kprof {
                nprof++;
                if nprof != 1 { vf_fail("function must have a single !prof attachment"); vf_wv(f); vf_wm(m); return; }
            } else if kind == kkcfi {
                nkcfi++;
                if nkcfi != 1 { vf_fail("function must have a single !kcfi_type attachment"); vf_wv(f); vf_wm(m); return; }
            }
            vf_visit_md_node(m, allow);
        }
    }
    // intrinsic address taken (hasAddressTaken with IgnoreCallbackUses=false, IgnoreAssumeLikeCalls=true,
    // IgnoreLLVMUsed=false, IgnoreARCAttachedCall=true)
    if is_intr {
        var u = vals[f].first_use;
        while u >= 0 {
            let user = uses[u].user;
            let ui = u - vals[user].ops;
            var ok = false;
            if vals[user].kind == VK_INST && is_call_base_op(iop(user)) {
                // IgnoreAssumeLikeCalls: an IntrinsicInst (a direct CallInst) of an assume-like intrinsic
                let cf = vf_called_function(user);
                let aid = if iop(user) == OP_CALL && cf >= 0 { func_iid(cf) } else { 0 };
                if aid == IID_assume || aid == IID_sideeffect || aid == IID_pseudoprobe || aid == IID_dbg_assign ||
                   aid == IID_dbg_declare || aid == IID_dbg_value || aid == IID_dbg_label || aid == IID_invariant_start ||
                   aid == IID_invariant_end || aid == IID_lifetime_start || aid == IID_lifetime_end ||
                   aid == IID_experimental_noalias_scope_decl || aid == IID_objectsize || aid == IID_ptr_annotation ||
                   aid == IID_var_annotation { ok = true; }
                // isCallee(&U) and the call's function type is F's (IgnoreCastedDirectCall=false)
                else if ui == nops(user) - 1 && insts[inst_of(user)].ty2 == ft { ok = true; }
                else if vf_is_attached_call_operand(user, ui as i64) { ok = true; }
            }
            // (a bitcast/addrspacecast operator whose users are all assume-like intrinsics is not ignored here:
            //  such casts of a Function don't survive parsing with opaque pointers)
            if !ok {
                vf_fail("Invalid user of intrinsic instruction!");
                vf_wv(user);
                return;
            }
            u = uses[u].next;
        }
    }
    let iid = func_iid(f);
    if iid != 0 {
        if !vf_check_intrinsic_signature(f, iid, ft) { return; }
    }
    let sp = dinfo_func_subprogram(f);
    vf_has_debug_info = sp >= 0;
    if !vf_has_debug_info { return; }
    vf_check_dbg_locs_lead_to_sp(f, sp);
}

// Constant::isConstantUsed for a blockaddress: some user that is not a dead constant
fn vf_cexpr_used(c: i32) -> bool { has_uses(c) }

fn vf_is_attached_call_operand(cb: i32, idx: i64) -> bool {
    for k in cb_nbundles(cb) {
        if sbytes(cb_bundle_tag(cb, k)) != "clang.arc.attachedcall" { continue; }
        let b = cb_bundle_begin(cb, k);
        if idx >= b && idx < b + cb_bundle_count(cb, k) { return true; }
    }
    return false;
}

// Calling-convention restrictions of visitFunction. Returns false when a check failed.
fn vf_check_cc(f: i32, ft: i32, al: i32, cc: i64) -> bool {
    let nargs = func_nargs(f);
    let vararg = ty_fn_vararg(ft);
    if cc == CC_X86_INTR {
        if !(nargs == 0 || aset_has(alist_param(al, 0), AK_ByVal)) { vf_fail("Calling convention parameter requires byval"); vf_wv(f); return false; }
        return true;
    }
    let amd_kernel = cc == CC_AMDGPU_KERNEL || cc == CC_SPIR_KERNEL || cc == CC_AMDGPU_CS_CHAIN || cc == CC_AMDGPU_CS_CHAIN_PRESERVE;
    let amd_shader = cc == CC_AMDGPU_VS || cc == CC_AMDGPU_HS || cc == CC_AMDGPU_GS || cc == CC_AMDGPU_PS || cc == CC_AMDGPU_CS;
    if amd_kernel || amd_shader {
        if amd_kernel && ty_fn_ret(ft) != T_VOID { vf_fail("Calling convention requires void return type"); vf_wv(f); return false; }
        let has_sret = aset_has(alist_param(al, 0), AK_StructRet) || aset_has(alist_param(al, 1), AK_StructRet);
        if has_sret { vf_fail("Calling convention does not allow sret"); vf_wv(f); return false; }
        if cc != CC_SPIR_KERNEL {
            for i in nargs {
                let s = alist_param(al, i);
                if aset_has(s, AK_ByVal) { vf_fail("Calling convention disallows byval"); vf_wv(f); return false; }
                if aset_has(s, AK_Preallocated) { vf_fail("Calling convention disallows preallocated"); vf_wv(f); return false; }
                if aset_has(s, AK_InAlloca) { vf_fail("Calling convention disallows inalloca"); vf_wv(f); return false; }
                if aset_has(s, AK_ByRef) {
                    if types[vals[func_arg(f, i)].ty].n as i64 == dl_alloca_addr_space { vf_fail("Calling convention disallows stack byref"); vf_wv(f); return false; }
                }
            }
        }
    }
    if amd_kernel || amd_shader || cc == CC_FAST || cc == CC_COLD || cc == CC_INTEL_OCL_BI || cc == CC_PTX_KERNEL || cc == CC_PTX_DEVICE {
        if vararg { vf_fail("Calling convention does not support varargs or perfect forwarding!"); vf_wv(f); return false; }
        return true;
    }
    if cc == CC_AMDGPU_GFX_WHOLE_WAVE {
        if !(nargs > 0 && ty_is_int(vals[func_arg(f, 0)].ty) && ty_bits(vals[func_arg(f, 0)].ty) == 1) {
            vf_fail("Calling convention requires first argument to be i1"); vf_wv(f); return false;
        }
        if aset_has(alist_param(al, 0), AK_InReg) { vf_fail("Calling convention requires first argument to not be inreg"); vf_wv(f); return false; }
        if vararg { vf_fail("Calling convention does not support varargs or perfect forwarding!"); vf_wv(f); return false; }
    }
    return true;
}

// The "!dbg attachments lead back to N" walk at the end of visitFunction.
fn vf_check_dbg_locs_lead_to_sp(f: i32, n: i32) {
    vf_seen_stamp++;
    let kloop = md_kind_id("llvm.loop");
    var b = func_first_block(f);
    while b >= 0 {
        var iv = block_first(b);
        while iv >= 0 {
            // VisitDebugLoc is a lambda: a failed check returns from it only
            let _ = vf_visit_debug_loc(f, n, iv, vf_inst_md(iv, 0));
            let lm = vf_inst_md(iv, kloop);
            if lm >= 0 && md_is_node(lm) {
                for i in 1..vf_nops(lm) {
                    let o = md_op(lm, i);
                    let _ = vf_visit_debug_loc(f, n, iv, if vf_is_node(o) { o } else { -1 });
                }
            }
            if vf_broken_di { return; }
            iv = inst_next(iv);
        }
        b = block_next(b);
    }
}

var vf_seen: i32[>..];
var vf_seen_stamp: i32 = 0;
fn vf_seen_insert(m: i32) -> bool { return vf_mark(vf_seen, m, vf_seen_stamp); }

// returns false if a Check (not CheckDI) failed and the walk must stop
fn vf_visit_debug_loc(f: i32, n: i32, iv: i32, node: i32) -> bool {
    if !vf_is_diloc(node) { return true; }
    if !vf_seen_insert(node) { return true; }
    let parent = vf_slot(node, "scope");
    if !(parent >= 0 && vf_is_local_scope(parent)) {
        vf_fail_di("DILocation's scope must be a DILocalScope"); vf_wm(n); vf_wv(f); vf_wv(iv); vf_wm(node); vf_wm(parent); return true;
    }
    let scope = vf_inlined_at_scope(node);
    if scope < 0 { vf_fail("Failed to find DILocalScope"); vf_wm(node); return false; }
    if !vf_seen_insert(scope) { return true; }
    let sp = vf_scope_subprogram(scope);
    if scope != sp && !vf_seen_insert(sp) { return true; }
    // DISubprogram::describes(F): F->getSubprogram() == SP (or a declaration of it)
    if !vf_sp_describes(sp, f) {
        vf_fail_di("!dbg attachment points at wrong subprogram for function"); vf_wm(n); vf_wv(f); vf_wv(iv); vf_wm(node); vf_wm(scope); vf_wm(sp);
    }
    return true;
}

fn vf_is_diloc(m: i32) -> bool { m >= 0 && mds[m].kind == MK_DI && di_kind(m) == DIK_LOCATION }
fn vf_is_di(m: i32, k: i64) -> bool { m >= 0 && mds[m].kind == MK_DI && di_kind(m) == k }
fn vf_is_local_scope(m: i32) -> bool {
    return vf_is_di(m, DIK_SUBPROGRAM) || vf_is_di(m, DIK_LEXICALBLOCK) || vf_is_di(m, DIK_LEXICALBLOCKFILE);
}
// DILocation::getInlinedAtScope: the scope of the outermost inlinedAt location
fn vf_inlined_at_scope(loc0: i32) -> i32 {
    var loc = loc0;
    var gcount = 0;
    loop {
        let ia = vf_slot(loc, "inlinedAt");
        if !vf_is_diloc(ia) { break; }
        loc = ia;
        gcount++;
        if gcount > 100000 { break; }
    }
    let s = vf_slot(loc, "scope");
    if s >= 0 && vf_is_local_scope(s) { return s; }
    return -1;
}
// DILocalScope::getSubprogram
fn vf_scope_subprogram(s0: i32) -> i32 {
    var s = s0;
    var gcount = 0;
    while s >= 0 && !vf_is_di(s, DIK_SUBPROGRAM) {
        if !(vf_is_di(s, DIK_LEXICALBLOCK) || vf_is_di(s, DIK_LEXICALBLOCKFILE)) { return -1; }
        s = vf_slot(s, "scope");
        gcount++;
        if gcount > 100000 { return -1; }
    }
    return s;
}
fn vf_sp_describes(sp: i32, f: i32) -> bool {
    if sp < 0 { return false; }
    let fsp = dinfo_func_subprogram(f);
    if fsp == sp { return true; }
    return false;
}

// verifyFunctionMetadata. Returns false when a Check failed.
fn vf_verify_function_metadata(f: i32) -> bool {
    let g = glob_of(f);
    let kprof = md_kind_id("prof");
    let kkcfi = md_kind_id("kcfi_type");
    let kwg = md_kind_id("reqd_work_group_size");
    for j in globs[g].nmd {
        let kind = md_att[globs[g].md + 2 * j];
        let m = md_att[globs[g].md + 2 * j + 1];
        if kind == kprof {
            if vf_nops(m) < 2 { vf_fail("!prof annotations should have no less than 2 operands"); vf_wm(m); return false; }
            if vf_op_is_str(m, 0, "unknown") { if !vf_verify_unknown_prof(m) { return false; } continue; }
            let o0 = md_op(m, 0);
            if o0 < 0 { vf_fail("first operand should not be null"); vf_wm(m); return false; }
            if !vf_is_string(o0) { vf_fail("expected string with name of the !prof annotation"); vf_wm(m); return false; }
            let pn = vf_mdstr(o0);
            if !(pn == "function_entry_count" || pn == "synthetic_function_entry_count") {
                vf_fail("first operand should be 'function_entry_count' or 'synthetic_function_entry_count'"); vf_wm(m); return false;
            }
            let o1 = md_op(m, 1);
            if o1 < 0 { vf_fail("second operand should not be null"); vf_wm(m); return false; }
            if !vf_is_cam(o1) { vf_fail("expected integer argument to function_entry_count"); vf_wm(m); return false; }
        } else if kind == kkcfi {
            if vf_nops(m) != 1 { vf_fail("!kcfi_type must have exactly one operand"); vf_wm(m); return false; }
            let o0 = md_op(m, 0);
            if o0 < 0 { vf_fail("!kcfi_type operand must not be null"); vf_wm(m); return false; }
            if !vf_is_cam(o0) { vf_fail("expected a constant operand for !kcfi_type"); vf_wm(m); return false; }
            let c = mds[o0].extra;
            if !(vals[c].kind == VK_CINT && ty_is_int(vals[c].ty)) { vf_fail("expected a constant integer operand for !kcfi_type"); vf_wm(m); return false; }
            if ty_bits(vals[c].ty) != 32 { vf_fail("expected a 32-bit integer constant operand for !kcfi_type"); vf_wm(m); return false; }
        } else if kind == kwg {
            if vf_nops(m) != 3 { vf_fail("reqd_work_group_size must have exactly three operands"); vf_wm(m); continue; }
            for i in 3 {
                let c = vf_md_cint(md_op(m, i));
                if c < 0 { vf_fail("reqd_work_group_size operands must be integer constants"); vf_wm(m); return false; }
            }
        }
    }
    return true;
}

fn vf_verify_unknown_prof(m: i32) -> bool {
    if vf_nops(m) != 2 { vf_fail("'unknown' !prof should have a single additional operand"); vf_wm(m); return false; }
    let pn = md_op(m, 1);
    if !vf_is_string(pn) { vf_fail("'unknown' !prof should have an additional operand of type string"); return false; }
    if vf_mdstr(pn).len == 0 { vf_fail("the 'unknown' !prof operand should not be an empty string"); return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Basic blocks

fn vf_visit_basic_block(bv: i32) {
    vf_bstamp++;
    vf_conv_visit_block();
    let first = block_first(bv);
    if block_terminator(bv) < 0 { vf_fail("Basic Block does not have terminator!"); vf_wv(bv); return; }
    if first >= 0 && iop(first) == OP_PHI {
        var preds: i32[>..<] = [];
        each_pred(bv) { p => preds.push(p); };
        sort(preds) { a, b => a < b };
        var pairs: i32[>..<] = [];   // (block, value)
        var pn = first;
        while pn >= 0 && iop(pn) == OP_PHI {
            let n = phi_nincoming(pn);
            if n != preds.len { vf_fail("PHINode should have one entry for each predecessor of its parent basic block!"); vf_wv(pn); return; }
            pairs.clear();
            for i in n { pairs.push(phi_block(pn, i)); pairs.push(phi_value(pn, i)); }
            // llvm::sort of (BasicBlock*, Value*) pairs: by block pointer, then value pointer. Pointers order like
            // allocation order; ids are allocation order here.
            vf_sort_pairs(pairs);
            for i in n {
                if i > 0 && pairs[2 * i] == pairs[2 * i - 2] && pairs[2 * i + 1] != pairs[2 * i - 1] {
                    vf_fail("PHI node has multiple entries for the same basic block with different incoming values!");
                    vf_wv(pn); vf_wv(pairs[2 * i]); vf_wv(pairs[2 * i + 1]); vf_wv(pairs[2 * i - 1]); return;
                }
                if pairs[2 * i] != preds[i] {
                    vf_fail("PHI node entries do not match predecessors!"); vf_wv(pn); vf_wv(pairs[2 * i]); vf_wv(preds[i]); return;
                }
            }
            pn = inst_next(pn);
        }
    }
    if block_has_trailing(bv) { vf_fail_di("Basic Block has trailing DbgRecords!"); vf_wv(bv); return; }
}

fn vf_sort_pairs(xs: i32[>..<]&) {
    let n = xs.len / 2;
    for i in 1..n {
        let a = xs[2 * i];
        let b = xs[2 * i + 1];
        var j = i;
        while j > 0 && (xs[2 * j - 2] > a || (xs[2 * j - 2] == a && xs[2 * j - 1] > b)) {
            xs[2 * j] = xs[2 * j - 2];
            xs[2 * j + 1] = xs[2 * j - 1];
            j--;
        }
        xs[2 * j] = a;
        xs[2 * j + 1] = b;
    }
}

// ---------------------------------------------------------------------------------------------
// Instructions

fn vf_visit(iv: i32) {
    vf_visit_dbg_records(iv);
    let o = iop(iv);
    if o == OP_BR || o == OP_UNREACHABLE { vf_visit_terminator(iv); return; }
    if o == OP_CLEANUPRET { vf_visit_cleanupret(iv); return; }
    if o == OP_CATCHRET { vf_visit_catchret(iv); return; }
    if o == OP_CATCHSWITCH { vf_visit_catchswitch(iv); return; }
    if o == OP_CATCHPAD { vf_visit_catchpad(iv); return; }
    if o == OP_CLEANUPPAD { vf_visit_cleanuppad(iv); return; }
    if o == OP_CONDBR {
        let c = op(iv, 0);
        if !(ty_is_int(vals[c].ty) && ty_bits(vals[c].ty) == 1) { vf_fail("Branch condition is not 'i1' type!"); vf_wv(iv); vf_wv(c); return; }
        vf_visit_terminator(iv); return;
    }
    if o == OP_RET { vf_visit_ret(iv); return; }
    if o == OP_SWITCH { vf_visit_switch(iv); return; }
    if o == OP_INDIRECTBR {
        if !vf_ty_is_ptr(vals[op(iv, 0)].ty) { vf_fail("Indirectbr operand must have pointer type!"); vf_wv(iv); return; }
        for i in 1..nops(iv) { if vals[op(iv, i)].ty != T_LABEL { vf_fail("Indirectbr destinations must all have pointer type!"); vf_wv(iv); return; } }
        vf_visit_terminator(iv); return;
    }
    if o == OP_RESUME {
        if globs[glob_of(vf_cur_fn)].has_personality == 0 { vf_fail("ResumeInst needs to be in a function with a personality."); vf_wv(iv); return; }
        let t = vals[op(iv, 0)].ty as i32;
        if vf_lpad_ty < 0 { vf_lpad_ty = t; }
        else if vf_lpad_ty != t { vf_fail("The resume instruction should have a consistent result type inside a function."); vf_wv(iv); return; }
        vf_visit_terminator(iv); return;
    }
    if o == OP_CALL { vf_visit_call_inst(iv); return; }
    if o == OP_INVOKE {
        vf_visit_call_base(iv);
        let ud = invoke_unwind_dest(iv);
        if !vf_block_is_eh_pad(ud) { vf_fail("The unwind destination does not have an exception handling instruction!"); vf_wv(iv); return; }
        vf_visit_terminator(iv); return;
    }
    if o == OP_CALLBR { vf_visit_callbr(iv); return; }
    if o == OP_FNEG {
        if vals[iv].ty != vals[op(iv, 0)].ty { vf_fail("Unary operators must have same type foroperands and result!"); vf_wv(iv); return; }
        if !vf_ty_is_fp_or_fpvec(vals[iv].ty) { vf_fail("FNeg operator only works with float types!"); vf_wv(iv); return; }
        vf_visit_instruction(iv); return;
    }
    if is_binary_op(o) { vf_visit_binop(iv); return; }
    if is_cast_op(o) { vf_visit_cast(iv); return; }
    if o == OP_ICMP || o == OP_FCMP {
        let t0 = vals[op(iv, 0)].ty as i32;
        let t1 = vals[op(iv, 1)].ty as i32;
        if o == OP_ICMP {
            if t0 != t1 { vf_fail("Both operands to ICmp instruction are not of the same type!"); vf_wv(iv); return; }
            if !(vf_ty_is_int_or_intvec(t0) || vf_ty_is_ptr_or_ptrvec(t0)) { vf_fail("Invalid operand types for ICmp instruction"); vf_wv(iv); return; }
        } else {
            if t0 != t1 { vf_fail("Both operands to FCmp instruction are not of the same type!"); vf_wv(iv); return; }
            if !vf_ty_is_fp_or_fpvec(t0) { vf_fail("Invalid operand types for FCmp instruction"); vf_wv(iv); return; }
        }
        vf_visit_instruction(iv); return;
    }
    if o == OP_PHI { vf_visit_phi(iv); return; }
    if o == OP_SELECT {
        let c = vals[op(iv, 0)].ty as i32;
        let t = vals[op(iv, 1)].ty as i32;
        let f = vals[op(iv, 2)].ty as i32;
        // SelectInst::areInvalidOperands
        var bad = t != f || ty_kind(t) == TK_TOKEN;
        if !bad {
            if ty_is_vector(c) {
                bad = !(ty_is_int(ty_elem(c)) && ty_bits(ty_elem(c)) == 1) || !ty_is_vector(t) || types[t].cnt != types[c].cnt || vf_ty_scalable(t) != vf_ty_scalable(c);
            } else {
                bad = !(ty_is_int(c) && ty_bits(c) == 1);
            }
        }
        if bad { vf_fail("Invalid operands for select instruction!"); vf_wv(iv); return; }
        if t != vals[iv].ty { vf_fail("Select values must have same type as select instruction!"); vf_wv(iv); return; }
        vf_visit_instruction(iv); return;
    }
    if o == OP_LOAD { vf_visit_load(iv); return; }
    if o == OP_STORE { vf_visit_store(iv); return; }
    if o == OP_ALLOCA { vf_visit_alloca(iv); return; }
    if o == OP_GEP { vf_visit_gep(iv); return; }
    if o == OP_CMPXCHG {
        let et = vals[op(iv, 1)].ty as i32;
        if !(ty_is_int(et) || vf_ty_is_ptr(et)) { vf_fail("cmpxchg operand must have integer or pointer type"); vf_wt(et); vf_wv(iv); return; }
        if !vf_check_atomic_size(et, iv) { return; }
        vf_visit_instruction(iv); return;
    }
    if o == OP_ATOMICRMW { vf_visit_atomicrmw(iv); return; }
    if o == OP_FENCE {
        let ord = insts[inst_of(iv)].ord as i64;
        // AtomicOrdering: 4 Acquire, 5 Release, 6 AcquireRelease, 7 SequentiallyConsistent
        if !(ord == 4 || ord == 5 || ord == 6 || ord == 7) { vf_fail("fence instructions may only have acquire, release, acq_rel, or seq_cst ordering."); vf_wv(iv); return; }
        vf_visit_instruction(iv); return;
    }
    if o == OP_LANDINGPAD { vf_visit_landingpad(iv); return; }
    vf_visit_instruction(iv);
}

fn vf_block_is_eh_pad(bv: i32) -> bool {
    let i = first_non_phi(bv);
    if i < 0 { return false; }
    let o = iop(i);
    return o == OP_LANDINGPAD || o == OP_CLEANUPPAD || o == OP_CATCHPAD || o == OP_CATCHSWITCH;
}

fn vf_visit_terminator(iv: i32) {
    if iv != block_last(inst_parent(iv)) { vf_fail("Terminator found in the middle of a basic block!"); vf_wv(inst_parent(iv)); return; }
    vf_visit_instruction(iv);
}

fn vf_visit_ret(iv: i32) {
    let rt = ty_fn_ret(globs[glob_of(vf_cur_fn)].vty);
    let n = nops(iv);
    if rt == T_VOID {
        if n != 0 { vf_fail("Found return instr that returns non-void in Function of void return type!"); vf_wv(iv); vf_wt(rt); return; }
    } else {
        if !(n == 1 && rt == vals[op(iv, 0)].ty) { vf_fail("Function return type does not match operand type of return inst!"); vf_wv(iv); vf_wt(rt); return; }
    }
    vf_visit_terminator(iv);
}

fn vf_visit_switch(iv: i32) {
    if vals[iv].ty != T_VOID { vf_fail("Switch must have void result type!"); vf_wv(iv); return; }
    let st = vals[op(iv, 0)].ty as i32;
    // operands: cond, default, (value, dest)*
    let ncases = (nops(iv) - 2) / 2;
    for i in ncases {
        let c = op(iv, 2 + 2 * i);
        if vals[c].kind != VK_CINT { vf_fail("Case value is not a constant integer."); vf_wv(iv); return; }
        if vals[c].ty != st { vf_fail("Switch constants must all be same type as switch value!"); vf_wv(iv); return; }
        for j in i { if op(iv, 2 + 2 * j) == c { vf_fail("Duplicate integer as switch case"); vf_wv(iv); vf_wv(c); return; } }
    }
    vf_visit_terminator(iv);
}

fn vf_visit_callbr(iv: i32) {
    let callee = cb_callee(iv);
    if vals[callee].kind != VK_INLINEASM {
        if !(vals[callee].kind == VK_FUNC && globs[glob_of(callee)].vty == insts[inst_of(iv)].ty2) { vf_fail("callbr: indirect function / invalid signature"); return; }
        if cb_nbundles(iv) != 0 { vf_fail("callbr for intrinsics currently doesn't support operand bundles"); return; }
        let id = func_iid(callee);
        if !starts_with(val_name(callee), "llvm.amdgcn.kill") { vf_fail("callbr currently only supports asm-goto and selected intrinsics"); }
        vf_visit_intrinsic_call(id, iv);
    } else {
        if asms[vals[callee].sub].unwind != 0 { vf_fail("Unwinding from Callbr is not allowed"); return; }
        vf_verify_inline_asm_call(iv);
    }
    vf_visit_terminator(iv);
}

fn vf_visit_binop(iv: i32) {
    let o = iop(iv);
    let t0 = vals[op(iv, 0)].ty as i32;
    if t0 != vals[op(iv, 1)].ty { vf_fail("Both operands to a binary operator are not of the same type!"); vf_wv(iv); return; }
    let t = vals[iv].ty as i32;
    if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SDIV || o == OP_UDIV || o == OP_SREM || o == OP_UREM {
        if !vf_ty_is_int_or_intvec(t) { vf_fail("Integer arithmetic operators only work with integral types!"); vf_wv(iv); return; }
        if t != t0 { vf_fail("Integer arithmetic operators must have same type for operands and result!"); vf_wv(iv); return; }
    } else if o == OP_FADD || o == OP_FSUB || o == OP_FMUL || o == OP_FDIV || o == OP_FREM {
        if !vf_ty_is_fp_or_fpvec(t) { vf_fail("Floating-point arithmetic operators only work with floating-point types!"); vf_wv(iv); return; }
        if t != t0 { vf_fail("Floating-point arithmetic operators must have same type for operands and result!"); vf_wv(iv); return; }
    } else if o == OP_AND || o == OP_OR || o == OP_XOR {
        if !vf_ty_is_int_or_intvec(t) { vf_fail("Logical operators only work with integral types!"); vf_wv(iv); return; }
        if t != t0 { vf_fail("Logical operators must have same type for operands and result!"); vf_wv(iv); return; }
    } else {
        if !vf_ty_is_int_or_intvec(t) { vf_fail("Shifts only work with integral types!"); vf_wv(iv); return; }
        if t != t0 { vf_fail("Shift return type must be same as operands!"); vf_wv(iv); return; }
    }
    vf_visit_instruction(iv);
}

fn vf_same_count(a: i32, b: i32) -> bool { types[a].cnt == types[b].cnt && vf_ty_scalable(a) == vf_ty_scalable(b) }

fn vf_visit_cast(iv: i32) {
    let o = iop(iv);
    let st = vals[op(iv, 0)].ty as i32;
    let dt = vals[iv].ty as i32;
    let sb = vf_prim_bits(ty_scalar(st));
    let db = vf_prim_bits(ty_scalar(dt));
    let sv = ty_is_vector(st);
    let dv = ty_is_vector(dt);
    if o == OP_TRUNC {
        if !vf_ty_is_int_or_intvec(st) { vf_fail("Trunc only operates on integer"); vf_wv(iv); return; }
        if !vf_ty_is_int_or_intvec(dt) { vf_fail("Trunc only produces integer"); vf_wv(iv); return; }
        if sv != dv { vf_fail("trunc source and destination must both be a vector or neither"); vf_wv(iv); return; }
        if !(sb > db) { vf_fail("DestTy too big for Trunc"); vf_wv(iv); return; }
    } else if o == OP_ZEXT || o == OP_SEXT {
        let nm = if o == OP_ZEXT { "ZExt" } else { "SExt" };
        let lnm = if o == OP_ZEXT { "zext" } else { "sext" };
        if !vf_ty_is_int_or_intvec(st) { vf_fail(str(nm, " only operates on integer")); vf_wv(iv); return; }
        if !vf_ty_is_int_or_intvec(dt) { vf_fail(str(nm, " only produces an integer")); vf_wv(iv); return; }
        if sv != dv { vf_fail(str(lnm, " source and destination must both be a vector or neither")); vf_wv(iv); return; }
        if !(sb < db) { vf_fail(str("Type too small for ", nm)); vf_wv(iv); return; }
    } else if o == OP_FPTRUNC {
        if !vf_ty_is_fp_or_fpvec(st) { vf_fail("FPTrunc only operates on FP"); vf_wv(iv); return; }
        if !vf_ty_is_fp_or_fpvec(dt) { vf_fail("FPTrunc only produces an FP"); vf_wv(iv); return; }
        if sv != dv { vf_fail("fptrunc source and destination must both be a vector or neither"); vf_wv(iv); return; }
        if !(sb > db) { vf_fail("DestTy too big for FPTrunc"); vf_wv(iv); return; }
    } else if o == OP_FPEXT {
        if !vf_ty_is_fp_or_fpvec(st) { vf_fail("FPExt only operates on FP"); vf_wv(iv); return; }
        if !vf_ty_is_fp_or_fpvec(dt) { vf_fail("FPExt only produces an FP"); vf_wv(iv); return; }
        if sv != dv { vf_fail("fpext source and destination must both be a vector or neither"); vf_wv(iv); return; }
        if !(sb < db) { vf_fail("DestTy too small for FPExt"); vf_wv(iv); return; }
    } else if o == OP_UITOFP || o == OP_SITOFP {
        let nm = if o == OP_UITOFP { "UIToFP" } else { "SIToFP" };
        if sv != dv { vf_fail(str(nm, " source and dest must both be vector or scalar")); vf_wv(iv); return; }
        if !vf_ty_is_int_or_intvec(st) { vf_fail(str(nm, " source must be integer or integer vector")); vf_wv(iv); return; }
        if !vf_ty_is_fp_or_fpvec(dt) { vf_fail(str(nm, " result must be FP or FP vector")); vf_wv(iv); return; }
        if sv && dv && !vf_same_count(st, dt) { vf_fail(str(nm, " source and dest vector length mismatch")); vf_wv(iv); return; }
    } else if o == OP_FPTOUI || o == OP_FPTOSI {
        let nm = if o == OP_FPTOUI { "FPToUI" } else { "FPToSI" };
        if sv != dv { vf_fail(str(nm, " source and dest must both be vector or scalar")); vf_wv(iv); return; }
        if !vf_ty_is_fp_or_fpvec(st) { vf_fail(str(nm, " source must be FP or FP vector")); vf_wv(iv); return; }
        if !vf_ty_is_int_or_intvec(dt) { vf_fail(str(nm, " result must be integer or integer vector")); vf_wv(iv); return; }
        if sv && dv && !vf_same_count(st, dt) { vf_fail(str(nm, " source and dest vector length mismatch")); vf_wv(iv); return; }
    } else if o == OP_PTRTOADDR {
        if !vf_check_ptrtoaddr(st, dt, iv) { return; }
    } else if o == OP_PTRTOINT {
        if !vf_ty_is_ptr_or_ptrvec(st) { vf_fail("PtrToInt source must be pointer"); vf_wv(iv); return; }
        if !vf_ty_is_int_or_intvec(dt) { vf_fail("PtrToInt result must be integral"); vf_wv(iv); return; }
        if sv != dv { vf_fail("PtrToInt type mismatch"); vf_wv(iv); return; }
        if sv && !vf_same_count(st, dt) { vf_fail("PtrToInt Vector length mismatch"); vf_wv(iv); return; }
    } else if o == OP_INTTOPTR {
        if !vf_ty_is_int_or_intvec(st) { vf_fail("IntToPtr source must be an integral"); vf_wv(iv); return; }
        if !vf_ty_is_ptr_or_ptrvec(dt) { vf_fail("IntToPtr result must be a pointer"); vf_wv(iv); return; }
        if sv != dv { vf_fail("IntToPtr type mismatch"); vf_wv(iv); return; }
        if sv && !vf_same_count(st, dt) { vf_fail("IntToPtr Vector length mismatch"); vf_wv(iv); return; }
    } else if o == OP_BITCAST {
        if !vf_cast_is_valid_bitcast(st, dt) { vf_fail("Invalid bitcast"); vf_wv(iv); return; }
    } else if o == OP_ADDRSPACECAST {
        if !vf_ty_is_ptr_or_ptrvec(st) { vf_fail("AddrSpaceCast source must be a pointer"); vf_wv(iv); return; }
        if !vf_ty_is_ptr_or_ptrvec(dt) { vf_fail("AddrSpaceCast result must be a pointer"); vf_wv(iv); return; }
        if types[ty_scalar(st)].n == types[ty_scalar(dt)].n { vf_fail("AddrSpaceCast must be between different address spaces"); vf_wv(iv); return; }
        if sv && !vf_same_count(st, dt) { vf_fail("AddrSpaceCast vector pointer number of elements mismatch"); vf_wv(iv); return; }
    }
    vf_visit_instruction(iv);
}

fn vf_visit_phi(iv: i32) {
    let bv = inst_parent(iv);
    let p = inst_prev(iv);
    if !(iv == block_first(bv) || iop(p) == OP_PHI) { vf_fail("PHI nodes not grouped at top of basic block!"); vf_wv(iv); vf_wv(bv); return; }
    if vf_ty_is_token_like(vals[iv].ty) { vf_fail("PHI nodes cannot have token type!"); return; }
    for i in nops(iv) {
        if vals[op(iv, i)].ty != vals[iv].ty { vf_fail("PHI node operands are not the same type as the result!"); vf_wv(iv); return; }
    }
    vf_visit_instruction(iv);
}

fn vf_check_atomic_size(t: i32, iv: i32) -> bool {
    let size = dl_size_bits(t);
    if size < 8 { vf_fail("atomic memory access' size must be byte-sized"); vf_wt(t); vf_wv(iv); return false; }
    if (size & (size - 1)) != 0 { vf_fail("atomic memory access' operand must have a power-of-two size"); vf_wt(t); vf_wv(iv); return false; }
    return true;
}

fn vf_atomic_scalar_ok(t: i32) -> bool {
    let s = ty_scalar(t);
    return ty_is_int(s) || vf_ty_is_ptr(s) || ty_kind(s) == TK_BYTE || ty_is_fp(s);
}

fn vf_visit_load(iv: i32) {
    let x = insts[inst_of(iv)];
    if !vf_ty_is_ptr(vals[op(iv, 0)].ty) { vf_fail("Load operand must be a pointer."); vf_wv(iv); return; }
    let et = vals[iv].ty as i32;
    if x.align != 0 && (x.align as i64) - 1 > 32 { vf_fail("huge alignment values are unsupported"); vf_wv(iv); return; }
    if !vf_ty_sized(et) { vf_fail("loading unsized types is not allowed"); vf_wv(iv); return; }
    if x.ord != 0 {
        if x.ord == 5 || x.ord == 6 { vf_fail("Load cannot have Release ordering"); vf_wv(iv); return; }
        if !vf_atomic_scalar_ok(et) { vf_fail("atomic load operand must have integer, byte, pointer, floating point, or vector type!"); vf_wt(et); vf_wv(iv); return; }
        if !vf_check_atomic_size(et, iv) { return; }
    } else {
        if x.ss >= 0 { vf_fail("Non-atomic load cannot have SynchronizationScope specified"); vf_wv(iv); return; }
    }
    vf_visit_instruction(iv);
}

fn vf_visit_store(iv: i32) {
    let x = insts[inst_of(iv)];
    if !vf_ty_is_ptr(vals[op(iv, 1)].ty) { vf_fail("Store operand must be a pointer."); vf_wv(iv); return; }
    let et = vals[op(iv, 0)].ty as i32;
    if x.align != 0 && (x.align as i64) - 1 > 32 { vf_fail("huge alignment values are unsupported"); vf_wv(iv); return; }
    if !vf_ty_sized(et) { vf_fail("storing unsized types is not allowed"); vf_wv(iv); return; }
    if x.ord != 0 {
        if x.ord == 4 || x.ord == 6 { vf_fail("Store cannot have Acquire ordering"); vf_wv(iv); return; }
        if !vf_atomic_scalar_ok(et) { vf_fail("atomic store operand must have integer, byte, pointer, floating point, or vector type!"); vf_wt(et); vf_wv(iv); return; }
        if !vf_check_atomic_size(et, iv) { return; }
    } else {
        if x.ss >= 0 { vf_fail("Non-atomic store cannot have SynchronizationScope specified"); vf_wv(iv); return; }
    }
    vf_visit_instruction(iv);
}

fn vf_visit_alloca(iv: i32) {
    if vf_require_logical_pointer() { vf_fail("Non-logical alloca disallowed for this module."); return; }
    let x = insts[inst_of(iv)];
    let t = x.ty2;
    if !vf_ty_sized(t) { vf_fail("Cannot allocate unsized type"); vf_wv(iv); return; }
    if vf_ty_contains_nonlocal_text(t) { vf_fail("Alloca has illegal target extension type"); vf_wv(iv); return; }
    if !ty_is_int(vals[op(iv, 0)].ty) { vf_fail("Alloca array size must have integer type"); vf_wv(iv); return; }
    if x.align != 0 && (x.align as i64) - 1 > 32 { vf_fail("huge alignment values are unsupported"); vf_wv(iv); return; }
    // swifterror alloca: bits & 32 (see parser)
    if (insts[inst_of(iv)].bits & 2) != 0 {
        if !vf_ty_is_ptr(t) { vf_fail("swifterror alloca must have pointer type"); vf_wv(iv); return; }
        let n = op(iv, 0);
        if !(vals[n].kind == VK_CINT && cint_lo(n) == 1) { vf_fail("swifterror alloca must not be array allocation"); vf_wv(iv); return; }
        if !vf_verify_swifterror_value(iv) { return; }
    }
    vf_visit_instruction(iv);
}

fn vf_visit_atomicrmw(iv: i32) {
    let x = insts[inst_of(iv)];
    if x.ord == 1 { vf_fail("atomicrmw instructions cannot be unordered."); vf_wv(iv); return; }
    let et = vals[op(iv, 1)].ty as i32;
    let opn = x.pred as i64;
    let name = rmw_name(x.pred);
    // AtomicRMWInst::BinOp: 0 xchg ... FP ops: fadd 11, fsub 12, fmax 13, fmin 14, fmaximum, fminimum, fmaximumnum, fminimumnum
    if opn == 0 {
        let s = et;
        if !(ty_is_int(s) || ty_is_fp(s) || vf_ty_is_ptr(s)) { vf_fail(str("atomicrmw ", name, " operand must have integer or floating point type!")); vf_wv(iv); vf_wt(et); return; }
    } else if vf_rmw_is_fp(name) {
        if !(vf_ty_is_fp_or_fpvec(et) && !vf_ty_scalable(et)) { vf_fail(str("atomicrmw ", name, " operand must have floating-point or fixed vector of floating-point type!")); vf_wv(iv); vf_wt(et); return; }
    } else {
        if !(vf_ty_is_int_or_intvec(et) && !vf_ty_scalable(et)) { vf_fail(str("atomicrmw ", name, " operand must have integer or fixed vector of integer type!")); vf_wv(iv); vf_wt(et); return; }
    }
    if !vf_check_atomic_size(et, iv) { return; }
    vf_visit_instruction(iv);
}
fn vf_rmw_is_fp(n: const u8[:]) -> bool { starts_with(n, "f") }

// Module::getModuleFlag(key): the value operand, -1 when absent
fn vf_module_flag(key: const u8[:]) -> i32 {
    let k = vf_named_md("llvm.module.flags");
    if k < 0 { return -1; }
    let nm = named_mds[k];
    for i in nm.nops {
        let e = md_ops[nm.ops + i];
        if e < 0 || mds[e].kind != MK_TUPLE || mds[e].nops < 3 { continue; }
        let kk = md_op(e, 1);
        if kk >= 0 && mds[kk].kind == MK_STRING && sbytes(mds[kk].extra) == key { return md_op(e, 2); }
    }
    return -1;
}
// "require-logical-pointer" set (mdconst::extract_or_null<ConstantInt> with a nonzero value)
fn vf_require_logical_pointer() -> bool {
    let v = vf_module_flag("require-logical-pointer");
    if v < 0 || mds[v].kind != MK_VALUE || vals[mds[v].extra].kind != VK_CINT { return false; }
    return !cint_is_zero(mds[v].extra);
}

fn vf_visit_gep(iv: i32) {
    if vf_require_logical_pointer() { vf_fail("Non-logical getelementptr disallowed for this module."); return; }
    let pt = vals[op(iv, 0)].ty as i32;
    if !vf_ty_is_ptr(ty_scalar(pt)) { vf_fail("GEP base pointer is not a vector or a vector of pointers"); vf_wv(iv); return; }
    let src = insts[inst_of(iv)].ty2;
    if !vf_ty_sized(src) { vf_fail("GEP into unsized type!"); vf_wv(iv); return; }
    if ty_is_struct(src) && vf_ty_scalable_any(src) { vf_fail("getelementptr cannot target structure that contains scalable vectortype"); vf_wv(iv); return; }
    for i in 1..nops(iv) { if !vf_ty_is_int_or_intvec(vals[op(iv, i)].ty) { vf_fail("GEP indexes must be integers"); vf_wv(iv); return; } }
    let rt = vals[iv].ty as i32;
    if ty_is_vector(rt) {
        if ty_is_vector(pt) && !vf_same_count(rt, pt) { vf_fail("Vector GEP result width doesn't match operand's"); vf_wv(iv); return; }
        for i in 1..nops(iv) {
            let it = vals[op(iv, i)].ty as i32;
            if ty_is_vector(it) && !vf_same_count(it, rt) { vf_fail("Invalid GEP index vector width"); vf_wv(iv); return; }
        }
    }
    // no indexing into a vector with non-byte-addressable elements (gep_type_iterator::isVector)
    var t = src;
    for i in 2..nops(iv) {
        if ty_is_vector(t) {
            let e = ty_elem(t);
            if dl_size_bits(e) != dl_store_size(e) * 8 { vf_fail("GEP into vector with non-byte-addressable element type"); vf_wv(iv); return; }
            t = e;
        } else if ty_is_array(t) { t = ty_elem(t); }
        else if ty_is_struct(t) {
            var c = op(iv, i);
            if vals[c].kind != VK_CINT { c = c_splat_value(c); }
            t = ty_field(t, cint_lo(c) as! i64);
        } else { break; }
    }
    vf_visit_instruction(iv);
}

fn vf_visit_landingpad(iv: i32) {
    let x = insts[inst_of(iv)];
    if !(nops(iv) > 0 || (x.bits & 1) != 0) { vf_fail("LandingPadInst needs at least one clause or to be a cleanup."); vf_wv(iv); return; }
    if !vf_visit_eh_pad_preds(iv) { return; }
    let t = vals[iv].ty as i32;
    if vf_lpad_ty < 0 { vf_lpad_ty = t; }
    else if vf_lpad_ty != t { vf_fail("The landingpad instruction should have a consistent result type inside a function."); vf_wv(iv); return; }
    if globs[glob_of(vf_cur_fn)].has_personality == 0 { vf_fail("LandingPadInst needs to be in a function with a personality."); vf_wv(iv); return; }
    if first_non_phi(inst_parent(iv)) != iv { vf_fail("LandingPadInst not the first non-PHI instruction in the block."); vf_wv(iv); return; }
    for i in nops(iv) {
        let c = op(iv, i);
        if !ty_is_array(vals[c].ty) {
            if !vf_ty_is_ptr(vals[c].ty) { vf_fail("Catch operand does not have pointer type!"); vf_wv(iv); return; }
        } else {
            if !(vals[c].kind == VK_CARRAY || vals[c].kind == VK_AGGZERO) { vf_fail("Filter operand is not an array of constants!"); vf_wv(iv); return; }
        }
    }
    vf_visit_instruction(iv);
}

// visitEHPadPredecessors (landingpad part). Returns false when a check failed.
fn vf_visit_eh_pad_preds(iv: i32) -> bool {
    let bv = inst_parent(iv);
    if bv == func_entry(vf_cur_fn) { vf_fail("EH pad cannot be in entry block."); vf_wv(iv); return false; }
    var ok = true;
    each_pred(bv) { p =>
        if ok {
            let t = block_terminator(p);
            if !(iop(t) == OP_INVOKE && invoke_unwind_dest(t) == bv && invoke_normal_dest(t) != bv) {
                vf_fail("Block containing LandingPadInst must be jumped to only by the unwind edge of an invoke.");
                vf_wv(iv);
                ok = false;
            }
        }
    };
    return ok;
}

// visitInstruction
fn vf_visit_instruction(iv: i32) {
    let bv = inst_parent(iv);
    let o = iop(iv);
    if o != OP_PHI {
        var u = vals[iv].first_use;
        while u >= 0 {
            if uses[u].user == iv && dt_has_node(DT_DOM, bv) { vf_fail("Only PHI nodes may reference their own value!"); vf_wv(iv); return; }
            u = uses[u].next;
        }
    }
    let t = vals[iv].ty as i32;
    if t == T_VOID && vals[iv].name >= 0 { vf_fail("Instruction has a name, but provides a void value!"); vf_wv(iv); return; }
    if !(t == T_VOID || vf_ty_first_class(t)) { vf_fail("Instruction returns a non-scalar type!"); vf_wv(iv); return; }
    if ty_kind(t) == TK_METADATA && !(o == OP_CALL || o == OP_INVOKE) { vf_fail("Invalid use of metadata!"); vf_wv(iv); return; }
    let is_cb = is_call_base_op(o);
    let n = nops(iv);
    for i in n {
        let v = op(iv, i);
        if v < 0 { vf_fail("Instruction has null operand!"); vf_wv(iv); return; }
        if !vf_ty_first_class(vals[v].ty) { vf_fail("Instruction operands must be first-class values!"); vf_wv(iv); return; }
        let k = vals[v].kind;
        if k == VK_FUNC {
            let intr = vf_is_intrinsic(v);
            let att = is_cb && vf_is_attached_call_operand(iv, i);
            if !(!intr || (is_cb && i == n - 1) || att) { vf_fail("Cannot take the address of an intrinsic!"); vf_wv(iv); return; }
            if intr && !(o == OP_CALL || o == OP_CALLBR || att) {
                let nm = val_name(v);
                let ok = nm == "llvm.donothing" || nm == "llvm.seh.try.begin" || nm == "llvm.seh.try.end" || nm == "llvm.seh.scope.begin" ||
                    nm == "llvm.seh.scope.end" || nm == "llvm.coro.resume" || nm == "llvm.coro.destroy" || nm == "llvm.coro.await.suspend.void" ||
                    nm == "llvm.coro.await.suspend.bool" || nm == "llvm.coro.await.suspend.handle" || starts_with(nm, "llvm.experimental.patchpoint") ||
                    nm == "llvm.fake.use" || starts_with(nm, "llvm.experimental.gc.statepoint") || nm == "llvm.wasm.throw" || nm == "llvm.wasm.rethrow";
                if !ok { vf_fail("Cannot invoke an intrinsic other than donothing, patchpoint, statepoint, coro_resume, coro_destroy, clang.arc.attachedcall or wasm.(re)throw"); vf_wv(iv); return; }
            }
        } else if k == VK_BLOCK {
            if block_func(v) != vf_cur_fn { vf_fail("Referring to a basic block in another function!"); vf_wv(iv); return; }
        } else if k == VK_ARG {
            if args_parent[vals[v].sub] != vf_cur_fn { vf_fail("Referring to an argument in another function!"); vf_wv(iv); return; }
        } else if is_global(v) {
        } else if k == VK_INST {
            if inst_func(v) != vf_cur_fn { vf_fail("Referring to an instruction in another function!"); vf_wv(iv); return; }
            if !vf_verify_dominates_use(iv, i) { return; }
        } else if k == VK_INLINEASM {
            if !(is_cb && i == n - 1) { vf_fail("Cannot take the address of an inline asm!"); vf_wv(iv); return; }
        } else if is_constant(v) {
            vf_visit_cexprs(v);
        }
    }
    if !vf_visit_inst_metadata(iv) { return; }
    vf_mark(vf_in_block, iv, vf_bstamp);
}

// verifyDominatesUse. Returns false when the check failed.
fn vf_verify_dominates_use(iv: i32, i: i64) -> bool {
    let d = op(iv, i);
    if iop(d) == OP_INVOKE && invoke_normal_dest(d) == invoke_unwind_dest(d) { return true; }
    if iop(iv) != OP_PHI && d < vf_in_block.len && vf_in_block[d] == vf_bstamp { return true; }
    if !vf_dominates_use(d, iv, i) { vf_fail("Instruction does not dominate all uses!"); vf_wv(d); vf_wv(iv); return false; }
    return true;
}

// DominatorTree::dominates(const Value *Def, const Use &U)
fn vf_dominates_use(d: i32, user: i32, i: i64) -> bool {
    let dbb = inst_parent(d);
    let is_phi = iop(user) == OP_PHI;
    let ubb = if is_phi { phi_block(user, i) } else { inst_parent(user) };
    if !dt_has_node(DT_DOM, ubb) { return true; }
    if !dt_has_node(DT_DOM, dbb) { return false; }
    if iop(d) == OP_INVOKE {
        let nd = invoke_normal_dest(d);
        if is_phi && inst_parent(user) == nd && ubb == dbb { return true; }
        return dt_edge_dominates_block(dbb, nd, ubb);
    }
    if dbb != ubb { return dt_dominates_block(DT_DOM, dbb, ubb); }
    if is_phi { return true; }
    var x = inst_next(d);
    while x >= 0 { if x == user { return true; } x = inst_next(x); }
    return false;
}

// ---------------------------------------------------------------------------------------------
// verify(Function) and verifyModule

fn vf_verify_function(f: i32) -> bool {
    vf_cur_fn = f;
    let decl = func_is_decl(f);
    if !decl { dt_recalculate(f, DT_DOM); }
    vf_broken = false;
    vf_visit_function(f);
    if !decl {
        var b = func_first_block(f);
        while b >= 0 {
            vf_visit_basic_block(b);
            var iv = block_first(b);
            while iv >= 0 {
                let nx = inst_next(iv);
                vf_visit(iv);
                iv = nx;
            }
            b = block_next(b);
        }
    }
    vf_verify_sibling_funclet_unwinds();
    if !decl && vf_conv_saw_tokens() { vf_conv_verify(f); }
    if !decl { dt_invalidate(f, DT_DOM); }
    vf_conv_reset_fn();
    vf_eh_reset_fn();
    vf_verify_noalias_scope_decl();
    vf_intr_reset_fn();
    vf_bstamp++;
    vf_debug_fn_args.clear();
    vf_lpad_ty = -1;
    vf_cur_fn = -1;
    return !vf_broken;
}

fn vf_verify_module_level() -> bool {
    vf_broken = false;
    vf_cur_fn = -1;
    vf_verify_frame_recover_indices();
    var gv = modules[cur_module].first_gvar;
    while gv >= 0 { vf_visit_global_variable(gv); gv = globs[glob_of(gv)].next; }
    var a = modules[cur_module].first_alias;
    while a >= 0 { vf_visit_global_alias(a); a = globs[glob_of(a)].next; }
    var i = modules[cur_module].first_ifunc;
    while i >= 0 { vf_visit_global_ifunc(i); i = globs[glob_of(i)].next; }
    for k in named_mds.len {
        let nm = named_mds[k];
        if nm.module != cur_module { continue; }
        vf_visit_named_md(k);
    }
    vf_visit_comdat();
    vf_visit_module_flags();
    vf_visit_module_idents("llvm.ident", "llvm.ident");
    vf_visit_module_idents("llvm.commandline", "llvm.commandline");
    vf_visit_module_errno_tbaa();
    vf_verify_compile_units();
    vf_verify_deoptimize_ccs();
    return !vf_broken;
}

// llvm::verifyModule(M, &errs(), BrokenDebugInfo): returns true if the module is broken. When want_di is set,
// broken debug info is reported in vf_broken_di instead of making the module broken.
fn verify_module(want_di: bool) -> bool {
    vf_run++;
    vf_bstamp++;
    vf_broken_di = false;
    vf_di_as_error = !want_di;
    vf_md_init();
    vf_intr_reset_run();
    vf_intr_reset_fn();
    vf_tbaa_reset_run();
    var broken = false;
    var f = modules[cur_module].first_func;
    while f >= 0 {
        if !vf_verify_function(f) { broken = true; }
        f = globs[glob_of(f)].next;
    }
    if !vf_verify_module_level() { broken = true; }
    return broken;
}

// opt's input verification: "opt: <file>: error: input module is broken!"
fn verify_input_module(input: const u8[:]) {
    if verify_module(false) {
        errs(str("opt: ", input, ": error: input module is broken!\n"));
        write_stderr(errbuf);
        exit(1);
    }
}

// VerifierPass (module): report_fatal_error on broken IR or broken debug info
fn verify_pass() {
    let b = verify_module(true);
    if b || vf_broken_di {
        errs("LLVM ERROR: Broken module found, compilation aborted!\n");
        write_stderr(errbuf);
        exit(1);
    }
}

// DI field access that tolerates fields a kind doesn't have (getRawScope() of a node without a scope is null)
fn vf_slot(m: i32, name: const u8[:]) -> i32 {
    if m < 0 || mds[m].kind != MK_DI || di_field_index(di_kind(m), name) < 0 { return -1; }
    return di_slot(m, name);
}
fn vf_int(m: i32, name: const u8[:]) -> i64 {
    if m < 0 || mds[m].kind != MK_DI || di_field_index(di_kind(m), name) < 0 { return 0; }
    return di_int(m, name);
}
fn vf_str(m: i32, name: const u8[:]) -> const u8[:] {
    if m < 0 || mds[m].kind != MK_DI || di_field_index(di_kind(m), name) < 0 { return ""; }
    return di_str(m, name);
}
fn vf_has(m: i32, name: const u8[:]) -> bool { vf_slot(m, name) >= 0 }
