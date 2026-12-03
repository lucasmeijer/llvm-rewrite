; SpeculativelyExecuteBB costs a phi's incoming constant expressions with TTI::getInstructionCost
; (computeSpeculationCost), where the constant is an Operator, not an Instruction: no access type for a GEP, no
; cast context. Found by scripts/fuzz (gen c, -O1: an out-of-bounds read when the constant was costed as an
; instruction; this file passed before the fix only by chance).
; @opt: -passes=simplifycfg
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@g = global [4 x i64] zeroinitializer

define ptr @gep(i1 %c, ptr %p) {
entry:
  br i1 %c, label %then, label %end
then:
  br label %end
end:
  %r = phi ptr [ getelementptr inbounds (i8, ptr @g, i64 16), %then ], [ %p, %entry ]
  ret ptr %r
}

define i64 @cast(i1 %c, i64 %x) {
entry:
  br i1 %c, label %then, label %end
then:
  br label %end
end:
  %r = phi i64 [ ptrtoint (ptr @g to i64), %then ], [ %x, %entry ]
  ret i64 %r
}

define i64 @add(i1 %c, i64 %x) {
entry:
  br i1 %c, label %then, label %end
then:
  br label %end
end:
  %r = phi i64 [ add (i64 ptrtoint (ptr @g to i64), i64 8), %then ], [ %x, %entry ]
  ret i64 %r
}
