; ArgumentPromotion splices the body into the new function: BasicBlock::setParent gives each moved block the new
; function's NextBlockNum++, so the blocks are numbered in layout order (here J2 before J1, though the branches name
; J1 first). PromoteMemToReg sorts its phi blocks by number, which decides the x.0 / x.1 phi names.
; @opt: -passes='cgscc(argpromotion),function(mem2reg)'
define internal i32 @callee(ptr %p, i1 %c, i1 %d) {
entry:
  %x = alloca i32, align 4
  %v = load i32, ptr %p, align 4
  store i32 %v, ptr %x, align 4
  br i1 %c, label %B, label %A

A:
  store i32 1, ptr %x, align 4
  br i1 %d, label %J1, label %J2

B:
  store i32 2, ptr %x, align 4
  br i1 %d, label %J2, label %J1

J2:
  %a2 = load i32, ptr %x, align 4
  %b2 = add i32 %a2, 7
  store i32 %b2, ptr %x, align 4
  br label %exit

J1:
  %a1 = load i32, ptr %x, align 4
  %b1 = mul i32 %a1, 3
  store i32 %b1, ptr %x, align 4
  br label %exit

exit:
  %r = load i32, ptr %x, align 4
  ret i32 %r
}

define i32 @caller(ptr %p, i1 %c, i1 %d) {
  %r = call i32 @callee(ptr %p, i1 %c, i1 %d)
  ret i32 %r
}
