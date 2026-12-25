// ctx-prof-flatten: port of llvm/lib/Transforms/Instrumentation/PGOCtxProfFlattening.cpp (PGOCtxProfFlatteningPass::run
// with IsPreThinlink = false, removeInstrumentation) for a module without a contextual profile: CtxProfAnalysis::run
// (llvm/lib/Analysis/CtxProfAnalysis.cpp) returns an empty profile when -use-ctx-profile is not given, so the module
// is never "in a specialized module" and only the scope_exit's removeInstrumentation runs.
// Not ported (fail loudly): -use-ctx-profile, ctx-prof-flatten-prethinlink.
import std;
import ir;
import irutil;
import instinfo;
import flags;
import gen_iids;

// isa<InstrProfCntrInstBase>: InstrProfInstBase::isCounterBase
fn cpf_is_counter(i: i32) -> bool {
    let id = inst_iid(i);
    return id == IID_instrprof_cover || id == IID_instrprof_increment || id == IID_instrprof_increment_step ||
        id == IID_instrprof_callsite || id == IID_instrprof_timestamp || id == IID_instrprof_value_profile;
}

// PGOCtxProfFlatteningPass::run(M, MAM) (IsPreThinlink = false)
fn ctx_prof_flatten_run(m: i32) -> u32 {
    if flag_given("use-ctx-profile") && flag_str("use-ctx-profile").len > 0 {
        fatal("ctx-prof-flatten: contextual profiles (-use-ctx-profile) are not ported yet");
    }
    var f = modules[m].first_func;
    while f >= 0 {
        // removeInstrumentation(F)
        if !func_is_decl(f) {
            var bb = func_first_block(f);
            while bb >= 0 {
                var i = block_first(bb);
                while i >= 0 {
                    let ni = inst_next(i);
                    if cpf_is_counter(i) { inst_erase_from_parent(i); }
                    i = ni;
                }
                bb = block_next(bb);
            }
        }
        f = globs[glob_of(f)].next;
    }
    return PA_NONE;
}
