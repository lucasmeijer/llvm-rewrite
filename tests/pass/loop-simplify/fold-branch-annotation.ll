; LoopSimplify hoists the invariant instructions of an exiting block with a single predecessor and folds its
; branch into the predecessor's (foldBranchToCommonDest). The builder's inserter copies the !annotation of the
; exiting block's branch onto every instruction it creates: the `.not` of an inverted condition and `or.cond`.
; @opt: -passes=loop-simplify

declare void @g()

define void @and_cond(i32 %a, i32 %b, i32 %n) {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %inc, %latch ]
  %c1 = icmp slt i32 %i, %n
  br i1 %c1, label %exiting, label %exit
exiting:
  %c2 = icmp ne i32 %i, %a
  br i1 %c2, label %latch, label %exit, !annotation !0
latch:
  call void @g()
  %inc = add i32 %i, 1
  br label %loop
exit:
  ret void
}

define void @inverted(i32 %a, i32 %n, i1 %flag) {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %inc, %latch ]
  %x = xor i1 %flag, true
  %c1 = and i1 %x, true
  %cc = freeze i1 %flag
  br i1 %cc, label %exit, label %exiting
exiting:
  %c2 = icmp ne i32 %i, %a
  br i1 %c2, label %latch, label %exit, !annotation !1
latch:
  call void @g()
  %inc = add i32 %i, 1
  br label %loop
exit:
  ret void
}

!0 = !{!"auto-init"}
!1 = !{!"a", !"b"}
