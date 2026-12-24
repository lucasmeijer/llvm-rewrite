// Analysis ids and preserved-analysis sets (llvm/include/llvm/IR/PassManager.h PreservedAnalyses), shared by
// the pass manager and every pass. Bit i of a preserved set = analysis A_i is preserved. Analysis sets are
// expanded into their members' bits, so abandon<X> (invalidate<X>: PA_ALL without X's bit) beats any set, as in
// PreservedAnalyses::getChecker. PA_CFG is LLVM's preserveSet<CFGAnalyses>: the bits of every analysis whose
// invalidate() accepts that set (DominatorTree, PostDominatorTree, LoopInfo, CycleInfo, BranchProbabilityInfo,
// BlockFrequencyInfo). A pass that changes the CFG but updates some trees returns those bits explicitly (ADCE:
// dom | postdom, not loops). The invalidation rules themselves are fam.goose's.
let A_DOMTREE = 0;
let A_POSTDOMTREE = 1;
let A_DEMANDED_BITS = 2;     // computed per query; listed so require<>/invalidate<> parse
let A_LOOPS = 3;
let A_CYCLES = 4;
let A_MEMORYSSA = 5;
let A_AA = 6;              // AAManager: stateless; invalidating it (or the DT) invalidates MemorySSA
let A_LRT = 8;               // LastRunTrackingAnalysis (InstCombine skips a rerun with no change in between)
let A_SCEV = 7;              // ScalarEvolution: invalidated unless preserved explicitly, or when domtree/loops go
let A_LVI = 12;              // LazyValueAnalysis: invalidated unless preserved explicitly
let A_BPI = 13;              // BranchProbabilityAnalysis
let A_BFI = 14;              // BlockFrequencyAnalysis
let A_VERIFY = 20;
let A_TARGET_IR = 21;        // TargetIRAnalysis: require<target-ir> creates the function's subtarget
let A_SNR = 24;              // ShouldNotRunFunctionPassesAnalysis: a marker (default invalidate: dropped unless preserved)
let A_ACCESS_INFO = 25;       // LoopAccessAnalysis: LoopAccessInfoManager computes each loop's info on request (laa.goose)
let A_PHI_VALUES = 23;       // PhiValuesAnalysis: computed lazily by its users; nothing reads it any more
let A_ORE = 22;              // OptimizationRemarkEmitterAnalysis: no state without -pass-remarks-with-hotness           // VerifierAnalysis: require<verify> is accepted; no verifier yet (the harness verifies our output)
// Analyses beyond the function level (bits above PA_FN): the call graph and the CGSCC proxies
let A_LCG = 27;              // LazyCallGraphAnalysis (module)
let A_FAMPROXY = 28;         // FunctionAnalysisManagerCGSCCProxy
let A_SCC_ALL = 29;          // AllAnalysesOn<LazyCallGraph::SCC>
let A_NOOP_CGSCC = 30;       // NoOpCGSCCAnalysis
let A_FAM_MPROXY = 31;       // FunctionAnalysisManagerModuleProxy: a module pass that doesn't preserve it clears
                             // every function's results (FAM.clear(), the AssumptionCache too)
let PA_FN: u32 = 0x07FFFFFF; // every function analysis (bits 0..26): AllAnalysesOn<Function>
let PA_ALL: u32 = 0xFFFFFFFF;
let PA_NONE: u32 = 0;
let PA_CFG: u32 = 0x601B;    // domtree | postdomtree | loops | cycles | bpi | bfi
