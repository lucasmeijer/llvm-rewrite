; LoopStrengthReduce with -lsr-preferred-addressing-mode=preindexed / postindexed / all on x86 (no indexed loads or
; stores: only the formula generation, loop-invariant fixups, existing-phi register costs and the solver's
; required registers change). IR from llvm/test/Transforms/LoopStrengthReduce/X86/lcssa-preservation-regression.ll (llvmorg-23.1.5),
; RUN/CHECK lines dropped.
; @opt: -passes=loop-reduce -lsr-preferred-addressing-mode=preindexed
; @opt: -passes=loop-reduce -lsr-preferred-addressing-mode=postindexed
; @opt: -passes=loop-reduce -lsr-preferred-addressing-mode=all

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define void @regression1() {
;
entry:
  br label %loop1.header

loop1.header:                                              ; preds = %exit, %entry
  br label %loop1

loop1:                                              ; preds = %loop1, %loop1.header
  %phi = phi i32 [ 0, %loop1.header ], [ 1, %loop1 ]
  br i1 false, label %loop2.header, label %loop1

loop2.header:                                              ; preds = %loop1
  br label %loop2

loop2:                                              ; preds = %loop2.header, %loop2
  %phi5 = phi i32 [ %add, %loop2 ], [ %phi, %loop2.header ]
  %add = add i32 %phi5, 1
  %select = select i1 false, i32 %add, i32 0
  br i1 false, label %exit, label %loop2

exit:                                              ; preds = %loop2
  br label %loop1.header
}

define void @regression2() {
;
entry:
  br label %loop1.header

loop1.header:                                              ; preds = %loop1.latch3, %loop1.header, %entry
  switch i8 0, label %loop1.header [
  i8 63, label %loop1.latch1
  i8 43, label %loop1.latch1
  i8 42, label %loop1.latch1
  ]

loop1.latch1:                                              ; preds = %loop1.latch2, %loop1.header, %loop1.header, %loop1.header
  %phi = phi i32 [ %add4, %loop1.latch2 ], [ 0, %loop1.header ], [ 0, %loop1.header ], [ 0, %loop1.header ]
  br i1 false, label %loop1.latch2, label %loop1.latch3

loop1.latch2:                                              ; preds = %loop1.latch1
  %add = add i32 0, 0
  %add4 = add i32 %phi, 1
  br i1 false, label %loop1.latch1, label %loop1.latch3

loop1.latch3:                                              ; preds = %loop1.latch2, %loop1.latch1
  %phi6 = phi i32 [ %add, %loop1.latch2 ], [ 0, %loop1.latch1 ]
  %phi7 = phi i32 [ 0, %loop1.latch2 ], [ %phi, %loop1.latch1 ]
  br label %loop1.header
}

define i64 @regression3() {
;
entry:
  %ashr = ashr i64 0, 1
  br label %loop2.header

funcexit:                                              ; preds = %loop1.latch, %loop1.header
  %phi = phi i64 [ %phi6, %loop1.header ], [ %ashr, %loop1.latch ]
  ret i64 %phi

loop2.header:                                              ; preds = %loop2.latch, %entry
  %phi3 = phi i64 [ 0, %entry ], [ %add, %loop2.latch ]
  br i1 false, label %loop2.latch, label %loop1.header

loop2.latch:                                              ; preds = %loop2.header
  %add = add i64 %phi3, 1
  %icmp = icmp eq i64 %phi3, %ashr
  br label %loop2.header

loop1.header:                                              ; preds = %loop1.latch, %loop2.header
  %phi6 = phi i64 [ 0, %loop1.latch ], [ 1, %loop2.header ]
  br i1 false, label %loop1.latch, label %funcexit

loop1.latch:                                              ; preds = %loop1.header
  br i1 false, label %funcexit, label %loop1.header
}

define i32 @regression4() {
;
entry:
  br label %while.cond.outer

while.cond.outer:                                              ; preds = %for.body, %entry
  %phi = phi i32 [ 0, %entry ], [ %add, %for.body ]
  br label %while.cond

while.cond:                                              ; preds = %while.cond, %while.cond.outer
  %phi3 = phi i32 [ 0, %while.cond.outer ], [ %add5, %while.cond ]
  %phi4 = phi i32 [ 0, %while.cond.outer ], [ %add, %while.cond ]
  %add = add i32 %phi4, 1
  %add5 = add i32 %phi3, 1
  br i1 false, label %while.cond, label %for.body

for.body:                                              ; preds = %for.body, %while.cond
  %phi7 = phi i32 [ %add8, %for.body ], [ 0, %while.cond ]
  %add8 = add i32 %phi7, 1
  %sub = sub i32 0, %phi3
  %icmp = icmp eq i32 %phi7, %sub
  br i1 false, label %while.cond.outer, label %for.body
}
