; @opt: -passes=memprof-context-disambiguation -supports-hot-cold-new -memprof-import-summary=tests/pass/memprof-import-summary/textual-summary-file.ll
; @analysis: -passes=memprof-context-disambiguation -supports-hot-cold-new -memprof-import-summary=tests/pass/memprof-import-summary/textual-summary-file.ll
; @analysis: -passes=memprof-context-disambiguation -memprof-import-summary=tests/pass/memprof-import-summary/missing.bc
; -memprof-import-summary is read with getModuleSummaryIndex (bitcode only): a file that cannot be read or parsed is
; reported and the pass runs without an import summary, i.e. the regular LTO cloning on the IR's !memprof metadata.
define ptr @alloc() {
  %p = call ptr @_Znam(i64 10), !memprof !0, !callsite !5
  ret ptr %p
}

define ptr @a() {
  %p = call ptr @alloc(), !callsite !6
  ret ptr %p
}

define ptr @b() {
  %p = call ptr @alloc(), !callsite !7
  ret ptr %p
}

declare ptr @_Znam(i64)

!0 = !{!1, !3}
!1 = !{!2, !"notcold"}
!2 = !{i64 1, i64 2}
!3 = !{!4, !"cold"}
!4 = !{i64 1, i64 3}
!5 = !{i64 1}
!6 = !{i64 2}
!7 = !{i64 3}
