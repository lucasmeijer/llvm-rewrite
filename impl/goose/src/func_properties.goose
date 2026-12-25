// print<func-properties>: port of llvm/lib/Analysis/FunctionPropertiesAnalysis.cpp (getNumBlocksFromCond, getUses,
// FunctionPropertiesInfo::updateForBB / updateAggregateStats / getFunctionPropertiesInfo / print,
// FunctionPropertiesPrinterPass) with llvm/include/llvm/IR/FunctionProperties.def's property order. The IR2Vec
// function embedding needs a cached IR2VecVocabAnalysis, which only the InlineAdvisor computes: never here.
// Not ported: the incremental FunctionPropertiesUpdater (used by the ML inline advisor).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import loopinfo;
import ir2vec;
import constfold;

// the properties, in FunctionProperties.def order; the first 9 are FUNCTION_PROPERTY, the rest DETAILED_
let FP_NAMES: const u8[:][50] = ["BasicBlockCount", "BlocksReachedFromConditionalInstruction", "Uses",
    "DirectCallsToDefinedFunctions", "LoadInstCount", "StoreInstCount", "MaxLoopDepth", "TopLevelLoopCount",
    "TotalInstructionCount", "BasicBlocksWithSingleSuccessor", "BasicBlocksWithTwoSuccessors",
    "BasicBlocksWithMoreThanTwoSuccessors", "BasicBlocksWithSinglePredecessor", "BasicBlocksWithTwoPredecessors",
    "BasicBlocksWithMoreThanTwoPredecessors", "BigBasicBlocks", "MediumBasicBlocks", "SmallBasicBlocks",
    "CastInstructionCount", "FloatingPointInstructionCount", "IntegerInstructionCount", "ConstantIntOperandCount",
    "ConstantFPOperandCount", "ConstantOperandCount", "InstructionOperandCount", "BasicBlockOperandCount",
    "GlobalValueOperandCount", "InlineAsmOperandCount", "ArgumentOperandCount", "UnknownOperandCount",
    "CriticalEdgeCount", "ControlFlowEdgeCount", "UnconditionalBranchCount", "ConditionalBranchCount",
    "BranchInstructionCount", "BranchSuccessorCount", "SwitchInstructionCount", "SwitchSuccessorCount",
    "IntrinsicCount", "NoReturnCallCount", "DirectCallCount", "IndirectCallCount", "CallReturnsIntegerCount",
    "CallReturnsFloatCount", "CallReturnsPointerCount", "CallReturnsVectorIntCount", "CallReturnsVectorFloatCount",
    "CallReturnsVectorPointerCount", "CallWithManyArgumentsCount", "CallWithPointerArgumentCount"];
let FPP_BB = 0; let FPP_COND = 1; let FPP_USES = 2; let FPP_DIRECT_DEF = 3; let FPP_LOAD = 4; let FPP_STORE = 5;
let FPP_MAXDEPTH = 6; let FPP_TOPLOOPS = 7; let FPP_TOTAL = 8; let FPP_SUCC1 = 9; let FPP_SUCC2 = 10; let FPP_SUCCN = 11;
let FPP_PRED1 = 12; let FPP_PRED2 = 13; let FPP_PREDN = 14; let FPP_BIG = 15; let FPP_MEDIUM = 16; let FPP_SMALL = 17;
let FPP_CAST = 18; let FPP_FLOAT = 19; let FPP_INT = 20; let FPP_OP_CINT = 21; let FPP_OP_CFP = 22; let FPP_OP_CONST = 23;
let FPP_OP_INST = 24; let FPP_OP_BB = 25; let FPP_OP_GV = 26; let FPP_OP_ASM = 27; let FPP_OP_ARG = 28; let FPP_OP_UNK = 29;
let FPP_CRIT = 30; let FPP_EDGES = 31; let FPP_UNCOND = 32; let FPP_CONDBR = 33; let FPP_BR = 34; let FPP_BR_SUCC = 35;
let FPP_SWITCH = 36; let FPP_SWITCH_SUCC = 37; let FPP_INTRINSIC = 38; let FPP_NORETURN = 39; let FPP_DIRECT = 40;
let FPP_INDIRECT = 41; let FPP_RET_INT = 42; let FPP_RET_FP = 43; let FPP_RET_PTR = 44; let FPP_RET_VINT = 45;
let FPP_RET_VFP = 46; let FPP_RET_VPTR = 47; let FPP_MANY_ARGS = 48; let FPP_PTR_ARG = 49;

var fpp: i64[50];

// F.getNumUses()
// (a BlockAddress is not a user of its function in LLVM 23: its only operand is the block)
fn fpp_num_uses(v: i32) -> i64 {
    var c: i64 = 0;
    var u = vals[v].first_use;
    while u >= 0 { if vals[uses[u].user].kind != VK_BLOCKADDR { c++; } u = uses[u].next; }
    return c;
}
// Function::isIntrinsic: the name starts with "llvm."
fn fpp_is_intrinsic_fn(f: i32) -> bool { let n = val_name(f); return n.len >= 5 && n[..5] == "llvm."; }
// CallBase::isIndirectCall
fn fpp_is_indirect(c: i32) -> bool {
    let v = cb_callee(c);
    if is_constant(v) { return false; }
    return vals[v].kind != VK_INLINEASM;
}
// isa<ConstantFP>: scalars and LLVM 23's vector-typed FP splats
fn fpp_is_cfp(v: i32) -> bool {
    let k = vals[v].kind;
    if k == VK_CFP { return true; }
    if !ty_is_vector(vals[v].ty) || !ty_is_fp(ty_scalar(vals[v].ty)) { return false; }
    if k == VK_CVECTOR || k == VK_CDVECTOR || k == VK_AGGZERO { return c_is_vector_cfp(v); }
    if k == VK_CEXPR && ty_kind(vals[v].ty) == TK_SVEC { let s = c_splat_value(v); return s >= 0 && vals[s].kind == VK_CFP; }
    return false;
}

// updateForBB(BB, +1)
fn fpp_update_for_bb(bb: i32, detailed: bool) {
    fpp[FPP_BB] += 1;
    let t = block_terminator(bb);
    if t >= 0 && iop(t) == OP_CONDBR { fpp[FPP_COND] += term_nsucc(t); }
    else if t >= 0 && iop(t) == OP_SWITCH { fpp[FPP_COND] += (nops(t) - 2) / 2 + 1; }
    var n: i64 = 0;
    var i = block_first(bb);
    while i >= 0 {
        n++;
        if is_callbase(i) {
            let f = called_function(i);
            if f >= 0 && !fpp_is_intrinsic_fn(f) && !func_is_decl(f) { fpp[FPP_DIRECT_DEF] += 1; }
        }
        if iop(i) == OP_LOAD { fpp[FPP_LOAD] += 1; } else if iop(i) == OP_STORE { fpp[FPP_STORE] += 1; }
        i = inst_next(i);
    }
    fpp[FPP_TOTAL] += n;
    if !detailed { return; }
    let sc = if t >= 0 { term_nsucc(t) } else { 0 };
    if sc == 1 { fpp[FPP_SUCC1] += 1; } else if sc == 2 { fpp[FPP_SUCC2] += 1; } else if sc > 2 { fpp[FPP_SUCCN] += 1; }
    let pc = pred_count(bb);
    if pc == 1 { fpp[FPP_PRED1] += 1; } else if pc == 2 { fpp[FPP_PRED2] += 1; } else if pc >= 3 { fpp[FPP_PREDN] += 1; }
    // classified by the running TotalInstructionCount (as LLVM does)
    if fpp[FPP_TOTAL] > flag_int("big-basic-block-instruction-threshold", 500) { fpp[FPP_BIG] += 1; }
    else if fpp[FPP_TOTAL] > flag_int("medium-basic-block-instruction-threshold", 15) { fpp[FPP_MEDIUM] += 1; }
    else { fpp[FPP_SMALL] += 1; }
    if sc > 1 { for k in sc { if pred_count(term_succ(t, k)) >= 2 { fpp[FPP_CRIT] += 1; } } }
    fpp[FPP_EDGES] += sc;
    if t >= 0 && iop(t) == OP_BR { fpp[FPP_BR] += 1; fpp[FPP_BR_SUCC] += 1; fpp[FPP_UNCOND] += 1; }
    else if t >= 0 && iop(t) == OP_CONDBR { fpp[FPP_BR] += 1; fpp[FPP_BR_SUCC] += 2; fpp[FPP_CONDBR] += 1; }
    else if t >= 0 && iop(t) == OP_SWITCH { fpp[FPP_SWITCH] += 1; fpp[FPP_SWITCH_SUCC] += sc; }
    let many = flag_int("call-with-many-arguments-threshold", 4);
    var ops: i32[>..<] = [];
    i = block_first(bb);
    while i >= 0 {
        if is_cast_op(iop(i)) { fpp[FPP_CAST] += 1; }
        let rt = vals[i].ty;
        if ty_kind(rt) == TK_FLOAT { fpp[FPP_FLOAT] += 1; } else if ty_kind(rt) == TK_INT { fpp[FPP_INT] += 1; }
        if iop(i) == OP_CALL {
            let f = called_function(i);
            if f >= 0 && fpp_is_intrinsic_fn(f) { fpp[FPP_INTRINSIC] += 1; }
            if call_has_fn_attr(i, AK_NoReturn) { fpp[FPP_NORETURN] += 1; }
            if fpp_is_indirect(i) { fpp[FPP_INDIRECT] += 1; } else { fpp[FPP_DIRECT] += 1; }
            let rk = ty_kind(rt);
            if rk == TK_INT { fpp[FPP_RET_INT] += 1; }
            else if ty_is_fp(rt) { fpp[FPP_RET_FP] += 1; }
            else if rk == TK_PTR { fpp[FPP_RET_PTR] += 1; }
            else if ty_is_vector(rt) {
                let sk = ty_kind(ty_scalar(rt));
                if sk == TK_INT { fpp[FPP_RET_VINT] += 1; }
                else if ty_is_fp(ty_scalar(rt)) { fpp[FPP_RET_VFP] += 1; }
                else if sk == TK_PTR { fpp[FPP_RET_VPTR] += 1; }
            }
            let na = cb_nargs(i);
            if na > many { fpp[FPP_MANY_ARGS] += 1; }
            for k in na { if ty_kind(vals[cb_arg(i, k)].ty) == TK_PTR { fpp[FPP_PTR_ARG] += 1; break; } }
        }
        iv_operands(i, ops);
        for o in ops {
            let k = vals[o].kind;
            if k == VK_FUNC || k == VK_ALIAS || k == VK_IFUNC || k == VK_GVAR { fpp[FPP_OP_GV] += 1; }
            else if k == VK_CINT && ty_kind(ty_scalar(vals[o].ty)) != TK_BYTE { fpp[FPP_OP_CINT] += 1; }
            else if fpp_is_cfp(o) { fpp[FPP_OP_CFP] += 1; }
            else if is_constant(o) { fpp[FPP_OP_CONST] += 1; }
            else if k == VK_INST { fpp[FPP_OP_INST] += 1; }
            else if k == VK_BLOCK { fpp[FPP_OP_BB] += 1; }
            else if k == VK_INLINEASM { fpp[FPP_OP_ASM] += 1; }
            else if k == VK_ARG { fpp[FPP_OP_ARG] += 1; }
            else { fpp[FPP_OP_UNK] += 1; }
        }
        i = inst_next(i);
    }
}

// FunctionPropertiesPrinterPass::run
fn func_properties_print(fv: i32) {
    errs(str("Printing analysis results of CFA for function '", val_name(fv), "':\n"));
    for k in 50 { fpp[k] = 0; }
    let detailed = flag_bool("enable-detailed-function-properties", false);
    // getFunctionPropertiesInfo: the blocks reachable from the entry, in function order
    var reach: bool[>..<] = [];
    var wl: i32[>..<] = [];
    fn mark(b: i32) -> bool {
        while reach.len <= (b as i64) { reach.push(false); }
        if reach[b] { return false; }
        reach[b] = true;
        return true;
    }
    let e = func_entry(fv);
    mark(e);
    wl.push(e);
    while wl.len > 0 {
        let b = wl.pop();
        for k in block_nsucc(b) { let s = block_succ(b, k); if mark(s) { wl.push(s); } }
    }
    var bb = func_first_block(fv);
    while bb >= 0 {
        if (bb as i64) < reach.len && reach[bb] { fpp_update_for_bb(bb, detailed); }
        bb = block_next(bb);
    }
    // updateAggregateStats
    let lk = globs[glob_of(fv)].linkage as i64;
    fpp[FPP_USES] = (if lk == LK_INTERNAL || lk == LK_PRIVATE { 0 } else { 1 }) + fpp_num_uses(fv);
    li_compute(fv);
    fpp[FPP_TOPLOOPS] = li_ntop(fv);
    var lw: i32[>..<] = [];
    for k in li_ntop(fv) { lw.push(li_top(fv, k)); }
    var j: i64 = 0;
    while j < lw.len {
        let l = lw[j];
        j++;
        let d = loop_depth(l);
        if d > fpp[FPP_MAXDEPTH] { fpp[FPP_MAXDEPTH] = d; }
        for k in loop_nsubs(l) { lw.push(loop_sub(l, k)); }
    }
    for k in 50 {
        if k >= 9 && !detailed { break; }
        errs(str(FP_NAMES[k], ": ", fpp[k], "\n"));
    }
    errs("\n");
}
