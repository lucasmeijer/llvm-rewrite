; @opt: -passes='loop(loop-idiom)'
; recognizeShiftUntilZero names its values CurLoop->getName() + ".iv" etc.: Loop::getName is "<unnamed loop>" when
; the header has no name (jai used the empty header name). From llvm-test-suite oggenc (-march=x86-64-v4) under -O2.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @mdct_init(i32 %0) #0 {
.preheader74:
  br label %1

1:                                                ; preds = %1, %.preheader74
  %.06978 = phi i32 [ 0, %.preheader74 ], [ %2, %1 ]
  %2 = add i32 %.06978, 1
  %3 = ashr i32 %0, %.06978
  %.not = icmp eq i32 %3, 0
  br i1 %.not, label %4, label %1, !llvm.loop !0

4:                                                ; preds = %1
  ret void
}

attributes #0 = { "target-cpu"="x86-64-v4" }

!0 = distinct !{!0, !1}
!1 = !{!"llvm.loop.mustprogress"}
