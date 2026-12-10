; LoopVectorize with -force-target-max-vector-interleave=0 and a forced interleave count: LLVM asserts
; MaxInterleaveCount > 0 in selectInterleaveCount, but a release build goes on with the selected count 0, which the
; user's count replaces (and max(IC, UserIC) sizes the runtime checks).
; @opt: -passes=loop-vectorize -force-vector-interleave=1 -force-vector-width=4 -force-target-max-vector-interleave=0 -mtriple=x86_64-unknown-linux-gnu -mcpu=x86-64-v4
; @opt: -passes=loop-vectorize -force-vector-interleave=2 -force-target-max-vector-interleave=0 -mtriple=x86_64-unknown-linux-gnu

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"

define void @add(ptr noalias %a, ptr noalias %b, i64 %n) {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %pa = getelementptr inbounds i32, ptr %a, i64 %i
  %pb = getelementptr inbounds i32, ptr %b, i64 %i
  %x = load i32, ptr %pb, align 4
  %y = add i32 %x, 7
  store i32 %y, ptr %pa, align 4
  %i.next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %i.next, %n
  br i1 %done, label %exit, label %loop

exit:
  ret void
}
