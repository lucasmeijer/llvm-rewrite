; @origin: llvm/test/Transforms/PGOProfile/profcheck-select.ll (split-file part verify.ll) (llvmorg-23.1.5)
; @opt: -passes=prof-verify
declare void @foo(i32 %a);
define void @bar(i1 %c) !prof !0 {
  %v = select i1 %c, i32 1, i32 2, !prof !1
  call void @foo(i32 %v)
  ret void
}
!0 = !{!"function_entry_count", i64 1000}
!1 = !{!"branch_weights", i32 1, i32 7}
; CHECK-NOT: Profile verification failed for function 'bar': select annotation missing

