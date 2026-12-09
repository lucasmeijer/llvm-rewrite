; @origin: llvm/test/Transforms/PGOProfile/memprof-call-site-at-alloc-site.ll (split-file part memprof-call-site-at-alloc-site.ll) (llvmorg-23.1.5)
; @opt: '-passes=memprof-use<profile-filename=tests/imported/llvm/Transforms/PGOProfile/Inputs/memprof-call-site-at-alloc-site.memprof-call-site-at-alloc-site.profdata>' -memprof-print-match-info
; CHECK: MemProf callsite match for inline call stack 774294594974568741

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-grtev4-linux-gnu"

declare void @_ZN9SomethingC1Ev()

define void @_Z3foov() {
  %1 = call ptr @_Znam(), !dbg !3
  call void @_ZN9SomethingC1Ev(), !dbg !3
  ret void
}

declare ptr @_Znam()

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2}

!0 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus_14, file: !1)
!1 = !DIFile(filename: "something.cc", directory: "/")
!2 = !{i32 2, !"Debug Info Version", i32 3}
!3 = !DILocation(line: 106, column: 12, scope: !4)
!4 = distinct !DISubprogram(name: "Init", linkageName: "_Z3foov", scope: !5, file: !1, line: 100, type: !7, scopeLine: 100, spFlags: DISPFlagDefinition, unit: !0)
!5 = distinct !DICompositeType(tag: DW_TAG_class_type, name: "Something", file: !1)
!6 = !{}
!7 = distinct !DISubroutineType(types: !6)
