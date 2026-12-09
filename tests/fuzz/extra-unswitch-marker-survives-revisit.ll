; After a nontrivial unswitch, SimpleLoopUnswitch revisits the current loop (U.revisitCurrentLoop), which makes the
; loop pass managers skip the rest of the loop's pipeline without AM.invalidate(L, PA). So the
; ShouldRunExtraSimpleLoopUnswitch marker IndVarSimplify left for the loop is not abandoned by the
; ExtraLoopPassManager that just ran, and on the revisit the extra simple-loop-unswitch runs again (here it unswitches
; %2 in %.lr.ph.split). We dropped the marker unconditionally. Found by scripts/fuzz (gen c2, -O3; llvm-reduce'd).
; @opt: -O3
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@g_5 = external global i32
@g_arr0 = external global <{ [16 x i16], [16 x i16] }>
@__const.func_4.a18 = external constant [4 x i64]

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #0

define i64 @func_4(i64 %0, i8 %1, i1 %2) {
  br label %4

4:                                                ; preds = %28, %3
  %.011 = phi i32 [ 10, %3 ], [ %5, %28 ]
  %5 = add i32 %.011, -1
  %.not = icmp eq i32 %.011, 0
  br i1 %.not, label %29, label %6

6:                                                ; preds = %25, %4
  %.0102 = phi i32 [ %26, %25 ], [ 0, %4 ]
  %7 = and i32 %.011, 7
  %8 = icmp ult i32 %.0102, %7
  br i1 %8, label %10, label %9

9:                                                ; preds = %6
  call void @llvm.memcpy.p0.p0.i64(ptr poison, ptr @__const.func_4.a18, i64 32, i1 false)
  br label %27

10:                                               ; preds = %6
  %11 = load i16, ptr @g_arr0, align 2
  %12 = trunc i32 %.0102 to i8
  %13 = call i8 @safe_mul_i8(i8 %1, i8 %12)
  %14 = trunc i16 %11 to i8
  %15 = trunc i32 %.011 to i8
  %16 = call i8 @safe_sub_i8(i8 %14, i8 %15)
  %.not12 = icmp sge i8 %13, %16
  %17 = trunc i32 %.011 to i16
  %18 = icmp sgt i16 %17, 0
  %or.cond = and i1 %.not12, %18
  br i1 %or.cond, label %19, label %25

19:                                               ; preds = %10
  br i1 %2, label %20, label %23

20:                                               ; preds = %19
  %21 = call i64 @safe_mod_i64(i64 %0)
  %22 = trunc i64 %21 to i32
  br label %23

23:                                               ; preds = %20, %19
  %24 = phi i32 [ %22, %20 ], [ 0, %19 ]
  store i32 %24, ptr @g_5, align 4
  br label %25

25:                                               ; preds = %23, %10
  %26 = add i32 %.0102, 1
  br label %6

27:                                               ; preds = %27, %9
  %.13 = phi i1 [ %2, %9 ], [ false, %27 ]
  br i1 %.13, label %27, label %28

28:                                               ; preds = %27
  store i32 0, ptr @g_5, align 4
  br label %4

29:                                               ; preds = %4
  ret i64 0
}

define i8 @safe_mul_i8(i8 %0, i8 %1) {
common.ret:
  %2 = call { i8, i1 } @llvm.smul.with.overflow.i8(i8 %0, i8 %1)
  %3 = extractvalue { i8, i1 } %2, 1
  %. = select i1 %3, i8 %0, i8 0
  ret i8 %.
}

define i8 @safe_sub_i8(i8 %0, i8 %1) {
  %3 = icmp sgt i8 %1, 0
  br i1 %3, label %common.ret1, label %4

common.ret1:                                      ; preds = %2
  %common.ret1.op = phi i8 [ 0, %2 ]
  ret i8 %common.ret1.op

4:                                                ; preds = %2
  %5 = sext i8 %1 to i32
  %6 = add i32 %5, 1
  %7 = sext i8 %0 to i32
  %8 = icmp sge i32 %6, %7
  %spec.select = zext i1 %8 to i8
  ret i8 %spec.select
}

define i64 @safe_mod_i64(i64 %0) {
  %2 = srem i64 1, %0
  ret i64 %2
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.smul.with.overflow.i8(i8, i8) #1

attributes #0 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
