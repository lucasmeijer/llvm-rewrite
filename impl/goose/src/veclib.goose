// Vector function libraries (-vector-library). Ports the vector half of llvm/lib/Analysis/TargetLibraryInfo.cpp
// (addVectorizableFunctionsFromVecLib, isFunctionVectorizable, getVectorMappingInfo, getWidestVF,
// VecDesc::getVectorFunctionABIVariantString; the tables are gen_vecfuncs.goose, from VecFuncs.def),
// llvm/lib/Transforms/Utils/InjectTLIMappings.cpp (whole) and VFABI::createFunctionType / setVectorVariantNames
// (llvm/lib/IR/VFABIDemangler.cpp).
//
// The library comes from the codegen flag -vector-library (llvm/lib/CodeGen/CommandFlags.cpp). Passes that read
// the vector tables and are not ported here fail loudly when it is set (vl_check_pipeline).
import std;
import stdsort;
import ir;
import irutil;
import instinfo;
import flags;
import triple;
import gen_triple;
import gen_vecfuncs;
import vfabi;
import ipo_args;
import ic_calls;
import ltt;
import autoupgrade;

// VectorLibrary
let VL_NONE: i64 = 0; let VL_ACCELERATE: i64 = 1; let VL_DARWIN_LIBSYSTEM_M: i64 = 2; let VL_LIBMVEC: i64 = 3;
let VL_MASSV: i64 = 4; let VL_SVML: i64 = 5; let VL_SLEEFGNUABI: i64 = 6; let VL_ARMPL: i64 = 7; let VL_AMDLIBM: i64 = 8;

// the -vector-library value
fn vl_kind() -> i64 {
    if !flag_given("vector-library") { return VL_NONE; }
    let s = flag_str("vector-library");
    if s == "none" { return VL_NONE; }
    if s == "Accelerate" { return VL_ACCELERATE; }
    if s == "Darwin_libsystem_m" { return VL_DARWIN_LIBSYSTEM_M; }
    if s == "LIBMVEC" { return VL_LIBMVEC; }
    if s == "MASSV" { return VL_MASSV; }
    if s == "SVML" { return VL_SVML; }
    if s == "sleefgnuabi" { return VL_SLEEFGNUABI; }
    if s == "ArmPL" { return VL_ARMPL; }
    if s == "AMDLIBM" { return VL_AMDLIBM; }
    fatal(str("for the --vector-library option: Cannot find option named '", s, "'!"));
}
fn vl_active() -> bool { vl_kind() != VL_NONE }

// The passes ported with the vector tables. Everything else that reads them (TTI's frem cost, LazyCallGraph,
// RuntimeLibcalls, declare-runtime-libcalls, the default pipelines) fails loudly instead of
// ignoring the library.
fn vl_check_pipeline(p: const u8[:]) {
    var st: i64 = 0;
    var k: i64 = 0;
    while k <= p.len {
        if k == p.len || p[k] == ',' || p[k] == '(' || p[k] == ')' {
            let tok = p[st..k];
            if tok.len > 0 && !(tok == "inject-tli-mappings" || tok == "loop-vectorize" || tok == "slp-vectorizer" ||
                                tok == "replace-with-veclib" ||
                                tok == "function" || tok == "module") {
                fatal(str("-vector-library with the pass '", tok, "' is not ported yet"));
            }
            st = k + 1;
        }
        k++;
    }
}

// VectorDescs: the table rows of the module's library, sorted by scalar name
var vl_descs: i32[>..<];
var vl_triple_id: i32 = -2;

fn vl_add(lib: i64) { for k in VFT_LIB.len { if VFT_LIB[k] as i64 == lib { vl_descs.push(k as i32); } } }

// addVectorizableFunctionsFromVecLib(VecLib, TargetTriple), for the current module
fn vl_init() {
    let tid = modules[cur_module].triple;
    if vl_triple_id == tid { return; }
    vl_triple_id = tid;
    vl_descs.clear();
    let t = triple_parse(if tid >= 0 { sbytes(tid) } else { "" });
    let k = vl_kind();
    let a = t.arch;
    if k == VL_ACCELERATE { vl_add(0); }
    else if k == VL_DARWIN_LIBSYSTEM_M { vl_add(1); }
    else if k == VL_LIBMVEC {
        if a == TA_x86 || a == TA_x86_64 { vl_add(2); }
        else if a == TA_aarch64 || a == TA_aarch64_be { vl_add(3); }
    }
    else if k == VL_MASSV { vl_add(4); }
    else if k == VL_SVML { vl_add(5); }
    else if k == VL_SLEEFGNUABI {
        if a == TA_aarch64 || a == TA_aarch64_be { vl_add(6); vl_add(7); vl_add(8); }
        else if a == TA_riscv64 { vl_add(9); }
    }
    else if k == VL_ARMPL { if a == TA_aarch64 || a == TA_aarch64_be { vl_add(10); } }
    else if k == VL_AMDLIBM { vl_add(11); }
    // llvm::sort(VectorDescs, compareByScalarFnName): no two rows of a library share (name, VF, masked), so the
    // order among equal names does not change any query
    std_sort(vl_descs, 0, vl_descs.len) { x, y => vl_bytes_lt(VFT_SCALAR[x], VFT_SCALAR[y]) };
}
fn vl_bytes_lt(a: const u8[:], b: const u8[:]) -> bool {
    let n = if a.len < b.len { a.len } else { b.len };
    for k in n { if a[k] != b[k] { return a[k] < b[k]; } }
    return a.len < b.len;
}

// sanitizeFunctionName: empty for names with a NUL; drops the \01 mangling escape
fn vl_sanitize(name: const u8[:]) -> const u8[:] {
    if name.len == 0 { return ""; }
    for c in name { if c == 0 { return ""; } }
    if name[0] == 1 { return name[1..]; }
    return name;
}
// llvm::lower_bound(VectorDescs, F, compareWithScalarFnName)
fn vl_lower_bound(f: const u8[:]) -> i64 {
    var lo: i64 = 0;
    var hi = vl_descs.len;
    while lo < hi {
        let mid = (lo + hi) / 2;
        if vl_bytes_lt(VFT_SCALAR[vl_descs[mid]], f) { lo = mid + 1; } else { hi = mid; }
    }
    return lo;
}

// isFunctionVectorizable(funcName)
fn vl_is_function_vectorizable(name: const u8[:]) -> bool {
    vl_init();
    let f = vl_sanitize(name);
    if f.len == 0 { return false; }
    let i = vl_lower_bound(f);
    return i < vl_descs.len && VFT_SCALAR[vl_descs[i]] == f;
}
// getVectorMappingInfo(F, VF, Masked): a table row, or -1
fn vl_vector_mapping_info(name: const u8[:], vf: i64, scalable: bool, masked: bool) -> i32 {
    vl_init();
    let f = vl_sanitize(name);
    if f.len == 0 { return -1; }
    var i = vl_lower_bound(f);
    while i < vl_descs.len && VFT_SCALAR[vl_descs[i]] == f {
        let r = vl_descs[i];
        if VFT_VF[r] as i64 == vf && VFT_SCALABLE[r] == scalable && VFT_MASKED[r] == masked { return r; }
        i++;
    }
    return -1;
}
// isFunctionVectorizable(F, VF)
fn vl_is_function_vectorizable_vf(name: const u8[:], vf: i64, scalable: bool) -> bool {
    let a = vl_vector_mapping_info(name, vf, scalable, false);
    let b = vl_vector_mapping_info(name, vf, scalable, true);
    return (a >= 0 && VFT_VECTOR[a].len != 0) || (b >= 0 && VFT_VECTOR[b].len != 0);
}
// getWidestVF(ScalarF, FixedVF, ScalableVF): (fixed, scalable known minimum)
fn vl_widest_vf(name: const u8[:]) -> i64, i64 {
    vl_init();
    var fixed: i64 = 1;
    var scal: i64 = 0;
    let f = vl_sanitize(name);
    if f.len == 0 { return fixed, scal; }
    var i = vl_lower_bound(f);
    while i < vl_descs.len && VFT_SCALAR[vl_descs[i]] == f {
        let r = vl_descs[i];
        let vf = VFT_VF[r] as i64;
        if VFT_SCALABLE[r] { if vf > scal { scal = vf; } } else { if vf > fixed { fixed = vf; } }
        i++;
    }
    return fixed, scal;
}
// VecDesc::getVectorFunctionABIVariantString
fn vl_abi_variant_string(r: i32, out: u8[>..]&) {
    out.append(VFT_PREFIX[r]);
    out.append("_");
    out.append(VFT_SCALAR[r]);
    out.append("(");
    out.append(VFT_VECTOR[r]);
    out.append(")");
}

// isTLIScalarize(TLI, CI) (LoopVectorizationLegality.cpp)
fn vl_is_tli_scalarize(ci: i32) -> bool {
    let name = sbytes(vals[called_function(ci)].name);
    var s = vl_is_function_vectorizable(name);
    if s {
        let wf, ws = vl_widest_vf(name);
        var vf: i64 = 2;
        while vf <= wf { s = s && !vl_is_function_vectorizable_vf(name, vf, false); vf *= 2; }
        vf = 1;
        while vf <= ws { s = s && !vl_is_function_vectorizable_vf(name, vf, true); vf *= 2; }
    }
    return s;
}

// TargetTransformInfo::getArithmeticInstrCost with a TargetLibraryInfo: a vector frem whose fmod / fmodf has a
// vector function at its element count costs getCallInstrCost(nullptr, VecTy, {VecTy, VecTy}) (BasicTTIImpl 10,
// TargetTransformInfoImplBase 1). -1: the target's arithmetic cost applies.
fn vl_frem_vector_call_cost(o: i64, ty: i32, x86: bool) -> i64 {
    if o != OP_FREM as i64 || !ty_is_vector(ty) || !vl_active() { return -1; }
    let et = ty_elem(ty);
    let k = types[et].kind;
    if k != TK_DOUBLE && k != TK_FLOAT { return -1; }
    let name = if k == TK_DOUBLE { "fmod" } else { "fmodf" };
    if !vl_is_function_vectorizable_vf(name, ty_count(ty), types[ty].kind == TK_SVEC) { return -1; }
    return if x86 { 10 } else { 1 };
}

// ---------------------------------------------------------------------------------------------
// InjectTLIMappings

// VFABI::createFunctionType(Info, ScalarFTy)
fn vl_create_function_type(info: i32, sfty: i32) -> i32 {
    let vf = vfi_tab[info].vf;
    let sc = vfi_tab[info].scalable;
    var ps: i32[>..<] = [];
    var si: i64 = 0;
    for k in vfi_nparams(info) {
        let p = vfi_param(info, k);
        if p.kind == VFP_GLOBAL_PREDICATE { ps.push(ty_vector(T_I1, vf, sc)); continue; }
        var t = ty_fn_param(sfty, si);
        si++;
        if p.kind == VFP_VECTOR { t = ty_vector(t, vf, sc); }
        ps.push(t);
    }
    var rt = ty_fn_ret(sfty);
    if rt != T_VOID {
        // toVectorizedTy(RetTy, VF)
        if ty_is_struct(rt) {
            var es: i32[>..<] = [];
            for k in ty_count(rt) { es.push(ty_vector(ty_field(rt, k), vf, sc)); }
            let at = ints.len as i32;
            for e in es { ints.push(e); }
            rt = ty_struct_run(at, es.len, false);
        } else {
            rt = ty_vector(rt, vf, sc);
        }
    }
    let at = ints.len as i32;
    ints.push(rt);
    for p in ps { ints.push(p); }
    return ty_func_run(at, ps.len + 1, false);
}

// addVariantDeclaration(CI, VF, VD)
fn vl_add_variant_declaration(ci: i32, r: i32) {
    let sfty = insts[inst_of(ci)].ty2;
    if (types[sfty].flags & TF_VARARG) != 0 { fatal("internal: inject-tli-mappings: VarArg functions are not supported."); }
    var mangled: u8[>..] = [];
    vl_abi_variant_string(r, mangled);
    let m = vfi_mark();
    let info = vf_try_demangle(mangled, sfty);
    if info < 0 { fatal("internal: inject-tli-mappings: Failed to demangle vector variant"); }
    let vfty = vl_create_function_type(info, sfty);
    vfi_release(m);
    // Function::Create(VectorFTy, ExternalLinkage, VFName, M)
    let vf = au_create_function_vl(VFT_VECTOR[r], vfty);
    ig_fn_copy_attributes_from(vf, called_function(ci));
    // drop the return / argument attributes that are incompatible with the vector types
    let l = globs[glob_of(vf)].attrs;
    var xs: i32[>..<] = [];
    xs.push(alist_fn(l));
    xs.push(ic::aset_remove_incompatible(ty_fn_ret(vfty), alist_ret(l), 3));
    for k in ty_fn_nparams(vfty) { xs.push(ic::aset_remove_incompatible(ty_fn_param(vfty, k), alist_param(l, k), 3)); }
    globs[glob_of(vf)].attrs = alist_get(xs);
    if VFT_CC[r] != 0 { globs[glob_of(vf)].cc = VFT_CC[r]; }
    // appendToCompilerUsed(*M, {VecFunc})
    lt_append_to_used(cur_module, "llvm.compiler.used", [vf]);
}
// Function::Create(FT, ExternalLinkage, Name, M) in the program address space, appended to the module
fn au_create_function_vl(name: const u8[:], fty: i32) -> i32 { au_create_function(name, fty) }

// addMappingsFromTLI(TLI, CI)
fn vl_add_mappings_from_tli(ci: i32) {
    if call_is_nobuiltin(ci) || called_function(ci) < 0 { return; }
    let sname = sbytes(vals[called_function(ci)].name);
    if !vl_is_function_vectorizable(sname) { return; }
    var mappings: i32[>..<] = [];
    vf_vector_variant_names(ci, mappings);
    let orig_n = mappings.len;
    let wf, ws = vl_widest_vf(sname);
    for pred in [false, true] {
        var vf: i64 = 2;
        while vf <= wf { vl_add_variant_decl(ci, sname, vf, false, pred, mappings, orig_n); vf *= 2; }
        vf = 2;
        while vf <= ws { vl_add_variant_decl(ci, sname, vf, true, pred, mappings, orig_n); vf *= 2; }
    }
    vl_set_vector_variant_names(ci, mappings);
}
fn vl_add_variant_decl(ci: i32, sname: const u8[:], vf: i64, scalable: bool, pred: bool, mappings: i32[>..<]&, orig_n: i64) {
    let r = vl_vector_mapping_info(sname, vf, scalable, pred);
    if r < 0 || VFT_VECTOR[r].len == 0 { return; }
    var mangled: u8[>..] = [];
    vl_abi_variant_string(r, mangled);
    let id = intern(mangled);
    var found = false;
    for k in orig_n { if mappings[k] == id { found = true; } }
    if !found { mappings.push(id); }
    let f = vfi_module_function(intern(VFT_VECTOR[r]));
    if f < 0 { vl_add_variant_declaration(ci, r); }
}

// VFABI::setVectorVariantNames(CI, VariantMappings): the call-site "vector-function-abi-variant" attribute
fn vl_set_vector_variant_names(ci: i32, names: const i32[:]) {
    if names.len == 0 { return; }
    var buf: u8[>..] = [];
    for k in names.len {
        if k > 0 { buf.append(","); }
        buf.append(sbytes(names[k]));
    }
    let a = attr_str("vector-function-abi-variant", buf, true);
    let ii = inst_of(ci);
    let l = insts[ii].attrs;
    var xs: i32[>..<] = [];
    let n = if l == 0 { 0 } else { alists[l].n as i64 };
    for k in n { xs.push(alist_runs[alists[l].at + k]); }
    if xs.len == 0 { xs.push(0); }
    // AttributeSet::addAttribute (a string attribute replaces the same key)
    let s = xs[0];
    var ys: i32[>..<] = [];
    for k in aset_n(s) {
        let x = aset_attr(s, k);
        if attrs[x].kind == 0 && attrs[x].skey == attrs[a].skey { continue; }
        ys.push(x);
    }
    ys.push(a);
    xs[0] = aset_get(ys);
    insts[ii].attrs = alist_get(xs);
}

// InjectTLIMappings::run(F)
fn vl_inject_tli_mappings(fv: i32) {
    var calls: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 { if iop(i) == OP_CALL { calls.push(i); } i = inst_next(i); }
        b = block_next(b);
    }
    for c in calls { vl_add_mappings_from_tli(c); }
}
