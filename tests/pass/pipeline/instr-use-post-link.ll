; Instrumentation PGO use (-pgo-kind=pgo-instr-use-pipeline) in the post-link pipelines, which read no profile:
; PGOForceFunctionAttrs (cold functions get -pgo-cold-func-opt's attribute) and PGOMemOPSizeOpt in thinlto<O2>,
; TailCallElim updating the entry count (isInstrumentedPGOUse) in both.
; @opt: -passes='thinlto<O2>' -pgo-kind=pgo-instr-use-pipeline -pgo-cold-func-opt=minsize
; @opt: -passes='lto<O2>' -pgo-kind=pgo-instr-use-pipeline -pgo-cold-func-opt=optsize
; @opt: -passes='thinlto<O3>' -pgo-kind=pgo-instr-use-pipeline
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare void @llvm.memcpy.p0.p0.i64(ptr, ptr, i64, i1)
declare void @use(i64)

define void @copy(ptr %d, ptr %s, i64 %n) !prof !30 {
  call void @llvm.memcpy.p0.p0.i64(ptr %d, ptr %s, i64 %n, i1 false), !prof !31
  ret void
}

define void @cold(i64 %x) !prof !32 {
  %a = mul i64 %x, 7
  call void @use(i64 %a)
  %b = mul i64 %a, 7
  call void @use(i64 %b)
  ret void
}

define i64 @acc(i64 %n, i64 %a) !prof !33 {
entry:
  %z = icmp eq i64 %n, 0
  br i1 %z, label %done, label %rec, !prof !34
rec:
  %n1 = sub i64 %n, 1
  %a1 = add i64 %a, %n
  %r = call i64 @acc(i64 %n1, i64 %a1)
  ret i64 %r
done:
  ret i64 %a
}

!llvm.module.flags = !{!1}
!1 = !{i32 1, !"ProfileSummary", !2}
!2 = !{!3, !4, !5, !6, !7, !8, !9, !10}
!3 = !{!"ProfileFormat", !"InstrProf"}
!4 = !{!"TotalCount", i64 10000}
!5 = !{!"MaxCount", i64 1000}
!6 = !{!"MaxInternalCount", i64 1000}
!7 = !{!"MaxFunctionCount", i64 1000}
!8 = !{!"NumCounts", i64 3}
!9 = !{!"NumFunctions", i64 3}
!10 = !{!"DetailedSummary", !11}
!11 = !{!12, !13, !14}
!12 = !{i32 10000, i64 100, i32 1}
!13 = !{i32 999000, i64 100, i32 1}
!14 = !{i32 999999, i64 1, i32 2}
!30 = !{!"function_entry_count", i64 5000}
!31 = !{!"VP", i32 1, i64 5000, i64 8, i64 4900, i64 16, i64 100}
!32 = !{!"function_entry_count", i64 0}
!33 = !{!"function_entry_count", i64 100}
!34 = !{!"branch_weights", i32 10, i32 1000}
