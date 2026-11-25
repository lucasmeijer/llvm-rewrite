; ArgumentPromotion moves the body into a new function; LLVM 23's blockaddress names only the block, so the
; constant follows the blocks to the new @run.
; @opt: -passes='cgscc(argpromotion)'
@ops = internal constant [2 x ptr] [ptr blockaddress(@run, %a), ptr blockaddress(@run, %b)]

define i32 @main() {
  %x = alloca i32
  store i32 7, ptr %x
  %r = call i32 @run(ptr %x, i64 0)
  ret i32 %r
}

define internal i32 @run(ptr %p, i64 %i) {
entry:
  %v = load i32, ptr %p
  %g = getelementptr [2 x ptr], ptr @ops, i64 0, i64 %i
  %t = load ptr, ptr %g
  indirectbr ptr %t, [label %a, label %b]
a:
  ret i32 %v
b:
  ret i32 0
}
