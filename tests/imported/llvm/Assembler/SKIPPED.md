# Skipped while importing llvm/test/Assembler/thinlto-*.ll (llvmorg-23.1.5)

7 of 13 files imported. Regenerate with `./harness/run import-llvm 'Assembler/thinlto-*.ll'`.

- `thinlto-bad-summary-5.ll` @error `-passes=verify`: llvm opt -passes=verify -disable-output: llvm opt succeeds (an @error line must fail):
- `thinlto-bad-summary-5.ll`: no working RUN lines
- `thinlto-bad-summary1.ll` @error `-passes=verify`: fails in the parser, not in the verifier
- `thinlto-bad-summary1.ll`: llvm opt rejects the file
- `thinlto-bad-summary2.ll` @error `-passes=verify`: fails in the parser, not in the verifier
- `thinlto-bad-summary2.ll`: llvm opt rejects the file
- `thinlto-bad-summary3.ll` @error `-passes=verify`: fails in the parser, not in the verifier
- `thinlto-bad-summary3.ll`: llvm opt rejects the file
- `thinlto-memprof-summary.ll` RUN `llvm-as %s -o - -combined-index-memprof-context | llvm-dis -o - | FileCheck %s --check-prefixes=CHECK,CONTEXT`: llvm-as option -combined-index-memprof-context
- `thinlto-memprof-summary.ll` RUN `llvm-as %s -o - -combined-index-memprof-context=false | llvm-dis -o - | FileCheck %s --check-prefixes=CHECK,NOCONTEXT`: llvm-as option -combined-index-memprof-context=false
- `thinlto-summary.ll`: llvm opt rejects the file
- `thinlto-vtable-summary.ll` RUN `grep "^\^" %s >%t2`: not an opt invocation
- `thinlto-vtable-summary.ll` RUN `grep "^\^" %t.ll >%t3`: not an opt invocation
- `thinlto-vtable-summary.ll` RUN `diff -b %t2 %t3`: not an opt invocation
