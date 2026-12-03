; @opt: -passes=function-import -summary-file=tests/pass/function-import/textual-summary-file.ll
; @analysis: -passes=function-import -summary-file=tests/pass/function-import/textual-summary-file.ll
; @analysis: -passes=function-import -summary-file tests/pass/function-import/no-such-summary.bc -import-instr-limit=5
; opt's function-import reads -summary-file as bitcode only (getModuleSummaryIndexForFile): a textual summary (this
; file) or a missing file is reported ("Error loading file ...") and the module is left unchanged.
define i32 @main() {
  %r = call i32 @foo()
  ret i32 %r
}

declare i32 @foo()

^0 = module: (path: "textual-summary-file.ll", hash: (0, 0, 0, 0, 0))
^1 = gv: (name: "foo")
