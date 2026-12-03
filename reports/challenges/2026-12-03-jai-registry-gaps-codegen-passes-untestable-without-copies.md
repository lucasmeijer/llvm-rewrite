# The registry-gap codegen IR passes have no importable tests; every one needed hand-made copies

- **Date / implementation / unit:** 2026-12-03 / jai / L1.extra.registry-gaps (second round: select-optimize,
  typepromotion, global-merge-func, interleaved-load-combine, x86-lower-amx-type, x86-winehstate)
- **What happened:** none of these passes has an LLVM test that `import-llvm` can take: their tests live under
  `CodeGen/AArch64`, `CodeGen/RISCV`, `CodeGen/X86/AMX`, `CodeGen/WinEH` (i686 triples) and
  `Transforms/TypePromotion/{ARM,AArch64}`, or are `llc` runs. Each pass needed copies under `tests/pass/<pass>/`
  with the target lines stripped and x86 `@opt` lines added, checked by hand against the oracle (and for
  typepromotion, i8/i16 -> i7/i12 variants, since x86 treats i8 and i16 as legal and the copied tests would
  otherwise not exercise the pass). Two further traps: the intrinsics a pass *creates* (llvm.x86.seh.lsda,
  tilestored64...) must also be added to `gen_intrinsics.py`'s EXTRA_DECLS or the implementation fails on the
  oracle's output types; and LLVM 23.1.5 itself crashes on one AMX test at `-codegen-opt-level=0`, so that RUN
  variant had to be dropped.
- **Time or effort lost:** about 30 minutes in total on test plumbing, little going in circles.
- **What would have helped:** an `import-llvm --retarget=x86_64` mode that strips `target triple`/`datalayout`,
  keeps `opt` RUN lines, rewrites `-mtriple`, and checks the oracle runs (what I did by hand with a shell loop);
  and a note in `write-test` that intrinsics created by a pass need EXTRA_DECLS.
- **What you did instead:** the copies carry an `@origin:` line naming the LLVM file and what was changed; the
  `opt`-vs-oracle comparison during development was a 20-line shell script comparing every `@opt` line of a file,
  which is faster than the harness for one-file iteration when another sweep holds `bin/`.
