; @source: tests/function/src/abi/varargs_int.c
; @llc: -O2
; @driver: tests/function/src/abi/varargs_int.driver.c
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/varargs_int.c'
source_filename = "tests/function/src/abi/varargs_int.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: nofree norecurse nosync nounwind uwtable
define dso_local i64 @vsum_l(i32 noundef %0, ...) local_unnamed_addr #0 {
  %2 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #5
  call void @llvm.va_start.p0(ptr nonnull %2)
  %3 = icmp sgt i32 %0, 0
  br i1 %3, label %4, label %33

4:                                                ; preds = %1
  %5 = load i32, ptr %2, align 16
  %6 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %8 = load ptr, ptr %7, align 16
  %9 = load ptr, ptr %6, align 8
  %10 = and i32 %0, 1
  %11 = icmp eq i32 %0, 1
  br i1 %11, label %16, label %12

12:                                               ; preds = %4
  %13 = and i32 %0, 2147483646
  br label %35

14:                                               ; preds = %62
  %15 = icmp eq i32 %10, 0
  br i1 %15, label %33, label %16

16:                                               ; preds = %14, %4
  %17 = phi ptr [ %9, %4 ], [ %63, %14 ]
  %18 = phi i64 [ 0, %4 ], [ %67, %14 ]
  %19 = phi i32 [ %5, %4 ], [ %64, %14 ]
  %20 = trunc i32 %0 to i1
  call void @llvm.assume(i1 %20)
  %21 = mul nsw i64 %18, 3
  %22 = icmp ult i32 %19, 41
  br i1 %22, label %25, label %23

23:                                               ; preds = %16
  %24 = getelementptr i8, ptr %17, i64 8
  store ptr %24, ptr %6, align 8
  br label %29

25:                                               ; preds = %16
  %26 = zext nneg i32 %19 to i64
  %27 = getelementptr i8, ptr %8, i64 %26
  %28 = add nuw nsw i32 %19, 8
  store i32 %28, ptr %2, align 16
  br label %29

29:                                               ; preds = %25, %23
  %30 = phi ptr [ %27, %25 ], [ %17, %23 ]
  %31 = load i64, ptr %30, align 8, !tbaa !9
  %32 = add nsw i64 %31, %21
  br label %33

33:                                               ; preds = %29, %14, %1
  %34 = phi i64 [ 0, %1 ], [ %67, %14 ], [ %32, %29 ]
  call void @llvm.va_end.p0(ptr nonnull %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #5
  ret i64 %34

35:                                               ; preds = %62, %12
  %36 = phi ptr [ %9, %12 ], [ %63, %62 ]
  %37 = phi i64 [ 0, %12 ], [ %67, %62 ]
  %38 = phi i32 [ %5, %12 ], [ %64, %62 ]
  %39 = phi i32 [ 0, %12 ], [ %68, %62 ]
  %40 = mul nsw i64 %37, 3
  %41 = icmp ult i32 %38, 41
  br i1 %41, label %42, label %46

42:                                               ; preds = %35
  %43 = zext nneg i32 %38 to i64
  %44 = getelementptr i8, ptr %8, i64 %43
  %45 = add nuw nsw i32 %38, 8
  store i32 %45, ptr %2, align 16
  br label %48

46:                                               ; preds = %35
  %47 = getelementptr i8, ptr %36, i64 8
  store ptr %47, ptr %6, align 8
  br label %48

48:                                               ; preds = %46, %42
  %49 = phi ptr [ %36, %42 ], [ %47, %46 ]
  %50 = phi i32 [ %45, %42 ], [ %38, %46 ]
  %51 = phi ptr [ %44, %42 ], [ %36, %46 ]
  %52 = load i64, ptr %51, align 8, !tbaa !9
  %53 = add nsw i64 %52, %40
  %54 = mul nsw i64 %53, 3
  %55 = icmp ult i32 %50, 41
  br i1 %55, label %58, label %56

56:                                               ; preds = %48
  %57 = getelementptr i8, ptr %49, i64 8
  store ptr %57, ptr %6, align 8
  br label %62

58:                                               ; preds = %48
  %59 = zext nneg i32 %50 to i64
  %60 = getelementptr i8, ptr %8, i64 %59
  %61 = add nuw nsw i32 %50, 8
  store i32 %61, ptr %2, align 16
  br label %62

62:                                               ; preds = %58, %56
  %63 = phi ptr [ %49, %58 ], [ %57, %56 ]
  %64 = phi i32 [ %61, %58 ], [ %50, %56 ]
  %65 = phi ptr [ %60, %58 ], [ %49, %56 ]
  %66 = load i64, ptr %65, align 8, !tbaa !9
  %67 = add nsw i64 %66, %54
  %68 = add i32 %39, 2
  %69 = icmp eq i32 %68, %13
  br i1 %69, label %14, label %35, !llvm.loop !11
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

; Function Attrs: nofree norecurse nosync nounwind uwtable
define dso_local i64 @vmix(ptr nofree noundef readonly captures(none) %0, ...) local_unnamed_addr #0 {
  %2 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #5
  call void @llvm.va_start.p0(ptr nonnull %2)
  %3 = load i32, ptr %2, align 16
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %6 = load ptr, ptr %5, align 16
  %7 = load ptr, ptr %4, align 8
  br label %8

8:                                                ; preds = %104, %1
  %9 = phi ptr [ %7, %1 ], [ %105, %104 ]
  %10 = phi i32 [ %3, %1 ], [ %106, %104 ]
  %11 = phi i64 [ 0, %1 ], [ %107, %104 ]
  %12 = phi ptr [ %0, %1 ], [ %108, %104 ]
  %13 = load i8, ptr %12, align 1, !tbaa !13
  switch i8 %13, label %104 [
    i8 0, label %14
    i8 105, label %15
    i8 117, label %31
    i8 108, label %47
    i8 112, label %62
    i8 115, label %79
  ]

14:                                               ; preds = %8
  call void @llvm.va_end.p0(ptr nonnull %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #5
  ret i64 %11

15:                                               ; preds = %8
  %16 = mul nsw i64 %11, 5
  %17 = icmp ult i32 %10, 41
  br i1 %17, label %18, label %22

18:                                               ; preds = %15
  %19 = zext nneg i32 %10 to i64
  %20 = getelementptr i8, ptr %6, i64 %19
  %21 = add nuw nsw i32 %10, 8
  store i32 %21, ptr %2, align 16
  br label %24

22:                                               ; preds = %15
  %23 = getelementptr i8, ptr %9, i64 8
  store ptr %23, ptr %4, align 8
  br label %24

24:                                               ; preds = %22, %18
  %25 = phi ptr [ %9, %18 ], [ %23, %22 ]
  %26 = phi i32 [ %21, %18 ], [ %10, %22 ]
  %27 = phi ptr [ %20, %18 ], [ %9, %22 ]
  %28 = load i32, ptr %27, align 4, !tbaa !14
  %29 = sext i32 %28 to i64
  %30 = add nsw i64 %16, %29
  br label %104

31:                                               ; preds = %8
  %32 = mul nsw i64 %11, 5
  %33 = icmp ult i32 %10, 41
  br i1 %33, label %34, label %38

34:                                               ; preds = %31
  %35 = zext nneg i32 %10 to i64
  %36 = getelementptr i8, ptr %6, i64 %35
  %37 = add nuw nsw i32 %10, 8
  store i32 %37, ptr %2, align 16
  br label %40

38:                                               ; preds = %31
  %39 = getelementptr i8, ptr %9, i64 8
  store ptr %39, ptr %4, align 8
  br label %40

40:                                               ; preds = %38, %34
  %41 = phi ptr [ %9, %34 ], [ %39, %38 ]
  %42 = phi i32 [ %37, %34 ], [ %10, %38 ]
  %43 = phi ptr [ %36, %34 ], [ %9, %38 ]
  %44 = load i32, ptr %43, align 4, !tbaa !14
  %45 = zext i32 %44 to i64
  %46 = add nsw i64 %32, %45
  br label %104

47:                                               ; preds = %8
  %48 = mul nsw i64 %11, 5
  %49 = icmp ult i32 %10, 41
  br i1 %49, label %50, label %54

50:                                               ; preds = %47
  %51 = zext nneg i32 %10 to i64
  %52 = getelementptr i8, ptr %6, i64 %51
  %53 = add nuw nsw i32 %10, 8
  store i32 %53, ptr %2, align 16
  br label %56

54:                                               ; preds = %47
  %55 = getelementptr i8, ptr %9, i64 8
  store ptr %55, ptr %4, align 8
  br label %56

56:                                               ; preds = %54, %50
  %57 = phi ptr [ %9, %50 ], [ %55, %54 ]
  %58 = phi i32 [ %53, %50 ], [ %10, %54 ]
  %59 = phi ptr [ %52, %50 ], [ %9, %54 ]
  %60 = load i64, ptr %59, align 8, !tbaa !9
  %61 = add nsw i64 %60, %48
  br label %104

62:                                               ; preds = %8
  %63 = mul nsw i64 %11, 5
  %64 = icmp ult i32 %10, 41
  br i1 %64, label %65, label %69

65:                                               ; preds = %62
  %66 = zext nneg i32 %10 to i64
  %67 = getelementptr i8, ptr %6, i64 %66
  %68 = add nuw nsw i32 %10, 8
  store i32 %68, ptr %2, align 16
  br label %71

69:                                               ; preds = %62
  %70 = getelementptr i8, ptr %9, i64 8
  store ptr %70, ptr %4, align 8
  br label %71

71:                                               ; preds = %69, %65
  %72 = phi ptr [ %9, %65 ], [ %70, %69 ]
  %73 = phi i32 [ %68, %65 ], [ %10, %69 ]
  %74 = phi ptr [ %67, %65 ], [ %9, %69 ]
  %75 = load ptr, ptr %74, align 8, !tbaa !15
  %76 = load i32, ptr %75, align 4, !tbaa !14
  %77 = sext i32 %76 to i64
  %78 = add nsw i64 %63, %77
  br label %104

79:                                               ; preds = %8
  %80 = icmp ult i32 %10, 41
  br i1 %80, label %81, label %85

81:                                               ; preds = %79
  %82 = zext nneg i32 %10 to i64
  %83 = getelementptr i8, ptr %6, i64 %82
  %84 = add nuw nsw i32 %10, 8
  store i32 %84, ptr %2, align 16
  br label %87

85:                                               ; preds = %79
  %86 = getelementptr i8, ptr %9, i64 8
  store ptr %86, ptr %4, align 8
  br label %87

87:                                               ; preds = %85, %81
  %88 = phi ptr [ %9, %81 ], [ %86, %85 ]
  %89 = phi i32 [ %84, %81 ], [ %10, %85 ]
  %90 = phi ptr [ %83, %81 ], [ %9, %85 ]
  %91 = load ptr, ptr %90, align 8, !tbaa !18
  %92 = load i8, ptr %91, align 1, !tbaa !13
  %93 = icmp eq i8 %92, 0
  br i1 %93, label %104, label %94

94:                                               ; preds = %87, %94
  %95 = phi i8 [ %102, %94 ], [ %92, %87 ]
  %96 = phi ptr [ %99, %94 ], [ %91, %87 ]
  %97 = phi i64 [ %101, %94 ], [ %11, %87 ]
  %98 = mul nsw i64 %97, 5
  %99 = getelementptr inbounds nuw i8, ptr %96, i64 1
  %100 = sext i8 %95 to i64
  %101 = add nsw i64 %98, %100
  %102 = load i8, ptr %99, align 1, !tbaa !13
  %103 = icmp eq i8 %102, 0
  br i1 %103, label %104, label %94, !llvm.loop !20

104:                                              ; preds = %94, %87, %8, %24, %56, %71, %40
  %105 = phi ptr [ %25, %24 ], [ %41, %40 ], [ %57, %56 ], [ %72, %71 ], [ %9, %8 ], [ %88, %87 ], [ %88, %94 ]
  %106 = phi i32 [ %26, %24 ], [ %42, %40 ], [ %58, %56 ], [ %73, %71 ], [ %10, %8 ], [ %89, %87 ], [ %89, %94 ]
  %107 = phi i64 [ %30, %24 ], [ %46, %40 ], [ %61, %56 ], [ %78, %71 ], [ %11, %8 ], [ %11, %87 ], [ %101, %94 ]
  %108 = getelementptr inbounds nuw i8, ptr %12, i64 1
  br label %8, !llvm.loop !21
}

; Function Attrs: nofree norecurse nosync nounwind uwtable
define dso_local i64 @vtwice(i32 noundef %0, ...) local_unnamed_addr #0 {
  %2 = alloca [1 x %struct.__va_list_tag], align 16
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #5
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #5
  call void @llvm.va_start.p0(ptr nonnull %2)
  call void @llvm.va_copy.p0(ptr nonnull %3, ptr nonnull %2)
  %4 = icmp sgt i32 %0, 0
  br i1 %4, label %5, label %101

5:                                                ; preds = %1
  %6 = load i32, ptr %2, align 16
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %8 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %9 = load ptr, ptr %8, align 16
  %10 = load ptr, ptr %7, align 8
  %11 = add nsw i32 %0, -1
  %12 = and i32 %0, 1
  %13 = icmp eq i32 %11, 0
  br i1 %13, label %18, label %14

14:                                               ; preds = %5
  %15 = and i32 %0, 2147483646
  br label %46

16:                                               ; preds = %71
  %17 = icmp eq i32 %12, 0
  br i1 %17, label %34, label %18

18:                                               ; preds = %16, %5
  %19 = phi ptr [ %10, %5 ], [ %72, %16 ]
  %20 = phi i64 [ 0, %5 ], [ %76, %16 ]
  %21 = phi i32 [ %6, %5 ], [ %73, %16 ]
  %22 = trunc i32 %0 to i1
  call void @llvm.assume(i1 %22)
  %23 = icmp ult i32 %21, 41
  br i1 %23, label %26, label %24

24:                                               ; preds = %18
  %25 = getelementptr i8, ptr %19, i64 8
  store ptr %25, ptr %7, align 8
  br label %30

26:                                               ; preds = %18
  %27 = zext nneg i32 %21 to i64
  %28 = getelementptr i8, ptr %9, i64 %27
  %29 = add nuw nsw i32 %21, 8
  store i32 %29, ptr %2, align 16
  br label %30

30:                                               ; preds = %26, %24
  %31 = phi ptr [ %28, %26 ], [ %19, %24 ]
  %32 = load i64, ptr %31, align 8, !tbaa !9
  %33 = add nsw i64 %32, %20
  br label %34

34:                                               ; preds = %16, %30
  %35 = phi i64 [ %76, %16 ], [ %33, %30 ]
  %36 = mul nsw i64 %35, 1000
  %37 = load i32, ptr %3, align 16
  %38 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %39 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %40 = load ptr, ptr %39, align 16
  %41 = load ptr, ptr %38, align 8
  %42 = and i32 %0, 1
  %43 = icmp eq i32 %11, 0
  br i1 %43, label %81, label %44

44:                                               ; preds = %34
  %45 = and i32 %0, 2147483646
  br label %103

46:                                               ; preds = %71, %14
  %47 = phi ptr [ %10, %14 ], [ %72, %71 ]
  %48 = phi i64 [ 0, %14 ], [ %76, %71 ]
  %49 = phi i32 [ %6, %14 ], [ %73, %71 ]
  %50 = phi i32 [ 0, %14 ], [ %77, %71 ]
  %51 = icmp ult i32 %49, 41
  br i1 %51, label %52, label %56

52:                                               ; preds = %46
  %53 = zext nneg i32 %49 to i64
  %54 = getelementptr i8, ptr %9, i64 %53
  %55 = add nuw nsw i32 %49, 8
  store i32 %55, ptr %2, align 16
  br label %58

56:                                               ; preds = %46
  %57 = getelementptr i8, ptr %47, i64 8
  store ptr %57, ptr %7, align 8
  br label %58

58:                                               ; preds = %56, %52
  %59 = phi ptr [ %47, %52 ], [ %57, %56 ]
  %60 = phi i32 [ %55, %52 ], [ %49, %56 ]
  %61 = phi ptr [ %54, %52 ], [ %47, %56 ]
  %62 = load i64, ptr %61, align 8, !tbaa !9
  %63 = add nsw i64 %62, %48
  %64 = icmp ult i32 %60, 41
  br i1 %64, label %67, label %65

65:                                               ; preds = %58
  %66 = getelementptr i8, ptr %59, i64 8
  store ptr %66, ptr %7, align 8
  br label %71

67:                                               ; preds = %58
  %68 = zext nneg i32 %60 to i64
  %69 = getelementptr i8, ptr %9, i64 %68
  %70 = add nuw nsw i32 %60, 8
  store i32 %70, ptr %2, align 16
  br label %71

71:                                               ; preds = %67, %65
  %72 = phi ptr [ %59, %67 ], [ %66, %65 ]
  %73 = phi i32 [ %70, %67 ], [ %60, %65 ]
  %74 = phi ptr [ %69, %67 ], [ %59, %65 ]
  %75 = load i64, ptr %74, align 8, !tbaa !9
  %76 = add nsw i64 %75, %63
  %77 = add i32 %50, 2
  %78 = icmp eq i32 %77, %15
  br i1 %78, label %16, label %46, !llvm.loop !22

79:                                               ; preds = %130
  %80 = icmp eq i32 %42, 0
  br i1 %80, label %98, label %81

81:                                               ; preds = %79, %34
  %82 = phi ptr [ %41, %34 ], [ %131, %79 ]
  %83 = phi i64 [ 0, %34 ], [ %135, %79 ]
  %84 = phi i32 [ %37, %34 ], [ %132, %79 ]
  %85 = trunc i32 %0 to i1
  call void @llvm.assume(i1 %85)
  %86 = shl nsw i64 %83, 1
  %87 = icmp ult i32 %84, 41
  br i1 %87, label %90, label %88

88:                                               ; preds = %81
  %89 = getelementptr i8, ptr %82, i64 8
  store ptr %89, ptr %38, align 8
  br label %94

90:                                               ; preds = %81
  %91 = zext nneg i32 %84 to i64
  %92 = getelementptr i8, ptr %40, i64 %91
  %93 = add nuw nsw i32 %84, 8
  store i32 %93, ptr %3, align 16
  br label %94

94:                                               ; preds = %90, %88
  %95 = phi ptr [ %92, %90 ], [ %82, %88 ]
  %96 = load i64, ptr %95, align 8, !tbaa !9
  %97 = add nsw i64 %96, %86
  br label %98

98:                                               ; preds = %79, %94
  %99 = phi i64 [ %135, %79 ], [ %97, %94 ]
  %100 = add nsw i64 %99, %36
  br label %101

101:                                              ; preds = %98, %1
  %102 = phi i64 [ 0, %1 ], [ %100, %98 ]
  call void @llvm.va_end.p0(ptr nonnull %3)
  call void @llvm.va_end.p0(ptr nonnull %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #5
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #5
  ret i64 %102

103:                                              ; preds = %130, %44
  %104 = phi ptr [ %41, %44 ], [ %131, %130 ]
  %105 = phi i64 [ 0, %44 ], [ %135, %130 ]
  %106 = phi i32 [ %37, %44 ], [ %132, %130 ]
  %107 = phi i32 [ 0, %44 ], [ %136, %130 ]
  %108 = icmp ult i32 %106, 41
  br i1 %108, label %109, label %113

109:                                              ; preds = %103
  %110 = zext nneg i32 %106 to i64
  %111 = getelementptr i8, ptr %40, i64 %110
  %112 = add nuw nsw i32 %106, 8
  store i32 %112, ptr %3, align 16
  br label %115

113:                                              ; preds = %103
  %114 = getelementptr i8, ptr %104, i64 8
  store ptr %114, ptr %38, align 8
  br label %115

115:                                              ; preds = %113, %109
  %116 = phi ptr [ %104, %109 ], [ %114, %113 ]
  %117 = phi i32 [ %112, %109 ], [ %106, %113 ]
  %118 = phi ptr [ %111, %109 ], [ %104, %113 ]
  %119 = load i64, ptr %118, align 8, !tbaa !9
  %120 = shl i64 %105, 2
  %121 = shl i64 %119, 1
  %122 = add i64 %120, %121
  %123 = icmp ult i32 %117, 41
  br i1 %123, label %126, label %124

124:                                              ; preds = %115
  %125 = getelementptr i8, ptr %116, i64 8
  store ptr %125, ptr %38, align 8
  br label %130

126:                                              ; preds = %115
  %127 = zext nneg i32 %117 to i64
  %128 = getelementptr i8, ptr %40, i64 %127
  %129 = add nuw nsw i32 %117, 8
  store i32 %129, ptr %3, align 16
  br label %130

130:                                              ; preds = %126, %124
  %131 = phi ptr [ %116, %126 ], [ %125, %124 ]
  %132 = phi i32 [ %129, %126 ], [ %117, %124 ]
  %133 = phi ptr [ %128, %126 ], [ %116, %124 ]
  %134 = load i64, ptr %133, align 8, !tbaa !9
  %135 = add nsw i64 %134, %122
  %136 = add i32 %107, 2
  %137 = icmp eq i32 %136, %45
  br i1 %137, label %79, label %103, !llvm.loop !23
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #2

; Function Attrs: nofree norecurse nosync nounwind uwtable
define dso_local i64 @vforward(i32 noundef %0, ...) local_unnamed_addr #0 {
  %2 = alloca [1 x %struct.__va_list_tag], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #5
  call void @llvm.va_start.p0(ptr nonnull %2)
  %3 = icmp sgt i32 %0, 0
  br i1 %3, label %4, label %73

4:                                                ; preds = %1
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %6 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %7 = load i32, ptr %2, align 16
  %8 = zext nneg i32 %0 to i64
  %9 = load ptr, ptr %5, align 8
  %10 = load ptr, ptr %6, align 16
  %11 = and i64 %8, 1
  %12 = icmp eq i32 %0, 1
  br i1 %12, label %55, label %13

13:                                               ; preds = %4
  %14 = and i64 %8, 2147483646
  br label %15

15:                                               ; preds = %43, %13
  %16 = phi ptr [ %9, %13 ], [ %44, %43 ]
  %17 = phi i64 [ 0, %13 ], [ %50, %43 ]
  %18 = phi i32 [ %7, %13 ], [ %45, %43 ]
  %19 = phi i64 [ 0, %13 ], [ %49, %43 ]
  %20 = phi i64 [ 0, %13 ], [ %51, %43 ]
  %21 = icmp ult i32 %18, 41
  br i1 %21, label %22, label %26

22:                                               ; preds = %15
  %23 = zext nneg i32 %18 to i64
  %24 = getelementptr i8, ptr %10, i64 %23
  %25 = add nuw nsw i32 %18, 8
  store i32 %25, ptr %2, align 16
  br label %28

26:                                               ; preds = %15
  %27 = getelementptr i8, ptr %16, i64 8
  store ptr %27, ptr %5, align 8
  br label %28

28:                                               ; preds = %26, %22
  %29 = phi ptr [ %16, %22 ], [ %27, %26 ]
  %30 = phi i32 [ %25, %22 ], [ %18, %26 ]
  %31 = phi ptr [ %24, %22 ], [ %16, %26 ]
  %32 = load i64, ptr %31, align 8, !tbaa !9
  %33 = shl i64 %32, %17
  %34 = xor i64 %33, %19
  %35 = or disjoint i64 %17, 1
  %36 = icmp ult i32 %30, 41
  br i1 %36, label %39, label %37

37:                                               ; preds = %28
  %38 = getelementptr i8, ptr %29, i64 8
  store ptr %38, ptr %5, align 8
  br label %43

39:                                               ; preds = %28
  %40 = zext nneg i32 %30 to i64
  %41 = getelementptr i8, ptr %10, i64 %40
  %42 = add nuw nsw i32 %30, 8
  store i32 %42, ptr %2, align 16
  br label %43

43:                                               ; preds = %39, %37
  %44 = phi ptr [ %29, %39 ], [ %38, %37 ]
  %45 = phi i32 [ %42, %39 ], [ %30, %37 ]
  %46 = phi ptr [ %41, %39 ], [ %29, %37 ]
  %47 = load i64, ptr %46, align 8, !tbaa !9
  %48 = shl i64 %47, %35
  %49 = xor i64 %48, %34
  %50 = add nuw nsw i64 %17, 2
  %51 = add i64 %20, 2
  %52 = icmp eq i64 %51, %14
  br i1 %52, label %53, label %15, !llvm.loop !24

53:                                               ; preds = %43
  %54 = icmp eq i64 %11, 0
  br i1 %54, label %73, label %55

55:                                               ; preds = %53, %4
  %56 = phi ptr [ %9, %4 ], [ %44, %53 ]
  %57 = phi i64 [ 0, %4 ], [ %50, %53 ]
  %58 = phi i32 [ %7, %4 ], [ %45, %53 ]
  %59 = phi i64 [ 0, %4 ], [ %49, %53 ]
  %60 = trunc i32 %0 to i1
  call void @llvm.assume(i1 %60)
  %61 = icmp ult i32 %58, 41
  br i1 %61, label %64, label %62

62:                                               ; preds = %55
  %63 = getelementptr i8, ptr %56, i64 8
  store ptr %63, ptr %5, align 8
  br label %68

64:                                               ; preds = %55
  %65 = zext nneg i32 %58 to i64
  %66 = getelementptr i8, ptr %10, i64 %65
  %67 = add nuw nsw i32 %58, 8
  store i32 %67, ptr %2, align 16
  br label %68

68:                                               ; preds = %64, %62
  %69 = phi ptr [ %66, %64 ], [ %56, %62 ]
  %70 = load i64, ptr %69, align 8, !tbaa !9
  %71 = shl i64 %70, %57
  %72 = xor i64 %71, %59
  br label %73

73:                                               ; preds = %68, %53, %1
  %74 = phi i64 [ 0, %1 ], [ %49, %53 ], [ %72, %68 ]
  call void @llvm.va_end.p0(ptr nonnull %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #5
  ret i64 %74
}

; Function Attrs: nounwind uwtable
define dso_local i64 @call_driver(ptr nofree noundef readonly captures(none) %0) local_unnamed_addr #3 {
  %2 = tail call i64 (i32, ...) %0(i32 noundef 3, i64 noundef 1, i64 noundef 2, i64 noundef 3) #5
  %3 = tail call i64 (i32, ...) %0(i32 noundef 9, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef 8, i64 noundef 9) #5
  %4 = add nsw i64 %3, %2
  ret i64 %4
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #4

attributes #0 = { nofree norecurse nosync nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn }
attributes #3 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #5 = { nounwind }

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
!9 = !{!10, !10, i64 0}
!10 = !{!"long", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!7, !7, i64 0}
!14 = !{!6, !6, i64 0}
!15 = !{!16, !16, i64 0}
!16 = !{!"p1 int", !17, i64 0}
!17 = !{!"any pointer", !7, i64 0}
!18 = !{!19, !19, i64 0}
!19 = !{!"p1 omnipotent char", !17, i64 0}
!20 = distinct !{!20, !12}
!21 = distinct !{!21, !12}
!22 = distinct !{!22, !12}
!23 = distinct !{!23, !12}
!24 = distinct !{!24, !12}
