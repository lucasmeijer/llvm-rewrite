; @origin: llvm/test/CodeGen/AArch64/cgdata-merge-crash.ll (llvmorg-23.1.5), target lines removed and run with opt for x86-64 (the llc AArch64 RUN lines are not importable)
; @opt: -passes=global-merge-func -mtriple=x86_64-unknown-unknown
; @opt: -passes=global-merge-func -mtriple=x86_64-unknown-unknown -global-merging-skip-no-params=false
; This test checks if the global merge func pass should not build module summary.


@0 = global { { ptr, i32, i32 } } { { ptr, i32, i32 } { ptr null, i32 19, i32 5 } }
@1 = global { { ptr, i32, i32 } } { { ptr, i32, i32 } { ptr null, i32 22, i32 5 } }
