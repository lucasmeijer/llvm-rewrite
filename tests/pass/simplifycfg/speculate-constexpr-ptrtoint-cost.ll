; SimplifyCFG's speculation cost (after InstCombine canonicalizes the GEPs) of a constant-expression ptrtoint phi operand: TTI::getInstructionCost passes
; I = dyn_cast<Instruction>(U) (null) to getCastContextHint / getCastInstrCost (found by a per-function
; debugify,lto<O2> sweep, where llvm-extract makes @G external so the ptrtoint is not folded).
; @opt: -passes=instcombine,simplifycfg
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
@G = external global [8 x i64]
define i64 @f(i1 %c) {
entry:
  br i1 %c, label %then, label %end
then:
  br label %end
end:
  %p = phi i64 [ ptrtoint (ptr getelementptr inbounds (i8, ptr @G, i64 24) to i64), %then ], [ ptrtoint (ptr getelementptr inbounds (i8, ptr @G, i64 32) to i64), %entry ]
  ret i64 %p
}
