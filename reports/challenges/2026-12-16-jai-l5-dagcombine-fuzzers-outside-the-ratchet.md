# A DAG-combine miscompile passed the ratchet for hours; only an out-of-ratchet fuzzer caught it

- **Date / implementation / unit:** 2026-12-16 / jai / L5.dagcombine
- **What happened:** an early-afternoon change (vector `(and x, C) -> x` using splat known bits) had a bug in
  `sd_vector_known_bits` (a BUILD_VECTOR with constant first lanes and a variable later lane looked constant). All
  1322 `::run` tests kept passing and it was published. It surfaced in the evening only because I reran
  `impl/jai/gen/fuzz_llc_vectors.py` over a wider seed range (seed 620, wrong even at -O0). The ::run corpus has
  few vector programs whose AND operands are partly-constant BUILD_VECTORs, so the ratchet cannot see this class.
  Several other agents were working on runtime perf on top of main at the time, so a wrong-code bug in shared
  lowering could have been "measured" as a speedup.
- **Time or effort lost:** ~25 min to bisect (it predated every commit I suspected; `-O0` failing too was the
  clue that it was a combine, not a pass), plus the risk window of ~5 hours on main.
- **What would have helped:** a small fixed-seed slice of the differential fuzzers (vector IR fuzzer, C fuzzer)
  inside `check` or `publish.sh` for the jai backend, e.g. 50 seeds each, ~1 minute. Or an instruction in the
  codegen skill: "after touching known bits / combines, run the fuzzers over N seeds".
- **What you did instead:** fixed it, noted the lesson in impl/jai/NOTES.md, and ran 1200 vector seeds + 60 C
  seeds after each later combine change.
