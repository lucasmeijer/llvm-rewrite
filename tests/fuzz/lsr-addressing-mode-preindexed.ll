; LoopStrengthReduce with -lsr-preferred-addressing-mode=preindexed / postindexed / all on x86 (no indexed loads or
; stores: only the formula generation, loop-invariant fixups, existing-phi register costs and the solver's
; required registers change). IR from llvm/test/Transforms/LoopStrengthReduce/X86/lifetime-use.ll (llvmorg-23.1.5),
; RUN/CHECK lines dropped.
; @opt: -passes=loop-reduce -mtriple=x86_64-unknown-linux-gnu -lsr-preferred-addressing-mode=preindexed
; @opt: -passes=loop-reduce -mtriple=x86_64-unknown-linux-gnu -lsr-preferred-addressing-mode=postindexed
; @opt: -passes=loop-reduce -mtriple=x86_64-unknown-linux-gnu -lsr-preferred-addressing-mode=all

define void @test(ptr %p, i64 %idx) {
;
entry:
  %alloca = alloca [4 x [4 x i32]], align 16
  call void @llvm.lifetime.start.p0(ptr %alloca)
  br label %loop

loop:
  %indvars.iv = phi i64 [ 0, %entry ], [ %indvars.iv.next, %loop ]
  %gep1 = getelementptr [4 x [12 x [4 x [4 x i32]]]], ptr %p, i64 0, i64 0, i64 0, i64 %indvars.iv, i64 0
  %0 = load i32, ptr %gep1, align 4
  %gep2 = getelementptr [6 x [4 x [4 x i32]]], ptr %p, i64 0, i64 0, i64 0, i64 %indvars.iv
  %1 = load i32, ptr %gep2, align 4
  %gep3 = getelementptr [4 x [4 x i32]], ptr %alloca, i64 0, i64 3, i64 %indvars.iv
  %2 = load i32, ptr %gep3, align 4
  %gep4 = getelementptr [6 x [4 x [4 x i32]]], ptr %p, i64 0, i64 %idx, i64 3, i64 %indvars.iv
  %3 = load i32, ptr %gep4, align 4
  %indvars.iv.next = add i64 %indvars.iv, 1
  %exitcond.not = icmp eq i64 %indvars.iv, 1
  br i1 %exitcond.not, label %exit, label %loop

exit:
  call void @llvm.lifetime.end.p0(ptr %alloca)
  ret void
}
