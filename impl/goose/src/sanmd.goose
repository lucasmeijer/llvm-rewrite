// sanmd-module: port of llvm/lib/Transforms/Instrumentation/SanitizerBinaryMetadata.cpp (SanitizerBinaryMetadataPass::run,
// SanitizerBinaryMetadata::run, runOn(Function), runOn(Instruction), getVersion, getSectionMarker,
// getSectionName / Start / End, isUARSafeCall, hasUseAfterReturnUnsafeUses, useAfterReturnUnsafe,
// pretendAtomicAccess, maybeSharedMutable) with findAllocaForValue (llvm/lib/Analysis/ValueTracking.cpp) and
// MDBuilder::createPCSections. The constructors come from sancov.goose's createSanitizerCtorAndInitFunctions.
// opt's "sanmd-module" passes no ignorelist files, so the SpecialCaseList checks never apply.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import triple;
import gen_triple;
import tli;
import capture;
import ipoutil;
import ipo_globals;
import inline_function;
import ic;
import vt;
import wpd;
import sancov;

let SBM_ATOMICS: u64 = 1;   // kSanitizerBinaryMetadataAtomics
let SBM_UAR: u64 = 2;       // kSanitizerBinaryMetadataUAR

var sbm_version: u64 = 2;
var sbm_mis: i64[>..<];     // the MetadataInfoSet in insertion order: 0 Covered, 1 Atomics
var sbm_fmt: i32 = 0;
var sbm_covered = false;
var sbm_atomics = false;
var sbm_uar = false;

fn sbm_suffix(mi: i64) -> const u8[:] { if mi == 0 { "sanmd_covered" } else { "sanmd_atomics" } }
fn sbm_prefix(mi: i64) -> const u8[:] { if mi == 0 { "__sanitizer_metadata_covered" } else { "__sanitizer_metadata_atomics" } }
fn sbm_add_mi(mi: i64) { if position(sbm_mis, mi) < 0 { sbm_mis.push(mi); } }
// getSectionName(SectionSuffix): suffix + version + "!C"
fn sbm_section_name(mi: i64) -> u8[>..] {
    var r: u8[>..] = [];
    r.append(sbm_suffix(mi));
    format_u64_dec(r, sbm_version);
    r.append("!C");
    return r;
}

// isUARSafeCall(CI)
fn sbm_is_uar_safe_call(ci: i32) -> bool {
    let f = called_function(ci);
    if f < 0 { return false; }
    let n = val_name(f);
    return starts_with(n, "llvm.") || func_has_fn_attr(f, AK_NoReturn) || starts_with(n, "__asan_") ||
           starts_with(n, "__hwsan_") || starts_with(n, "__ubsan_") || starts_with(n, "__msan_") || starts_with(n, "__tsan_");
}
// User::isDroppable
fn sbm_is_droppable(i: i32) -> bool {
    if !is_callbase(i) { return false; }
    let id = call_iid(i);
    return id == IID_assume || id == IID_pseudoprobe;
}
// hasUseAfterReturnUnsafeUses(V)
recursive fn sbm_has_uar_unsafe_uses(v: i32) -> bool {
    var u = vals[v].first_use;
    while u >= 0 {
        let usr = uses[u].user;
        u = uses[u].next;
        if vals[usr].kind == VK_INST {
            if inst_is_lifetime_start_or_end(usr) || sbm_is_droppable(usr) { continue; }
            let o = iop(usr);
            if o == OP_CALL && sbm_is_uar_safe_call(usr) { continue; }
            if o == OP_LOAD { continue; }
            if o == OP_STORE && op(usr, 1) == v { continue; }
            if o == OP_GEP { if !sbm_has_uar_unsafe_uses(usr) { continue; } }
            else if o == OP_BITCAST { if !sbm_has_uar_unsafe_uses(usr) { continue; } }
        }
        return true;
    }
    return false;
}
// useAfterReturnUnsafe(I)
fn sbm_use_after_return_unsafe(i: i32) -> bool {
    let o = iop(i);
    if o == OP_ALLOCA { return sbm_has_uar_unsafe_uses(i); }
    if o == OP_CALL {
        let tk = insts[inst_of(i)].pred;
        return (tk == 1 || tk == 2) && !sbm_is_uar_safe_call(i);
    }
    return false;
}

// pretendAtomicAccess(Addr)
fn sbm_pretend_atomic_access(addr0: i32) -> bool {
    if addr0 < 0 { return false; }
    let addr = ic::strip_in_bounds_offsets(addr0);
    if vals[addr].kind != VK_GVAR { return false; }
    let sec = globs[glob_of(addr)].section;
    if sec >= 0 {
        // getInstrProfSectionName(IPSK_cnts, OF, /*AddSegmentInfo=*/false)
        let cnts = if sbm_fmt == TOF_COFF { ".lprfc$M" } else { "__llvm_prf_cnts" };
        if ends_with(sbytes(sec), cnts) { return true; }
    }
    let n = val_name(addr);
    return starts_with(n, "__llvm_gcov") || starts_with(n, "__llvm_gcda");
}

// findAllocaForValue(V, OffsetZero = false)
fn sbm_find_alloca_for_value(v0: i32) -> i32 {
    var result: i32 = -1;
    var visited: i32[>..<] = [];
    var work: i32[>..<] = [];
    visited.push(v0); work.push(v0);
    while work.len > 0 {
        let v = work[work.len - 1];
        work.pop();
        if vals[v].kind != VK_INST { return -1; }
        let o = iop(v);
        var adds: i32[>..<] = [];
        if o == OP_ALLOCA {
            if result >= 0 && result != v { return -1; }
            result = v;
        } else if is_cast_op(o) {
            adds.push(op(v, 0));
        } else if o == OP_PHI {
            for k in phi_nincoming(v) { adds.push(phi_value(v, k)); }
        } else if o == OP_SELECT {
            adds.push(op(v, 1)); adds.push(op(v, 2));
        } else if o == OP_GEP {
            adds.push(op(v, 0));
        } else if is_callbase(v) {
            let r = returned_arg_operand(v);
            if r < 0 { return -1; }
            adds.push(r);
        } else {
            return -1;
        }
        for a in adds { if position(visited, a) < 0 { visited.push(a); work.push(a); } }
    }
    return result;
}

// maybeSharedMutable(Addr)
fn sbm_maybe_shared_mutable(addr0: i32) -> bool {
    if addr0 < 0 { return true; }
    let ai = sbm_find_alloca_for_value(addr0);
    if ai >= 0 && !ct_may_be_captured_bool(ai, true) { return false; }
    let addr = ic::strip_in_bounds_offsets(addr0);
    if vals[addr].kind == VK_GVAR && globs[glob_of(addr)].is_const != 0 { return false; }
    return true;
}

// Instruction::isAtomic
fn sbm_is_atomic(i: i32) -> bool {
    let o = iop(i);
    if o == OP_CMPXCHG || o == OP_ATOMICRMW || o == OP_FENCE { return true; }
    if o == OP_LOAD || o == OP_STORE { return insts[inst_of(i)].ord != 0; }
    return false;
}

// runOn(Instruction &I, MIS, MDB, FeatureMask): (requires covered, new mask)
fn sbm_run_on_inst(i: i32, mask0: u64) -> bool, u64 {
    var mask = mask0;
    var requires_covered = false;
    var atomic_md = false;
    if sbm_uar && (mask & SBM_UAR) == 0 {
        if sbm_use_after_return_unsafe(i) { mask |= SBM_UAR; }
    }
    if sbm_atomics {
        var addr: i32 = -1;
        let o = iop(i);
        if o == OP_STORE { addr = op(i, 1); } else if o == OP_LOAD { addr = op(i, 0); }
        if inst_may_read_or_write_memory(i) && sbm_maybe_shared_mutable(addr) {
            let ss = insts[inst_of(i)].ss;
            let single = ss >= 0 && sbytes(ss) == "singlethread";
            if (sbm_is_atomic(i) && !single) || sbm_pretend_atomic_access(addr) { atomic_md = true; }
            mask |= SBM_ATOMICS;
            requires_covered = true;
        }
    }
    if atomic_md {
        sbm_add_mi(1);
        let sn = sbm_section_name(1);
        inst_set_md(i, MDK_PCSECTIONS, md_get(MK_TUPLE, -1, [md_string(sn[..])], false));
    }
    return requires_covered, mask;
}

// runOn(Function &F, MIS)
fn sbm_run_on_function(f: i32) {
    if func_is_decl(f) { return; }
    if func_has_fn_attr(f, AK_Naked) || func_has_fn_attr(f, AK_DisableSanitizerInstrumentation) { return; }
    if gv_linkage(f) == LK_AVAILABLE_EXTERNALLY { return; }
    var mask: u64 = 0;
    var requires_covered = false;
    if sbm_atomics || sbm_uar {
        var bb = func_first_block(f);
        while bb >= 0 {
            var i = block_first(bb);
            while i >= 0 {
                let rc, nm = sbm_run_on_inst(i, mask);
                mask = nm;
                if rc { requires_covered = true; }
                i = inst_next(i);
            }
            bb = block_next(bb);
        }
    }
    if flag_bool("sanitizer-metadata-nosanitize-attr", true) && aset_find_str(alist_fn(func_attrs(f)), "no_sanitize_thread") >= 0 {
        mask &= ~SBM_ATOMICS;
    }
    if ty_fn_vararg(globs[glob_of(f)].vty) { mask &= ~SBM_UAR; }
    if (mask & SBM_UAR) != 0 { requires_covered = true; }
    if sbm_covered || (mask != 0 && requires_covered) {
        sbm_add_mi(0);
        let sn = sbm_section_name(0);
        let aux = md_get(MK_TUPLE, -1, [md_value(c_int(T_I64, mask as! i64))], false);
        glob_set_md(f, MDK_PCSECTIONS, md_get(MK_TUPLE, -1, [md_string(sn[..]), aux], false));
    }
}

// getSectionMarker(MarkerName, Ty)
fn sbm_marker(m: i32, start: bool, mi: i64) -> i32 {
    var n: u8[>..] = [];
    n.append(if start { "__start_" } else { "__stop_" });
    n.append(sbm_suffix(mi));
    format_u64_dec(n, sbm_version);
    let g = san_new_gvar(m, ty_ptr(0), false, LK_EXTERN_WEAK, -1, n[..]);
    ig_set_visibility(g, 1);
    return g;
}

// SanitizerBinaryMetadataPass::run + SanitizerBinaryMetadata::run
fn sanmd_run(m: i32) -> u32 {
    sbm_covered = flag_bool("sanitizer-metadata-covered", false);
    sbm_atomics = flag_bool("sanitizer-metadata-atomics", false);
    sbm_uar = flag_bool("sanitizer-metadata-uar", false);
    let weak = flag_bool("sanitizer-metadata-weak-callbacks", true);
    let t = triple_parse(tli_triple_str(m));
    sbm_fmt = t.fmt;
    // getVersion: kVersionPtrSizeRel for the medium / large code models
    sbm_version = 2;
    let cm = tli_module_flag_int(m, "Code Model");
    if cm == 3 || cm == 4 { sbm_version |= (1 as u64) << 16; }
    sbm_mis.clear();
    var f = modules[m].first_func;
    while f >= 0 {
        sbm_run_on_function(f);
        f = globs[glob_of(f)].next;
    }
    if sbm_mis.len == 0 { return PA_ALL; }
    let pt = ty_ptr(0);
    let supports_comdat = !(t.fmt == TOF_MachO || t.fmt == TOF_XCOFF || t.fmt == TOF_DXContainer);
    for mi in sbm_mis {
        let st = sbm_marker(m, true, mi);
        let en = sbm_marker(m, false, mi);
        let args: i32[3] = [c_int(T_I32, sbm_version as! i64), st, en];
        let tys: i32[3] = [T_I32, pt, pt];
        var sp: u8[>..] = [];
        sp.append(sbm_prefix(mi));
        format_u64_dec(sp, sbm_version);
        var cn: u8[>..] = []; cn.append(sp); cn.append(".module_ctor");
        var dn: u8[>..] = []; dn.append(sp); dn.append(".module_dtor");
        var an: u8[>..] = []; an.append(sbm_prefix(mi)); an.append("_add");
        var deln: u8[>..] = []; deln.append(sbm_prefix(mi)); deln.append("_del");
        let ctor = san_create_ctor_and_init(m, cn[..], an[..], tys[..], args[..], weak);
        let dtor = san_create_ctor_and_init(m, dn[..], deln[..], tys[..], args[..], weak);
        var ck: i32 = -1;
        var dk: i32 = -1;
        if supports_comdat {
            globs[glob_of(ctor)].comdat = wpd_get_or_insert_comdat(m, val_name(ctor));
            globs[glob_of(dtor)].comdat = wpd_get_or_insert_comdat(m, val_name(dtor));
            ig_set_linkage(ctor, LK_EXTERNAL);
            ig_set_linkage(dtor, LK_EXTERNAL);
            ig_set_visibility(ctor, 1);
            ig_set_visibility(dtor, 1);
            ck = ctor; dk = dtor;
        }
        san_append_to_global_array(m, "llvm.global_ctors", ctor, 2, ck);
        san_append_to_global_array(m, "llvm.global_dtors", dtor, 2, dk);
    }
    return PA_NONE;
}
