// opt -passes=... registration of the IR passes llc runs (or can run) before instruction selection (the L1.codegen-ir and
// L1.extra.cg units; pass ids 2000..2199). passmgr.goose calls cgo_parse_* while parsing a pipeline and cgo_run_*
// for these ids, like extra_passes.goose does for 1600..1999. The new-PM wrappers follow the passes' run()
// methods (CodeGenPrepare.cpp, AtomicExpandPass.cpp, LoopStrengthReduce.cpp, PreISelIntrinsicLowering.cpp, ...);
// opt's TargetMachine has CodeGenOptLevel -codegen-opt-level (0 = None unless given, optdriver.cpp).
import std;
import ir;
import irutil;
import analyses;
import tti;
import loopinfo;
import flags;
import cgp;
import cgp_tl;
import cg_atomic;
import cg_preisel;
import pilc;
import consthoist;
import interleaved_access;
import expand_reductions;
import x86_partial_reduction;
import lsr_impl;
import loop_term_fold;
import stack_protector;
import dwarf_eh_prepare;
import safe_stack;
import x86_lower_amx_type;
import objcarc_contract;
import objcarc_expand;
import cg_simple;
import replace_with_veclib;

let CGO_CODEGENPREPARE = 2000;
let CGO_ATOMIC_EXPAND = 2001;
let CGO_PARTIALLY_INLINE_LIBCALLS = 2002;
let CGO_CONSTHOIST = 2003;
let CGO_INTERLEAVED_ACCESS = 2004;
let CGO_EXPAND_REDUCTIONS = 2005;
let CGO_X86_PARTIAL_REDUCTION = 2006;
let CGO_STACK_PROTECTOR = 2007;
let CGO_DWARF_EH_PREPARE = 2008;
let CGO_SAFE_STACK = 2009;
let CGO_REPLACE_WITH_VECLIB = 2010;
let CGO_UNREACHABLE_BLOCK_ELIM = 2011;
let CGO_OBJC_ARC_CONTRACT = 2012;
let CGO_X86_LOWER_AMX_TYPE = 2013;
let CGO_X86_LOWER_AMX_INTRINSICS = 2014;
let CGO_OBJC_ARC_EXPAND = 2015;
let CGO_LOOP_REDUCE = 2050;           // loop passes
let CGO_CANON_FREEZE = 2051;
let CGO_LOOP_TERM_FOLD = 2052;
let CGO_PRE_ISEL = 2100;              // module passes
let CGO_NOOP_MODULE = 2101;           // require<libcall-lowering-info> / invalidate<libcall-lowering-info>

fn cgo_is_ours(p: i64) -> bool { p >= 2000 && p < 2200 }

// A function pass name -> (pass id, arg, required); pass id -1 if not ours. "required" follows LLVM's
// RequiredPassInfoMixin (such passes also run on optnone functions).
fn cgo_parse_function(name: const u8[:]) -> i32, i32, bool {
    if name == "codegenprepare" { return CGO_CODEGENPREPARE as i32, 0, false; }
    if name == "atomic-expand" { return CGO_ATOMIC_EXPAND as i32, 0, true; }
    if name == "partially-inline-libcalls" { return CGO_PARTIALLY_INLINE_LIBCALLS as i32, 0, false; }
    if name == "consthoist" { return CGO_CONSTHOIST as i32, 0, false; }
    if name == "interleaved-access" { return CGO_INTERLEAVED_ACCESS as i32, 0, false; }
    if name == "expand-reductions" { return CGO_EXPAND_REDUCTIONS as i32, 0, false; }
    if name == "x86-partial-reduction" { return CGO_X86_PARTIAL_REDUCTION as i32, 0, false; }
    if name == "stack-protector" { return CGO_STACK_PROTECTOR as i32, 0, true; }
    if name == "dwarf-eh-prepare" { return CGO_DWARF_EH_PREPARE as i32, 0, true; }
    if name == "safe-stack" { return CGO_SAFE_STACK as i32, 0, true; }
    if name == "replace-with-veclib" { return CGO_REPLACE_WITH_VECLIB as i32, 0, true; }
    if name == "unreachableblockelim" { return CGO_UNREACHABLE_BLOCK_ELIM as i32, 0, true; }
    if name == "objc-arc-contract" { return CGO_OBJC_ARC_CONTRACT as i32, 0, false; }
    if name == "objc-arc-expand" { return CGO_OBJC_ARC_EXPAND as i32, 0, false; }
    if name == "x86-lower-amx-type" { return CGO_X86_LOWER_AMX_TYPE as i32, 0, true; }
    if name == "x86-lower-amx-intrinsics" { return CGO_X86_LOWER_AMX_INTRINSICS as i32, 0, true; }
    return -1, 0, false;
}
// A loop pass name -> (pass id, arg, required)
fn cgo_parse_loop(name: const u8[:]) -> i32, i32, bool {
    if name == "loop-reduce" { return CGO_LOOP_REDUCE as i32, 0, false; }
    if name == "canon-freeze" { return CGO_CANON_FREEZE as i32, 0, false; }
    if name == "loop-term-fold" { return CGO_LOOP_TERM_FOLD as i32, 0, false; }
    return -1, 0, false;
}
// A module pass name -> (pass id, arg, required)
fn cgo_parse_module(name: const u8[:]) -> i32, i32, bool {
    if name == "pre-isel-intrinsic-lowering" { return CGO_PRE_ISEL as i32, 0, true; }
    // LibcallLoweringModuleAnalysis: nothing to compute (the libcall decisions are made where they are used)
    if name == "require<libcall-lowering-info>" || name == "invalidate<libcall-lowering-info>" { return CGO_NOOP_MODULE as i32, 0, true; }
    return -1, 0, false;
}

fn cgo_class_name(p: i64) -> const u8[:] {
    return match p {
        CGO_CODEGENPREPARE => "CodeGenPreparePass",
        CGO_ATOMIC_EXPAND => "AtomicExpandPass",
        CGO_PARTIALLY_INLINE_LIBCALLS => "PartiallyInlineLibCallsPass",
        CGO_CONSTHOIST => "ConstantHoistingPass",
        CGO_INTERLEAVED_ACCESS => "InterleavedAccessPass",
        CGO_EXPAND_REDUCTIONS => "ExpandReductionsPass",
        CGO_X86_PARTIAL_REDUCTION => "X86PartialReductionPass",
        CGO_STACK_PROTECTOR => "StackProtectorPass",
        CGO_DWARF_EH_PREPARE => "DwarfEHPreparePass",
        CGO_SAFE_STACK => "SafeStackPass",
        CGO_REPLACE_WITH_VECLIB => "ReplaceWithVeclib",
        CGO_UNREACHABLE_BLOCK_ELIM => "UnreachableBlockElimPass",
        CGO_OBJC_ARC_CONTRACT => "ObjCARCContractPass",
        CGO_OBJC_ARC_EXPAND => "ObjCARCExpandPass",
        CGO_X86_LOWER_AMX_TYPE => "X86LowerAMXTypePass",
        CGO_X86_LOWER_AMX_INTRINSICS => "X86LowerAMXIntrinsicsPass",
        CGO_LOOP_REDUCE => "LoopStrengthReducePass",
        CGO_CANON_FREEZE => "CanonicalizeFreezeInLoopsPass",
        CGO_LOOP_TERM_FOLD => "LoopTermFoldPass",
        CGO_PRE_ISEL => "PreISelIntrinsicLoweringPass",
        CGO_NOOP_MODULE => "RequireAnalysisPass",
        _ => "Pass",
    };
}

fn cgo_run_function(p: i64, arg: i32, fv: i32) -> u32 {
    tti_init_function(fv, globs[glob_of(fv)].module);
    match p {
        CGO_CODEGENPREPARE => {
            cgp_tl_opt_level = flag_int("codegen-opt-level", 0);
            let pa = cgp_entry(fv);
            cgp_tl_opt_level = 2;
            return pa;
        },
        CGO_ATOMIC_EXPAND => { return cg_atomic_expand_run(fv); },
        CGO_PARTIALLY_INLINE_LIBCALLS => { return pilc_run(fv); },
        CGO_CONSTHOIST => { return consthoist_run(fv); },
        CGO_INTERLEAVED_ACCESS => { return interleaved_access_run(fv); },
        CGO_EXPAND_REDUCTIONS => { return expand_reductions_run(fv); },
        CGO_X86_PARTIAL_REDUCTION => { return x86_partial_reduction_run(fv); },
        // opt's TargetMachine: EnableFastISel off; changed: SSPLayoutAnalysis and the DominatorTree preserved
        CGO_STACK_PROTECTOR => { if stack_protector_run(fv, false) { return (1 as u32) << A_DOMTREE; } return PA_ALL; },
        // TM->getOptLevel() is -codegen-opt-level (0 unless given). LLVM keeps the DominatorTree up to date; ours
        // is not told about the unwind_resume edges, so nothing is claimed preserved
        // SafeStackPass::run: the DominatorTree is preserved (we do not update ours: nothing preserved)
        CGO_REPLACE_WITH_VECLIB => { if replace_with_veclib_run(fv) { return PA_CFG; } return PA_ALL; },
        // UnreachableBlockElimPass::run: the DominatorTree is preserved when something changed
        CGO_UNREACHABLE_BLOCK_ELIM => { return unreachable_block_elim_run(fv); },
        // X86LowerAMXTypePass::run: the CFG analyses are preserved; the TM's opt level is -codegen-opt-level
        CGO_X86_LOWER_AMX_TYPE => {
            if x86_lower_amx_type_run(fv, flag_int("codegen-opt-level", 0) == 0) { return PA_CFG; }
            return PA_ALL;
        },
        CGO_X86_LOWER_AMX_INTRINSICS => {
            if flag_bool("enable-x86-scalar-amx", false) { fatal("opt: x86-lower-amx-intrinsics with -enable-x86-scalar-amx is not implemented yet in the Goose opt"); }
            return PA_ALL;
        },
        // ObjCARCExpandPass::run: the CFG analyses are preserved
        CGO_OBJC_ARC_EXPAND => { if objcarc_expand_run(fv) { return PA_CFG; } return PA_ALL; },
        // ObjCARCContractPass::run: the CFG analyses survive unless an invoke's normal edge was split
        CGO_OBJC_ARC_CONTRACT => {
            let ch, cfg = objcarc_contract_run(fv);
            if !ch { return PA_ALL; }
            return if cfg { PA_NONE } else { PA_CFG };
        },
        CGO_SAFE_STACK => { if safe_stack_run(fv) { return PA_NONE; } return PA_ALL; },
        CGO_DWARF_EH_PREPARE => {
            if dwarf_eh_prepare_run(fv, flag_int("codegen-opt-level", 0) == 0) { return PA_NONE; }
            return PA_ALL;
        },
        _ => { fatal("internal: unknown codegen function pass id"); return PA_ALL; },
    }
}

fn cgo_run_loop(p: i64, arg: i32, l: i32, use_mssa: bool) -> u32 {
    let fv = block_func(loop_header(l));
    tti_init_function(fv, globs[glob_of(fv)].module);
    match p {
        CGO_LOOP_REDUCE => { return lsr_loop_pass_run(l); },
        CGO_CANON_FREEZE => { return canon_freeze_loop_pass_run(l); },
        CGO_LOOP_TERM_FOLD => { return loop_term_fold_loop_pass_run(l); },
        _ => { fatal("internal: unknown codegen loop pass id"); return PA_ALL; },
    }
}

// Returns the module pass's preserved set (PA_ALL = no change).
fn cgo_run_module(p: i64, arg: i32, m: i32) -> u32 {
    match p {
        CGO_PRE_ISEL => { if pre_isel_intrinsic_lowering_run(m) { return PA_NONE; } return PA_ALL; },
        CGO_NOOP_MODULE => { return PA_ALL; },
        _ => { fatal("internal: unknown codegen module pass id"); return PA_ALL; },
    }
}
