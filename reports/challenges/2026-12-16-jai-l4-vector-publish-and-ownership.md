# L4 (-O2 codegen) turned out to be "port SSE2 vectors"; publishing it took three queue rounds

- **Date / implementation / unit:** 2026-12-15/16 / jai / L4.core, L4.all, L4.pipeline-run, L4.debuginfo-run, L4.lto-run
- **What happened:** The task framed L4 as "make -O2 inputs work with the existing machine passes, port the
  DAGCombiner combines and missing lowerings". Measuring first showed that llc -O2 already ran the -O0 machine
  pipeline (behaviourally fine) and that the only big -O2-only blocker was vectors: the backend had no vector
  support at all (builder, DAG nodes, type legalization, X86 shuffle/BUILD_VECTOR lowering), ~100 tests across the
  four units. Everything else failing at -O2 was in the L3 owners' areas (C_EXPR, intrinsics, fmuladd, varargs,
  extended EVTs) and cleared as they landed. So the unit really was "port LLVM's SSE2 vector codegen", which no
  unit or roadmap entry names.
- **Time or effort lost:** ~1 h of builds early on (6 agents compiling 3.5 GB jobs in a 12 GB cgroup: 10+ minute
  builds, OOM kills) until the flock on build.sh landed; ~1.5 h getting the vector work onto main: two publish
  attempts reached the head of the queue only to fail on rebase conflicts (#load lists in sd.jai/xl.jai,
  NOTES.md, a builder refactor of getCopyFromParts) because main had moved while waiting, and each retry put me at
  the back again. Two agents (jai_l3_misc, jai_l3_float) started on vector pieces in parallel before my first
  publish landed; we caught it by messages, but only because they asked.
- **What would have helped:** (1) a roadmap/assignment line saying "vectors are owned by L4" up front; (2) a
  publish queue that rebases *before* waiting and re-runs the rebase when it gets the lock, failing fast to the
  author with the conflict instead of after 20+ minutes; (3) per-layer `#load` registration that doesn't conflict
  (e.g. one file per layer listing its files in sorted order, or each new file loaded from a per-agent list);
  (4) a differential backend fuzzer in the repo from the start — scripts/fuzz only compares opt output.
- **What you did instead:** Squashed and rebased by hand right before re-queuing; asked root to let the vector
  publish go first. Added `impl/jai/gen/fuzz_llc_vectors.py` (random vector IR, llc -O2 vs ours, run and
  compare) and used scripts/fuzz/gen_c.py / gen_vec.py through clang -O2 + both llcs as a whole-backend
  differential test: 0 wrong outputs over ~500 programs, all remaining differences are loud "unsupported" errors.
  That fuzz loop should become a standard L4/L5 check.
