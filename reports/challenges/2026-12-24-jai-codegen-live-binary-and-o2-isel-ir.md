# A running check uses impl/<lang>/bin live, and -O2 has no isel-input check

- **Date / implementation / unit:** 2026-12-24 / jai / L5 (llc -O2 code quality)
- **What happened:** two separate frictions.
  1. `./harness/run check` builds `impl/jai/bin/llc` once at the start and then calls that path for every test.
     I rebuilt the binary (a different change) while a 26k-test check was still running, so the rest of the check
     ran a mix of two binaries and its result was meaningless. Nothing warns about this. I noticed only because
     the build log and the check overlapped in time, then had to kill the check and rerun it (~15 min lost).
  2. `::isel-ir` (the IR reaching instruction selection must equal LLVM's) only runs for `@llc: -O0` tests. At
     -O2 nothing checks it. While chasing an fbench difference I suspected a CodeGenPrepare mismatch and compared
     `llc -O2 -stop-before=x86-isel` by hand. The IR was identical, but the only way to know was a manual diff.
  Also: the Jai trap "`defer x += k` in a loop also runs on `break`" is written down three times in
  impl/jai/NOTES.md, and I still hit it in a new port (ReduceLoadOpStoreWidth). It produced a deleted store, which
  is wrong code. My own small repro caught it before any check or fuzzer did.
- **Time or effort lost:** ~15 min rerunning the check; ~10 min on the manual isel-input comparison; ~15 min
  debugging the defer bug.
- **What would have helped:** (1) the harness copying the built binaries to a private per-run directory, or
  refusing to start a build while a check holds the bin directory (a lock file). (2) An `isel-ir` comparison for
  -O2 e2e tests too, even if only as a report. (3) A lint in build.sh that flags `defer` that increments a loop
  variable inside a `while` body that also contains `break`.
- **What you did instead:** I copy every binary I measure to `/tmp/<task>/<name>/llc` and never rebuild while a
  check runs. For the -O2 isel input I diff `-stop-before=x86-isel` output by hand, stripping the MIR
  indentation. I write loop steps explicitly at the end of the body instead of using `defer`.
