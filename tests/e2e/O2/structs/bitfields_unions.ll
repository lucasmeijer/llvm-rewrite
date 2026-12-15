; @source: tests/e2e/src/structs/bitfields_unions.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/bitfields_unions.c'
source_filename = "tests/e2e/src/structs/bitfields_unions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.Inner = type { i16, [3 x i8] }

@.str = private unnamed_addr constant [29 x i8] c"%u %d %u %d %llu %lld %u %u\0A\00", align 1
@.str.1 = private unnamed_addr constant [11 x i8] c"sizeof %u\0A\00", align 1
@.str.2 = private unnamed_addr constant [24 x i8] c"%d %02x %02x %04x %04x\0A\00", align 1
@.str.3 = private unnamed_addr constant [6 x i8] c"%08x\0A\00", align 1
@.str.4 = private unnamed_addr constant [13 x i8] c"%u %u %d %d\0A\00", align 1
@.str.5 = private unnamed_addr constant [20 x i8] c"%d %lld %08x %d %s\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca %struct.Inner, align 2
  br label %14

2:                                                ; preds = %14
  %3 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 16)
  %4 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef -559038737, i32 noundef 239, i32 noundef 222, i32 noundef 48879, i32 noundef 57005)
  %5 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i32 noundef 573772271)
  %6 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, i32 noundef -2147483646, i32 noundef -2147483647, i32 noundef 2, i32 noundef -128)
  %7 = getelementptr inbounds nuw i8, ptr %1, i64 2
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #3
  store i16 100, ptr %1, align 2, !tbaa !9
  store i8 97, ptr %7, align 2
  %8 = getelementptr inbounds nuw i8, ptr %1, i64 3
  store i8 66, ptr %8, align 1
  %9 = getelementptr inbounds nuw i8, ptr %1, i64 4
  store i16 0, ptr %9, align 2
  %10 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 3, i64 noundef 8589934592, i32 noundef 16909060, i32 noundef 100, ptr noundef nonnull %7)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #3
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #3
  store i16 401, ptr %1, align 2, !tbaa !9
  store i8 98, ptr %7, align 2
  store i8 69, ptr %8, align 1
  store i16 0, ptr %9, align 2
  %11 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 12, i64 noundef 34359738368, i32 noundef 67636240, i32 noundef 401, ptr noundef nonnull %7)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #3
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #3
  store i16 302, ptr %1, align 2, !tbaa !9
  store i8 99, ptr %7, align 2
  store i8 68, ptr %8, align 1
  store i16 0, ptr %9, align 2
  %12 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 9, i64 noundef 25769803776, i32 noundef 50727180, i32 noundef 302, ptr noundef nonnull %7)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #3
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #3
  store i16 200, ptr %1, align 2, !tbaa !9
  store i8 97, ptr %7, align 2
  store i8 67, ptr %8, align 1
  store i16 0, ptr %9, align 2
  %13 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 6, i64 noundef 17179869184, i32 noundef 33818120, i32 noundef 200, ptr noundef nonnull %7)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #3
  ret i32 0

14:                                               ; preds = %0, %14
  %15 = phi i64 [ 0, %0 ], [ %68, %14 ]
  %16 = phi i64 [ 0, %0 ], [ %35, %14 ]
  %17 = phi i64 [ 0, %0 ], [ %46, %14 ]
  %18 = add i64 %16, 10
  %19 = and i64 %18, 14
  %20 = and i64 %16, -2305843009213693951
  %21 = add i64 %16, 176
  %22 = and i64 %21, 2032
  %23 = lshr i64 %16, 11
  %24 = mul i64 %23, 6144
  %25 = add i64 %24, 14336
  %26 = and i64 %25, 16775168
  %27 = lshr i64 %16, 24
  %28 = mul i64 %27, 83886080
  %29 = add i64 %28, 207114731520
  %30 = and i64 %29, 2305843009196916736
  %31 = or disjoint i64 %22, %20
  %32 = or disjoint i64 %31, %30
  %33 = or disjoint i64 %32, %19
  %34 = or disjoint i64 %33, %26
  %35 = xor i64 %34, 1
  %36 = add nuw nsw i64 %17, 133439951
  %37 = and i64 %36, 134217727
  %38 = and i64 %17, -2195265159168
  %39 = add nuw nsw i64 %17, 402653184
  %40 = and i64 %39, 402653184
  %41 = or disjoint i64 %37, %40
  %42 = mul i64 %15, 158913789952
  %43 = xor i64 %42, %17
  %44 = and i64 %43, 2194728288256
  %45 = or disjoint i64 %44, %38
  %46 = or disjoint i64 %41, %45
  %47 = trunc i64 %35 to i32
  %48 = and i32 %47, 1
  %49 = shl nuw i64 %19, 60
  %50 = ashr exact i64 %49, 61
  %51 = trunc nsw i64 %50 to i32
  %52 = trunc i64 %21 to i32
  %53 = lshr i32 %52, 4
  %54 = and i32 %53, 127
  %55 = shl nuw i64 %26, 40
  %56 = ashr exact i64 %55, 51
  %57 = trunc nsw i64 %56 to i32
  %58 = lshr exact i64 %29, 24
  %59 = and i64 %58, 137438953471
  %60 = shl i64 %36, 37
  %61 = ashr exact i64 %60, 37
  %62 = trunc i64 %39 to i32
  %63 = lshr i32 %62, 27
  %64 = and i32 %63, 3
  %65 = lshr i64 %45, 32
  %66 = trunc nuw nsw i64 %65 to i32
  %67 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %48, i32 noundef %51, i32 noundef %54, i32 noundef %57, i64 noundef %59, i64 noundef %61, i32 noundef %64, i32 noundef %66)
  %68 = add nuw nsw i64 %15, 1
  %69 = icmp eq i64 %68, 20
  br i1 %69, label %2, label %14, !llvm.loop !11
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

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
!10 = !{!"short", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
