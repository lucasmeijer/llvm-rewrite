; SimplifyIndvar's eliminateIVComparison passes ICmp->getCmpPredicate(), samesign included, to evaluatePredicateAt.
; SimplifyICmpOperands turns `samesign ult %iv, 14` into `samesign ule %iv, 13`, and isImpliedCond's
; CmpPredicate::getMatching then matches it with the dominating `sle %iv, %s` (the inverse of the header exit's sgt),
; so the compare folds to true (%s <= 0). We dropped samesign on the predicate being proved. Found by scripts/fuzz
; (gen lto3, lto-pre-link<O2>; bisected to indvars, reduced by hand).
; @opt: -passes=indvars
define i64 @f() {
  br label %1

1:
  %iv = phi i64 [ 16, %0 ], [ %n, %4 ]
  %.030 = phi i32 [ 17, %0 ], [ 0, %4 ]
  %3 = sub i32 0, %.030
  %s = sext i32 %3 to i64
  %.not28 = icmp sgt i64 %iv, %s
  br i1 %.not28, label %11, label %4

4:
  %6 = icmp samesign ult i64 %iv, 14
  %7 = zext i1 %6 to i16
  call void @use(i16 %7)
  %n = add nsw i64 %iv, -1
  %.not27 = icmp eq i64 %iv, 0
  br i1 %.not27, label %12, label %1

11:
  ret i64 0

12:
  ret i64 0
}
declare void @use(i16)
