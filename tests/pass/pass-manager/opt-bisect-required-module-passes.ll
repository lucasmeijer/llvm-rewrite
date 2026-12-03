; drop-type-tests and name-anon-globals are RequiredPassInfoMixin: -opt-bisect-limit doesn't count or skip them, so
; instsimplify is pass (1) and runs. (thinlto<O2> runs drop-type-tests; counting it shifted every bisect number.)
; @opt: -passes=drop-type-tests,name-anon-globals,function(instsimplify) -opt-bisect-limit=1
@0 = global i32 0

define i32 @f(i32 %x, ptr %p) {
  %t = call i1 @llvm.type.test(ptr %p, metadata !"T")
  call void @llvm.assume(i1 %t)
  %a = add i32 %x, 0
  %v = load i32, ptr @0
  %r = add i32 %a, %v
  ret i32 %r
}

declare i1 @llvm.type.test(ptr, metadata)
declare void @llvm.assume(i1)
