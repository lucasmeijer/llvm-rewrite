; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
; factorizeLerp ((Y * (1 - Z)) + (X * Z) --> Y + Z * (X - Y)) matches only an fadd (m_c_FAdd), although
; factorizeFAddFSub also runs on fsub: jai rewrote (1 - x) * 0 - x * 0 as a lerp, which is wrong for a
; subtraction. From llvm-test-suite mafft/Ralignmm.c compiled with -ffast-math (IR from /root/jai_loud_audit2).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define double @R__align(double %0) {
  %2 = fsub double 1.000000e+00, %0
  %3 = fmul double %2, 0.000000e+00
  %4 = fmul double 0.000000e+00, %0
  %5 = fsub reassoc nsz double %3, %4
  ret double %5
}
