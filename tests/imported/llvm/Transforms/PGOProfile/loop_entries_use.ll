; @origin: llvm/test/Transforms/PGOProfile/loop_entries_use.ll (split-file part main.ll) (llvmorg-23.1.5)
; @opt: -passes=pgo-instr-use -pgo-test-profile-file=tests/imported/llvm/Transforms/PGOProfile/Inputs/loop_entries_use.default.profdata
; @opt: -passes=pgo-instr-use -pgo-test-profile-file=tests/imported/llvm/Transforms/PGOProfile/Inputs/loop_entries_use.loop_entries.profdata
; @opt: -passes=pgo-instr-use -pgo-test-profile-file=tests/imported/llvm/Transforms/PGOProfile/Inputs/loop_entries_use.function_entry.profdata

define i32 @test_simple_for_with_bypass(i32 %n) {
; CHECK: define i32 @test_simple_for_with_bypass(i32 %n)
; CHECK-SAME: !prof ![[ENTRY_COUNT:[0-9]*]]
entry:
; CHECK: entry:
  %mask = and i32 %n, 65535
  %skip = icmp eq i32 %mask, 0
  br i1 %skip, label %end, label %for.entry
; CHECK: br i1 %skip, label %end, label %for.entry
; CHECK-SAME: !prof ![[BW_FOR_BYPASS:[0-9]+]]

for.entry:
; CHECK: for.entry:
  br label %for.cond

for.cond:
; CHECK: for.cond:
  %i = phi i32 [ 0, %for.entry ], [ %inc1, %for.inc ]
  %sum = phi i32 [ 1, %for.entry ], [ %inc, %for.inc ]
  %cmp = icmp slt i32 %i, %n
  br i1 %cmp, label %for.body, label %for.end, !prof !1
; CHECK: br i1 %cmp, label %for.body, label %for.end
; CHECK-SAME: !prof ![[BW_FOR_COND:[0-9]+]]

for.body:
; CHECK: for.body:
  %inc = add nsw i32 %sum, 1
  br label %for.inc

for.inc:
; CHECK: for.inc:
  %inc1 = add nsw i32 %i, 1
  br label %for.cond

for.end:
; CHECK: for.end:
  br label %end

end:
; CHECK: end:
  %final_sum = phi i32 [ %sum, %for.end ], [ 0, %entry ]
  ret i32 %final_sum
}

!1 = !{!"branch_weights", i32 100000, i32 80}

; CHECK: ![[ENTRY_COUNT]] = !{!"function_entry_count", i64 12}
; CHECK: ![[BW_FOR_BYPASS]] = !{!"branch_weights", i32 4, i32 8}
; CHECK: ![[BW_FOR_COND]] = !{!"branch_weights", i32 123456, i32 8}

