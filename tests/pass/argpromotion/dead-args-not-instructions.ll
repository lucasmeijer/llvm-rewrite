; ArgumentPromotion drops @f's parameter %p, which is only passed on in a recursive call; the dead call arguments
; (`ptr null` and the alloca %o) go to RecursivelyDeleteTriviallyDeadInstructionsPermissive, which must skip the
; ones that are not instructions. Reduced from FunctionSpecialization/bug55000-read-uninitialized-value.ll under
; lto<O2>, where the constant's row number was read as an instruction's and the unrelated alloca %v was erased.
; @opt: -passes=argpromotion
; @opt: -passes='lto<O2>'
declare void @g(ptr)
declare i1 @c()

define void @h(i1 %b) {
  %o = alloca i64, align 8
  call fastcc void @f(ptr null, i1 %b)
  call fastcc void @f(ptr %o, i1 %b)
  ret void
}

define internal fastcc void @f(ptr readnone %p, i1 %b) {
entry:
  %v = alloca i64, align 8
  %cmp = call i1 @c()
  br i1 %cmp, label %rec, label %exit

rec:
  call fastcc void @f(ptr %p, i1 %b)
  unreachable

exit:
  call void @g(ptr %v)
  ret void
}
