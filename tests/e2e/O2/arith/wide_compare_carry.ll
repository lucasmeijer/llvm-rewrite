; @source: tests/e2e/src/arith/wide_compare_carry.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/wide_compare_carry.c'
source_filename = "tests/e2e/src/arith/wide_compare_carry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [28 x i8] c"compares and carries: %llx\0A\00", align 1
@__const.main.a = private unnamed_addr constant [4 x i64] [i64 -1, i64 -1, i64 5, i64 0], align 16
@__const.main.b = private unnamed_addr constant [4 x i64] [i64 1, i64 0, i64 -1, i64 7], align 16
@.str.1 = private unnamed_addr constant [27 x i8] c"add4: %llx %llx %llx %llx\0A\00", align 1
@.str.2 = private unnamed_addr constant [27 x i8] c"sub4: %llx %llx %llx %llx\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca [7 x i64], align 16
  %2 = alloca i32, align 4
  %3 = alloca [4 x i64], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #8
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(56) %1, i8 0, i64 16, i1 false)
  %4 = getelementptr inbounds nuw i8, ptr %1, i64 8
  store i64 1, ptr %4, align 8
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 16
  store i64 2, ptr %5, align 16
  %6 = getelementptr inbounds nuw i8, ptr %1, i64 24
  store i64 9223372036854775807, ptr %6, align 8
  %7 = getelementptr inbounds nuw i8, ptr %1, i64 32
  store i64 -9223372036854775808, ptr %7, align 16
  %8 = getelementptr inbounds nuw i8, ptr %1, i64 40
  store i64 -1, ptr %8, align 8
  %9 = getelementptr inbounds nuw i8, ptr %1, i64 48
  store i64 81985529216486895, ptr %9, align 16
  br label %10

10:                                               ; preds = %0, %46
  %11 = phi i64 [ 0, %0 ], [ %47, %46 ]
  %12 = phi i64 [ 0, %0 ], [ %90, %46 ]
  %13 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %11
  %14 = load i64, ptr %13, align 8, !tbaa !9
  %15 = zext i64 %14 to i128
  %16 = shl nuw i128 %15, 64
  %17 = and i64 %14, 255
  br label %33

18:                                               ; preds = %46
  %19 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %90)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #8
  call fastcc void @add4(ptr noundef %3, ptr noundef @__const.main.a, ptr noundef @__const.main.b)
  %20 = getelementptr inbounds nuw i8, ptr %3, i64 24
  %21 = load i64, ptr %20, align 8, !tbaa !9
  %22 = getelementptr inbounds nuw i8, ptr %3, i64 16
  %23 = load i64, ptr %22, align 16, !tbaa !9
  %24 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %25 = load i64, ptr %24, align 8, !tbaa !9
  %26 = load i64, ptr %3, align 16, !tbaa !9
  %27 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %21, i64 noundef %23, i64 noundef %25, i64 noundef %26)
  call fastcc void @sub4(ptr noundef %3, ptr noundef @__const.main.b, ptr noundef @__const.main.a)
  %28 = load i64, ptr %20, align 8, !tbaa !9
  %29 = load i64, ptr %22, align 16, !tbaa !9
  %30 = load i64, ptr %24, align 8, !tbaa !9
  %31 = load i64, ptr %3, align 16, !tbaa !9
  %32 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i64 noundef %28, i64 noundef %29, i64 noundef %30, i64 noundef %31)
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #8
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #8
  ret i32 0

33:                                               ; preds = %10, %49
  %34 = phi i64 [ 0, %10 ], [ %50, %49 ]
  %35 = phi i64 [ %12, %10 ], [ %90, %49 ]
  %36 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %34
  %37 = load i64, ptr %36, align 8, !tbaa !9
  %38 = zext i64 %37 to i128
  %39 = or disjoint i128 %16, %38
  %40 = shl nuw i128 %38, 64
  %41 = and i64 %37, 255
  %42 = tail call fastcc i32 @cmp72(i64 noundef %37, i64 noundef %17, i64 noundef %37, i64 noundef %17)
  %43 = zext nneg i32 %42 to i64
  %44 = tail call fastcc i32 @kcmp128(i128 noundef %39)
  %45 = zext nneg i32 %44 to i64
  br label %52

46:                                               ; preds = %49
  %47 = add nuw nsw i64 %11, 1
  %48 = icmp eq i64 %47, 7
  br i1 %48, label %18, label %10, !llvm.loop !11

49:                                               ; preds = %52
  %50 = add nuw nsw i64 %34, 1
  %51 = icmp eq i64 %50, 7
  br i1 %51, label %46, label %33, !llvm.loop !13

52:                                               ; preds = %33, %52
  %53 = phi i64 [ 0, %33 ], [ %91, %52 ]
  %54 = phi i64 [ %35, %33 ], [ %90, %52 ]
  %55 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %53
  %56 = load i64, ptr %55, align 8, !tbaa !9
  %57 = zext i64 %56 to i128
  %58 = or disjoint i128 %40, %57
  %59 = mul i64 %54, 31
  %60 = tail call fastcc i32 @cmp72(i64 noundef %37, i64 noundef %17, i64 noundef %56, i64 noundef %41)
  %61 = zext nneg i32 %60 to i64
  %62 = add i64 %59, %61
  %63 = mul i64 %62, 31
  %64 = add i64 %63, %43
  %65 = mul i64 %64, 31
  %66 = tail call fastcc i32 @cmp128(i128 noundef %39, i128 noundef %58)
  %67 = zext nneg i32 %66 to i64
  %68 = add i64 %65, %67
  %69 = mul i64 %68, 31
  %70 = tail call fastcc i32 @cmp128(i128 noundef %58, i128 noundef %58)
  %71 = zext nneg i32 %70 to i64
  %72 = add i64 %69, %71
  %73 = mul i64 %72, 31
  %74 = add i64 %73, %45
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #8
  %75 = mul i64 %74, 31
  %76 = trunc nuw nsw i64 %53 to i32
  %77 = and i32 %76, 1
  %78 = call fastcc i64 @addc(i64 noundef %14, i64 noundef %37, i32 noundef %77, ptr noundef %2)
  %79 = add i64 %75, %78
  %80 = mul i64 %79, 31
  %81 = load i32, ptr %2, align 4, !tbaa !14
  %82 = sext i32 %81 to i64
  %83 = add i64 %80, %82
  %84 = mul i64 %83, 31
  %85 = call fastcc i64 @subb(i64 noundef %14, i64 noundef %37, i32 noundef %77, ptr noundef %2)
  %86 = add i64 %84, %85
  %87 = mul i64 %86, 31
  %88 = load i32, ptr %2, align 4, !tbaa !14
  %89 = sext i32 %88 to i64
  %90 = add i64 %87, %89
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #8
  %91 = add nuw nsw i64 %53, 1
  %92 = icmp eq i64 %91, 7
  br i1 %92, label %49, label %52, !llvm.loop !15
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc range(i32 0, 29525) i32 @cmp72(i64 noundef %0, i64 noundef range(i64 0, 256) %1, i64 noundef %2, i64 noundef range(i64 0, 256) %3) unnamed_addr #3 {
  %5 = zext nneg i64 %1 to i72
  %6 = shl nuw i72 %5, 64
  %7 = zext i64 %0 to i72
  %8 = or disjoint i72 %6, %7
  %9 = zext nneg i64 %3 to i72
  %10 = shl nuw i72 %9, 64
  %11 = zext i64 %2 to i72
  %12 = or disjoint i72 %10, %11
  %13 = icmp eq i72 %8, %12
  %14 = select i1 %13, i32 3, i32 0
  %15 = icmp ne i72 %8, %12
  %16 = zext i1 %15 to i32
  %17 = add nuw nsw i32 %14, %16
  %18 = mul nuw nsw i32 %17, 3
  %19 = icmp ult i72 %8, %12
  %20 = zext i1 %19 to i32
  %21 = add nuw nsw i32 %18, %20
  %22 = mul nuw nsw i32 %21, 3
  %23 = icmp ule i72 %8, %12
  %24 = zext i1 %23 to i32
  %25 = add nuw nsw i32 %22, %24
  %26 = mul nuw nsw i32 %25, 3
  %27 = icmp ugt i72 %8, %12
  %28 = zext i1 %27 to i32
  %29 = add nuw nsw i32 %26, %28
  %30 = mul nuw nsw i32 %29, 3
  %31 = icmp uge i72 %8, %12
  %32 = zext i1 %31 to i32
  %33 = add nuw nsw i32 %30, %32
  %34 = mul nuw nsw i32 %33, 3
  %35 = icmp slt i72 %8, %12
  %36 = zext i1 %35 to i32
  %37 = add nuw nsw i32 %34, %36
  %38 = mul nuw nsw i32 %37, 3
  %39 = icmp sle i72 %8, %12
  %40 = zext i1 %39 to i32
  %41 = add nuw nsw i32 %38, %40
  %42 = mul nuw nsw i32 %41, 3
  %43 = icmp sgt i72 %8, %12
  %44 = zext i1 %43 to i32
  %45 = add nuw nsw i32 %42, %44
  %46 = mul nuw nsw i32 %45, 3
  %47 = icmp sge i72 %8, %12
  %48 = zext i1 %47 to i32
  %49 = add nuw nsw i32 %46, %48
  ret i32 %49
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc range(i32 0, 29525) i32 @cmp128(i128 noundef %0, i128 noundef %1) unnamed_addr #3 {
  %3 = icmp eq i128 %0, %1
  %4 = select i1 %3, i32 3, i32 0
  %5 = icmp ne i128 %0, %1
  %6 = zext i1 %5 to i32
  %7 = add nuw nsw i32 %4, %6
  %8 = mul nuw nsw i32 %7, 3
  %9 = icmp ult i128 %0, %1
  %10 = zext i1 %9 to i32
  %11 = add nuw nsw i32 %8, %10
  %12 = mul nuw nsw i32 %11, 3
  %13 = icmp ule i128 %0, %1
  %14 = zext i1 %13 to i32
  %15 = add nuw nsw i32 %12, %14
  %16 = mul nuw nsw i32 %15, 3
  %17 = icmp ugt i128 %0, %1
  %18 = zext i1 %17 to i32
  %19 = add nuw nsw i32 %16, %18
  %20 = mul nuw nsw i32 %19, 3
  %21 = icmp uge i128 %0, %1
  %22 = zext i1 %21 to i32
  %23 = add nuw nsw i32 %20, %22
  %24 = mul nuw nsw i32 %23, 3
  %25 = icmp slt i128 %0, %1
  %26 = zext i1 %25 to i32
  %27 = add nuw nsw i32 %24, %26
  %28 = mul nuw nsw i32 %27, 3
  %29 = icmp sle i128 %0, %1
  %30 = zext i1 %29 to i32
  %31 = add nuw nsw i32 %28, %30
  %32 = mul nuw nsw i32 %31, 3
  %33 = icmp sgt i128 %0, %1
  %34 = zext i1 %33 to i32
  %35 = add nuw nsw i32 %32, %34
  %36 = mul nuw nsw i32 %35, 3
  %37 = icmp sge i128 %0, %1
  %38 = zext i1 %37 to i32
  %39 = add nuw nsw i32 %36, %38
  ret i32 %39
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc range(i32 0, 29525) i32 @kcmp128(i128 noundef %0) unnamed_addr #3 {
  %2 = icmp ult i128 %0, 18446744073709551616
  %3 = select i1 %2, i32 3, i32 0
  %4 = icmp ult i128 %0, 18446744073709551617
  %5 = zext i1 %4 to i32
  %6 = add nuw nsw i32 %3, %5
  %7 = mul nuw nsw i32 %6, 3
  %8 = icmp ugt i128 %0, 18446744073709551616
  %9 = zext i1 %8 to i32
  %10 = add nuw nsw i32 %7, %9
  %11 = mul nuw nsw i32 %10, 3
  %12 = icmp ugt i128 %0, 18446744073709551615
  %13 = zext i1 %12 to i32
  %14 = add nuw nsw i32 %11, %13
  %15 = mul nuw nsw i32 %14, 3
  %16 = lshr i128 %0, 127
  %17 = trunc nuw nsw i128 %16 to i32
  %18 = add nuw nsw i32 %15, %17
  %19 = mul nuw nsw i32 %18, 3
  %20 = icmp sgt i128 %0, -1
  %21 = zext i1 %20 to i32
  %22 = add nuw nsw i32 %19, %21
  %23 = mul nuw nsw i32 %22, 3
  %24 = icmp eq i128 %0, -1
  %25 = zext i1 %24 to i32
  %26 = add nuw nsw i32 %23, %25
  %27 = mul nuw nsw i32 %26, 3
  %28 = icmp sgt i128 %0, 100
  %29 = zext i1 %28 to i32
  %30 = add nuw nsw i32 %27, %29
  %31 = mul nuw nsw i32 %30, 3
  %32 = icmp ult i128 %0, 5
  %33 = zext i1 %32 to i32
  %34 = add nuw nsw i32 %31, %33
  %35 = mul nuw nsw i32 %34, 3
  %36 = icmp ugt i128 %0, 4
  %37 = zext i1 %36 to i32
  %38 = add nuw nsw i32 %35, %37
  ret i32 %38
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable
define internal fastcc noundef i64 @addc(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr nofree noundef nonnull writeonly captures(none) initializes((0, 4)) %3) unnamed_addr #4 {
  %5 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %0, i64 %1)
  %6 = extractvalue { i64, i1 } %5, 1
  %7 = extractvalue { i64, i1 } %5, 0
  %8 = sext i32 %2 to i64
  %9 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %7, i64 %8)
  %10 = extractvalue { i64, i1 } %9, 1
  %11 = extractvalue { i64, i1 } %9, 0
  %12 = or i1 %6, %10
  %13 = zext i1 %12 to i32
  store i32 %13, ptr %3, align 4, !tbaa !14
  ret i64 %11
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable
define internal fastcc noundef i64 @subb(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr nofree noundef nonnull writeonly captures(none) initializes((0, 4)) %3) unnamed_addr #4 {
  %5 = tail call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %0, i64 %1)
  %6 = extractvalue { i64, i1 } %5, 1
  %7 = extractvalue { i64, i1 } %5, 0
  %8 = sext i32 %2 to i64
  %9 = tail call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %7, i64 %8)
  %10 = extractvalue { i64, i1 } %9, 1
  %11 = extractvalue { i64, i1 } %9, 0
  %12 = or i1 %6, %10
  %13 = zext i1 %12 to i32
  store i32 %13, ptr %3, align 4, !tbaa !14
  ret i64 %11
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable
define internal fastcc void @add4(ptr nofree noundef nonnull writeonly captures(none) initializes((0, 32)) %0, ptr nofree noundef nonnull readonly captures(none) %1, ptr nofree noundef nonnull readonly captures(none) %2) unnamed_addr #6 {
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #8
  %5 = load i64, ptr %1, align 8, !tbaa !9
  %6 = load i64, ptr %2, align 8, !tbaa !9
  %7 = call fastcc i64 @addc(i64 noundef %5, i64 noundef %6, i32 noundef 0, ptr noundef %4)
  store i64 %7, ptr %0, align 8, !tbaa !9
  %8 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %9 = load i64, ptr %8, align 8, !tbaa !9
  %10 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %11 = load i64, ptr %10, align 8, !tbaa !9
  %12 = load i32, ptr %4, align 4, !tbaa !14
  %13 = call fastcc i64 @addc(i64 noundef %9, i64 noundef %11, i32 noundef %12, ptr noundef %4)
  %14 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i64 %13, ptr %14, align 8, !tbaa !9
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load i64, ptr %15, align 8, !tbaa !9
  %17 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %18 = load i64, ptr %17, align 8, !tbaa !9
  %19 = load i32, ptr %4, align 4, !tbaa !14
  %20 = call fastcc i64 @addc(i64 noundef %16, i64 noundef %18, i32 noundef %19, ptr noundef %4)
  %21 = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i64 %20, ptr %21, align 8, !tbaa !9
  %22 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %23 = load i64, ptr %22, align 8, !tbaa !9
  %24 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %25 = load i64, ptr %24, align 8, !tbaa !9
  %26 = load i32, ptr %4, align 4, !tbaa !14
  %27 = call fastcc i64 @addc(i64 noundef %23, i64 noundef %25, i32 noundef %26, ptr noundef %4)
  %28 = getelementptr inbounds nuw i8, ptr %0, i64 24
  store i64 %27, ptr %28, align 8, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #8
  ret void
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable
define internal fastcc void @sub4(ptr nofree noundef nonnull writeonly captures(none) initializes((0, 32)) %0, ptr nofree noundef nonnull readonly captures(none) %1, ptr nofree noundef nonnull readonly captures(none) %2) unnamed_addr #6 {
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #8
  %5 = load i64, ptr %1, align 8, !tbaa !9
  %6 = load i64, ptr %2, align 8, !tbaa !9
  %7 = call fastcc i64 @subb(i64 noundef %5, i64 noundef %6, i32 noundef 0, ptr noundef %4)
  store i64 %7, ptr %0, align 8, !tbaa !9
  %8 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %9 = load i64, ptr %8, align 8, !tbaa !9
  %10 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %11 = load i64, ptr %10, align 8, !tbaa !9
  %12 = load i32, ptr %4, align 4, !tbaa !14
  %13 = call fastcc i64 @subb(i64 noundef %9, i64 noundef %11, i32 noundef %12, ptr noundef %4)
  %14 = getelementptr inbounds nuw i8, ptr %0, i64 8
  store i64 %13, ptr %14, align 8, !tbaa !9
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load i64, ptr %15, align 8, !tbaa !9
  %17 = getelementptr inbounds nuw i8, ptr %2, i64 16
  %18 = load i64, ptr %17, align 8, !tbaa !9
  %19 = load i32, ptr %4, align 4, !tbaa !14
  %20 = call fastcc i64 @subb(i64 noundef %16, i64 noundef %18, i32 noundef %19, ptr noundef %4)
  %21 = getelementptr inbounds nuw i8, ptr %0, i64 16
  store i64 %20, ptr %21, align 8, !tbaa !9
  %22 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %23 = load i64, ptr %22, align 8, !tbaa !9
  %24 = getelementptr inbounds nuw i8, ptr %2, i64 24
  %25 = load i64, ptr %24, align 8, !tbaa !9
  %26 = load i32, ptr %4, align 4, !tbaa !14
  %27 = call fastcc i64 @subb(i64 noundef %23, i64 noundef %25, i32 noundef %26, ptr noundef %4)
  %28 = getelementptr inbounds nuw i8, ptr %0, i64 24
  store i64 %27, ptr %28, align 8, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #8
  ret void
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #7

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #7

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: readwrite) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nounwind }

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
!10 = !{!"long long", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = distinct !{!13, !12}
!14 = !{!6, !6, i64 0}
!15 = distinct !{!15, !12}
