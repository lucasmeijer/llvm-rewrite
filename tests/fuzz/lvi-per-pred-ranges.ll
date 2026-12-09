; -lvi-per-pred-ranges: LVI keeps each value's per-predecessor results (solveBlockValueNonLocal / PHINode) and a
; binary operator combines its operands' per-predecessor ranges, intersected with the merged range. From
; llvm/test/Transforms/CorrelatedValuePropagation/track-predecessor-ranges.ll (option-space fuzzing found the flag unparsed).
; @opt: -passes=correlated-propagation -lvi-per-pred-ranges
; @opt: -passes=correlated-propagation

@global = external local_unnamed_addr global [4338 x i32], align 16

define dso_local noundef zeroext i1 @bar(i64 noundef %arg, ptr noundef writeonly captures(none) %arg1) local_unnamed_addr {
;
;
bb:
  %icmp = icmp ult i64 %arg, 1025
  br i1 %icmp, label %bb4, label %bb2

bb2:                                              ; preds = %bb
  %icmp3 = icmp ult i64 %arg, 262145
  br i1 %icmp3, label %bb4, label %bb9

bb4:                                              ; preds = %bb2, %bb
  %phi = phi i64 [ 7, %bb ], [ 15487, %bb2 ]
  %phi5 = phi i64 [ 3, %bb ], [ 7, %bb2 ]
  %add = add nuw nsw i64 %phi, %arg
  %lshr = lshr i64 %add, %phi5
  %icmp6 = icmp samesign ult i64 %lshr, 4338
  br i1 %icmp6, label %bb8, label %bb7

bb7:                                              ; preds = %bb4
  tail call void @llvm.ubsantrap(i8 18)
  unreachable

bb8:                                              ; preds = %bb4
  %getelementptr = getelementptr inbounds nuw [4338 x i32], ptr @global, i64 0, i64 %lshr
  %load = load i32, ptr %getelementptr, align 4
  %sext = sext i32 %load to i64
  store i64 %sext, ptr %arg1, align 8
  br label %bb9

bb9:                                              ; preds = %bb8, %bb2
  %phi10 = phi i1 [ true, %bb8 ], [ false, %bb2 ]
  ret i1 %phi10
}

; Function Attrs: cold noreturn nounwind
declare void @llvm.ubsantrap(i8 immarg) #0

attributes #0 = { cold noreturn nounwind }
