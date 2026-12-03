; ArgumentPromotion creates the new function with F's name and inserts it into the module before takeName: the
; insertion collides and uniques it (F.<++LastUnique>), so the module's LastUnique counter moves. A later collision
; (SimplifyCFG's switch table, here colliding with @switch.table.sw) takes the next number.
; (Found by sweep `default<O3>` / `lto<O2>` on tests/perf/compile/sqlite3.ll.)
; @opt: -passes='cgscc(argpromotion),function(simplifycfg<switch-to-lookup>)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@switch.table.sw = global i32 0

define internal i32 @callee(ptr %p) {
  %v = load i32, ptr %p, align 4
  ret i32 %v
}

define i32 @caller(ptr %p) {
  %r = call i32 @callee(ptr %p)
  ret i32 %r
}

define i32 @sw(i32 %x) {
entry:
  switch i32 %x, label %def [
    i32 0, label %a
    i32 1, label %b
    i32 2, label %c
    i32 3, label %d
  ]
a:
  br label %exit
b:
  br label %exit
c:
  br label %exit
d:
  br label %exit
def:
  br label %exit
exit:
  %r = phi i32 [ 17, %a ], [ 5, %b ], [ 99, %c ], [ 42, %d ], [ 0, %def ]
  ret i32 %r
}
