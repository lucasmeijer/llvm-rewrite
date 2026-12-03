; A random call graph with memprof contexts and tail calls whose frames are missing from the contexts (the
;; tail call search synthesizes nodes for them): impl/jai/tools/memprof_ccd_fuzz.py --tail-frames 159.
; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new
; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new -memprof-tail-call-search-depth=1
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @f0() {
  tail call void @f5(), !callsite !0
  ret void
}

define void @f1() {
  tail call void @f0(), !callsite !3
  tail call void @f3(), !callsite !2
  tail call void @f3(), !callsite !1
  ret void
}

define void @f2() {
  tail call void @f2(), !callsite !4
  %a1 = call ptr @_Znam(i64 10), !memprof !19, !callsite !20
  ret void
}

define void @f3() {
  tail call void @f0(), !callsite !6
  call void @f2(), !callsite !5
  ret void
}

define void @f4() {
  tail call void @f5(), !callsite !7
  ret void
}

define void @f5() {
  tail call void @f5(), !callsite !8
  %a1 = call ptr @_Znam(i64 10), !memprof !32, !callsite !33
  ret void
}

declare ptr @_Znam(i64)

!0 = !{i64 8045704, i64 8362464}
!1 = !{i64 -9223372036846270802}
!2 = !{i64 -9223372036846104503}
!3 = !{i64 -9223372036845993637, i64 -9223372036845740229, i64 9360258}
!4 = !{i64 9637423, i64 9748289}
!5 = !{i64 9764127, i64 9811641, i64 10033373}
!6 = !{i64 10350133}
!7 = !{i64 -9223372036844275214, i64 10508513}
!8 = !{i64 -9223372036844013887}
!9 = !{i64 10809435, i64 -9223372036843934697, i64 9637423, i64 9748289}
!10 = !{!9, !"hot"}
!11 = !{i64 10809435, i64 -9223372036843934697, i64 9764127, i64 9811641, i64 10033373}
!12 = !{!11, !"cold"}
!13 = !{i64 10809435, i64 -9223372036843934697}
!14 = !{!13, !"cold"}
!15 = !{i64 10809435, i64 -9223372036843934697, i64 9637423, i64 9748289, i64 9637423, i64 9748289, i64 11292494}
!16 = !{!15, !"cold"}
!17 = !{i64 10809435, i64 -9223372036843934697, i64 9764127, i64 9811641, i64 10033373}
!18 = !{!17, !"cold"}
!19 = !{!10, !12, !14, !16, !18}
!20 = !{i64 10809435, i64 -9223372036843934697}
!21 = !{i64 11173709, i64 10350133}
!22 = !{i64 1057565326259, i64 381}
!23 = !{!21, !"hot", !22}
!24 = !{i64 11173709}
!25 = !{!24, !"notcold"}
!26 = !{i64 11173709}
!27 = !{!26, !"notcold"}
!28 = !{i64 11173709}
!29 = !{!28, !"cold"}
!30 = !{i64 11173709, i64 -9223372036846104503}
!31 = !{!30, !"cold"}
!32 = !{!23, !25, !27, !29, !31}
!33 = !{i64 11173709}
