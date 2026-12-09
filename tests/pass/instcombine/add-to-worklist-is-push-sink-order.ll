; InstCombiner::addToWorklist is Worklist.push (visited next, LIFO), not the deferred Worklist.add. Here
; handleUnreachableTerminator pushes %.not165 before the dead block's store is erased (which defers the GEP), so the
; GEP is visited and sunk first and the icmp, sunk after it, ends up above it. We deferred the icmp and sank in the
; other order. Found by scripts/fuzz (gen c3, -O3; bisected, llvm-reduce'd).
; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i64 @func_2(i16 %0, i64 %1, i1 %2) {
safe_umod_32.exit:
  %3 = getelementptr i8, ptr null, i64 %1
  %.not165 = icmp eq i16 %0, 0
  %4 = and i1 %2, false
  br i1 %4, label %.lr.ph.split.us, label %.lr.ph.split

.lr.ph.split.us:                                  ; preds = %safe_umod_32.exit
  br i1 %.not165, label %.lr.ph.split.us.split.us, label %.lr.ph.split.us.split

.lr.ph.split.us.split.us:                         ; preds = %.lr.ph.split.us
  store i8 0, ptr %3, align 1
  ret i64 0

.lr.ph.split.us.split:                            ; preds = %.lr.ph.split.us
  ret i64 0

.lr.ph.split:                                     ; preds = %safe_umod_32.exit
  store i8 0, ptr %3, align 1
  br i1 %.not165, label %safe_udiv_32.exit192, label %._crit_edge

safe_udiv_32.exit192:                             ; preds = %.lr.ph.split
  ret i64 0

._crit_edge:                                      ; preds = %.lr.ph.split
  ret i64 0
}
