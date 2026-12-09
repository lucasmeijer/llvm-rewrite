; @opt: -passes=instcombine
; A load from a memset at offsets whose difference overflows int64 (getAvailableLoadStore: LLVM computes
; LoadSize + (LoadOffset - StoreOffset) * 8 in wrapping 64-bit arithmetic, so this folds to the splat).
; Found by a thinlto<O2> -module-summary sweep (SROA/basictest.ll).
define i32 @f(ptr %p) {
  %s = getelementptr i8, ptr %p, i64 -4611686018427387904
  call void @llvm.memset.p0.i64(ptr %s, i8 1, i64 64, i1 false)
  %l = getelementptr i8, ptr %p, i64 4611686018427387904
  %v = load i32, ptr %l
  ret i32 %v
}
declare void @llvm.memset.p0.i64(ptr, i8, i64, i1)
