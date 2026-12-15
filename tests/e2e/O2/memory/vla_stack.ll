; @source: tests/e2e/src/memory/vla_stack.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/vla_stack.c'
source_filename = "tests/e2e/src/memory/vla_stack.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [19 x i8] c"%ld %d %ld %ld %d\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  br label %2

1:                                                ; preds = %2
  ret i32 0

2:                                                ; preds = %0, %2
  %3 = phi i64 [ 1, %0 ], [ %21, %2 ]
  %4 = trunc nuw nsw i64 %3 to i32
  %5 = add nsw i64 %3, -1
  %6 = zext nneg i64 %5 to i65
  %7 = add nsw i64 %3, -2
  %8 = zext i64 %7 to i65
  %9 = mul i65 %6, %8
  %10 = lshr i65 %9, 1
  %11 = trunc nuw i65 %10 to i64
  %12 = add i64 %3, %11
  %13 = mul i64 %12, 3
  %14 = add i64 %13, -3
  %15 = tail call fastcc i32 @aligned_vla(i32 noundef %4)
  %16 = tail call fastcc i64 @loop_vla(i32 noundef %4)
  %17 = tail call fastcc i64 @loop_alloca(i32 noundef %4)
  %18 = add nuw nsw i32 %4, 2
  %19 = tail call fastcc i32 @matrix(i32 noundef %4, i32 noundef %18)
  %20 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %14, i32 noundef %15, i64 noundef %16, i64 noundef %17, i32 noundef %19)
  %21 = add nuw nsw i64 %3, 7
  %22 = icmp samesign ult i64 %3, 33
  br i1 %22, label %2, label %1, !llvm.loop !9
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: nofree norecurse nosync nounwind memory(none) uwtable
define internal fastcc range(i32 -2147383648, -2147483648) i32 @aligned_vla(i32 noundef range(i32 -2147483648, 40) %0) unnamed_addr #2 {
  %2 = zext i32 %0 to i64
  %3 = alloca i8, i64 %2, align 16
  %4 = icmp sgt i32 %0, 0
  br i1 %4, label %5, label %73

5:                                                ; preds = %1
  %6 = icmp ult i32 %0, 4
  br i1 %6, label %36, label %7

7:                                                ; preds = %5
  %8 = icmp ult i32 %0, 16
  br i1 %8, label %19, label %9

9:                                                ; preds = %7
  %10 = and i64 %2, 12
  %11 = and i64 %2, 2147483632
  store <16 x i8> <i8 85, i8 84, i8 87, i8 86, i8 81, i8 80, i8 83, i8 82, i8 93, i8 92, i8 95, i8 94, i8 89, i8 88, i8 91, i8 90>, ptr %3, align 16, !tbaa !11
  %12 = icmp eq i64 %11, 16
  br i1 %12, label %15, label %13

13:                                               ; preds = %9
  %14 = getelementptr inbounds nuw i8, ptr %3, i64 16
  store <16 x i8> <i8 69, i8 68, i8 71, i8 70, i8 65, i8 64, i8 67, i8 66, i8 77, i8 76, i8 79, i8 78, i8 73, i8 72, i8 75, i8 74>, ptr %14, align 16, !tbaa !11
  br label %15

15:                                               ; preds = %13, %9
  %16 = icmp eq i64 %11, %2
  br i1 %16, label %45, label %17

17:                                               ; preds = %15
  %18 = icmp eq i64 %10, 0
  br i1 %18, label %36, label %19, !prof !12

19:                                               ; preds = %7, %17
  %20 = phi i64 [ %11, %17 ], [ 0, %7 ]
  %21 = and i64 %2, 2147483644
  %22 = trunc i64 %20 to i8
  %23 = insertelement <4 x i8> poison, i8 %22, i64 0
  %24 = shufflevector <4 x i8> %23, <4 x i8> poison, <4 x i32> zeroinitializer
  %25 = or disjoint <4 x i8> %24, <i8 0, i8 1, i8 2, i8 3>
  br label %26

26:                                               ; preds = %26, %19
  %27 = phi i64 [ %20, %19 ], [ %31, %26 ]
  %28 = phi <4 x i8> [ %25, %19 ], [ %32, %26 ]
  %29 = xor <4 x i8> %28, splat (i8 85)
  %30 = getelementptr inbounds nuw i8, ptr %3, i64 %27
  store <4 x i8> %29, ptr %30, align 4, !tbaa !11
  %31 = add nuw i64 %27, 4
  %32 = add <4 x i8> %28, splat (i8 4)
  %33 = icmp eq i64 %31, %21
  br i1 %33, label %34, label %26, !llvm.loop !13

34:                                               ; preds = %26
  %35 = icmp eq i64 %21, %2
  br i1 %35, label %45, label %36

36:                                               ; preds = %5, %17, %34
  %37 = phi i64 [ 0, %5 ], [ %11, %17 ], [ %21, %34 ]
  br label %38

38:                                               ; preds = %36, %38
  %39 = phi i64 [ %43, %38 ], [ %37, %36 ]
  %40 = trunc i64 %39 to i8
  %41 = xor i8 %40, 85
  %42 = getelementptr inbounds nuw i8, ptr %3, i64 %39
  store i8 %41, ptr %42, align 1, !tbaa !11
  %43 = add nuw nsw i64 %39, 1
  %44 = icmp eq i64 %43, %2
  br i1 %44, label %45, label %38, !llvm.loop !16

45:                                               ; preds = %38, %34, %15
  %46 = icmp ult i32 %0, 8
  br i1 %46, label %67, label %47

47:                                               ; preds = %45
  %48 = and i64 %2, 2147483640
  br label %49

49:                                               ; preds = %49, %47
  %50 = phi i64 [ 0, %47 ], [ %61, %49 ]
  %51 = phi <4 x i32> [ zeroinitializer, %47 ], [ %59, %49 ]
  %52 = phi <4 x i32> [ zeroinitializer, %47 ], [ %60, %49 ]
  %53 = getelementptr inbounds nuw i8, ptr %3, i64 %50
  %54 = getelementptr inbounds nuw i8, ptr %53, i64 4
  %55 = load <4 x i8>, ptr %53, align 8, !tbaa !11
  %56 = load <4 x i8>, ptr %54, align 4, !tbaa !11
  %57 = sext <4 x i8> %55 to <4 x i32>
  %58 = sext <4 x i8> %56 to <4 x i32>
  %59 = add <4 x i32> %51, %57
  %60 = add <4 x i32> %52, %58
  %61 = add nuw i64 %50, 8
  %62 = icmp eq i64 %61, %48
  br i1 %62, label %63, label %49, !llvm.loop !17

63:                                               ; preds = %49
  %64 = add <4 x i32> %60, %59
  %65 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %64)
  %66 = icmp eq i64 %48, %2
  br i1 %66, label %70, label %67

67:                                               ; preds = %45, %63
  %68 = phi i64 [ 0, %45 ], [ %48, %63 ]
  %69 = phi i32 [ 0, %45 ], [ %65, %63 ]
  br label %75

70:                                               ; preds = %75, %63
  %71 = phi i32 [ %65, %63 ], [ %81, %75 ]
  %72 = add nsw i32 %71, 100000
  br label %73

73:                                               ; preds = %1, %70
  %74 = phi i32 [ %72, %70 ], [ 100000, %1 ]
  ret i32 %74

75:                                               ; preds = %67, %75
  %76 = phi i64 [ %82, %75 ], [ %68, %67 ]
  %77 = phi i32 [ %81, %75 ], [ %69, %67 ]
  %78 = getelementptr inbounds nuw i8, ptr %3, i64 %76
  %79 = load i8, ptr %78, align 1, !tbaa !11
  %80 = sext i8 %79 to i32
  %81 = add nsw i32 %77, %80
  %82 = add nuw nsw i64 %76, 1
  %83 = icmp eq i64 %82, %2
  br i1 %83, label %70, label %75, !llvm.loop !18
}

; Function Attrs: nofree norecurse nosync nounwind uwtable
define internal fastcc i64 @loop_vla(i32 noundef range(i32 -2147483648, 40) %0) unnamed_addr #3 {
  %2 = icmp slt i32 %0, 1
  br i1 %2, label %6, label %3

3:                                                ; preds = %1
  %4 = add nuw nsw i32 %0, 1
  %5 = zext nneg i32 %4 to i64
  br label %8

6:                                                ; preds = %75, %1
  %7 = phi i64 [ 0, %1 ], [ %85, %75 ]
  ret i64 %7

8:                                                ; preds = %3, %75
  %9 = phi i64 [ 0, %3 ], [ %89, %75 ]
  %10 = phi i64 [ 1, %3 ], [ %86, %75 ]
  %11 = phi i64 [ 3, %3 ], [ %87, %75 ]
  %12 = phi i64 [ 0, %3 ], [ %85, %75 ]
  %13 = mul nuw nsw i64 %10, 3
  %14 = tail call ptr @llvm.stacksave.p0()
  %15 = alloca i32, i64 %13, align 16
  %16 = and i64 %11, 3
  %17 = icmp eq i64 %9, 0
  br i1 %17, label %22, label %18

18:                                               ; preds = %8
  %19 = and i64 %11, 9223372036854775804
  br label %54

20:                                               ; preds = %54
  %21 = icmp eq i64 %16, 0
  br i1 %21, label %34, label %22

22:                                               ; preds = %20, %8
  %23 = phi i64 [ 0, %8 ], [ %72, %20 ]
  %24 = icmp ne i64 %16, 0
  tail call void @llvm.assume(i1 %24)
  br label %25

25:                                               ; preds = %25, %22
  %26 = phi i64 [ %23, %22 ], [ %31, %25 ]
  %27 = phi i64 [ 0, %22 ], [ %32, %25 ]
  %28 = mul nuw nsw i64 %26, %10
  %29 = getelementptr inbounds nuw [4 x i8], ptr %15, i64 %26
  %30 = trunc nuw nsw i64 %28 to i32
  store i32 %30, ptr %29, align 4, !tbaa !19
  %31 = add nuw nsw i64 %26, 1
  %32 = add i64 %27, 1
  %33 = icmp eq i64 %32, %16
  br i1 %33, label %34, label %25, !llvm.loop !20

34:                                               ; preds = %25, %20
  %35 = alloca i16, i64 %10, align 16
  %36 = icmp samesign ult i64 %10, 8
  br i1 %36, label %52, label %37

37:                                               ; preds = %34
  %38 = and i64 %10, 9223372036854775800
  br label %39

39:                                               ; preds = %39, %37
  %40 = phi i64 [ 0, %37 ], [ %47, %39 ]
  %41 = phi <4 x i16> [ <i16 0, i16 1, i16 2, i16 3>, %37 ], [ %48, %39 ]
  %42 = mul <4 x i16> %41, splat (i16 5)
  %43 = mul <4 x i16> %41, splat (i16 5)
  %44 = add <4 x i16> %43, splat (i16 20)
  %45 = getelementptr inbounds nuw [2 x i8], ptr %35, i64 %40
  %46 = getelementptr inbounds nuw i8, ptr %45, i64 8
  store <4 x i16> %42, ptr %45, align 16, !tbaa !22
  store <4 x i16> %44, ptr %46, align 8, !tbaa !22
  %47 = add nuw i64 %40, 8
  %48 = add <4 x i16> %41, splat (i16 8)
  %49 = icmp eq i64 %47, %38
  br i1 %49, label %50, label %39, !llvm.loop !24

50:                                               ; preds = %39
  %51 = icmp eq i64 %10, %38
  br i1 %51, label %75, label %52

52:                                               ; preds = %34, %50
  %53 = phi i64 [ 0, %34 ], [ %38, %50 ]
  br label %90

54:                                               ; preds = %54, %18
  %55 = phi i64 [ 0, %18 ], [ %72, %54 ]
  %56 = phi i64 [ 0, %18 ], [ %73, %54 ]
  %57 = mul nuw nsw i64 %55, %10
  %58 = getelementptr inbounds nuw [4 x i8], ptr %15, i64 %55
  %59 = trunc nuw nsw i64 %57 to i32
  store i32 %59, ptr %58, align 16, !tbaa !19
  %60 = or disjoint i64 %55, 1
  %61 = mul nuw nsw i64 %60, %10
  %62 = getelementptr inbounds nuw [4 x i8], ptr %15, i64 %60
  %63 = trunc nuw nsw i64 %61 to i32
  store i32 %63, ptr %62, align 4, !tbaa !19
  %64 = or disjoint i64 %55, 2
  %65 = mul nuw nsw i64 %64, %10
  %66 = getelementptr inbounds nuw [4 x i8], ptr %15, i64 %64
  %67 = trunc nuw nsw i64 %65 to i32
  store i32 %67, ptr %66, align 8, !tbaa !19
  %68 = or disjoint i64 %55, 3
  %69 = mul nuw nsw i64 %68, %10
  %70 = getelementptr inbounds nuw [4 x i8], ptr %15, i64 %68
  %71 = trunc nuw nsw i64 %69 to i32
  store i32 %71, ptr %70, align 4, !tbaa !19
  %72 = add nuw nsw i64 %55, 4
  %73 = add i64 %56, 4
  %74 = icmp eq i64 %73, %19
  br i1 %74, label %20, label %54, !llvm.loop !25

75:                                               ; preds = %90, %50
  %76 = getelementptr [4 x i8], ptr %15, i64 %13
  %77 = getelementptr i8, ptr %76, i64 -4
  %78 = load i32, ptr %77, align 4, !tbaa !19
  %79 = getelementptr [2 x i8], ptr %35, i64 %10
  %80 = getelementptr i8, ptr %79, i64 -2
  %81 = load i16, ptr %80, align 2, !tbaa !22
  %82 = sext i16 %81 to i32
  %83 = add nsw i32 %78, %82
  %84 = sext i32 %83 to i64
  %85 = add nsw i64 %12, %84
  call void @llvm.stackrestore.p0(ptr %14)
  %86 = add nuw nsw i64 %10, 1
  %87 = add nuw nsw i64 %11, 3
  %88 = icmp eq i64 %86, %5
  %89 = add i64 %9, 1
  br i1 %88, label %6, label %8, !llvm.loop !26

90:                                               ; preds = %52, %90
  %91 = phi i64 [ %95, %90 ], [ %53, %52 ]
  %92 = trunc i64 %91 to i16
  %93 = mul i16 %92, 5
  %94 = getelementptr inbounds nuw [2 x i8], ptr %35, i64 %91
  store i16 %93, ptr %94, align 2, !tbaa !22
  %95 = add nuw nsw i64 %91, 1
  %96 = icmp eq i64 %95, %10
  br i1 %96, label %75, label %90, !llvm.loop !27
}

; Function Attrs: nofree norecurse nosync nounwind memory(none) uwtable
define internal fastcc i64 @loop_alloca(i32 noundef range(i32 -2147483648, 40) %0) unnamed_addr #2 {
  %2 = icmp slt i32 %0, 1
  br i1 %2, label %6, label %3

3:                                                ; preds = %1
  %4 = add nuw nsw i32 %0, 1
  %5 = zext nneg i32 %4 to i64
  br label %8

6:                                                ; preds = %35, %1
  %7 = phi i64 [ 0, %1 ], [ %40, %35 ]
  ret i64 %7

8:                                                ; preds = %3, %35
  %9 = phi i64 [ 1, %3 ], [ %41, %35 ]
  %10 = phi i64 [ 0, %3 ], [ %40, %35 ]
  %11 = shl nuw nsw i64 %9, 2
  %12 = alloca i8, i64 %11, align 16
  %13 = icmp samesign ult i64 %9, 8
  br i1 %13, label %33, label %14

14:                                               ; preds = %8
  %15 = and i64 %9, 9223372036854775800
  %16 = insertelement <4 x i64> poison, i64 %9, i64 0
  %17 = shufflevector <4 x i64> %16, <4 x i64> poison, <4 x i32> zeroinitializer
  %18 = add nuw <4 x i64> splat (i64 4), %17
  br label %19

19:                                               ; preds = %19, %14
  %20 = phi i64 [ 0, %14 ], [ %28, %19 ]
  %21 = phi <4 x i64> [ <i64 0, i64 1, i64 2, i64 3>, %14 ], [ %29, %19 ]
  %22 = add nuw nsw <4 x i64> %21, %17
  %23 = add nuw <4 x i64> %21, %18
  %24 = getelementptr inbounds nuw [4 x i8], ptr %12, i64 %20
  %25 = trunc nuw nsw <4 x i64> %22 to <4 x i32>
  %26 = trunc nuw nsw <4 x i64> %23 to <4 x i32>
  %27 = getelementptr inbounds nuw i8, ptr %24, i64 16
  store <4 x i32> %25, ptr %24, align 16, !tbaa !19
  store <4 x i32> %26, ptr %27, align 16, !tbaa !19
  %28 = add nuw i64 %20, 8
  %29 = add nuw <4 x i64> %21, splat (i64 8)
  %30 = icmp eq i64 %28, %15
  br i1 %30, label %31, label %19, !llvm.loop !28

31:                                               ; preds = %19
  %32 = icmp eq i64 %9, %15
  br i1 %32, label %35, label %33

33:                                               ; preds = %8, %31
  %34 = phi i64 [ 0, %8 ], [ %15, %31 ]
  br label %43

35:                                               ; preds = %43, %31
  %36 = getelementptr [4 x i8], ptr %12, i64 %9
  %37 = getelementptr i8, ptr %36, i64 -4
  %38 = load i32, ptr %37, align 4, !tbaa !19
  %39 = sext i32 %38 to i64
  %40 = add nsw i64 %10, %39
  %41 = add nuw nsw i64 %9, 1
  %42 = icmp eq i64 %41, %5
  br i1 %42, label %6, label %8, !llvm.loop !29

43:                                               ; preds = %33, %43
  %44 = phi i64 [ %48, %43 ], [ %34, %33 ]
  %45 = add nuw nsw i64 %44, %9
  %46 = getelementptr inbounds nuw [4 x i8], ptr %12, i64 %44
  %47 = trunc nuw nsw i64 %45 to i32
  store i32 %47, ptr %46, align 4, !tbaa !19
  %48 = add nuw nsw i64 %44, 1
  %49 = icmp eq i64 %48, %9
  br i1 %49, label %35, label %43, !llvm.loop !30
}

; Function Attrs: nofree norecurse nosync nounwind memory(none) uwtable
define internal fastcc i32 @matrix(i32 noundef range(i32 -2147483648, 40) %0, i32 noundef range(i32 -2147483646, 42) %1) unnamed_addr #2 {
  %3 = zext i32 %0 to i64
  %4 = zext i32 %1 to i64
  %5 = mul nuw i64 %4, %3
  %6 = alloca i32, i64 %5, align 16
  %7 = icmp sgt i32 %0, 0
  %8 = icmp sgt i32 %1, 0
  %9 = and i1 %7, %8
  br i1 %9, label %10, label %61

10:                                               ; preds = %2
  %11 = icmp ult i32 %1, 8
  %12 = and i64 %4, 2147483640
  %13 = icmp eq i64 %12, 8
  %14 = icmp eq i64 %12, 16
  %15 = icmp eq i64 %12, 24
  %16 = icmp eq i64 %12, 32
  %17 = icmp eq i64 %12, %4
  br label %18

18:                                               ; preds = %10, %67
  %19 = phi i64 [ %68, %67 ], [ 0, %10 ]
  %20 = mul nuw nsw i64 %19, %4
  %21 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %20
  br i1 %11, label %59, label %22

22:                                               ; preds = %18
  %23 = insertelement <4 x i64> poison, i64 %20, i64 0
  %24 = shufflevector <4 x i64> %23, <4 x i64> poison, <4 x i32> zeroinitializer
  %25 = trunc <4 x i64> %24 to <4 x i32>
  %26 = add <4 x i32> %25, <i32 0, i32 1, i32 2, i32 3>
  %27 = trunc <4 x i64> %24 to <4 x i32>
  %28 = add <4 x i32> %27, <i32 4, i32 5, i32 6, i32 7>
  %29 = getelementptr inbounds nuw i8, ptr %21, i64 16
  store <4 x i32> %26, ptr %21, align 4, !tbaa !19
  store <4 x i32> %28, ptr %29, align 4, !tbaa !19
  br i1 %13, label %58, label %30

30:                                               ; preds = %22
  %31 = getelementptr inbounds nuw i8, ptr %21, i64 32
  %32 = trunc <4 x i64> %24 to <4 x i32>
  %33 = add <4 x i32> %32, <i32 8, i32 9, i32 10, i32 11>
  %34 = trunc <4 x i64> %24 to <4 x i32>
  %35 = add <4 x i32> %34, <i32 12, i32 13, i32 14, i32 15>
  %36 = getelementptr inbounds nuw i8, ptr %21, i64 48
  store <4 x i32> %33, ptr %31, align 4, !tbaa !19
  store <4 x i32> %35, ptr %36, align 4, !tbaa !19
  br i1 %14, label %58, label %37

37:                                               ; preds = %30
  %38 = getelementptr inbounds nuw i8, ptr %21, i64 64
  %39 = trunc <4 x i64> %24 to <4 x i32>
  %40 = add <4 x i32> %39, <i32 16, i32 17, i32 18, i32 19>
  %41 = trunc <4 x i64> %24 to <4 x i32>
  %42 = add <4 x i32> %41, <i32 20, i32 21, i32 22, i32 23>
  %43 = getelementptr inbounds nuw i8, ptr %21, i64 80
  store <4 x i32> %40, ptr %38, align 4, !tbaa !19
  store <4 x i32> %42, ptr %43, align 4, !tbaa !19
  br i1 %15, label %58, label %44

44:                                               ; preds = %37
  %45 = getelementptr inbounds nuw i8, ptr %21, i64 96
  %46 = trunc <4 x i64> %24 to <4 x i32>
  %47 = add <4 x i32> %46, <i32 24, i32 25, i32 26, i32 27>
  %48 = trunc <4 x i64> %24 to <4 x i32>
  %49 = add <4 x i32> %48, <i32 28, i32 29, i32 30, i32 31>
  %50 = getelementptr inbounds nuw i8, ptr %21, i64 112
  store <4 x i32> %47, ptr %45, align 4, !tbaa !19
  store <4 x i32> %49, ptr %50, align 4, !tbaa !19
  br i1 %16, label %58, label %51

51:                                               ; preds = %44
  %52 = getelementptr inbounds nuw i8, ptr %21, i64 128
  %53 = trunc <4 x i64> %24 to <4 x i32>
  %54 = add <4 x i32> %53, <i32 32, i32 33, i32 34, i32 35>
  %55 = trunc <4 x i64> %24 to <4 x i32>
  %56 = add <4 x i32> %55, <i32 36, i32 37, i32 38, i32 39>
  %57 = getelementptr inbounds nuw i8, ptr %21, i64 144
  store <4 x i32> %54, ptr %52, align 4, !tbaa !19
  store <4 x i32> %56, ptr %57, align 4, !tbaa !19
  br label %58

58:                                               ; preds = %51, %44, %37, %30, %22
  br i1 %17, label %67, label %59

59:                                               ; preds = %18, %58
  %60 = phi i64 [ 0, %18 ], [ %12, %58 ]
  br label %70

61:                                               ; preds = %67, %2
  br i1 %7, label %62, label %93

62:                                               ; preds = %61
  %63 = and i64 %3, 1
  %64 = icmp eq i32 %0, 1
  br i1 %64, label %79, label %65

65:                                               ; preds = %62
  %66 = and i64 %3, 2147483646
  br label %95

67:                                               ; preds = %70, %58
  %68 = add nuw nsw i64 %19, 1
  %69 = icmp eq i64 %68, %3
  br i1 %69, label %61, label %18, !llvm.loop !31

70:                                               ; preds = %59, %70
  %71 = phi i64 [ %75, %70 ], [ %60, %59 ]
  %72 = add nuw nsw i64 %71, %20
  %73 = getelementptr inbounds nuw [4 x i8], ptr %21, i64 %71
  %74 = trunc nuw i64 %72 to i32
  store i32 %74, ptr %73, align 4, !tbaa !19
  %75 = add nuw nsw i64 %71, 1
  %76 = icmp eq i64 %75, %4
  br i1 %76, label %67, label %70, !llvm.loop !32

77:                                               ; preds = %95
  %78 = icmp eq i64 %63, 0
  br i1 %78, label %93, label %79

79:                                               ; preds = %77, %62
  %80 = phi i64 [ 0, %62 ], [ %120, %77 ]
  %81 = phi i32 [ 0, %62 ], [ %119, %77 ]
  %82 = trunc i32 %0 to i1
  tail call void @llvm.assume(i1 %82)
  %83 = mul nuw nsw i64 %80, %4
  %84 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %83
  %85 = trunc nuw nsw i64 %80 to i32
  %86 = srem i32 %85, %1
  %87 = xor i32 %86, -1
  %88 = add i32 %1, %87
  %89 = sext i32 %88 to i64
  %90 = getelementptr inbounds [4 x i8], ptr %84, i64 %89
  %91 = load i32, ptr %90, align 4, !tbaa !19
  %92 = add nsw i32 %91, %81
  br label %93

93:                                               ; preds = %79, %77, %61
  %94 = phi i32 [ 0, %61 ], [ %119, %77 ], [ %92, %79 ]
  ret i32 %94

95:                                               ; preds = %95, %65
  %96 = phi i64 [ 0, %65 ], [ %120, %95 ]
  %97 = phi i32 [ 0, %65 ], [ %119, %95 ]
  %98 = phi i64 [ 0, %65 ], [ %121, %95 ]
  %99 = mul nuw nsw i64 %96, %4
  %100 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %99
  %101 = trunc nuw nsw i64 %96 to i32
  %102 = srem i32 %101, %1
  %103 = xor i32 %102, -1
  %104 = add i32 %1, %103
  %105 = sext i32 %104 to i64
  %106 = getelementptr inbounds [4 x i8], ptr %100, i64 %105
  %107 = load i32, ptr %106, align 4, !tbaa !19
  %108 = add nsw i32 %107, %97
  %109 = or disjoint i64 %96, 1
  %110 = mul nuw nsw i64 %109, %4
  %111 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %110
  %112 = trunc nuw nsw i64 %109 to i32
  %113 = srem i32 %112, %1
  %114 = xor i32 %113, -1
  %115 = add i32 %1, %114
  %116 = sext i32 %115 to i64
  %117 = getelementptr inbounds [4 x i8], ptr %111, i64 %116
  %118 = load i32, ptr %117, align 4, !tbaa !19
  %119 = add nsw i32 %118, %108
  %120 = add nuw nsw i64 %96, 2
  %121 = add i64 %98, 2
  %122 = icmp eq i64 %121, %66
  br i1 %122, label %77, label %95, !llvm.loop !33
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #6

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree norecurse nosync nounwind memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree norecurse nosync nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = distinct !{!9, !10}
!10 = !{!"llvm.loop.mustprogress"}
!11 = !{!7, !7, i64 0}
!12 = !{!"branch_weights", i32 4, i32 12}
!13 = distinct !{!13, !10, !14, !15}
!14 = !{!"llvm.loop.isvectorized", i32 1}
!15 = !{!"llvm.loop.unroll.runtime.disable"}
!16 = distinct !{!16, !10, !15, !14}
!17 = distinct !{!17, !10, !14, !15}
!18 = distinct !{!18, !10, !15, !14}
!19 = !{!6, !6, i64 0}
!20 = distinct !{!20, !21}
!21 = !{!"llvm.loop.unroll.disable"}
!22 = !{!23, !23, i64 0}
!23 = !{!"short", !7, i64 0}
!24 = distinct !{!24, !10, !14, !15}
!25 = distinct !{!25, !10}
!26 = distinct !{!26, !10}
!27 = distinct !{!27, !10, !15, !14}
!28 = distinct !{!28, !10, !14, !15}
!29 = distinct !{!29, !10}
!30 = distinct !{!30, !10, !15, !14}
!31 = distinct !{!31, !10}
!32 = distinct !{!32, !10, !15, !14}
!33 = distinct !{!33, !10}
