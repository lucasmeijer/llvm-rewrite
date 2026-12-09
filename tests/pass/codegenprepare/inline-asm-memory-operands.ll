; CodeGenPrepare's optimizeInlineAsmInst sinks the address computation of indirect memory operands ("*m", "=*m",
; "*rm" chooses C_Memory over a register class) into the asm's block, and FindAllMemoryUses accepts an inline asm user
; only when IsOperandAMemoryOperand says the address is an indirect memory operand (TargetLowering::ParseConstraints +
; ComputeConstraintToUse). Reached by gcc-torture programs of llvm-test-suite in llc -O2.
; @opt: -passes='require<profile-summary>,function(codegenprepare)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { [8 x i32], i64 }

define void @sink_into_m(ptr %s, i64 %i, i1 %c) {
entry:
  %idx = add i64 %i, 2
  %q = getelementptr inbounds [8 x i32], ptr %s, i64 0, i64 %idx
  br i1 %c, label %then, label %end
then:
  call void asm sideeffect "incl $0", "=*m,*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %q, ptr elementtype(i32) %q)
  br label %end
end:
  ret void
}

define i64 @input_m(ptr %s, i1 %c) {
entry:
  %q = getelementptr inbounds i8, ptr %s, i64 32
  br i1 %c, label %then, label %end
then:
  %r = call i64 asm sideeffect "movq $1, $0", "=r,*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i64) %q)
  br label %end
end:
  %p = phi i64 [ %r, %then ], [ 0, %entry ]
  ret i64 %p
}

define i32 @input_rm(ptr %s, i64 %i, i1 %c, i32 %x) {
entry:
  %q = getelementptr inbounds [8 x i32], ptr %s, i64 0, i64 %i
  %q4 = getelementptr inbounds i8, ptr %q, i64 4
  br i1 %c, label %then, label %end
then:
  %r = call i32 asm "addl $1, $0", "=r,*rm,0,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %q4, i32 %x)
  br label %end
end:
  %p = phi i32 [ %r, %then ], [ 0, %entry ]
  ret i32 %p
}

; the address is also loaded in another block: folding it into the load's addressing mode is profitable only
; if every use is a memory use, and the asm's indirect "*m" operand counts as one; the "r" operand does not
define i32 @memory_use_asm(ptr %s, i64 %i, i1 %c) {
entry:
  %a = add i64 %i, 1
  %q = getelementptr inbounds [8 x i32], ptr %s, i64 0, i64 %a
  %q8 = getelementptr inbounds i8, ptr %q, i64 8
  br i1 %c, label %then, label %else
then:
  %v = load i32, ptr %q8, align 4
  call void asm sideeffect "notl $0", "=*m,*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %q8, ptr elementtype(i32) %q8)
  br label %end
else:
  %w = load i32, ptr %q8, align 4
  br label %end
end:
  %p = phi i32 [ %v, %then ], [ %w, %else ]
  ret i32 %p
}

define i32 @memory_use_asm_reg(ptr %s, i64 %i, i1 %c) {
entry:
  %a = add i64 %i, 1
  %q = getelementptr inbounds [8 x i32], ptr %s, i64 0, i64 %a
  %q8 = getelementptr inbounds i8, ptr %q, i64 8
  br i1 %c, label %then, label %else
then:
  %v = load i32, ptr %q8, align 4
  call void asm sideeffect "", "r,~{dirflag},~{fpsr},~{flags}"(ptr %q8)
  br label %end
else:
  %w = load i32, ptr %q8, align 4
  br label %end
end:
  %p = phi i32 [ %v, %then ], [ %w, %else ]
  ret i32 %p
}

; tied operands of different types (an indirect i32 output tied to a pointer input): integer value types on both sides
define void @tied_indirect(ptr %x, ptr %s, i1 %c) {
entry:
  %q = getelementptr inbounds i8, ptr %s, i64 4
  br i1 %c, label %then, label %end
then:
  call void asm "", "=*imr,=*m,0,*m,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %x, ptr elementtype(i32) %q, ptr %x, ptr elementtype(i32) %q)
  br label %end
end:
  ret void
}

; a flag output ({@ccz}) and an explicit register next to a memory operand
define i8 @flag_output(ptr %s, i64 %i, i1 %c) {
entry:
  %q = getelementptr inbounds [8 x i32], ptr %s, i64 0, i64 %i
  br i1 %c, label %then, label %end
then:
  %f = call i8 asm "cmpl $$0, $1", "={@ccz},*m,{ax},~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %q, i32 7)
  br label %end
end:
  %p = phi i8 [ %f, %then ], [ 0, %entry ]
  ret i8 %p
}
