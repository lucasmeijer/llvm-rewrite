// ReplaceWithVeclib: replaces vector intrinsic calls with calls of the -vector-library's vector functions. Port of
// llvm/lib/CodeGen/ReplaceWithVeclib.cpp (getTLIFunction, replaceWithTLIFunction, replaceWithCallToVeclib, runImpl;
// ReplaceWithVeclib::run / ReplaceWithVeclibLegacy) on the vector tables of veclib.goose and the VFABI demangler
// of vfabi.goose.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import intrinsics;
import autoupgrade;
import sroa;
import vecutils;
import vfabi;
import veclib;
import ipo_args;
import ltt;

fn rwv_np(what: const u8[:]) { fatal(str("replace-with-veclib: ", what, " is not ported yet")); }

// getTLIFunction(M, VectorFTy, TLIName, CC, ScalarFunc)
fn rwv_get_tli_function(vfty: i32, name: const u8[:], cc: i64, scalar_fn: i32) -> i32 {
    let ex = symtab_lookup(modules[cur_module].symtab, intern(name));
    if ex >= 0 {
        // M->getFunction(TLIName): any function of that name, whatever its type
        if vals[ex].kind != VK_FUNC { rwv_np("a vector function name taken by a variable"); }
        return ex;
    }
    let f = au_create_function(name, vfty);
    if scalar_fn >= 0 { ig_fn_copy_attributes_from(f, scalar_fn); }
    if cc != 0 { globs[glob_of(f)].cc = cc as i32; }
    // appendToCompilerUsed(*M, {TLIFunc})
    let fs: i32[1] = [f];
    lt_append_to_used(cur_module, "llvm.compiler.used", fs[..]);
    return f;
}

// replaceWithTLIFunction(II, Info, TLIVecFunc)
fn rwv_replace_with_tli_function(ii: i32, info: i32, f: i32) {
    if cb_nbundles(ii) > 0 { rwv_np("operand bundles on a replaced intrinsic call"); }
    irb_set_prefix("");
    irb_set_before(ii);
    var opsv: i32[>..<] = [];
    for k in cb_nargs(ii) { opsv.push(cb_arg(ii, k)); }
    if vfi_is_masked(info) {
        let mt = ty_vector(T_I1, vfi_tab[info].vf, vfi_tab[info].scalable);
        opsv.push(c_all_ones(mt));
    }
    opsv.push(f);
    let fty = globs[glob_of(f)].vty;
    let rt = ty_fn_ret(fty);
    let c = create_inst(OP_CALL, rt, opsv);
    insts[inst_of(c)].ty2 = fty;
    // CreateCall(..., FMFSource = II->getFastMathFlagsOrNone()): only an FPMathOperator call gets them
    if ty_is_fp(ty_scalar(rt)) { insts[inst_of(c)].fmf = insts[inst_of(ii)].fmf; }
    irb_insert(c, "", false);
    rauw(ii, c);
    insts[inst_of(c)].cc = globs[glob_of(f)].cc;
}

// replaceWithCallToVeclib(TLI, II)
fn rwv_replace_with_call_to_veclib(ii: i32) -> bool {
    let id = inst_iid(ii);
    let rt = vals[ii].ty;
    let srt = ty_scalar(rt);
    var vf: i64 = 0;
    var sc = false;
    if ty_is_vector(rt) { vf = ty_count(rt); sc = types[rt].kind == TK_SVEC; }
    var oload: i32[>..<] = [];
    if rt != T_VOID && vu_overload_type_at_arg(id, -1, false) { oload.push(srt); }
    var sargs: i32[>..<] = [];
    for k in cb_nargs(ii) {
        let at = vals[cb_arg(ii, k)].ty;
        let is_ol = vu_overload_type_at_arg(id, k, false);
        if vu_scalar_op_at_arg(id, k, false) {
            sargs.push(at);
            if is_ol { oload.push(at); }
        } else if ty_is_vector(at) {
            let st = ty_scalar(at);
            sargs.push(st);
            if is_ol { oload.push(st); }
            let asc = types[at].kind == TK_SVEC;
            if vf == 0 { vf = ty_count(at); sc = asc; }
            else if vf != ty_count(at) || sc != asc { return false; }
        } else {
            return false;
        }
    }
    var sname: u8[>..] = [];
    if intr_is_overloaded(id as i64) { sname.append(intr_full_name(id as i64, oload)); } else { sname.append(intr_name(id as i64)); }
    var r = vl_vector_mapping_info(sname, vf, sc, false);
    if r < 0 { r = vl_vector_mapping_info(sname, vf, sc, true); }
    if r < 0 { return false; }
    // FunctionType::get(ScalarRetTy, ScalarArgTypes, false)
    let at = ints.len as i32;
    ints.push(srt);
    for t in sargs { ints.push(t); }
    let sfty = ty_func_run(at, sargs.len + 1, false);
    var mangled: u8[>..] = [];
    vl_abi_variant_string(r, mangled);
    let m = vfi_mark();
    let info = vf_try_demangle(mangled, sfty);
    if info < 0 { vfi_release(m); return false; }
    for k in vfi_nparams(info) {
        let p = vfi_param(info, k);
        if p.kind == VFP_GLOBAL_PREDICATE { continue; }
        let ot = vals[cb_arg(ii, p.pos as i64)].ty;
        if ty_is_vector(ot) != (p.kind == VFP_VECTOR) { vfi_release(m); return false; }
    }
    let vfty = vl_create_function_type(info, sfty);
    let f = rwv_get_tli_function(vfty, VFT_VECTOR[r], VFT_CC[r] as i64, called_function(ii));
    rwv_replace_with_tli_function(ii, info, f);
    vfi_release(m);
    return true;
}

// runImpl(TLI, F): changed?
fn replace_with_veclib_run(fv: i32) -> bool {
    // without a vector library getVectorMappingInfo finds nothing
    if !vl_active() { return false; }
    var done: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if inst_iid(i) != 0 {
                let t = vals[i].ty;
                if (ty_is_vector(t) || t == T_VOID) && rwv_replace_with_call_to_veclib(i) { done.push(i); }
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    for d in done { inst_erase_from_parent(d); }
    return done.len > 0;
}
