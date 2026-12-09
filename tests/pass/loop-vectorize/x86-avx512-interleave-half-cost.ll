; X86TTIImpl::getInterleavedMemoryOpCostAVX512 computes the load's NumOfMoves = NumOfResults *
; NumOfShufflesPerResult / 2 as an InstructionCost, whose fixed-point division keeps the half (9.5 for VF 4,
; 26.5 for VF 8 here). Truncating it ties VF 4 and VF 8 at 8.5 per lane and picks 4; LLVM picks 8.
; @opt: -passes=loop-vectorize
; Found by scripts/fuzz (cvec, -march=znver4 struct-of-doubles kernel).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @st4(ptr %p, i64 %n) #0 {
entry:
  br label %loop

loop:
  %iv = phi i64 [ 0, %entry ], [ %iv.next, %loop ]
  %x = getelementptr nuw [32 x i8], ptr %p, i64 %iv
  %w = getelementptr i8, ptr %x, i64 24
  %a = load double, ptr %x, align 8
  %b = load double, ptr %w, align 8
  %c = fadd double 0.000000e+00, %b
  %d = fneg double %a
  %e = fmul double 0.000000e+00, %d
  %f = fmul double %c, %e
  %g = tail call double @llvm.fmuladd.f64(double 0.000000e+00, double 0.000000e+00, double %f)
  store double %g, ptr %x, align 8
  %y = getelementptr i8, ptr %x, i64 8
  store double 0.000000e+00, ptr %y, align 8
  %z = getelementptr i8, ptr %x, i64 16
  %h = load double, ptr %z, align 8
  %i = fadd double %h, 0.000000e+00
  store double %i, ptr %z, align 8
  store double 0.000000e+00, ptr %w, align 8
  %iv.next = add i64 %iv, 1
  %done = icmp eq i64 %iv, %n
  br i1 %done, label %exit, label %loop

exit:
  ret void
}

define void @st4f(ptr %p, i64 %n) #0 {
entry:
  br label %loop

loop:
  %iv = phi i64 [ 0, %entry ], [ %iv.next, %loop ]
  %x = getelementptr nuw [16 x i8], ptr %p, i64 %iv
  store float 0.000000e+00, ptr %x, align 4
  %y = getelementptr i8, ptr %x, i64 4
  %a = load float, ptr %y, align 4
  %z = getelementptr i8, ptr %x, i64 8
  %b = fadd float %a, 0.000000e+00
  %c = fadd float %a, 0.000000e+00
  %d = fadd float %b, 0.000000e+00
  %e = tail call float @llvm.copysign.f32(float %d, float %c)
  store float %e, ptr %y, align 4
  store float 0.000000e+00, ptr %z, align 4
  %w = getelementptr i8, ptr %x, i64 12
  %f = load float, ptr %w, align 4
  %g = fmul float %f, 0.000000e+00
  store float %g, ptr %w, align 4
  %iv.next = add i64 %iv, 1
  %done = icmp eq i64 %iv, %n
  br i1 %done, label %exit, label %loop

exit:
  ret void
}

declare double @llvm.fmuladd.f64(double, double, double)
declare float @llvm.copysign.f32(float, float)

attributes #0 = { "target-cpu"="znver4" }
