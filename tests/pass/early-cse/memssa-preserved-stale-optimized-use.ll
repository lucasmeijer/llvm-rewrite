; @opt: -passes='function(early-cse<memssa>,loop-mssa(licm<no-allowspeculation>))'
; early-cse<memssa> preserves MemorySSA (the AAManager survives: BasicAA's AssumptionCache and TLI are never
; invalidated). EarlyCSE optimized the loop load's MemoryUse to the loop phi while the store went through an
; unknown loaded pointer, then forwarded that pointer to %m1; LICM reuses the cached (stale) clobber and does not
; hoist the load (jai rebuilt MemorySSA and hoisted it). From llvm-test-suite espresso/pair.c at -O1.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare noalias ptr @malloc(i64)

define ptr @f(ptr %a, ptr %b) {
entry:
  %m1 = call ptr @malloc(i64 0)
  %m2 = call noalias ptr @malloc(i64 0)
  %p = getelementptr i8, ptr %m2, i64 8
  store ptr %m1, ptr %p, align 8
  %v = load i32, ptr %a, align 8
  store i32 %v, ptr %b, align 8
  br label %loop

loop:
  %x = load i32, ptr %a, align 8
  %c = icmp sgt i32 %x, 0
  br i1 %c, label %body, label %exit

body:
  %q = getelementptr i8, ptr %m2, i64 8
  %r = load ptr, ptr %q, align 8
  store i32 0, ptr %r, align 4
  br label %loop

exit:
  ret ptr %m2
}
