# Profile-use tests need llvm-profdata, which the oracle install lacks; sweeping a profile pass needs matching profiles

- **Date / implementation / unit:** 2026-12-09 / jai / L1.extra.pgo.instr (pgo-instr-use, cspgo, memprof-use)
- **What happened:** The task suggested rewriting `llvm-profdata merge x.proftext` + `-pgo-test-profile-file=%t.profdata`
  into the `.proftext` path. Checking first showed LLVM's opt rejects text profiles ("bad magic"): only the indexed
  format works, and /opt/llvm-23.1.5 has no llvm-profdata to make one. I fetched the official LLVM-23.1.5-Linux-X64
  release (its `bin/opt` is byte-identical to /opt's, sha256), kept only llvm-profdata under /persistent/toolchains
  and taught `import-llvm` to run merge lines at import time (generated `Inputs/*.profdata`, committed). The importer
  also had to learn `split-file` tests (most memprof-use tests use it) and `%S/Inputs` inside pass parameters.
  Re-importing Transforms/SampleProfile with the same importer adds ext-binary / MD5 / CS sample profiles that the
  sample loader does not handle yet (6 lines that would regress passing tests), so that directory was left alone.
- **Time or effort lost:** ~1 hour on tooling (finding the release asset, zstd window size, deciding where generated
  inputs live). ~30 minutes on a Jai compiler hang (`for * l: table` over a local Table value: no error, no CPU, the
  build just never finished; found by bisecting the new file).
- **What would have helped:** llvm-profdata (and llvm-lto2, split-file) in the image next to opt; a sentence in the
  task that opt only reads indexed profiles. For sweeps of profile-*use* passes there was no way to get profiles that
  match the corpus; impl/jai/tools/pgo_use_profile_gen.py (one corpus-wide profile from LLVM's own instrumentation,
  random counts) and tools/memprof_use_fuzz.py could become harness features (`sweep --profile-from-gen`).
- **What you did instead:** scripts/ensure-llvm-profdata.sh + the importer extension (docs/testing.md), and the two
  generator tools; with them every PGO-use pipeline sweeps at 0 differs and found 5 bugs in other passes.
