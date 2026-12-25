// rtsan: port of llvm/lib/Transforms/Instrumentation/RealtimeSanitizer.cpp (RealtimeSanitizerPass::run,
// runSanitizeRealtime, runSanitizeRealtimeBlocking, insertCallBeforeInstruction, insertCallAtFunctionEntryPoint,
// insertCallAtAllFunctionExitPoints) with getOrCreateSanitizerCtorAndInitFunctions (tsan.goose) and
// IRBuilder::CreateGlobalString.
// Not ported (fail loudly): llvm::demangle of Microsoft, Rust and D names and of the Itanium manglings the
// instrumentor's demangler subset does not cover (instrumentor_util.goose inm_demangle).
import std;
import ir;
import irutil;
import instinfo;
import gen_attrs;
import sroa;
import analyses;
import build_libcalls;
import sancov;
import tsan;
import instrumentor;
import instrumentor_util;

// insertCallBeforeInstruction(Fn, I, FunctionName, FunctionArgs): void FunctionName(arg types), IRBuilder<> (I)
fn rts_insert_call_before(i: i32, name: const u8[:], argsv: const i32[:]) {
    var ps: i32[>..<] = [];
    for a in argsv { ps.push(vals[a].ty); }
    let f, fty = san_get_or_insert_fn(name, T_VOID, ps, 0);
    irb_set_before(i);
    irb_set_prefix("");
    irb_prefixed = false;
    san_call(f, fty, argsv);
}

// RealtimeSanitizerPass::run(M, MAM)
fn rtsan_run(m: i32) -> u32 {
    tsn_get_or_create_ctor(m, "rtsan.module_ctor", "__rtsan_ensure_initialized");
    let none: i32[0] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            if func_has_fn_attr(f, AK_SanitizeRealtime) {
                // runSanitizeRealtime
                rts_insert_call_before(block_first(func_entry(f)), "__rtsan_realtime_enter", none[..]);
                var rets: i32[>..<] = [];
                var bb = func_first_block(f);
                while bb >= 0 {
                    var i = block_first(bb);
                    while i >= 0 { if iop(i) == OP_RET { rets.push(i); } i = inst_next(i); }
                    bb = block_next(bb);
                }
                for r in rets { rts_insert_call_before(r, "__rtsan_realtime_exit", none[..]); }
            }
            if func_has_fn_attr(f, AK_SanitizeRealtimeBlocking) {
                // runSanitizeRealtimeBlocking: Builder.CreateGlobalString(demangle(Fn.getName()))
                let dn = inm_demangle(val_name(f));
                let gs = inm_create_global_string(sbytes(dn), "", 0);
                rts_insert_call_before(block_first(func_entry(f)), "__rtsan_notify_blocking_call", [gs]);
            }
        }
        f = globs[glob_of(f)].next;
    }
    irb_dl = -1;
    return PA_NONE;
}
