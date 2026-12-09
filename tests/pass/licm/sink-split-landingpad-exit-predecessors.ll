; @opt: -passes='loop-mssa(licm)'
; LICM sinks %x into a landing-pad exit block whose phi is not trivially replaceable: splitPredecessorsOfLoopExit
; calls SplitBlockPredecessors with a DomTreeUpdater on a landing pad, i.e. SplitLandingPadPredecessors (jai
; failed loudly). Seen on llvm-test-suite 7zip under lto<O2> (scripts/fuzz/testsuite.py).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare void @f()
declare void @use(i32)
declare i32 @__gxx_personality_v0(...)

define void @g(i32 %n) personality ptr @__gxx_personality_v0 {
entry:
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %i.next, %cont2 ]
  %x = mul i32 %i, 7
  invoke void @f()
          to label %cont1 unwind label %lpad

cont1:
  invoke void @f()
          to label %cont2 unwind label %lpad

cont2:
  %i.next = add i32 %i, 1
  %c = icmp slt i32 %i.next, %n
  br i1 %c, label %loop, label %exit

exit:
  ret void

lpad:
  %p = phi i32 [ %x, %loop ], [ %i, %cont1 ]
  %lp = landingpad { ptr, i32 }
          cleanup
  call void @use(i32 %p)
  resume { ptr, i32 } %lp
}
