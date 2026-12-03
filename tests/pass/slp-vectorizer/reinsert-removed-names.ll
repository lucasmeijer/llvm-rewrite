; ~BoUpSLP temporarily reinserts the instructions it removed from their blocks (removeFromParent keeps the name)
; before erasing them: a reinserted name that a newer value took meanwhile (op.rdx) is uniqued, which moves the
; function's LastUnique counter, visible in loop-unroll's later block names (.peel.next4). Reduced (llvm-reduce) from
; tests/perf/compile/oggenc.ll under thinlto<O2>.
; @opt: -passes='function(slp-vectorizer,loop-unroll<O2>)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define fastcc i1 @dradbg(i1 %found.conflict837) {
.preheader119:
  br label %._crit_edge141

._crit_edge141:                                   ; preds = %.preheader119
  br i1 false, label %.preheader108, label %.preheader115

.preheader115:                                    ; preds = %._crit_edge141
  %conflict.rdx834 = or i1 false, false
  %conflict.rdx839 = or i1 %found.conflict837, %conflict.rdx834
  ret i1 %conflict.rdx839

.preheader108:                                    ; preds = %.preheader108, %._crit_edge141
  %indvars.iv533 = phi i64 [ 0, %.preheader108 ], [ 1, %._crit_edge141 ]
  %conflict.rdx1104 = or i1 false, false
  %conflict.rdx1108 = or i1 %conflict.rdx1104, false
  %found.conflict1111 = and i1 false, false
  %conflict.rdx1112 = or i1 %conflict.rdx1108, %found.conflict1111
  %found.conflict1115 = and i1 false, false
  %conflict.rdx1116 = or i1 %conflict.rdx1112, %found.conflict1115
  %found.conflict1119 = and i1 false, false
  %conflict.rdx1120 = or i1 %conflict.rdx1116, %found.conflict1119
  br i1 %conflict.rdx1120, label %scalar.ph1129, label %.preheader108

scalar.ph1129:                                    ; preds = %.preheader108
  ret i1 false
}
