// prof_verify: prof-inject (ProfileInjectorPass) and prof-verify (ProfileVerifierPass). Ported from
// llvm/lib/Transforms/Utils/ProfileVerify.cpp (ProfileInjector::inject, getTerminatorBenefitingFromMDProf,
// isAsmOnly, emitProfileError, ProfileVerifierPass::run for the module and for a function) with
// isExplicitlyUnknownProfileMetadata (llvm/lib/IR/ProfDataUtils.cpp).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import bpi;
import psi;
import ipo_globals;
import inline_function;
import pgo_use;
import autoupgrade;
import instrumentor_cfg;
import profdata;
import simplifycfg;

// getTerminatorBenefitingFromMDProf(BB): -1 if none
fn pv_term_benefiting(bb: i32) -> i32 {
    let t = block_terminator(bb);
    if t < 0 || term_nsucc(t) < 2 { return -1; }
    let o = iop(t);
    if o == OP_CONDBR || o == OP_SWITCH || o == OP_INDIRECTBR || o == OP_CALLBR { return t; }
    return -1;
}
// isAsmOnly(F)
fn pv_asm_only(fv: i32) -> bool {
    if !func_has_fn_attr(fv, AK_Naked) { return false; }
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 && inst_next(i) >= 0 {
            if !is_callbase(i) || vals[cb_callee(i)].kind != VK_INLINEASM { return false; }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    return true;
}
// emitProfileError: LLVMContext::emitError prints the error and opt goes on; NewPMDriver then exits 1 without
// writing the output (HasErrors, opt.goose)
fn pv_error(fv: i32, msg: const u8[:]) {
    errs(str("error: Profile verification failed for function '", val_name(fv), "': ", msg, "\n"));
    inm_had_error = true;
}
fn pv_weights(i: i32, ws: const u64[:]) {
    var opsv: i32[>..<] = [];
    opsv.push(md_string("branch_weights"));
    for w in ws { opsv.push(md_value(c_int(T_I32, (w & 0xFFFFFFFF) as! i64))); }
    inst_set_md(i, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false));
}
fn pv_gcd(a0: u64, b0: u64) -> u64 { var a = a0; var b = b0; while b != 0 { let t = a % b; a = b; b = t; } return a; }

// ProfileInjector::inject
fn prof_inject_run(fv: i32) -> u32 {
    if pv_asm_only(fv) { return PA_ALL; }
    bpi_get(fv);
    let has, ec0 = fn_entry_count(fv);
    var ec = ec0;
    if !has {
        ec = flag_int("profcheck-default-function-entry-count", 1000) as! u64;
        fn_set_entry_count(fv, ec);
    }
    // the entry count is set even when nothing else changes (inject() then returns false: PreservedAnalyses::all)
    if ec == 0 { return PA_ALL; }
    let sel = flag_bool("profcheck-annotate-select", true);
    let for_test = flag_bool("profcheck-weights-for-test", false);
    let primes: u64[19] = [3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71];
    var off: u64 = 0;
    var bb = func_first_block(fv);
    var did = false;
    while bb >= 0 {
        if sel {
            var i = block_first(bb);
            while i >= 0 {
                if iop(i) == OP_SELECT && !ty_is_vector(vals[op(i, 0)].ty) && inst_get_md(i, MDK_PROF) < 0 {
                    let tw = flag_int("profcheck-default-select-true-weight", 2) as! u64;
                    let fw = flag_int("profcheck-default-select-false-weight", 3) as! u64;
                    pv_weights(i, [tw, fw]);
                }
                i = inst_next(i);
            }
        }
        let t = pv_term_benefiting(bb);
        if t >= 0 && inst_get_md(t, MDK_PROF) < 0 {
            var ws: u64[>..<] = [];
            let ns = term_nsucc(t);
            if for_test {
                for k in ns { ws.push(primes[((off + (k as u64)) % 19) as i64]); }
                off++;
            } else {
                var ps: u64[>..<] = [];
                for k in ns { ps.push(bpi_edge_prob_to(bb, term_succ(t, k)) as u64); }
                var g: u64 = 0;
                var first = true;
                for p in ps { if p != 0 { if first { g = p; first = false; } } }
                if first { fatal("internal: prof-inject: all branch probabilities are zero"); }
                for p, k in ps { if k > 0 && p != 0 { g = pv_gcd(g, p); } }
                for p in ps { ws.push(p / g); }
            }
            pv_weights(t, ws[..]);
            did = true;
        }
        bb = block_next(bb);
    }
    if !did { return PA_ALL; }
    return PA_NONE;
}

// ProfileVerifierPass::run(F)
fn pv_verify_function(fv: i32, ignore: const i32[:]) {
    if pv_asm_only(fv) { return; }
    for x in ignore { if x == fv { return; } }
    let has, ec = fn_entry_count(fv);
    if !has {
        let md = func_get_md(fv, MDK_PROF);
        if md < 0 || !(mds[md].nops == 2 && pd_md_string_is(md_op(md, 0), "unknown")) {
            pv_error(fv, "function entry count missing (set to 0 if cold)");
            return;
        }
    } else if ec == 0 { return; }
    let sel = flag_bool("profcheck-annotate-select", true);
    var bb = func_first_block(fv);
    while bb >= 0 {
        if sel {
            var i = block_first(bb);
            while i >= 0 {
                if iop(i) == OP_SELECT && !ty_is_vector(vals[op(i, 0)].ty) && inst_get_md(i, MDK_PROF) < 0 { pv_error(fv, "select annotation missing"); }
                i = inst_next(i);
            }
        }
        let t = pv_term_benefiting(bb);
        if t >= 0 && inst_get_md(t, MDK_PROF) < 0 { pv_error(fv, "branch annotation missing"); }
        bb = block_next(bb);
    }
}

// ProfileVerifierPass::run(M)
fn prof_verify_run(m: i32) -> u32 {
    var ignore: i32[>..<] = [];
    for name in ["llvm.global_ctors", "llvm.global_dtors"] {
        let gv = ig_module_gvar(m, name, true);
        if gv < 0 || !ig_has_init(gv) { continue; }
        let ca = ig_init(gv);
        if vals[ca].kind != VK_CARRAY { continue; }
        for k in nops(ca) {
            let cs = op(ca, k);
            if vals[cs].kind != VK_CSTRUCT || nops(cs) < 2 { continue; }
            let f = strip_pointer_casts(op(cs, 1));
            if is_func(f) { ignore.push(f); }
        }
    }
    var f = modules[m].first_func;
    while f >= 0 {
        // the Wrapper is an OptionalPassInfoMixin function pass: skipped on optnone functions
        if !func_is_decl(f) && !func_has_fn_attr(f, AK_OptimizeNone) { pv_verify_function(f, ignore[..]); }
        f = globs[glob_of(f)].next;
    }
    return PA_ALL;
}
