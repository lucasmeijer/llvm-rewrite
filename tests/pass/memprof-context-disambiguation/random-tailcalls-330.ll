; A random call graph with memprof contexts and tail calls whose frames are missing from the contexts (the
;; tail call search synthesizes nodes for them): impl/jai/tools/memprof_ccd_fuzz.py --tail-frames 330.
; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new
; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new -memprof-tail-call-search-depth=1
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @f0() {
  %a0 = call ptr @_Znam(i64 10), !memprof !17, !callsite !18
  ret void
}

define void @f1() {
  ret void
}

define void @f2() {
  call void @f5(), !callsite !1
  call void @f4(), !callsite !10
  tail call void @f4(), !callsite !2
  call void @f4(), !callsite !0
  %a4 = call ptr @_Znam(i64 10), !memprof !25, !callsite !26
  ret void
}

define void @f3() {
  ret void
}

define void @f4() {
  call void @f3(), !callsite !3
  call void @f4(), !callsite !4
  tail call void @f2(), !callsite !5
  call void @f3(), !callsite !11
  ret void
}

define void @f5() {
  call void @f4(), !callsite !6
  %a4 = call ptr @_Znam(i64 10), !memprof !29, !callsite !30
  call void @f3(), !callsite !12
  tail call void @f3(), !callsite !7
  tail call void @f5(), !callsite !8
  ret void
}

define void @f6() {
  call void @f5(), !callsite !9
  ret void
}

declare ptr @_Znam(i64)

!0 = !{i64 -9223372036846682590}
!1 = !{i64 8219922, i64 8291193, i64 8512925}
!2 = !{i64 8782171}
!3 = !{i64 -9223372036845906528}
!4 = !{i64 -9223372036845645201, i64 9415691, i64 -9223372036845122547}
!5 = !{i64 -9223372036845114628}
!6 = !{i64 -9223372036844789949, i64 10247186, i64 -9223372036844417756}
!7 = !{i64 10603541, i64 -9223372036843990130}
!8 = !{i64 11031167}
!9 = !{i64 11126195}
!10 = !{i64 -9223372036846682590}
!11 = !{i64 -9223372036845906528}
!12 = !{i64 10603541, i64 -9223372036843990130}
!13 = !{i64 11324170}
!14 = !{!13, !"cold"}
!15 = !{i64 11324170}
!16 = !{!15, !"cold"}
!17 = !{!14, !16}
!18 = !{i64 11324170}
!19 = !{i64 -9223372036843348691, i64 -9223372036845114628, i64 -9223372036846682590}
!20 = !{!19, !"hot"}
!21 = !{i64 -9223372036843348691, i64 -9223372036846682590, i64 -9223372036845114628, i64 -9223372036845645201, i64 9415691, i64 -9223372036845122547, i64 11735958}
!22 = !{!21, !"hot"}
!23 = !{i64 -9223372036843348691, i64 8782171, i64 -9223372036846682590, i64 -9223372036845114628}
!24 = !{!23, !"cold"}
!25 = !{!20, !22, !24}
!26 = !{i64 -9223372036843348691}
!27 = !{i64 -9223372036843245744, i64 8219922, i64 8291193, i64 8512925, i64 -9223372036846682590, i64 -9223372036844789949, i64 10247186, i64 -9223372036844417756}
!28 = !{!27, !"hot"}
!29 = !{!28}
!30 = !{i64 -9223372036843245744}
