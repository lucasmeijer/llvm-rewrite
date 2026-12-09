; CodeGenPrepare's isFormingBranchFromSelectProfitable asks sinkSelectOperand whether a select operand is safe and
; expensive to speculate: isSafeToSpeculativelyExecute (no context) of a load checks isDereferenceableAndAlignedPointer.
; Reached by 70 llvm-test-suite programs in llc -O2 (jai used to fail loudly on any load here).
; @opt: -passes='require<profile-summary>,function(codegenprepare)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i32 @deref_arg(i32 %x, ptr align 4 dereferenceable(4) %p, i32 %b) {
  %c = icmp sgt i32 %x, 7
  %l = load i32, ptr %p, align 4
  %s = select i1 %c, i32 %l, i32 %b
  ret i32 %s
}

define i32 @unknown_ptr(i32 %x, ptr %p, i32 %b) {
  %c = icmp sgt i32 %x, 7
  %l = load i32, ptr %p, align 4
  %s = select i1 %c, i32 %b, i32 %l
  ret i32 %s
}

@g = global [4 x i32] zeroinitializer

define i32 @global(i32 %x, i32 %b) {
  %q = getelementptr inbounds i8, ptr @g, i64 8
  %c = icmp sgt i32 %x, 7
  %l = load i32, ptr %q, align 4
  %s = select i1 %c, i32 %l, i32 %b
  ret i32 %s
}

define <16 x i32> @wide_deref(i32 %x, ptr align 64 dereferenceable(64) %p, <16 x i32> %b) {
  %c = icmp sgt i32 %x, 7
  %l = load <16 x i32>, ptr %p, align 1
  %s = select i1 %c, <16 x i32> %l, <16 x i32> %b
  ret <16 x i32> %s
}

define <16 x i32> @wide_unknown(i32 %x, ptr %p, <16 x i32> %b) {
  %c = icmp sgt i32 %x, 7
  %l = load <16 x i32>, ptr %p, align 1
  %s = select i1 %c, <16 x i32> %l, <16 x i32> %b
  ret <16 x i32> %s
}
