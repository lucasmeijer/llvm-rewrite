; SLPVectorizer: ~BoUpSLP re-inserts deleted instructions that were already removed from their block (here the
; folded reduction steps of a chain of xors with 0) before erasing them; their names go back into the symbol
; table, and a name taken meanwhile is uniqued, which advances the function's unique-name counter (instnamer's
; suffixes show it). Reduced from a fuzzer -O2 mismatch.
; @opt: -passes='function(slp-vectorizer,instnamer)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define fastcc i32 @func_2(i64 %indvars.iv) {
.lr.ph.preheader:
  %0 = xor i64 0, 0
  %1 = xor i64 %0, 0
  %2 = xor i64 %1, 0
  %3 = xor i64 %2, 0
  %4 = xor i64 %3, 0
  %5 = xor i64 %4, 0
  %6 = xor i64 %5, 0
  %7 = xor i64 %6, 0
  %8 = xor i64 %7, 0
  %9 = xor i64 %8, 0
  %10 = xor i64 %9, 0
  %11 = xor i64 %10, 0
  %12 = xor i64 %11, 0
  %13 = xor i64 %12, 0
  %14 = xor i64 %13, 0
  %15 = xor i64 %14, 0
  %16 = xor i64 %15, 0
  %17 = xor i64 %16, 0
  %18 = xor i64 %17, 0
  %19 = xor i64 %18, 0
  %20 = xor i64 %19, 0
  %21 = xor i64 %20, 0
  %22 = xor i64 %21, 0
  %23 = xor i64 %22, 0
  %24 = xor i64 %23, 0
  %25 = xor i64 %24, 0
  %26 = xor i64 %25, 0
  br label %.lr.ph

.lr.ph:                                           ; preds = %.lr.ph, %.lr.ph.preheader
  %.04852 = phi i16 [ 0, %.lr.ph.preheader ], [ %28, %.lr.ph ]
  %27 = xor i64 %26, %indvars.iv
  %28 = trunc i64 %27 to i16
  %29 = trunc i64 0 to i32
  br label %.lr.ph
}
