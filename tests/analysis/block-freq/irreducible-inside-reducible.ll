; BlockFrequencyInfo: an irreducible loop (b7 package, b3, b8) created inside the reducible loop b2 around the
; reducible loop b7: unwrapLoop scales it through getPackagedLoop(), so b3/b8 get b2's scale too.
; @analysis: -passes='print<block-freq>'
define i32 @f(i1 %cmp) {
b1:

  br label %b2

b2:                                               ; preds = %b4, %b1
  br i1 %cmp, label %b7, label %b3

b3:                                               ; preds = %b8, %b2
  br i1 %cmp, label %b7, label %b4

b4:                                               ; preds = %b3
  br label %b2

b5:                                               ; preds = %b7
  br i1 %cmp, label %b9, label %b6

b6:                                               ; preds = %b5
  br label %b7

b7:                                               ; preds = %b6, %b3, %b2
  br i1 %cmp, label %b5, label %b8

b8:                                               ; preds = %b7
  br label %b3

b9:                                               ; preds = %b5
  ret i32 0
}
