; @error: -passes=function-import
; function-import without -summary-file: report_fatal_error("error: -function-import requires -summary-file\n").
define void @f() {
  ret void
}
