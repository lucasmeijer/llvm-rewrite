; ArgumentPromotion creates the new function with F's name and inserts it into the module, where the name collides
; with F's and is uniqued (ValueSymbolTable::makeUniqueName increments LastUnique) before takeName gives it the plain
; name. So the module's next collision, the second switch table of @use, is named switch.table.use.2, not .1.
; Found by scripts/fuzz (gen c, -O3; llvm-reduce'd), where the switch tables came from SimplifyCFG after inlining.
; @opt: -passes='cgscc(argpromotion),function(simplifycfg<switch-to-lookup>)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define internal i32 @callee(ptr %p) {
  %v = load i32, ptr %p, align 4
  ret i32 %v
}

define i32 @caller(ptr %q) {
  %r = call i32 @callee(ptr %q)
  ret i32 %r
}

define i32 @use(i32 %a, i32 %b) {
entry:
  switch i32 %a, label %d1 [
    i32 0, label %c0
    i32 1, label %c1
    i32 2, label %c2
    i32 3, label %c3
  ]
c0:
  br label %m1
c1:
  br label %m1
c2:
  br label %m1
c3:
  br label %m1
d1:
  br label %m1
m1:
  %x = phi i32 [ 7, %c0 ], [ 11, %c1 ], [ 19, %c2 ], [ 23, %c3 ], [ 0, %d1 ]
  switch i32 %b, label %d2 [
    i32 0, label %e0
    i32 1, label %e1
    i32 2, label %e2
    i32 3, label %e3
  ]
e0:
  br label %m2
e1:
  br label %m2
e2:
  br label %m2
e3:
  br label %m2
d2:
  br label %m2
m2:
  %y = phi i32 [ 5, %e0 ], [ 13, %e1 ], [ 29, %e2 ], [ 31, %e3 ], [ 0, %d2 ]
  %s = add i32 %x, %y
  ret i32 %s
}
