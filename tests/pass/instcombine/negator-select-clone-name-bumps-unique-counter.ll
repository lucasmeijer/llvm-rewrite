; The Negator negates `select %3, %2, -%2` by cloning it, naming the clone ".neg" while it is unlinked, and
; Builder.Insert(NewSelect): insertInto enters ".neg" in the function's symbol table, where it collides with the
; %.neg made for the first block and is uniqued (LastUnique 0 -> 1), and InsertHelper's setName("") then drops it.
; So the later icmp named after %.not207 becomes %.not2072, not %.not2071. Found by scripts/fuzz (gen lto3,
; lto-pre-link<O2>; bisected, llvm-reduce'd).
; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i64 @func_0(i64 %0, i32 %1, i32 %2, i1 %3) {
  switch i32 %1, label %safe_udiv_32.exit [
    i32 3, label %5
  ]

5:                                                ; preds = %4
  %6 = select i1 %3, i64 0, i64 1
  %7 = sub i64 0, %6
  ret i64 %7

safe_udiv_32.exit:                                ; preds = %4
  %8 = sub i32 0, %2
  %9 = select i1 %3, i32 %2, i32 %8
  %10 = sub i32 0, %9
  store i32 %10, ptr null, align 4
  %11 = select i1 %3, i64 0, i64 %0
  %.not207 = icmp eq i64 %11, 0
  br i1 %.not207, label %13, label %12

12:                                               ; preds = %safe_udiv_32.exit
  ret i64 0

13:                                               ; preds = %safe_udiv_32.exit
  ret i64 0
}
