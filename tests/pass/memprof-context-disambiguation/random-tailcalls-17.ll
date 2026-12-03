; A random call graph with memprof contexts and tail calls whose frames are missing from the contexts (the
;; tail call search synthesizes nodes for them): impl/jai/tools/memprof_ccd_fuzz.py --tail-frames 17.
; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new
; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new -memprof-tail-call-search-depth=1
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @f0() {
  call void @f3(), !callsite !2
  call void @f6(), !callsite !16
  tail call void @f6(), !callsite !0
  %a4 = call ptr @_Znam(i64 10), !memprof !30, !callsite !31
  call void @f5(), !callsite !1
  ret void
}

define void @f1() {
  tail call void @f0(), !callsite !4
  %a3 = call ptr @_Znam(i64 10), !memprof !44, !callsite !45
  tail call void @f1(), !callsite !3
  call void @f6(), !callsite !5
  ret void
}

define void @f2() {
  call void @f3(), !callsite !7
  tail call void @f0(), !callsite !6
  ret void
}

define void @f3() {
  tail call void @f0(), !callsite !8
  ret void
}

define void @f4() {
  tail call void @f1(), !callsite !9
  tail call void @f0(), !callsite !10
  ret void
}

define void @f5() {
  tail call void @f3(), !callsite !11
  call void @f4(), !callsite !17
  call void @f0(), !callsite !12
  ret void
}

define void @f6() {
  call void @f1(), !callsite !13
  %a3 = call ptr @_Znam(i64 10), !memprof !51, !callsite !52
  call void @f2(), !callsite !15
  call void @f1(), !callsite !14
  ret void
}

declare ptr @_Znam(i64)

!0 = !{i64 -9223372036846666752}
!1 = !{i64 -9223372036846326235, i64 8512925, i64 -9223372036846136179}
!2 = !{i64 -9223372036845874852}
!3 = !{i64 8932632, i64 9035579, i64 9399853}
!4 = !{i64 -9223372036845217575}
!5 = !{i64 9882912, i64 -9223372036844544460}
!6 = !{i64 10421404, i64 -9223372036843966373}
!7 = !{i64 11110357}
!8 = !{i64 11221223, i64 -9223372036843285339, i64 -9223372036843253663}
!9 = !{i64 11807229, i64 -9223372036842833956, i64 -9223372036842651819}
!10 = !{i64 -9223372036842350897, i64 12599129, i64 -9223372036842145003}
!11 = !{i64 13002998}
!12 = !{i64 13018836, i64 -9223372036841551078}
!13 = !{i64 13359353}
!14 = !{i64 -9223372036841139290}
!15 = !{i64 13668194}
!16 = !{i64 -9223372036846666752}
!17 = !{i64 13002998}
!18 = !{i64 14056225, i64 13018836, i64 -9223372036841551078}
!19 = !{!18, !"notcold"}
!20 = !{i64 14056225, i64 13668194, i64 -9223372036846666752, i64 14753097, i64 13002998, i64 -9223372036846326235, i64 8512925, i64 -9223372036846136179}
!21 = !{i64 816864210648, i64 8}
!22 = !{!20, !"cold", !21}
!23 = !{i64 14056225}
!24 = !{!23, !"notcold"}
!25 = !{i64 14056225, i64 13668194, i64 -9223372036839777222}
!26 = !{i64 269017288337, i64 344}
!27 = !{!25, !"hot", !26}
!28 = !{i64 14056225, i64 -9223372036845217575, i64 11807229, i64 -9223372036842833956, i64 -9223372036842651819, i64 15204480, i64 13002998, i64 -9223372036846326235, i64 8512925, i64 -9223372036846136179, i64 13018836, i64 -9223372036841551078}
!29 = !{!28, !"cold"}
!30 = !{!19, !22, !24, !27, !29}
!31 = !{i64 14056225}
!32 = !{i64 -9223372036840616636, i64 -9223372036841139290, i64 -9223372036845217575, i64 8932632, i64 9035579, i64 9399853}
!33 = !{!32, !"cold"}
!34 = !{i64 -9223372036840616636, i64 13002998}
!35 = !{i64 169619912581, i64 441}
!36 = !{!34, !"notcold", !35}
!37 = !{i64 -9223372036840616636, i64 8932632, i64 9035579, i64 9399853}
!38 = !{!37, !"notcold"}
!39 = !{i64 -9223372036840616636}
!40 = !{i64 831141625662, i64 250}
!41 = !{!39, !"hot", !40}
!42 = !{i64 -9223372036840616636, i64 -9223372036841139290}
!43 = !{!42, !"hot"}
!44 = !{!33, !36, !38, !41, !43}
!45 = !{i64 -9223372036840616636}
!46 = !{i64 14460094, i64 -9223372036846666752, i64 13018836, i64 -9223372036841551078, i64 -9223372036846326235, i64 8512925, i64 -9223372036846136179, i64 11221223, i64 -9223372036843285339, i64 -9223372036843253663}
!47 = !{!46, !"notcold"}
!48 = !{i64 14460094, i64 -9223372036846666752, i64 -9223372036842350897, i64 12599129, i64 -9223372036842145003, i64 13002998}
!49 = !{i64 155350399362, i64 954}
!50 = !{!48, !"notcold", !49}
!51 = !{!47, !50}
!52 = !{i64 14460094}
