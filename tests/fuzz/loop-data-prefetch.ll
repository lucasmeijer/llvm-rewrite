; LoopDataPrefetch's prefetch insertion (reachable on x86 with -prefetch-distance and -cache-line-size): strided
; loads (and stores with -loop-prefetch-writes) of innermost loops, accesses within a cache line sharing one prefetch
; at the nearest common dominator, the minimum stride, iterations-ahead limits and the remark. Functions from
; llvm/test/Transforms/LoopDataPrefetch/{RISCV/basic,AArch64/large-stride,AArch64/opt-remark}.ll (llvmorg-23.1.5),
; retargeted to x86-64, RUN/CHECK lines dropped.
; @opt: -passes=loop-data-prefetch -cache-line-size=64 -prefetch-distance=64
; @opt: -passes=loop-data-prefetch -cache-line-size=64 -prefetch-distance=600 -loop-prefetch-writes
; @opt: -passes=loop-data-prefetch -cache-line-size=128 -prefetch-distance=3000 -min-prefetch-stride=1024 -max-prefetch-iters-ahead=1000
; @opt: -passes=loop-data-prefetch -cache-line-size=64 -prefetch-distance=300 -max-prefetch-iters-ahead=4
; @analysis: -passes=loop-data-prefetch -cache-line-size=64 -prefetch-distance=200 -pass-remarks=loop-data-prefetch

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @foo(ptr nocapture %a, ptr nocapture readonly %b) {
entry:
  br label %for.body

for.body:                                         ; preds = %for.body, %entry
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %for.body ]
  %arrayidx = getelementptr inbounds double, ptr %b, i64 %indvars.iv
  %0 = load double, ptr %arrayidx, align 8
  %add = fadd double %0, 1.000000e+00
  %arrayidx2 = getelementptr inbounds double, ptr %a, i64 %indvars.iv
  store double %add, ptr %arrayidx2, align 8
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond = icmp eq i64 %indvars.iv.next, 1600
  br i1 %exitcond, label %for.end, label %for.body

for.end:                                          ; preds = %for.body
  ret void
}


define void @small_stride(ptr nocapture %a, ptr nocapture readonly %b) {
entry:
  br label %for.body

for.body:                                         ; preds = %for.body, %entry
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %for.body ]
  %arrayidx = getelementptr inbounds double, ptr %b, i64 %indvars.iv
  %0 = load double, ptr %arrayidx, align 8
  %add = fadd double %0, 1.000000e+00
  %arrayidx2 = getelementptr inbounds double, ptr %a, i64 %indvars.iv
  store double %add, ptr %arrayidx2, align 8
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1
  %exitcond = icmp eq i64 %indvars.iv.next, 1600
  br i1 %exitcond, label %for.end, label %for.body

for.end:                                          ; preds = %for.body
  ret void
}

define void @large_stride(ptr nocapture %a, ptr nocapture readonly %b) {
entry:
  br label %for.body

for.body:                                         ; preds = %for.body, %entry
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %for.body ]
  %arrayidx = getelementptr inbounds double, ptr %b, i64 %indvars.iv
  %0 = load double, ptr %arrayidx, align 8
  %add = fadd double %0, 1.000000e+00
  %arrayidx2 = getelementptr inbounds double, ptr %a, i64 %indvars.iv
  store double %add, ptr %arrayidx2, align 8
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 300
  %exitcond = icmp eq i64 %indvars.iv.next, 160000
  br i1 %exitcond, label %for.end, label %for.body

for.end:                                          ; preds = %for.body
  ret void
}

; ModuleID = '/tmp/s.c'

;   1	struct MyStruct {
;   2	  int field;
;   3	  char kk[2044];
;   4	} *my_struct;
;   5
;   6	int f(struct MyStruct *p, int N) {
;   7	  int total = 0;
;   8	  for (int i = 0; i < N; i++) {
;   9	    total += my_struct[i].field;
;  10	  }
;  11	  return total;
;  12	}


%struct.MyStruct = type { i32, [2044 x i8] }

@my_struct = common global ptr null, align 8

define i32 @f(ptr nocapture readnone %p, i32 %N) !dbg !6 {
entry:
  %cmp6 = icmp sgt i32 %N, 0, !dbg !8
  br i1 %cmp6, label %for.body.lr.ph, label %for.cond.cleanup, !dbg !9

for.body.lr.ph:                                   ; preds = %entry
  %0 = load ptr, ptr @my_struct, align 8, !dbg !10, !tbaa !11
  br label %for.body, !dbg !9

for.cond.cleanup:                                 ; preds = %for.body, %entry
  %total.0.lcssa = phi i32 [ 0, %entry ], [ %add, %for.body ]
  ret i32 %total.0.lcssa, !dbg !15

for.body:                                         ; preds = %for.body, %for.body.lr.ph
  %indvars.iv = phi i64 [ 0, %for.body.lr.ph ], [ %indvars.iv.next, %for.body ]
  %total.07 = phi i32 [ 0, %for.body.lr.ph ], [ %add, %for.body ]
  %field = getelementptr inbounds %struct.MyStruct, ptr %0, i64 %indvars.iv, i32 0, !dbg !16
  %1 = load i32, ptr %field, align 4, !dbg !16, !tbaa !17
  %add = add nsw i32 %1, %total.07, !dbg !20
  %indvars.iv.next = add nuw nsw i64 %indvars.iv, 1, !dbg !9
  %lftr.wideiv = trunc i64 %indvars.iv.next to i32, !dbg !9
  %exitcond = icmp eq i32 %lftr.wideiv, %N, !dbg !9
  br i1 %exitcond, label %for.cond.cleanup, label %for.body, !dbg !9
}

; accesses in different blocks: the prefetch goes to the terminator of the nearest common dominator; a store to the
; same address as the first load makes it a write prefetch (with -loop-prefetch-writes); an existing prefetch call in
; the second loop stops the pass there
define void @diamond(ptr %a, ptr %b, i64 %n) {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %latch ]
  %pa = getelementptr inbounds i32, ptr %a, i64 %i
  %c = icmp slt i64 %i, 100
  br i1 %c, label %then, label %else

then:
  %x = load i32, ptr %pa, align 4
  %pa1 = getelementptr inbounds i32, ptr %a, i64 %i
  %pa2 = getelementptr inbounds i8, ptr %pa1, i64 8
  %y = load i32, ptr %pa2, align 4
  %s = add i32 %x, %y
  store i32 %s, ptr %pa, align 4
  br label %latch

else:
  %pb = getelementptr inbounds i32, ptr %b, i64 %i
  %z = load i32, ptr %pb, align 4
  %pa3 = getelementptr inbounds i8, ptr %pa, i64 4
  %w = load i32, ptr %pa3, align 4
  %t = add i32 %z, %w
  store i32 %t, ptr %pb, align 4
  br label %latch

latch:
  %i.next = add nuw nsw i64 %i, 1
  %done = icmp eq i64 %i.next, %n
  br i1 %done, label %loop2, label %loop

loop2:
  %j = phi i64 [ 0, %latch ], [ %j.next, %loop2 ]
  %pj = getelementptr inbounds i64, ptr %b, i64 %j
  call void @llvm.prefetch.p0(ptr %pj, i32 0, i32 3, i32 1)
  %v = load i64, ptr %pj, align 8
  %j.next = add nuw nsw i64 %j, 1
  %d2 = icmp eq i64 %j.next, %n
  br i1 %d2, label %exit, label %loop2

exit:
  ret void
}

declare void @llvm.prefetch.p0(ptr, i32, i32, i32)

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3, !4}
!llvm.ident = !{!5}

!0 = distinct !DICompileUnit(language: DW_LANG_C99, file: !1, producer: "clang version 3.9.0", isOptimized: true, runtimeVersion: 0, emissionKind: NoDebug, enums: !2)
!1 = !DIFile(filename: "/tmp/s.c", directory: "/tmp")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 1, !"PIC Level", i32 2}
!5 = !{!"clang version 3.9.0"}
!6 = distinct !DISubprogram(name: "f", scope: !1, file: !1, line: 6, type: !7, isLocal: false, isDefinition: true, scopeLine: 6, flags: DIFlagPrototyped, isOptimized: true, unit: !0, retainedNodes: !2)
!7 = !DISubroutineType(types: !2)
!8 = !DILocation(line: 8, column: 21, scope: !6)
!9 = !DILocation(line: 8, column: 3, scope: !6)
!10 = !DILocation(line: 9, column: 14, scope: !6)
!11 = !{!12, !12, i64 0}
!12 = !{!"any pointer", !13, i64 0}
!13 = !{!"omnipotent char", !14, i64 0}
!14 = !{!"Simple C/C++ TBAA"}
!15 = !DILocation(line: 11, column: 3, scope: !6)
!16 = !DILocation(line: 9, column: 27, scope: !6)
!17 = !{!18, !19, i64 0}
!18 = !{!"MyStruct", !19, i64 0, !13, i64 4}
!19 = !{!"int", !13, i64 0}
!20 = !DILocation(line: 9, column: 11, scope: !6)
