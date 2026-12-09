; InstCombine inverts `br (not %c)` by swapping the successors and, if BranchProbabilityInfo is cached, calls
; BPI->swapSuccEdgesProbabilities: the cached result stays valid (CFGAnalyses are preserved), so print<branch-prob>
; and later passes (JumpThreading's profile updates) see the swapped probabilities, not a recomputed BPI.
; @analysis: -passes='function(require<branch-prob>,instcombine,print<branch-prob>)' -disable-output
; @opt: -passes='function(require<branch-prob>,instcombine,jump-threading)'
define i32 @f(i32 %x, ptr %p) !prof !0 {
entry:
  %c = icmp eq i32 %x, 0
  %n = xor i1 %c, true
  br i1 %n, label %a, label %b, !prof !1

a:
  store i32 1, ptr %p
  br label %m

b:
  store i32 2, ptr %p
  br label %m

m:
  %r = phi i32 [ 1, %a ], [ 2, %b ]
  ret i32 %r
}

!0 = !{!"function_entry_count", i64 1000}
!1 = !{!"branch_weights", i32 900, i32 100}
