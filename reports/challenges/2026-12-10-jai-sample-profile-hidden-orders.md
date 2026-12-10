# Sample-profile exit tests passed with a wrong profile-map order; only random profiles showed it

- **Date / implementation / unit:** 2026-12-10 / jai / L1.extra.sample-profile (re-import with llvm-profdata, sweep)
- **What happened:** The re-imported Transforms/SampleProfile tests (CS, MD5, remapped ext-binary profiles) passed
  after porting the missing reader parts, and the usual sweeps (`sample-profile` with one fixed profile over the
  corpus) were already at 0 differs. A sweep of a profile-*use* pass with one fixed profile mostly exercises early
  exits: almost no corpus function has `use-sample-profile` or a matching debug location. I wrote
  impl/jai/tools/sample_profile_fuzz.py (prepare each module with LLVM's opt: forceattrs from a CSV, debugify,
  pseudo-probe; random text / CS / probe profiles; llvm-profdata into seven formats; six flag sets plus three
  SampleUse pipelines). It found five silent mismatches the tests never hit: the profile map's iteration order (an
  `std::unordered_map`, modelled as insertion order), the DenseSet order of the ext-binary reader's FuncsToUse, a
  uint32 wrap in the matcher (a bounds-check panic), InstCombine keeping `!prof` when it drops a kcfi bundle, and
  lazily assigned block numbers after the sample loader's inlining (mem2reg's phi names).
- **Time or effort lost:** ~1 hour on the generator; the order bugs were quick once a reproducer existed. The
  libstdc++ hashtable model needed the library's prime table: read with ctypes from the system libstdc++.so and
  checked against a compiled std::unordered_map (a C++ compiler is in the image).
- **What would have helped:** a note in the port-pass skill that profile-use passes need *matching* random
  profiles for a meaningful sweep (the PGO unit found the same; see 2026-12-09-jai-pgo-use-profdata-tooling.md), and
  a shared harness feature for "prepare with LLVM's opt, then compare the pass" (`sweep --prep '<llvm passes>'`):
  each profile unit now has its own fuzz script with its own comparison loop.
- **What you did instead:** the tool above (reproducible by seed, keeps every differ/crash with its inputs and
  command). The remaining loud case (the loader's SymbolMap when `f` and `f.x` both exist and the value symbol
  table's StringMap order decides) would need the module's symbol-table insertion history; I left it loud.
