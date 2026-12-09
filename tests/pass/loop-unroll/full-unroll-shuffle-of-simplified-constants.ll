; analyzeLoopUnrollCost prices each instruction with TTI.getInstructionCost(I, Operands) where Operands are the
; simplified values of the iteration. A shufflevector whose operands simplify to constants then costs nothing
; (X86TTIImpl::getShuffleCost: "If all args are constant than this will be constant folded away"), so the
; full unroll here is profitable (UnrolledCost 48 vs RolledDynamicCost 196). Pricing it with the instruction's
; own operands (cost 32 per iteration) rejects the unroll. Found by scripts/fuzz (cvec, -march=znver4).
; @opt: -passes='loop-unroll<O2>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @f(ptr %p) #0 {
entry:
  br label %loop

loop:
  %index = phi i64 [ 0, %entry ], [ %index.next, %loop ]
  %c = icmp eq <16 x i64> zeroinitializer, zeroinitializer
  %rm = shufflevector <16 x i1> %c, <16 x i1> zeroinitializer, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %l = call <16 x float> @llvm.masked.load.v16f32.p0(ptr align 4 %p, <16 x i1> %rm, <16 x float> zeroinitializer)
  %rl = shufflevector <16 x float> %l, <16 x float> zeroinitializer, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  %m = fmul <16 x float> %rl, splat (float 2.0)
  %cmp = fcmp ult <16 x float> %m, zeroinitializer
  %s = select <16 x i1> %cmp, <16 x float> zeroinitializer, <16 x float> %m
  %rs = shufflevector <16 x float> %s, <16 x float> zeroinitializer, <16 x i32> <i32 15, i32 14, i32 13, i32 12, i32 11, i32 10, i32 9, i32 8, i32 7, i32 6, i32 5, i32 4, i32 3, i32 2, i32 1, i32 0>
  store <16 x float> %rs, ptr %p, align 4
  %index.next = add nuw i64 %index, 64
  %done = icmp eq i64 %index.next, 256
  br i1 %done, label %exit, label %loop

exit:
  ret void
}

declare <16 x float> @llvm.masked.load.v16f32.p0(ptr captures(none), <16 x i1>, <16 x float>)

attributes #0 = { "target-cpu"="znver4" }
