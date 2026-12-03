; @origin: llvm/test/Bitcode/thinlto-summary-globalvar.ll (llvmorg-23.1.5)
; @opt: -module-summary
; @opt: -passes=gvn -module-summary
; RUN: opt -module-summary %s -o - | llvm-bcanalyzer -dump | FileCheck %s
; Check with new pass manager (by enabling a random pass in the new pipeline).
; RUN: opt -passes=gvn -module-summary %s -o - | llvm-bcanalyzer -dump | FileCheck %s

; CHECK: <GLOBALVAL_SUMMARY_BLOCK

@a = global i32 0
