; LSR rewrites an IV use that is a phi operand in an exception landing pad outside the loop: the edges from the
; invokes are critical, and a landing pad's predecessors are split with SplitLandingPadPredecessors (a DomTreeUpdater
; on the tree, LoopInfo) instead of SplitCriticalEdge, so the rewritten value can be placed on the new edge block.
; @opt: -passes=loop-reduce -mtriple=x86_64-unknown-linux-gnu

declare void @g(ptr)
declare void @h(i64)
declare i32 @__gxx_personality_v0(...)

define void @f(ptr %p, i64 %n) personality ptr @__gxx_personality_v0 {
entry:
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %cont2 ]
  %m = mul i64 %i, 12
  %a = getelementptr i8, ptr %p, i64 %m
  invoke void @g(ptr %a) to label %cont1 unwind label %lpad
cont1:
  %i3 = shl i64 %i, 3
  invoke void @g(ptr %a) to label %cont2 unwind label %lpad
cont2:
  %i.next = add nuw nsw i64 %i, 1
  %c = icmp slt i64 %i.next, %n
  br i1 %c, label %loop, label %exit
lpad:
  %x = phi i64 [ %m, %loop ], [ %i3, %cont1 ]
  %lp = landingpad { ptr, i32 } cleanup
  call void @h(i64 %x)
  resume { ptr, i32 } %lp
exit:
  ret void
}
