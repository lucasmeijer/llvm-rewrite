// Command-line options of passes (LLVM's cl::opt), the analysis printers' output stream, and the
// value-as-operand text helper the printers use.
import std;
import ir;
import printer;

// ---------------------------------------------------------------------------------------------
// cl::opt flags. opt.goose records every "-name[=value]" it doesn't handle itself; flag_known() decides which
// are accepted (unknown ones fail loudly, as `opt` does with "Unknown command line argument").

struct Flag { name: i32, value: i32 }
var cl_flags: Flag[>..];
var cl_mattr: u8[>..];     // -mattr (target features for the TargetTransformInfo)
var cl_mcpu: u8[>..];      // -mcpu

// Options passes read. Options that would change output in ways we don't implement are not listed, so they
// fail loudly. Options listed as no-ops change nothing we print (e.g. extra verification).
// a -pass-remarks*= filter was given (OptimizationRemarkEmitter::enabled()); set by opt.goose's argument parsing
var opt_remarks_enabled: bool = false;
let KNOWN_FLAGS: const u8[:][] = [
    "vectorize-slp", "slp-vectorize-hor", "slp-vectorize-hor-store", "slp-postprocess-stores-operands",   // slp-vectorizer
    "slp-non-vectorizables-as-reductions", "slp-vectorize-poor-throughput", "slp-threshold", "slp-recursion-max-depth",
    "slp-max-reg-size", "slp-min-reg-size", "slp-reorder-debug", "slp-revec", "slp-max-vf", "slp-schedule-budget", "slp-min-tree-size",
    "slp-phi-vectorization-budget", "slp-vectorize-non-power-of-2", "slp-enable-masked-stores", "slp-inst-count-check",
    "slp-copyable-elements", "slp-cost-loop-trip-count", "slp-disable-tree-reorder", "slp-max-look-ahead-depth",
    "slp-max-root-look-ahead-depth", "slp-per-lane-gather-scale", "slp-split-alternate-instructions",
    // no-ops without legal strided loads / stores (TTI::isLegalStridedLoadStore: false on X86 and NoTTI);
    // -slp-enable-strided-stores=true (strided store chains) fails loudly in slp.goose
    "slp-max-stride", "slp-min-strided-loads", "slp-min-strided-stores", "slp-force-strided-loads", "slp-enable-strided-stores",
    "debug-only",                                        // -debug-only=SLP: SLPVectorizer traces (release LLVM rejects it)
    "disable-cgp-branch-opts", "disable-complex-addr-modes", "cgp-verify-bfi-updates", "codegen-opt-level",   // llc IR passes
    "cgp-icmp-eq2icmp-st", "cgp-optimize-phi-types", "cgp-type-promotion-merge", "disable-cgp-delete-phis",
    "disable-cgp-ext-ld-promotion", "disable-preheader-prot", "enable-andcmp-sinking", "cgp-freq-ratio-to-skip-merge",
    "cgp-max-address-users-to-scan", "cgpp-huge-func", "enable-lsr-phielim", "lsr-exp-narrow", "lsr-filter-same-scaled-reg",
    "lsr-insns-cost", "lsr-complexity-limit", "lsr-setupcost-depth-limit", "profile-guided-section-prefix",
    "profile-unknown-in-special-section", "disable-cgp-select2branch", "addr-sink-using-gep", "addr-sink-new-phis",
    "addr-sink-new-select", "force-split-store", "consthoist-with-block-frequency", "consthoist-gep",
    "expandvp-override-evl-transform", "expandvp-override-mask-transform", "disable-check-noreturn-call", "enable-selectiondag-sp",
    "disable-vector-combine", "disable-binop-extract-shuffle", "vector-combine-max-scan-instrs",   // vector-combine
    "adce-remove-loops", "adce-remove-control-flow",
    "verify-dom-info",                                   // no-op: extra verification only
    "verify-each",                                       // no-op: the verifier would only report broken IR
    "verify-loop-info", "verify-loop-lcssa",             // no-op: extra verification only
    "simplifycfg-require-and-preserve-domtree",          // read by simplifycfg
    "bonus-inst-threshold", "keep-loops", "switch-range-to-icmp", "switch-to-lookup", "forward-switch-cond",
    "hoist-common-insts", "hoist-loads-stores-with-cond-faulting", "sink-common-insts", "speculate-unpredictables",
    "phi-node-folding-threshold", "two-entry-phi-node-folding-threshold", "simplifycfg-hoist-common",
    "simplifycfg-hoist-loads-with-cond-faulting", "simplifycfg-hoist-stores-with-cond-faulting",
    "hoist-loads-stores-with-cond-faulting-threshold", "simplifycfg-hoist-common-skip-limit",
    "simplifycfg-sink-common", "simplifycfg-hoist-cond-stores", "simplifycfg-merge-cond-stores",
    "simplifycfg-merge-cond-stores-aggressively", "speculate-one-expensive-inst", "max-speculation-depth",
    "simplifycfg-max-small-block-size", "simplifycfg-branch-fold-threshold",
    "simplifycfg-branch-fold-common-dest-vector-multiplier", "simplifycfg-merge-compatible-invokes",
    "max-switch-cases-per-result", "max-jump-threading-live-blocks",
    "jump-threading-threshold", "jump-threading-implication-search-threshold",   // read by jump-threading
    "jump-threading-phi-threshold", "jump-threading-across-loop-headers",
    "max-phi-entries-increase-after-removing-empty-block",   // read by simplifycfg (Local.cpp)
    "safe-stack-coloring", "safe-stack-layout", "safestack-use-pointer-address",   // SafeStack (safe_stack.goose)
    "enable-objc-arc-opts", "arc-contract-use-objc-claim-rv",                     // ObjCARCContract
    "enable-x86-scalar-amx",                                                      // X86LowerAMXIntrinsics
    "emulated-tls",                                      // codegen (TargetOptions): llc runs LowerEmuTLS for it
    "enable-coldcc-stress-test", "coldcc-rel-freq", "optimize-non-fmv-callers", "max-ifunc-versions",   // globalopt
    "internalize-public-api-list", "internalize-public-api-file",
    "enable-vfe", "avail-extern-to-local", "avail-extern-gv-in-addrspace-to-local",   // globaldce, elim-avail-extern
    "sroa-skip-mem2reg",                                 // read by sroa
    "aa-pipeline",                                       // the AAManager pipeline (aa.goose)
    "print-all-alias-modref-info", "print-no-aliases", "print-may-aliases", "print-partial-aliases",
    "print-must-aliases", "print-no-modref", "print-ref", "print-mod", "print-modref",
    "evaluate-aa-metadata",                              // read by aa-eval
    "use-dereferenceable-at-point-semantics",            // Value::getPointerDereferenceableBytes CanBeFreed (speculate.goose)
    "basic-aa-recphi", "basic-aa-separate-storage", "enable-tbaa", "enable-scoped-noalias",
    "capture-tracking-max-uses-to-explore",
    "memssa-check-limit",                                // read by MemorySSA
    "verify-memoryssa",                                  // MemorySSA verification (fails loudly; never changes output)
    "disable-licm-promotion", "licm-control-flow-hoisting", "licm-force-thread-model-single",   // read by licm
    "licm-max-num-uses-traversed", "licm-max-num-fp-reassociations", "licm-max-num-int-reassociations",
    "licm-mssa-optimization-cap", "licm-mssa-max-acc-promotion", "alias-set-saturation-threshold",
    "rotation-max-header-size", "rotation-prepare-for-lto", "enable-loop-header-duplication-at-minsize",   // loop-rotate
    "use-constant-int-for-fixed-length-splat", "use-constant-int-for-scalable-splat",   // Constants.cpp (ir.goose)
    "scalar-evolution-max-iterations", "scalar-evolution-classify-expressions",      // read by ScalarEvolution
    "scalar-evolution-max-arith-depth", "scalar-evolution-max-cast-depth", "scalar-evolution-max-add-rec-size",
    "scalar-evolution-huge-expr-threshold", "scev-addops-inline-threshold", "scev-mulops-inline-threshold",
    "scev-range-iter-threshold", "scalar-evolution-use-expensive-range-sharpening",
    "enable-knowledge-retention",                        // salvageKnowledge (knowledge.goose): dce, early-cse
    "expand-fp-convert-bits", "expand-div-rem-bits", "profcheck-disable-metadata-fixes",   // ExpandIRInsts
    "gvn-max-hoisted", "gvn-hoist-max-bbs", "gvn-hoist-max-depth", "gvn-hoist-max-chain-length",   // GVNHoist
    "enable-global-merge", "global-merge-max-offset", "global-merge-group-by-use", "global-merge-all-const",
    "global-merge-ignore-single-use", "global-merge-on-const", "global-merge-on-external",
    "global-merge-min-data-size",                        // GlobalMerge (utility_passes.goose); the new-PM pass ignores most
    "earlycse-debug-hash",                               // no-op in release builds (see earlycse.goose)
    "earlycse-mssa-optimization-cap",                    // read by early-cse<memssa>
    "verify-scev",                                       // no-op: extra verification only
    "replexitval", "indvars-post-increment-ranges", "disable-lftr", "indvars-predicate-loops",   // indvars
    "indvars-predicate-loop-traps", "indvars-widen-indvars", "scev-cheap-expansion-budget",
    "scalar-evolution-use-context-for-no-wrap-flag-inference",
    "enable-scalar-pre", "enable-load-pre", "enable-load-in-loop-pre", "enable-split-backedge-in-load-pre",   // gvn
    "enable-gvn-memdep", "enable-gvn-memoryssa", "gvn-max-num-deps", "gvn-max-block-speculations",
    "gvn-max-num-visited-insts", "gvn-max-num-insns", "gvn-scan-users-limit", "gvn-add-phi-translation",
    "memdep-block-scan-limit", "memdep-block-number-limit", "memdep-cache-global-limit",   // MemoryDependence
    "disable-basic-aa",                                  // no-op: only read by the legacy AAResultsWrapperPass
    "verify-analysis-invalidation",                      // no-op: extra verification only
    "instcombine-code-sinking", "instcombine-max-sink-users", "instcombine-negator-enabled",   // read by instcombine
    "instcombine-negator-max-depth", "instcombine-lower-dbg-declare", "disable-last-run-tracking",
    "debugify-quiet", "debugify-level", "debugify-atoms",   // read by debugify / check-debugify
    "enable-debugify", "debugify-each", "strip-debug",      // opt driver options (debugify.goose)
    "enable-double-float-shrink", "optimize-hot-cold-new", "optimize-existing-hot-cold-new",   // LibCallSimplifier
    "optimize-nobuiltin-hot-cold-new-new", "cold-new-hint-value", "notcold-new-hint-value", "hot-new-hint-value",
    "ambiguous-new-hint-value",
    "enable-dse-partial-overwrite-tracking", "enable-dse-partial-store-merging", "dse-memoryssa-scanlimit",   // dse
    "dse-memoryssa-walklimit", "dse-memoryssa-partial-store-limit", "dse-memoryssa-defs-per-block-limit",
    "dse-memoryssa-samebb-cost", "dse-memoryssa-otherbb-cost", "dse-memoryssa-path-check-limit",
    "dse-optimize-memoryssa", "enable-dse-initializes-attr-improvement", "dse-max-dom-cond-depth",
    "enable-memcpyopt-without-libcalls",                 // memcpyopt
    "reassociate-use-cse-local",                         // reassociate
    "constraint-elimination-max-rows",                   // constraint-elimination
    "loop-deletion-enable-symbolic-execution",           // loop-deletion
    "enable-loop-simplifycfg-term-folding",              // loop-simplifycfg
    "aggressive-instcombine-max-scan-instrs", "strncmp-inline-threshold", "memchr-inline-threshold",   // aggressive-instcombine
    "enable-poison-arg-attr-prop", "disable-nounwind-inference", "disable-nofree-inference",   // function-attrs
    "disable-thinlto-funcattrs",
    "abort-on-max-devirt-iterations-reached",            // the CGSCC devirt<N> wrapper
    "disable-loop-idiom-all", "disable-loop-idiom-memset", "disable-loop-idiom-memcpy",   // loop-idiom
    "disable-loop-idiom-strlen", "disable-loop-idiom-wcslen", "disable-loop-idiom-hashrecognize",
    "use-lir-code-size-heurs", "loop-idiom-force-memset-pattern-intrinsic",
    "memory-check-merge-threshold", "max-dependences", "enable-mem-access-versioning",   // loop-access analysis
    "store-to-load-forwarding-conflict-detection", "max-forked-scev-depth", "laa-speculate-unit-stride",
    "hoist-runtime-checks", "runtime-memory-check-threshold", "force-vector-width", "force-vector-interleave",
    "runtime-check-per-loop-load-elim", "loop-load-elimination-scev-check-threshold", "pgso",   // loop-load-elim
    "loop-version-annotate-no-alias",                    // loop-versioning
    "enable-loop-distribute", "loop-distribute-non-if-convertible", "loop-distribute-scev-check-threshold",   // loop-distribute
    "loop-distribute-scev-check-threshold-with-pragma", "loop-distribute-verify",
    "inline-threshold", "inlinehint-threshold", "inlinedefault-threshold", "inline-cold-callsite-threshold",   // InlineCost
    "inlinecold-threshold", "hot-callsite-threshold", "locally-hot-callsite-threshold", "cold-callsite-rel-freq",
    "hot-callsite-rel-freq", "inline-enable-cost-benefit-analysis", "inline-savings-multiplier",
    "inline-savings-profitable-multiplier", "inline-size-allowance", "inline-instr-cost", "inline-asm-instr-cost",
    "inline-memaccess-cost", "inline-call-penalty", "inline-max-stacksize", "recursive-inline-max-stacksize",
    "inline-cost-full", "inline-caller-superset-nobuiltin", "disable-gep-const-evaluation", "inline-all-viable-calls",
    "ignore-tti-inline-compatible", "print-instruction-comments",
    "min-jump-table-entries", "max-jump-table-size", "jump-table-density", "optsize-jump-table-density",   // TargetLoweringBase
    "min-bit-test-cmps",
    "intra-scc-cost-multiplier", "inliner-forwarding-scan-limit", "inline-remark-attribute", "inline-deferral",   // Inliner
    "inline-deferral-scale", "inline-priority-mode", "module-inliner-top-priority-threshold", "cgscc-inline-replay",
    "enable-scc-inline-advisor-printing", "keep-inline-advisor-for-printing",
    "max-devirt-iterations",                             // no-op: only read by the default pipelines
    "enable-noalias-to-md-conversion", "use-noalias-intrinsic-during-inlining",   // InlineFunction
    "preserve-alignment-assumptions-during-inlining", "max-inst-checked-for-throw-during-inlining",
    "memprof-report-hinted-sizes", "memprof-keep-all-not-cold-contexts", "memprof-cloning-cold-threshold",   // MemoryProfileInfo
    "memprof-callsite-cold-threshold", "memprof-min-percent-max-cold-size", "memprof-keep-context-size-info",
    "memprof-ambiguous-attributes",
    "profile-summary-cutoff-hot", "profile-summary-cutoff-cold", "profile-summary-hot-count",   // ProfileSummaryInfo
    "profile-summary-cold-count", "profile-summary-huge-working-set-size-threshold",
    "profile-summary-large-working-set-size-threshold", "partial-profile", "scale-partial-sample-profile-working-set-size",
    "partial-sample-profile-working-set-size-scale-factor",
    "pgso-lwss-only", "pgso-cold-code-only", "pgso-cold-code-only-for-instr-pgo", "pgso-cold-code-only-for-sample-pgo",   // SizeOpts
    "pgso-cold-code-only-for-partial-sample-pgo", "force-pgso", "pgso-cutoff-instr-prof", "pgso-cutoff-sample-prof",
    "run-twice",                                         // no-op: optdriver.cpp only reads it on the legacy-PM path
    "unroll-threshold", "unroll-optsize-threshold", "unroll-partial-threshold",   // loop-unroll (LoopUnrollPass.cpp)
    "unroll-max-percent-threshold-boost", "unroll-max-iteration-count-to-analyze", "unroll-count", "unroll-max-count",
    "unroll-full-max-count", "unroll-allow-partial", "unroll-allow-remainder", "unroll-runtime", "unroll-max-upperbound",
    "pragma-unroll-threshold", "flat-loop-tripcount-threshold", "unroll-remainder", "unroll-revisit-child-loops",
    "unroll-threshold-aggressive", "unroll-threshold-default", "pragma-unroll-full-max-iterations",
    "forget-scev-loop-unroll", "unroll-runtime-epilog", "unroll-verify-domtree", "unroll-verify-loopinfo",   // LoopUnroll.cpp
    "unroll-add-parallel-reductions",
    "unroll-runtime-multi-exit", "unroll-runtime-other-exit-predictable",   // LoopUnrollRuntime.cpp
    "unroll-peel-count", "unroll-allow-peeling", "unroll-allow-loop-nests-peeling", "unroll-peel-max-count",   // LoopPeel.cpp
    "unroll-force-peel-count", "disable-advanced-peeling", "enable-peeling-for-iv",
    "partial-unrolling-threshold",                       // BasicTTIImpl.cpp
    "enable-nontrivial-unswitch", "unswitch-threshold", "enable-unswitch-cost-multiplier",   // simple-loop-unswitch
    "unswitch-siblings-toplevel-div", "unswitch-parent-blocks-div", "unswitch-num-initial-unscaled-candidates",
    "simple-loop-unswitch-guards", "simple-loop-unswitch-drop-non-trivial-implicit-null-checks",
    "simple-loop-unswitch-memoryssa-threshold", "freeze-loop-unswitch-cond",
    "simple-loop-unswitch-inject-invariant-conditions", "simple-loop-unswitch-inject-invariant-condition-hotness-threshold",
    "simple-loop-unswitch-estimate-profile",
    "cost-kind", "intrinsic-cost-strategy",               // read by print<cost-model> (tti.goose)
    "costmodel-reduxcost",                               // no-op: declared but unused in TargetTransformInfo.cpp
    "disable-verify",                                    // no-op: opt only skips its own input/output verification
    "disable-debug-info-type-map",                       // optdriver.cpp: no enableDebugTypeODRUniquing()
    "disable-loop-unrolling",                            // PipelineTuningOptions of -O<n> (pipelines.goose)
    // PassBuilderPipelines.cpp / PipelineTuningOptions cl::opts (pipelines.goose; non-default values that add
    // passes we don't build fail loudly there)
    "enable-loopinterchange", "enable-loopfusion", "enable-merge-functions", "eagerly-invalidate-analyses",
    "enable-devirtualize-speculatively", "enable-module-inliner", "mandatory-inlining-first", "enable-global-analyses",
    "enable-partial-inlining", "extra-vectorizer-passes", "enable-newgvn", "enable-unroll-and-jam", "enable-loop-flatten",
    "enable-instrumentor", "enable-dfa-jump-thread", "hot-cold-split", "ir-outliner", "enable-gvn-hoist", "enable-gvn-sink",
    "enable-jump-table-to-switch", "enable-chr", "enable-matrix", "enable-mergeicmps", "enable-constraint-elimination",
    "attributor-enable", "enable-loop-versioning-licm", "opt-pipeline-trigger-crash", "max-devirt-iterations",
    "goose-print-pipeline",
    "memcmp-num-loads-per-block", "max-loads-per-memcmp", "max-loads-per-memcmp-opt-size",   // expand-memcmp
    "goose-ic-lenient",
    "goose-scev-trace",                                  // development only: ScalarEvolution value map events                                  // development only: unported InstCombine visitors do nothing
];

// Flags read by the small passes of misc_passes.goose (L1.scalar-misc, L1.o2-gaps, the rest of default<O2>).
let KNOWN_FLAGS_MISC: const u8[:][] = [
    // OpenMPOpt (openmp_opt*.goose)
    "openmp-opt-disable", "openmp-opt-enable-merging", "openmp-opt-disable-internalization", "openmp-deduce-icv-values", "openmp-print-icv-values", "openmp-print-gpu-kernels", "openmp-hide-memory-transfer-latency", "openmp-opt-disable-deglobalization", "openmp-opt-disable-spmdization", "openmp-opt-disable-folding", "openmp-opt-disable-state-machine-rewrite", "openmp-opt-disable-barrier-elimination", "openmp-opt-print-module-after", "openmp-opt-print-module-before", "openmp-opt-inline-device", "openmp-opt-verbose-remarks", "openmp-opt-max-iterations", "openmp-opt-shared-limit", "openmp-ir-builder-optimistic-attributes",
    // Attributor (attributor*.goose)
    "goose-atr-trace",
    "attributor-max-iterations", "attributor-max-initialization-chain-length", "attributor-annotate-decl-cs", "enable-heap-to-stack-conversion", "attributor-allow-shallow-wrappers", "attributor-allow-deep-wrappers", "attributor-print-dep", "attributor-dump-dep-graph", "attributor-view-dep-graph", "attributor-depgraph-dot-filename-prefix", "attributor-enable-call-site-specific-deduction", "attributor-print-call-graph", "attributor-simplify-all-loads", "attributor-assume-closed-world", "attributor-max-specializations-per-call-base", "attributor-manifest-internal", "max-heap-to-stack-size", "attributor-max-potential-values", "attributor-max-potential-values-iterations", "attributor-seed-allow-list", "attributor-function-seed-allow-list",
    // AddDiscriminators, SampleProfile (add_discriminators.goose, sample_*.goose)
    "no-discriminators",
    "flattened-profile-used", "enable-npm-pgo-inline-deferral",
    "verify-pseudo-probe", "update-pseudo-probe", "verify-pseudo-probe-funcs", "function-sections", "available-load-scan-limit", "sample-profile-even-flow-distribution", "sample-profile-rebalance-unknown", "sample-profile-join-islands", "sample-profile-profi-cost-block-inc", "sample-profile-profi-cost-block-dec", "sample-profile-profi-cost-block-entry-inc", "sample-profile-profi-cost-block-entry-dec", "sample-profile-profi-cost-block-zero-inc", "sample-profile-profi-cost-block-unknown-inc",
    "sample-profile-file", "sample-profile-remapping-file", "salvage-stale-profile", "salvage-unused-profile", "report-profile-staleness", "persist-profile-staleness", "profile-sample-accurate", "profile-sample-block-accurate", "profile-accurate-for-symsinlist", "sample-profile-merge-inlinee", "sample-profile-top-down-load", "use-profiled-call-graph", "sample-profile-inline-size", "disable-sample-loader-inlining", "sort-profiled-scc-member", "sample-profile-inline-growth-limit", "sample-profile-inline-limit-min", "sample-profile-inline-limit-max", "sample-profile-hot-inline-threshold", "sample-profile-cold-inline-threshold", "sample-profile-icp-relative-hotness", "sample-profile-icp-relative-hotness-skip", "hot-func-cutoff-for-staleness-error", "min-functions-for-staleness-error", "precent-mismatch-for-staleness-error", "sample-profile-prioritized-inline", "sample-profile-use-preinliner", "sample-profile-recursive-inline", "sample-profile-remove-probe", "sample-profile-inline-replay", "sample-profile-inline-replay-scope", "sample-profile-inline-replay-fallback", "sample-profile-inline-replay-format", "sample-profile-icp-max-prom", "overwrite-existing-weights", "annotate-sample-profile-inline-phase", "sample-profile-max-propagate-iterations", "sample-profile-check-record-coverage", "sample-profile-check-sample-coverage", "no-warn-sample-unused", "sample-profile-use-profi", "profile-isfs", "profile-summary-contextless", "profile-symbol-list-cutoff",
    // MemProfInstrumentation (memprof.goose)
    "memprof-guard-against-version-mismatch", "memprof-instrument-reads", "memprof-instrument-writes",
    "memprof-instrument-atomics", "memprof-use-callbacks", "memprof-memory-access-callback-prefix",
    "memprof-mapping-scale", "memprof-mapping-granularity", "memprof-instrument-stack", "memprof-debug",
    "memprof-debug-func", "memprof-debug-min", "memprof-debug-max", "memprof-histogram",
    "memprof-runtime-default-options",
    // MemProfContextDisambiguation (memprof_ccg*.goose)
    "memprof-dot-file-path-prefix", "memprof-export-to-dot", "memprof-merge-iteration", "memprof-dot-scope",
    "memprof-dot-alloc-id", "memprof-dot-context-id", "memprof-dump-ccg", "memprof-verify-ccg", "memprof-verify-nodes",
    "memprof-import-summary", "memprof-tail-call-search-depth", "memprof-allow-recursive-callsites",
    "memprof-clone-recursive-contexts", "memprof-merge-clones", "memprof-allow-recursive-contexts",
    "memprof-icp-noinline-threshold", "enable-memprof-context-disambiguation", "memprof-require-definition-for-promotion",
    "memprof-top-n-important", "memprof-fixup-important",
    // MemProfUse (memprof_use.goose), MemProfCommon.cpp
    "memprof-match-hot-cold-new", "memprof-print-match-info", "memprof-print-matched-alloc-stack",
    "memprof-print-function-guids", "memprof-salvage-stale-profile", "memprof-attach-calleeguids",
    "memprof-matching-cold-threshold", "memprof-annotate-static-data-prefix",
    "memprof-lifetime-access-density-cold-threshold", "memprof-ave-lifetime-cold-threshold",
    "memprof-min-ave-lifetime-access-density-hot-threshold", "memprof-use-hot-hints",
    // PGOInstrumentation (pgo_gen.goose, pgo_use.goose), InstrProf.cpp names
    "pgo-instrument-entry", "pgo-instrument-loop-entries", "pgo-function-entry-coverage", "pgo-block-coverage",
    "pgo-temporal-instrumentation", "pgo-instr-select", "pgo-instr-memop", "disable-vp", "do-comdat-renaming",
    "pgo-memop-optimize-memcmp-bcmp", "enable-vtable-value-profiling", "static-func-full-module-prefix",
    "static-func-strip-dirname-prefix", "pgo-critical-edge-threshold", "pgo-function-size-threshold",
    "pgo-instrument-cold-function-only", "pgo-cold-instrument-entry-threshold", "pgo-treat-unknown-as-cold",
    "pgo-test-profile-file", "pgo-test-profile-remapping-file", "pgo-warn-missing-function", "no-pgo-warn-mismatch",
    "no-pgo-warn-mismatch-comdat-weak", "pgo-fix-entry-count", "pgo-verify-bfi", "pgo-verify-hot-bfi", "pgo-verify-bfi-ratio",
    "pgo-verify-bfi-cutoff", "pgo-emit-branch-prob", "pgo-view-counts", "pgo-view-raw-counts", "icp-max-annotations",
    "memop-max-annotations", "icp-max-num-vtables", "enable-vtable-profile-use", "pgo-warn-misexpect", "misexpect-tolerance",
    // IndirectCallPromotion (pgo_icp.goose)
    "icp-lto", "icp-samplepgo", "icp-total-percent-threshold", "icp-remaining-percent-threshold", "icp-minimum-count-threshold",
    "icp-allow-decls", "icp-allow-hot-only", "icp-allow-candidate-skip", "icp-cutoff", "icp-csskip", "icp-call-only",
    "icp-invoke-only", "icp-dumpafter",
    // PGOMemOPSizeOpt (pgo_memop.goose)
    "pgo-memop-count-threshold", "disable-memop-opt", "pgo-memop-percent-threshold", "pgo-memop-max-version",
    "pgo-memop-scale-count", "memop-value-prof-max-opt-size",
    // ProfileVerify (prof_verify.goose)
    "profcheck-default-function-entry-count", "profcheck-annotate-select", "profcheck-weights-for-test",
    "profcheck-default-select-true-weight", "profcheck-default-select-false-weight",
    // ControlHeightReduction (chr.goose); -verify-region-info only verifies
    "disable-chr", "force-chr", "chr-bias-threshold", "chr-merge-threshold", "chr-module-list", "chr-function-list",
    "chr-dup-threshold", "verify-region-info",
    // PGOOptions (opt's NewPMDriver) and the PGO pieces of PassBuilderPipelines.cpp (pipelines.goose)
    "pgo-kind", "profile-file", "cspgo-kind", "cs-profilegen-file", "profile-remapping-file", "memory-profile-file",
    "debug-info-for-profiling", "pseudo-probe-for-profiling", "disable-preinline", "preinline-threshold",
    "enable-post-pgo-loop-rotation", "enable-sampled-instr", "pgo-cold-func-opt",
    // AddressSanitizer (asan*.goose) and StackSafetyAnalysis (stack_safety.goose)
    "asan-kernel", "asan-recover", "asan-guard-against-version-mismatch", "asan-instrument-reads",
    "asan-instrument-writes", "asan-use-stack-safety", "asan-instrument-atomics", "asan-instrument-byval",
    "asan-always-slow-path", "asan-force-dynamic-shadow", "asan-with-ifunc", "asan-shadow-addr-space",
    "asan-with-ifunc-suppress-remat", "asan-max-ins-per-bb", "asan-stack", "asan-max-inline-poisoning-size",
    "asan-use-after-return", "asan-redzone-byval-args", "asan-use-after-scope", "asan-globals",
    "asan-initialization-order", "asan-detect-invalid-pointer-pair", "asan-detect-invalid-pointer-cmp",
    "asan-detect-invalid-pointer-sub", "asan-realign-stack", "asan-instrumentation-with-call-threshold",
    "asan-memory-access-callback-prefix", "asan-kernel-mem-intrinsic-prefix", "asan-instrument-dynamic-allocas",
    "asan-skip-promotable-allocas", "asan-constructor-kind", "asan-mapping-scale", "asan-mapping-offset", "asan-opt",
    "asan-optimize-callbacks", "asan-opt-same-temp", "asan-opt-globals", "asan-opt-stack",
    "asan-stack-dynamic-alloca", "asan-force-experiment", "asan-use-private-alias", "asan-use-odr-indicator",
    "asan-globals-live-support", "asan-with-comdat", "asan-destructor-kind", "asan-instrument-address-spaces",
    "asan-debug", "asan-debug-stack", "asan-debug-func", "asan-debug-min", "asan-debug-max",
    "stack-safety-max-iterations", "stack-safety-print",
    // DataFlowSanitizer (dfsan*.goose)
    "dfsan-preserve-alignment", "dfsan-abilist", "dfsan-combine-pointer-labels-on-load",
    "dfsan-combine-pointer-labels-on-store", "dfsan-combine-offset-labels-on-gep", "dfsan-combine-taint-lookup-table",
    "dfsan-debug-nonzero-labels", "dfsan-event-callbacks", "dfsan-conditional-callbacks",
    "dfsan-reaches-function-callbacks", "dfsan-track-select-control-flow", "dfsan-instrument-with-call-threshold",
    "dfsan-track-origins", "dfsan-ignore-personality-routine", "dfsan-add-global-name-suffix",
    // MemorySanitizer (msan*.goose)
    "msan-track-origins", "msan-keep-going", "msan-poison-stack", "msan-poison-stack-with-call",
    "msan-poison-stack-pattern", "msan-print-stack-names", "msan-poison-undef", "msan-poison-undef-vectors",
    "msan-precise-disjoint-or", "msan-handle-icmp", "msan-handle-icmp-exact", "msan-switch-precision",
    "msan-handle-lifetime-intrinsics", "msan-handle-asm-conservative", "msan-check-access-address",
    "msan-eager-checks", "msan-dump-strict-instructions", "msan-dump-heuristic-instructions",
    "msan-instrumentation-with-call-threshold", "msan-kernel", "msan-disable-checks", "msan-check-constant-shadow",
    "msan-with-comdat", "msan-and-mask", "msan-xor-mask", "msan-shadow-base", "msan-origin-base",
    "msan-disambiguate-warning-threshold",
    // ThreadSanitizer (tsan.goose) and checkIfAlreadyInstrumented
    "tsan-instrument-memory-accesses", "tsan-instrument-func-entry-exit", "tsan-handle-cxx-exceptions",
    "tsan-instrument-atomics", "tsan-instrument-memintrinsics", "tsan-distinguish-volatile",
    "tsan-instrument-read-before-write", "tsan-compound-read-before-write", "tsan-omit-by-pointer-capturing",
    "ignore-redundant-instrumentation",
    // HWAddressSanitizer (hwasan.goose)
    "hwasan-memory-access-callback-prefix", "hwasan-kernel-mem-intrinsic-prefix", "hwasan-instrument-with-calls",
    "hwasan-instrument-reads", "hwasan-instrument-writes", "hwasan-instrument-atomics", "hwasan-instrument-byval",
    "hwasan-recover", "hwasan-instrument-stack", "hwasan-use-stack-safety", "hwasan-max-lifetimes-for-alloca",
    "hwasan-use-after-scope", "hwasan-strict-use-after-scope", "hwasan-generate-tags-with-calls", "hwasan-globals",
    "hwasan-all-globals", "hwasan-match-all-tag", "hwasan-kernel", "hwasan-mapping-offset",
    "hwasan-mapping-offset-dynamic", "hwasan-with-frame-record", "hwasan-percentile-cutoff-hot", "hwasan-random-rate",
    "hwasan-static-linking", "hwasan-record-stack-history", "hwasan-instrument-mem-intrinsics",
    "hwasan-instrument-landing-pads", "hwasan-use-short-granules", "hwasan-instrument-personality-functions",
    "hwasan-inline-all-checks", "hwasan-inline-fast-path-checks", "hwasan-experimental-use-page-aliases",
    "hwasan-tag-bits",
    // TypeSanitizer (tysan.goose)
    "tysan-writes-always-set-type", "tysan-outline-instrumentation", "tysan-verify-outlined-instrumentation",
    // NumericalStabilitySanitizer (nsan.goose)
    "nsan-shadow-type-mapping", "nsan-instrument-fcmp", "check-functions-filter", "nsan-truncate-fcmp-eq",
    "nsan-check-loads", "nsan-check-stores", "nsan-check-ret", "nsan-propagate-non-ft-const-stores-as-ft",
    // GCOVProfiling
    "default-gcov-version", "gcov-atomic-counter",
    // SanitizerCoverage
    "sanitizer-coverage-level", "sanitizer-coverage-trace-pc", "sanitizer-coverage-trace-pc-entry-exit",
    "sanitizer-coverage-trace-pc-guard", "sanitizer-coverage-pc-table", "sanitizer-coverage-inline-8bit-counters",
    "sanitizer-coverage-drop-ctors", "sanitizer-coverage-inline-bool-flag", "sanitizer-coverage-trace-compares",
    "sanitizer-coverage-trace-divs", "sanitizer-coverage-trace-loads", "sanitizer-coverage-trace-stores",
    "sanitizer-coverage-trace-geps", "sanitizer-coverage-prune-blocks", "sanitizer-coverage-stack-depth",
    "sanitizer-coverage-stack-depth-callback-min", "sanitizer-coverage-control-flow",
    "sanitizer-coverage-gated-trace-callbacks",
    // SanitizerBinaryMetadata
    "sanitizer-metadata-weak-callbacks", "sanitizer-metadata-nosanitize-attr", "sanitizer-metadata-covered",
    "sanitizer-metadata-atomics", "sanitizer-metadata-uar",
    // Instrumentor
    "instrumentor-read-config-files", "instrumentor-read-config-paths-file", "instrumentor-write-config-file",
    // IR2Vec
    "ir2vec-vocab-path", "ir2vec-kind", "ir2vec-opc-weight", "ir2vec-type-weight", "ir2vec-arg-weight",
    // InferAddressSpaces
    "assume-default-is-flat-addrspace",
    // LowerAllowCheck
    "lower-allow-check-random-rate", "lower-allow-check-percentile-cutoff-hot", "rng-seed",
    // BoundsChecking
    "bounds-checking-single-trap",
    // AllocToken
    "alloc-token-prefix", "alloc-token-max", "alloc-token-fast-abi", "alloc-token-extended",
    "alloc-token-cover-replaceable-new", "alloc-token-fallback",
    // InstrProfiling (instrprof.goose)
    "profile-correlate", "hash-based-counter-split", "runtime-counter-relocation", "vp-static-alloc", "vp-counters-per-site",
    "instrprof-atomic-counter-update-all", "verify-atomic-counter-promoted", "atomic-counter-update-promoted",
    "atomic-first-counter", "conditional-counter-update", "do-counter-promotion", "max-counter-promotions-per-loop",
    "max-counter-promotions", "speculative-counter-promotion-max-exiting", "speculative-counter-promotion-to-loop",
    "offload-pgo-sampling", "iterative-counter-promotion", "skip-ret-exit-block", "sampled-instrumentation",
    "sampled-instr-period", "sampled-instr-burst-duration", "enable-name-compression", "enable-vtable-value-profiling",
    // CtxProfAnalysis
    "use-ctx-profile",
    // FunctionPropertiesAnalysis
    "enable-detailed-function-properties", "big-basic-block-instruction-threshold",
    "medium-basic-block-instruction-threshold", "call-with-many-arguments-threshold",
    // L1.extra.guards (guard_utils, guard_widening, loop_predication)
    "loop-fusion-peel-max-count", "loop-flatten-cost-threshold", "loop-flatten-assume-no-overflow", "loop-flatten-widen-iv", "loop-flatten-version-loops",
    "print-region-style", "structurizecfg-skip-uniform-regions", "structurizecfg-relaxed-uniform-regions",
    "max-booleans-in-control-flow-hub",
    "disable-separate-const-offset-from-gep", "reassociate-geps-verify-no-dead-code", "enable-poison-reuse-guard", "licm-versioning-invariant-threshold", "licm-versioning-max-depth-threshold",
    // HardwareLoops: the legacy pass reads these; HardwareLoopsPass (new PM) ignores them
    "force-hardware-loops", "force-hardware-loop-phi", "force-nested-hardware-loop", "hardware-loop-decrement", "hardware-loop-counter-bitwidth", "force-hardware-loop-guard",
    "allow-unroll-and-jam", "unroll-and-jam-count", "unroll-and-jam-threshold", "pragma-unroll-and-jam-threshold",
    "fuse-matrix", "fuse-matrix-tile-size", "fuse-matrix-loops-threshold", "force-fuse-matrix", "matrix-allow-contract",
    "verify-matrix-shapes", "matrix-default-layout",
    "non-global-value-max-name-size", "rename-exclude-function-prefixes", "rename-exclude-alias-prefixes", "rename-exclude-global-prefixes", "rename-exclude-struct-prefixes", "rename-only-inst", "strip-global-constants", "matrix-print-after-transpose-opt", "matrix-split-matmul-remainder-over-threshold",
    "irce-loop-size-cutoff", "irce-print-changed-loops", "irce-print-range-checks", "irce-skip-profitability-checks",
    "irce-min-eliminated-checks", "irce-allow-unsigned-latch", "irce-allow-narrow-latch",
    "irce-max-type-size-for-overflow-check", "irce-print-scaled-boundary-range-checks",
    "guard-widening-widen-branch-guards", "guards-predicate-pass-branch-weight", "loop-predication-enable-iv-truncation",
    "loop-predication-enable-count-down-loop", "loop-predication-skip-profitability-checks",
    "loop-predication-latch-probability-scale", "loop-predication-predicate-widenable-branches-to-deopt",
    "loop-predication-insert-assumes-of-predicated-guards-conditions",
    "force-attribute", "force-remove-attribute", "forceattrs-csv-path",        // forceattrs (lto_passes.goose)
    "disable-upgrade-debug-info",                                              // opt: parse with an index
    "module-summary", "module-hash", "force-summary-edges-cold", "module-summary-dot-file",  // summary.goose
    "thinlto-bc", "thinlto-split-lto-unit",                                    // opt: -thinlto-bc module flags
    "summary-file", "import-instr-limit",                                      // function-import
    "icp-max-prom", "icp-max-num-vtables", "module-summary-max-indirect-edges", // summary.goose (ICP analysis)
    "lowertypetests-summary-action", "lowertypetests-read-summary", "lowertypetests-write-summary",  // ltt.goose
    "lowertypetests-avoid-reuse", "lowertypetests-jump-table-debug-info",
    "whole-program-visibility", "disable-whole-program-visibility", "wholeprogramdevirt-summary-action",   // wpd.goose
    "wholeprogramdevirt-read-summary", "wholeprogramdevirt-write-summary", "wholeprogramdevirt-branch-funnel-threshold",
    "wholeprogramdevirt-keep-unreachable-function", "wholeprogramdevirt-check", "wholeprogramdevirt-skip",
    "devirtualize-speculatively", "pass-remarks", "hot-cold-static-analysis", "hotcoldsplit-threshold", "enable-cold-section",
    "hotcoldsplit-cold-section-name", "hotcoldsplit-max-params", "hotcoldsplit-cold-probability-denom",
    "pass-remarks-missed", "pass-remarks-analysis",
    "extract-blocks-file", "extract-blocks-erase-funcs",
    "enable-store-refinement", "enable-phi-of-ops",
    "no-ir-sim-branch-matching", "no-ir-sim-indirect-calls", "ir-sim-calls-by-name", "no-ir-sim-intrinsics", "goose-sim-debug", "ir-outlining-no-cost", "enable-linkonceodr-ir-outlining", "arc-opt-max-ptr-states", "enable-objc-arc-opts", "spp-print-liveset", "spp-print-liveset-size", "spp-print-base-pointers", "spp-rematerialization-threshold", "rs4gc-clobber-non-live", "rs4gc-allow-statepoint-with-no-deopt-info", "rs4gc-remat-derived-at-uses", "spp-all-backedges", "spp-counted-loop-trip-width", "spp-split-backedge", "spp-no-entry", "spp-no-call", "spp-no-backedge", "safepoint-ir-verifier-print-only",
    "rewrite-map-file", "prefetch-distance", "min-prefetch-stride", "max-prefetch-iters-ahead", "loop-prefetch-writes", "enable-x86-scalar-amx",
    "disable-partial-inlining", "disable-mr-partial-inlining", "pi-force-live-exit-outline", "pi-mark-coldcc",
    "skip-partial-inlining-cost-analysis", "min-region-size-ratio", "min-block-execution", "cold-branch-ratio",
    "max-num-inline-blocks", "max-partial-inlining", "outline-region-freq-percent", "partial-inlining-extra-penalty",
    "scale-partial-sample-profile-working-set-size", "supports-hot-cold-new", "stack-safety-run",
    "mergefunc-use-aliases", "mergefunc-preserve-debug-info", "mergefunc-verify",  // mergefunc
    "likely-branch-weight", "unlikely-branch-weight",                      // lower-expect
    "spec-exec-max-speculation-cost", "spec-exec-max-not-hoisted", "spec-exec-only-if-divergent-target",
    "float2int-max-integer-bw", "tre-disable-entrycount-recompute", "callsite-splitting-duplication-threshold",
    "move-auto-init-threshold", "disable-lower-comment-string", "dfa-early-exit-heuristic", "cvp-max-functions-per-value",
    "dfa-max-path-length", "dfa-max-num-visited-paths", "dfa-max-num-paths", "dfa-cost-threshold", "dfa-max-cloned-rate",
    "dfa-max-out-use-blocks", "delinearize-use-fixed-size-array-heuristic",
    "da-delinearize", "da-disable-delinearization-checks", "loop-interchange-threshold", "loop-interchange-max-mem-instr-ratio",
    "loop-interchange-min-loop-nest-depth", "loop-interchange-max-loop-nest-depth", "loop-interchange-profitabilities",
    "loop-interchange-reduction-to-mem", "cache-line-size", "default-trip-count", "temporal-reuse-threshold", "da-miv-max-level-threshold", "da-enable-dependence-test",
    "jump-table-to-switch-size-threshold", "jump-table-to-switch-function-size-threshold",
    "force-specialization", "funcspec-max-clones", "funcspec-max-discovery-iterations", "funcspec-max-incoming-phi-values",
    "funcspec-max-block-predecessors", "funcspec-min-function-size", "funcspec-max-codesize-growth",
    "funcspec-min-codesize-savings", "funcspec-min-latency-savings", "funcspec-min-inlining-bonus", "funcspec-on-address",
    "funcspec-for-literal-constant", "funcspec-max-iters",
];

// Flags read by LoopVectorize (lv_*.goose, iv_descriptors.goose); each one is handled or fails loudly where read.
let KNOWN_FLAGS_LV: const u8[:][] = [
    "sbvec-passes", "sbvec-allow-files", "sbvec-print-pass-pipeline", "sbvec-vec-reg-bits", "sbvec-allow-non-pow2",   // sandbox-vectorizer
    "sbvec-collect-seeds", "sbvec-cost-threshold", "sbvec-stop-at", "sbvec-stop-bndl", "sbvec-seed-bundle-size-limit",
    "sbvec-seed-groups-limit",
    "force-target-supports-scalable-vectors", "vectorize-memory-check-threshold", "vector-library", "scev-verify-ir", "interleave-loops", "vectorize-loops", "enable-if-conversion", "lv-strided-pointer-ivs", "hints-allow-reordering",
    "scalable-vectorization", "enable-histogram-loop-vectorization", "vectorizer-min-trip-count",
    "loop-vectorize-with-block-frequency", "enable-early-exit-vectorization",
    "enable-early-exit-vectorization-with-side-effects", "enable-interleaved-mem-accesses",
    "enable-masked-interleaved-mem-accesses", "force-ordered-reductions", "tail-folding-policy",
    "force-tail-folding-style", "epilogue-tail-folding-policy", "epilogue-vectorization-force-VF",
    "force-partial-aliasing-vectorization", "vectorizer-maximize-bandwidth", "vectorizer-maximize-bandwidth-for-vector-calls",
    "prefer-inloop-reductions", "force-target-max-scalar-interleave", "vplan-build-outerloop-stress-test",
    "enable-vplan-native-path", "max-interleave-group-factor",
    "force-target-instruction-cost", "vectorize-num-stores-pred", "force-widen-divrem-via-masked-intrinsic", "prefer-predicated-reduction-select", "vplan-verify-each", "small-loop-cost", "enable-ind-var-reg-heur", "vectorizer-consider-reg-pressure", "enable-loadstore-runtime-interleave", "max-nested-scalar-reduction-interleave", "force-target-num-scalar-regs", "force-target-num-vector-regs", "force-target-max-vector-interleave", "epilogue-vectorization-minimum-VF", "enable-epilogue-vectorization", "force-target-supports-masked-memory-ops", "force-target-supports-gather-scatter-ops", "vectorize-scev-check-threshold", "pragma-vectorize-scev-check-threshold",
];

// Flags whose non-default value is not supported (checked before the pipeline runs).
fn flags_check_unsupported() {
    // ir.goose caps function-local names at the default NonGlobalValueMaxNameSize
    if flag_given("non-global-value-max-name-size") && flag_int("non-global-value-max-name-size", 1024) != 1024 {
        fatal("opt: -non-global-value-max-name-size other than 1024 is not supported yet");
    }
    // optimization remarks: only the names of the passes whose remarks are ported (remarks.goose rm_ported_pass)
    // are accepted as the -pass-remarks regex
    let pr = flag_str("pass-remarks");
    if flag_given("pass-remarks") && pr != "wholeprogramdevirt" && pr != "loop-unroll-and-jam" && pr != "hotcoldsplit" &&
       pr != "iroutliner" && pr != "partial-inlining" && pr != "loop-vectorize" && pr != "vplan" && pr != "transform-warning" &&
       pr != "lower-allow-check" && pr != "sample-profile" {
        fatal(str("opt: -pass-remarks=", flag_str("pass-remarks"), " (optimization remarks of other passes) is not supported yet"));
    }
    // missed / analysis remarks: partial_inliner.goose and the vectorizer remarks (remarks.goose)
    for fl in ["pass-remarks-missed", "pass-remarks-analysis"] {
        let v = flag_str(fl);
        if flag_given(fl) && v != "partial-inlining" && v != "sample-profile" && !(fl == "pass-remarks-missed" && v == "iroutliner") && v != "loop-vectorize" && v != "vplan" && v != "transform-warning" &&
           !(fl == "pass-remarks-missed" && v == "lower-allow-check") {
            fatal(str("opt: -", fl, "=", flag_str(fl), " (optimization remarks of other passes) is not supported yet"));
        }
    }
}

// Non-boolean cl::opts that may be given as "-x v" (the value in the next argument)
let VALUE_FLAGS_MISC: const u8[:][] = [
    "openmp-opt-max-iterations", "openmp-opt-shared-limit",
    "attributor-max-iterations", "attributor-max-initialization-chain-length", "attributor-depgraph-dot-filename-prefix", "attributor-max-specializations-per-call-base", "max-heap-to-stack-size", "attributor-max-potential-values", "attributor-max-potential-values-iterations", "attributor-seed-allow-list", "attributor-function-seed-allow-list",
    "sample-profile-file", "sample-profile-remapping-file", "sample-profile-icp-max-prom", "sample-profile-cold-inline-threshold", "sample-profile-hot-inline-threshold", "sample-profile-inline-replay", "profile-symbol-list-cutoff",
    "memprof-memory-access-callback-prefix", "memprof-mapping-scale", "memprof-mapping-granularity", "memprof-debug",
    "memprof-debug-func", "memprof-debug-min", "memprof-debug-max", "memprof-runtime-default-options",
    "asan-mapping-scale", "asan-mapping-offset", "asan-instrumentation-with-call-threshold", "asan-use-after-return",
    "asan-realign-stack", "asan-max-inline-poisoning-size", "asan-force-experiment",
    "asan-memory-access-callback-prefix", "asan-constructor-kind", "asan-destructor-kind", "asan-debug-func",
    "asan-max-ins-per-bb", "asan-shadow-addr-space", "asan-debug", "asan-debug-stack", "asan-debug-min",
    "asan-debug-max", "stack-safety-max-iterations",
    "dfsan-abilist", "dfsan-track-origins", "dfsan-combine-taint-lookup-table", "dfsan-instrument-with-call-threshold",
    "msan-track-origins", "msan-poison-stack-pattern", "msan-switch-precision",
    "msan-instrumentation-with-call-threshold", "msan-and-mask", "msan-xor-mask", "msan-shadow-base",
    "msan-origin-base", "msan-disambiguate-warning-threshold",
    "default-gcov-version", "nsan-shadow-type-mapping", "check-functions-filter",
    "sanitizer-coverage-level", "sanitizer-coverage-stack-depth-callback-min",
    "instrumentor-read-config-files", "instrumentor-read-config-paths-file", "instrumentor-write-config-file",
    "force-attribute", "force-remove-attribute", "forceattrs-csv-path", "mergefunc-verify",
    "force-summary-edges-cold", "module-summary-dot-file", "summary-file", "import-instr-limit",
    "icp-max-prom", "icp-max-num-vtables", "module-summary-max-indirect-edges",
    "lowertypetests-summary-action", "lowertypetests-read-summary", "lowertypetests-write-summary",
    "wholeprogramdevirt-summary-action", "wholeprogramdevirt-read-summary", "wholeprogramdevirt-write-summary",
    "wholeprogramdevirt-branch-funnel-threshold", "wholeprogramdevirt-check", "wholeprogramdevirt-skip", "pass-remarks",
    "spec-exec-max-speculation-cost", "spec-exec-max-not-hoisted", "float2int-max-integer-bw",
    "callsite-splitting-duplication-threshold", "likely-branch-weight", "unlikely-branch-weight",
    "move-auto-init-threshold", "cvp-max-functions-per-value",
    "jump-table-to-switch-size-threshold", "jump-table-to-switch-function-size-threshold",
    "dfa-max-path-length", "dfa-max-num-visited-paths", "dfa-max-num-paths", "dfa-cost-threshold", "dfa-max-cloned-rate",
    "dfa-max-out-use-blocks", "da-miv-max-level-threshold", "da-enable-dependence-test",
    "loop-interchange-threshold", "loop-interchange-max-mem-instr-ratio", "loop-interchange-min-loop-nest-depth",
    "loop-interchange-max-loop-nest-depth", "loop-interchange-profitabilities", "cache-line-size",
    "default-trip-count", "temporal-reuse-threshold",
    "expand-div-rem-bits", "expand-fp-convert-bits",
    // IR2Vec
    "ir2vec-vocab-path", "ir2vec-kind", "ir2vec-opc-weight", "ir2vec-type-weight", "ir2vec-arg-weight",
];
fn flag_takes_value(name: const u8[:]) -> bool {
    for k in VALUE_FLAGS_MISC { if k == name { return true; } }
    return false;
}

fn flag_known(name: const u8[:]) -> bool {
    for k in KNOWN_FLAGS { if k == name { return true; } }
    for k in KNOWN_FLAGS_MISC { if k == name { return true; } }
    for k in KNOWN_FLAGS_LV { if k == name { return true; } }
    return false;
}

fn flag_set(name: const u8[:], value: const u8[:]) {
    cl_flags.push(Flag { name: intern(name), value: intern(value) });
}

// cl::opt<bool>: absent -> dflt; "-x" -> true; "-x=true/1/false/0".
// A flag's name compared by length first: these run in per-instruction paths (cl::opt reads in LLVM).
fn flag_is(f: Flag, name: const u8[:]) -> bool { strs[f.name].len as i64 == name.len && sbytes(f.name) == name }

fn flag_bool(name: const u8[:], dflt: bool) -> bool {
    var r = dflt;
    for f in cl_flags {
        if !flag_is(f, name) { continue; }
        let v = sbytes(f.value);
        if v == "" || v == "true" || v == "1" || v == "TRUE" || v == "True" { r = true; }
        else if v == "false" || v == "0" || v == "FALSE" || v == "False" { r = false; }
        else { fatal(str("opt: for the --", name, " option: '", v, "' is invalid value for boolean argument!")); }
    }
    return r;
}

// cl::opt<std::string>: the last value given, "" when absent
fn flag_str(name: const u8[:]) -> const u8[:] {
    var r: i32 = -1;
    for f in cl_flags { if flag_is(f, name) { r = f.value; } }
    if r < 0 { return ""; }
    return sbytes(r);
}

// cl::opt::getNumOccurrences() > 0
fn flag_given(name: const u8[:]) -> bool {
    for f in cl_flags { if flag_is(f, name) { return true; } }
    return false;
}

fn flag_int(name: const u8[:], dflt: i64) -> i64 {
    var r = dflt;
    for f in cl_flags {
        if !flag_is(f, name) { continue; }
        let v, ok = parse_int(sbytes(f.value));
        if !ok { fatal(str("opt: for the --", name, " option: '", sbytes(f.value), "' value invalid for integer argument!")); }
        r = v;
    }
    return r;
}

// cl::opt<uint64_t>: parser<unsigned long long> (StringRef::getAsInteger(0, ...): 0x hex, 0 octal, decimal)
fn flag_u64(name: const u8[:], dflt: u64) -> u64 {
    var r = dflt;
    for f in cl_flags {
        if !flag_is(f, name) { continue; }
        let s = sbytes(f.value);
        var radix: u64 = 10;
        var k: i64 = 0;
        if s.len > 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X') { radix = 16; k = 2; }
        else if s.len > 1 && s[0] == '0' { radix = 8; k = 1; }
        var v: u64 = 0;
        var ok = s.len > 0;
        while ok && k < s.len {
            let c = s[k];
            var d: u64 = 99;
            if c >= '0' && c <= '9' { d = (c - '0') as u64; }
            else if c >= 'a' && c <= 'f' { d = (c - 'a') as u64 + 10; }
            else if c >= 'A' && c <= 'F' { d = (c - 'A') as u64 + 10; }
            if d >= radix { ok = false; break; }
            // overflow check: v * radix + d > 2^64 - 1
            if v > (0xFFFFFFFFFFFFFFFF - d) / radix { ok = false; break; }
            v = v * radix + d;
            k++;
        }
        if !ok { fatal(str("opt: for the --", name, " option: '", s, "' value invalid for uint argument!")); }
        r = v;
    }
    return r;
}

// ---------------------------------------------------------------------------------------------
// errs(): analysis printers write here; opt flushes it to stderr at exit.

var errbuf: u8[>..];

fn errs(s: const u8[:]) { errbuf.append(s); }
fn errs_int(v: i64) { format(errbuf, v); }
fn errs_u64(v: u64) { format_u64_dec(errbuf, v); }
fn errs_hex(v: u64) {
    if v == 0 { errbuf.push('0'); return; }
    var buf: u8[16] = [0; 16];
    var n = 0;
    var x = v;
    while x > 0 { buf[n] = "0123456789abcdef"[(x & 15) as i64]; x = x >> 4; n++; }
    while n > 0 { n--; errbuf.push(buf[n]); }
}

// ---------------------------------------------------------------------------------------------
// Value::printAsOperand / Instruction::print into errbuf. LLVM builds a ModuleSlotTracker for the function;
// we number the module and the function with the printer's SlotTracker and undo the metadata/attribute-group
// slots the function added, so a later print_module numbers them as if this never happened.

var slots_fn: i32 = -1;
var slots_md_mark: i64 = 0;
var slots_as_mark: i64 = 0;
var slots_module_done: bool = false;

fn slots_begin(fv: i32) {
    if slots_fn == fv { return; }
    if slots_fn >= 0 { slots_end(); }
    ensure_slot_arrays();
    if !slots_module_done {
        mnext = 0;
        process_module(globs[glob_of(fv)].module);
        type_finder(globs[glob_of(fv)].module);   // TypePrinter.incorporateTypes: numbered struct types
        slots_module_done = true;
    }
    slots_md_mark = md_order.len;
    slots_as_mark = as_order.len;
    process_function(fv);
    slots_fn = fv;
}

fn slots_end() {
    if slots_fn < 0 { return; }
    purge_function();
    while md_order.len > slots_md_mark { mdslot[md_order[md_order.len - 1]] = -1; md_order.resize(md_order.len - 1); }
    while as_order.len > slots_as_mark { asslot[as_order[as_order.len - 1]] = -1; as_order.resize(as_order.len - 1); }
    slots_fn = -1;
}

// The IR changed: slot numbers must be recomputed before the next printout, the module's included (a pass can add
// declarations or attribute sets; LLVM numbers the module afresh for every print).
fn slots_invalidate() { slots_reset_all(); }

fn errs_operand(v: i32, fv: i32, with_type: bool) {
    slots_begin(fv);
    let mark = out.len;
    put_operand(v, with_type);
    errbuf.append(out[mark..]);
    out.resize(mark);
}

// Instruction::print (`OS << *I`): the instruction line as the module printer prints it, without the newline.
// Instruction::print uses a SlotTracker that numbers the metadata of every function (in module order) when the
// instruction is an intrinsic call with an MDNode operand (isReferencingMDNode in AsmWriter.cpp).
fn errs_referencing_md_node(iv: i32) -> bool {
    if iop(iv) != OP_CALL || !is_intrinsic_call(iv) { return false; }
    for k in nops(iv) { let o = op(iv, k); if vals[o].kind == VK_MDVAL && md_is_node(vals[o].sub) { return true; } }
    return false;
}
fn slots_begin_all_metadata(fv: i32) {
    slots_end();
    slots_begin(fv);
    slots_end();
    // module slots are done; number every function's metadata in module order
    slots_md_mark = md_order.len;
    slots_as_mark = as_order.len;
    var f = modules[globs[glob_of(fv)].module].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            let am = as_order.len;
            process_function(f);
            purge_function();
            while as_order.len > am { asslot[as_order[as_order.len - 1]] = -1; as_order.resize(as_order.len - 1); }
        }
        f = globs[glob_of(f)].next;
    }
    process_function(fv);
    slots_fn = fv;
}

// Instruction::print with a ModuleSlotTracker(&M) (ShouldInitializeAllMetadata), as the Verifier's Write does
fn errs_inst_module_slots(iv: i32, fv: i32) {
    slots_begin_all_metadata(fv);
    let mark = out.len;
    print_inst(iv);
    var end = out.len;
    if end > mark && out[end - 1] == '\n' { end--; }
    errbuf.append(out[mark..end]);
    out.resize(mark);
    slots_reset_all();
}

// Forget all slot numbers, the module's included (for printing before the module's metadata changes: the
// Verifier runs before UpgradeDebugInfo strips debug info).
fn slots_reset_all() {
    slots_end();
    while md_order.len > 0 { mdslot[md_order[md_order.len - 1]] = -1; md_order.resize(md_order.len - 1); }
    while as_order.len > 0 { asslot[as_order[as_order.len - 1]] = -1; as_order.resize(as_order.len - 1); }
    slots_md_mark = 0;
    slots_as_mark = 0;
    slots_module_done = false;
}

fn errs_inst(iv: i32, fv: i32) {
    if errs_referencing_md_node(iv) {
        slots_begin_all_metadata(fv);
        let mark = out.len;
        print_inst(iv);
        var end = out.len;
        if end > mark && out[end - 1] == '\n' { end--; }
        errbuf.append(out[mark..end]);
        out.resize(mark);
        slots_end();
        return;
    }
    slots_begin(fv);
    let mark = out.len;
    print_inst(iv);
    if iop(iv) == OP_CALL && is_gc_relocate(iv) { print_gc_relocate_comment(iv); }
    var end = out.len;
    if end > mark && out[end - 1] == '\n' { end--; }
    errbuf.append(out[mark..end]);
    out.resize(mark);
}
