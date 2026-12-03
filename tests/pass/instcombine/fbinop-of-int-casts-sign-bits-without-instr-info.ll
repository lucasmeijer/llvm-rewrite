; foldFBinOpOfIntCasts measures the integer operand with InstCombiner::ComputeNumSignBits(IntOps[OpNo]), whose
; Depth argument (0) lands in UseInstrInfo: without nsw the loop counter's range comes from the latch branch
; (`icmp ult %next, 12`), so fadd (uitofp nneg %iv), -100.0 becomes sitofp (add nsw %iv, -100). Found by
; scripts/fuzz (gen c2: floating point, -O1).
; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define fastcc float @func_4(i32 %.080) {
  br label %2

1:                                                ; preds = %._crit_edge
  ret float 0.000000e+00

2:                                                ; preds = %._crit_edge, %0
  %.0801 = phi i32 [ 0, %0 ], [ %5, %._crit_edge ]
  switch i32 %.080, label %._crit_edge [
    i32 6, label %safe_udiv_32.exit
  ]

safe_udiv_32.exit:                                ; preds = %2
  %3 = uitofp i32 %.0801 to float
  %4 = fadd float %3, -1.000000e+02
  ret float %4

._crit_edge:                                      ; preds = %2
  %5 = add nsw i32 %.0801, 1
  %6 = icmp ult i32 %5, 12
  br i1 %6, label %2, label %1
}
