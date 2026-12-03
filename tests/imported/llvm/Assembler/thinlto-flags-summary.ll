; @origin: llvm/test/Assembler/thinlto-flags-summary.ll (llvmorg-23.1.5)
; @analysis: -passes=verify
; Test that we can parse flag summaries.
; RUN: opt %s -o /dev/null

define void @main() {
entry:
    ret void
}

^0 = module: (path: "{{.*}}thinlto-flags-summary.ll", hash: (0, 0, 0, 0, 0))
^1 = flags: 8
