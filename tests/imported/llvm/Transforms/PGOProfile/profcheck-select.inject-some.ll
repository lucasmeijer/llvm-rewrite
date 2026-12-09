; @origin: llvm/test/Transforms/PGOProfile/profcheck-select.ll (split-file part inject-some.ll) (llvmorg-23.1.5)
; @opt: -passes=prof-inject -profcheck-default-select-true-weight=1 -profcheck-default-select-false-weight=6
declare void @foo(i32 %a);
define void @bar(i1 %c) {
  %e = select i1 %c, i32 1, i32 2, !prof !0
  %c2 = icmp eq i32 %e, 2
  %v = select i1 %c2, i32 5, i32 10
  call void @foo(i32 %v)
  ret void
}
!0 = !{!"branch_weights", i32 2, i32 3}
; CHECK-LABEL: @bar
; CHECK: %v = select i1 %c2, i32 5, i32 10, !prof !2
; CHECK: !0 = !{!"function_entry_count", i64 1000}
; CHECK: !1 = !{!"branch_weights", i32 2, i32 3}
; CHECK: !2 = !{!"branch_weights", i32 1, i32 6}

