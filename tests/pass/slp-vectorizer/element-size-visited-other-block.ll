; SLPVectorizer: getVectorElementSize puts an operand into Visited before checking its block, so an operand from
; another block (here the sext feeding the loop's or) is cached with the width of the traversal that saw it (16, not
; the 8 of its i8 load); transformNodes then uses MinVF 4 and vectorizes the sext lanes of a gather node as a
; sub-tree. Reduced from a fuzzer -O3 mismatch.
; @opt: -passes=slp-vectorizer
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i32 @func_2() {
.loopexit54:
  %.pre = load i8, ptr null, align 16
  %0 = sext i8 %.pre to i16
  %1 = sext i8 0 to i16
  %2 = sext i8 0 to i16
  %3 = sext i8 0 to i16
  br label %.preheader.preheader

.preheader.preheader:                             ; preds = %.preheader.preheader, %.loopexit54
  %4 = phi i16 [ 0, %.loopexit54 ], [ %5, %.preheader.preheader ]
  %5 = or i16 %4, %0
  %6 = or i16 0, %1
  %7 = or i16 0, %2
  %8 = or i16 0, %3
  %9 = sub i16 0, 0
  br i1 false, label %safe_umod_32.exit, label %.preheader.preheader

safe_umod_32.exit:                                ; preds = %.preheader.preheader
  store i16 %5, ptr null, align 16
  store i16 %6, ptr getelementptr inbounds nuw (i8, ptr null, i64 2), align 2
  store i16 %7, ptr getelementptr inbounds nuw (i8, ptr null, i64 4), align 4
  store i16 %8, ptr getelementptr inbounds nuw (i8, ptr null, i64 6), align 2
  store i16 %9, ptr getelementptr inbounds nuw (i8, ptr null, i64 8), align 8
  store i16 0, ptr getelementptr inbounds nuw (i8, ptr null, i64 10), align 2
  store i16 0, ptr getelementptr inbounds nuw (i8, ptr null, i64 12), align 4
  store i16 0, ptr getelementptr inbounds nuw (i8, ptr null, i64 14), align 2
  ret i32 0
}
