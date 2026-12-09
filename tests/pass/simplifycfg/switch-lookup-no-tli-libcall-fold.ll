; @opt: -passes='simplifycfg<switch-to-lookup>'
; SimplifyCFG's constantFold (switch to lookup table) is ConstantFoldInstOperands(I, COps, DL) without a
; TargetLibraryInfo: a call of a library function with constant arguments (sinf(0)) is not folded, so the
; switch is not turned into a lookup table. Found on llvm-test-suite by scripts/fuzz/testsuite.py.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define float @f(i32 %x) {
entry:
  switch i32 %x, label %def [
    i32 0, label %c0
    i32 1, label %c1
    i32 2, label %c2
    i32 3, label %c3
  ]
c0:
  %s0 = call float @sinf(float 0.000000e+00)
  br label %end
c1:
  br label %end
c2:
  br label %end
c3:
  br label %end
def:
  br label %end
end:
  %r = phi float [ %s0, %c0 ], [ 2.0, %c1 ], [ 3.0, %c2 ], [ 4.0, %c3 ], [ 5.0, %def ]
  ret float %r
}
declare float @sinf(float) #0
attributes #0 = { willreturn }
