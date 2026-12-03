; LoopUnroll's simplifyLoopAfterUnroll uses SimplifyQuery{DL, nullptr, DT, AC}: without a TargetLibraryInfo a call to
; a math library function with a constant argument is not constant-folded, so the stores keep the calls' results.
; (Found by `sweep --passes 'thinlto<O2>' --with-test-flags` on LoopVectorize/X86/amdlibm-calls.ll.)
; @opt: -passes=loop-unroll
; @opt: -passes=loop-unroll-full
define void @f(ptr %p) {
entry:
  br label %loop

loop:
  %i = phi i64 [ 1, %entry ], [ %i.next, %loop ]
  %fi = sitofp i64 %i to double
  %c = call double @log(double %fi) #0
  %gep = getelementptr double, ptr %p, i64 %i
  store double %c, ptr %gep, align 8
  %i.next = add i64 %i, 1
  %cmp = icmp ult i64 %i.next, 5
  br i1 %cmp, label %loop, label %exit

exit:
  ret void
}

declare double @log(double) #0

attributes #0 = { nounwind memory(none) }
