; StackProtector inserts the guard check before a tail call in tail-call position (isInTailCallPosition), so the
; returned value must come from the call through no-op instructions only: returnTypeIsEligibleForTailCall /
; slotOnlyDiscardsData / getNoopInput (CodeGen/Analysis.cpp), including truncations, no-op casts, `returned`
; arguments, insertvalue / extractvalue paths through aggregates, and the zeroext / signext size rule.
; -fstack-protector-strong programs (sqlite3, SPASS, spectral-norm, ...) reach it in llc -O2.
; @opt: -passes='require<libcall-lowering-info>,stack-protector'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare i64 @g64(ptr)
declare ptr @gp(ptr)
declare ptr @gret(ptr returned, ptr)
declare { i64, i32 } @gpair(ptr)
declare { i32, { i64, i8 } } @gnest(ptr)
declare <4 x i32> @gv(ptr)
declare signext i16 @gs16(ptr)
declare zeroext i8 @gz8(ptr)
declare i32 @g32(ptr)

define i32 @trunc_ret() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call i64 @g64(ptr %a)
  %t = trunc i64 %r to i32
  ret i32 %t
}

define i64 @ptrtoint_ret() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call ptr @gp(ptr %a)
  %i = ptrtoint ptr %r to i64
  ret i64 %i
}

define ptr @returned_arg(ptr %x) sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call ptr @gret(ptr %x, ptr %a)
  ret ptr %x
}

define ptr @other_value(ptr %x) sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call ptr @gp(ptr %a)
  ret ptr %x
}

define <2 x i64> @vector_bitcast() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call <4 x i32> @gv(ptr %a)
  %b = bitcast <4 x i32> %r to <2 x i64>
  ret <2 x i64> %b
}

define { i64, i32 } @pair_same() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call { i64, i32 } @gpair(ptr %a)
  ret { i64, i32 } %r
}

define { i64, i32 } @pair_rebuilt() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call { i64, i32 } @gpair(ptr %a)
  %x = extractvalue { i64, i32 } %r, 0
  %y = extractvalue { i64, i32 } %r, 1
  %s0 = insertvalue { i64, i32 } undef, i64 %x, 0
  %s1 = insertvalue { i64, i32 } %s0, i32 %y, 1
  ret { i64, i32 } %s1
}

define { i64, i32 } @pair_swapped_slot() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call { i64, i32 } @gpair(ptr %a)
  %y = extractvalue { i64, i32 } %r, 1
  %s1 = insertvalue { i64, i32 } %r, i32 7, 1
  ret { i64, i32 } %s1
}

define i64 @nested_extract() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call { i32, { i64, i8 } } @gnest(ptr %a)
  %x = extractvalue { i32, { i64, i8 } } %r, 1, 0
  ret i64 %x
}

define { i32, i32 } @call_shorter() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call i32 @g32(ptr %a)
  %s = insertvalue { i32, i32 } undef, i32 %r, 0
  ret { i32, i32 } %s
}

define signext i8 @sext_trunc() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call signext i16 @gs16(ptr %a)
  %t = trunc i16 %r to i8
  ret i8 %t
}

define zeroext i8 @zext_same() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call zeroext i8 @gz8(ptr %a)
  ret i8 %r
}

define i8 @plain_trunc_of_zext_call() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call zeroext i8 @gz8(ptr %a)
  ret i8 %r
}

define ptr @returned_arg_through_zero_gep(ptr %x) sspstrong {
  %a = alloca [16 x i8], align 16
  %g = getelementptr inbounds i8, ptr %x, i64 0
  %r = tail call ptr @gret(ptr %g, ptr %a)
  ret ptr %x
}

define ptr @returned_arg_offset_gep(ptr %x) sspstrong {
  %a = alloca [16 x i8], align 16
  %g = getelementptr inbounds i8, ptr %x, i64 8
  %r = tail call ptr @gret(ptr %g, ptr %a)
  ret ptr %x
}

define i64 @returned_ptr_as_int(ptr %x) sspstrong {
  %a = alloca [16 x i8], align 16
  %i = ptrtoint ptr %x to i64
  %r = tail call ptr @gret(ptr %x, ptr %a)
  ret i64 %i
}

define i32 @ret_undef() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call i32 @g32(ptr %a)
  ret i32 undef
}

define { i64, i32 } @pair_partly_undef() sspstrong {
  %a = alloca [16 x i8], align 16
  %r = tail call i64 @g64(ptr %a)
  ret { i64, i32 } { i64 undef, i32 undef }
}
