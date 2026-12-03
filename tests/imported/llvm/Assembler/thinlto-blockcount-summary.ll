; @origin: llvm/test/Assembler/thinlto-blockcount-summary.ll (llvmorg-23.1.5)
; @analysis: -passes=verify
; Test that we can parse blockcount summaries.
; RUN: opt %s -o /dev/null

define void @main() {
entry:
    ret void
}

^0 = module: (path: "{{.*}}thinlto-bad-summary5.ll", hash: (0, 0, 0, 0, 0))
^1 = blockcount: 1234
