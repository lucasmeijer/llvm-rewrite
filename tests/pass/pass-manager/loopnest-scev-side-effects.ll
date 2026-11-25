; The loop pass manager builds a LoopNest (getMaxPerfectDepth -> Loop::getBounds -> isInductionPHI) before the
; loop-nest pass loop-interchange; the SCEVs it creates stay in the cached ScalarEvolution, and loop-vectorize's
; SCEVExpander then reuses the existing `add nsw i32 %m, -2` through the ExprValueMap instead of expanding a new one.
; Reduced from LoopVectorize/X86/illegal-parallel-loop-uniform-write.ll after -O2 -pgo-kind=pgo-instr-gen-pipeline.
; @opt: -passes='function(loop(loop-interchange),loop-vectorize)'
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v64:64:64-v128:128:128-a0:0:64-s0:64:64-f80:128:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__profc_foo = external hidden global [4 x i64], section "__llvm_prf_cnts", align 8

; Function Attrs: nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none)
define void @foo(ptr nofree captures(none) %a, ptr nofree captures(none) %b, i32 %k, i32 %m) local_unnamed_addr #0 {
entry:
  %pgocount = load i64, ptr getelementptr inbounds nuw (i8, ptr @__profc_foo, i64 24), align 8
  %0 = add i64 %pgocount, 1
  store i64 %0, ptr getelementptr inbounds nuw (i8, ptr @__profc_foo, i64 24), align 8
  %cmp27 = icmp sgt i32 %m, 0
  br i1 %cmp27, label %for.body3.lr.ph.us.preheader, label %entry.for.end15_crit_edge

for.body3.lr.ph.us.preheader:                     ; preds = %entry
  %exitcond324 = icmp eq i32 %m, 1
  %1 = add nsw i32 %m, -2
  %2 = zext i32 %1 to i64
  %3 = add nuw nsw i64 %2, 1
  %zext = zext nneg i32 %m to i64
  br label %for.body3.lr.ph.us

entry.for.end15_crit_edge:                        ; preds = %entry
  %pgocount6 = load i64, ptr getelementptr inbounds nuw (i8, ptr @__profc_foo, i64 8), align 8
  %4 = add i64 %pgocount6, 1
  store i64 %4, ptr getelementptr inbounds nuw (i8, ptr @__profc_foo, i64 8), align 8
  br label %for.end15

for.body3.us.for.end.us_crit_edge:                ; preds = %for.body3.us.for.body3.us_crit_edge
  %5 = add i64 %3, %pgocount.promoted13
  br label %for.end.us, !llvm.loop !0

for.end.us:                                       ; preds = %for.body3.lr.ph.us, %for.body3.us.for.end.us_crit_edge
  %pgocount.promoted12 = phi i64 [ %5, %for.body3.us.for.end.us_crit_edge ], [ %pgocount.promoted13, %for.body3.lr.ph.us ]
  %arrayidx9.us = getelementptr inbounds nuw [4 x i8], ptr %b, i64 %pgocount810
  %6 = load i32, ptr %arrayidx9.us, align 4, !llvm.mem.parallel_loop_access !1
  %add10.us = add nsw i32 %6, 3
  store i32 %add10.us, ptr %arrayidx9.us, align 4, !llvm.mem.parallel_loop_access !1
  %7 = icmp eq i64 %10, %zext
  br i1 %7, label %for.end15.loopexit, label %for.body3.lr.ph.us, !llvm.loop !2

for.body3.us.for.body3.us_crit_edge:              ; preds = %for.body3.us.for.body3.us_crit_edge.preheader, %for.body3.us.for.body3.us_crit_edge
  %indvars.iv.next305 = phi i64 [ %indvars.iv.next30, %for.body3.us.for.body3.us_crit_edge ], [ 1, %for.body3.us.for.body3.us_crit_edge.preheader ]
  %8 = trunc i64 %indvars.iv.next305 to i32
  %add4.us = add i32 %add.us, %8
  %idxprom.us = sext i32 %add4.us to i64
  %arrayidx.us = getelementptr inbounds [4 x i8], ptr %a, i64 %idxprom.us
  %9 = load i32, ptr %arrayidx.us, align 4, !llvm.mem.parallel_loop_access !1
  %add5.us = add nsw i32 %9, 1
  store i32 %add5.us, ptr %arrayidx7.us, align 4, !llvm.mem.parallel_loop_access !1
  %indvars.iv.next30 = add nuw nsw i64 %indvars.iv.next305, 1
  %lftr.wideiv = trunc i64 %indvars.iv.next30 to i32
  %exitcond = icmp eq i32 %m, %lftr.wideiv
  br i1 %exitcond, label %for.body3.us.for.end.us_crit_edge, label %for.body3.us.for.body3.us_crit_edge, !llvm.loop !0

for.body3.lr.ph.us:                               ; preds = %for.end.us, %for.body3.lr.ph.us.preheader
  %pgocount.promoted13 = phi i64 [ %pgocount.promoted12, %for.end.us ], [ 0, %for.body3.lr.ph.us.preheader ]
  %pgocount810 = phi i64 [ %10, %for.end.us ], [ 0, %for.body3.lr.ph.us.preheader ]
  %10 = add nuw nsw i64 %pgocount810, 1
  %11 = trunc i64 %pgocount810 to i32
  %add.us = add i32 %k, %11
  %arrayidx7.us = getelementptr inbounds nuw [4 x i8], ptr %a, i64 %pgocount810
  %idxprom.us1 = sext i32 %add.us to i64
  %arrayidx.us2 = getelementptr inbounds [4 x i8], ptr %a, i64 %idxprom.us1
  %12 = load i32, ptr %arrayidx.us2, align 4, !llvm.mem.parallel_loop_access !1
  %add5.us3 = add nsw i32 %12, 1
  store i32 %add5.us3, ptr %arrayidx7.us, align 4, !llvm.mem.parallel_loop_access !1
  br i1 %exitcond324, label %for.end.us, label %for.body3.us.for.body3.us_crit_edge.preheader, !llvm.loop !0

for.body3.us.for.body3.us_crit_edge.preheader:    ; preds = %for.body3.lr.ph.us
  br label %for.body3.us.for.body3.us_crit_edge

for.end15.loopexit:                               ; preds = %for.end.us
  %pgocount.promoted12.lcssa = phi i64 [ %pgocount.promoted12, %for.end.us ]
  %13 = zext nneg i32 %m to i64
  %pgocount.promoted11 = load i64, ptr getelementptr inbounds nuw (i8, ptr @__profc_foo, i64 16), align 8
  %14 = add i64 %pgocount.promoted11, %13
  store i64 %14, ptr getelementptr inbounds nuw (i8, ptr @__profc_foo, i64 16), align 8
  %pgocount.promoted14 = load i64, ptr @__profc_foo, align 8
  %15 = add i64 %pgocount.promoted14, %pgocount.promoted12.lcssa
  store i64 %15, ptr @__profc_foo, align 8
  br label %for.end15

for.end15:                                        ; preds = %for.end15.loopexit, %entry.for.end15_crit_edge
  ret void
}

attributes #0 = { nofree norecurse nosync nounwind memory(readwrite, inaccessiblemem: none, target_mem: none) "frame-pointer"="none" "less-precise-fpmad"="false" "no-infs-fp-math"="false" "no-nans-fp-math"="false" "use-soft-float"="false" }

!0 = distinct !{!0}
!1 = !{!0, !2}
!2 = distinct !{!2}
