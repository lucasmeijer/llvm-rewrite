; -hotcoldsplit-cold-probability-denom=-1: the int option converts to BranchProbability's uint32_t denominator
; (0xFFFFFFFF), which crashed a bounds check in the port.
; @opt: -passes=hotcoldsplit -hotcoldsplit-cold-probability-denom=-1
; @opt: -passes=hotcoldsplit -hotcoldsplit-max-params=-1 -hotcoldsplit-threshold=-1
target triple = "x86_64-unknown-linux-gnu"
declare void @sink(i32) cold
declare void @use(i32)
define void @f(i32 %x, i32 %y) {
entry:
  %c = icmp eq i32 %x, 0
  br i1 %c, label %cold, label %exit
cold:
  %a = add i32 %x, %y
  %b = mul i32 %a, %y
  call void @use(i32 %a)
  call void @use(i32 %b)
  call void @sink(i32 %b)
  br label %exit
exit:
  ret void
}
