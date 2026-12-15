; @source: tests/e2e/src/intrinsics/frame_return_address.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/frame_return_address.c'
source_filename = "tests/e2e/src/intrinsics/frame_return_address.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%ld %ld %d\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca [64 x i32], align 16
  %2 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #8
  br label %3

3:                                                ; preds = %3, %0
  %4 = phi i64 [ 0, %0 ], [ %22, %3 ]
  %5 = add nuw nsw i64 %4, 8
  %6 = icmp samesign ult i64 %4, 56
  %7 = select i1 %6, i64 %5, i64 %4
  %8 = and i64 %7, 4294967294
  %9 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %8
  call void @llvm.prefetch.p0(ptr nonnull %9, i32 0, i32 3, i32 1)
  %10 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %4
  call void @llvm.prefetch.p0(ptr nonnull %10, i32 1, i32 1, i32 1)
  %11 = mul nuw nsw i64 %4, %4
  %12 = trunc nuw i64 %11 to i32
  store i32 %12, ptr %10, align 8, !tbaa !9
  %13 = or disjoint i64 %4, 1
  %14 = add nuw nsw i64 %4, 9
  %15 = icmp samesign ult i64 %4, 56
  %16 = select i1 %15, i64 %14, i64 %13
  %17 = and i64 %16, 4294967295
  %18 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %17
  call void @llvm.prefetch.p0(ptr nonnull %18, i32 0, i32 3, i32 1)
  %19 = getelementptr inbounds nuw [4 x i8], ptr %1, i64 %13
  call void @llvm.prefetch.p0(ptr nonnull %19, i32 1, i32 1, i32 1)
  %20 = mul nuw nsw i64 %13, %13
  %21 = trunc nuw i64 %20 to i32
  store i32 %21, ptr %19, align 4, !tbaa !9
  %22 = add nuw nsw i64 %4, 2
  %23 = icmp eq i64 %22, 64
  br i1 %23, label %24, label %3, !llvm.loop !10

24:                                               ; preds = %3
  %25 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %26 = load <2 x i32>, ptr %1, align 16, !tbaa !9
  %27 = load <2 x i32>, ptr %25, align 8, !tbaa !9
  %28 = sext <2 x i32> %26 to <2 x i64>
  %29 = sext <2 x i32> %27 to <2 x i64>
  %30 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %31 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %32 = load <2 x i32>, ptr %30, align 16, !tbaa !9
  %33 = load <2 x i32>, ptr %31, align 8, !tbaa !9
  %34 = sext <2 x i32> %32 to <2 x i64>
  %35 = sext <2 x i32> %33 to <2 x i64>
  %36 = add nsw <2 x i64> %28, %34
  %37 = add nsw <2 x i64> %29, %35
  %38 = getelementptr inbounds nuw i8, ptr %1, i64 32
  %39 = getelementptr inbounds nuw i8, ptr %1, i64 40
  %40 = load <2 x i32>, ptr %38, align 16, !tbaa !9
  %41 = load <2 x i32>, ptr %39, align 8, !tbaa !9
  %42 = sext <2 x i32> %40 to <2 x i64>
  %43 = sext <2 x i32> %41 to <2 x i64>
  %44 = add nsw <2 x i64> %36, %42
  %45 = add nsw <2 x i64> %37, %43
  %46 = getelementptr inbounds nuw i8, ptr %1, i64 48
  %47 = getelementptr inbounds nuw i8, ptr %1, i64 56
  %48 = load <2 x i32>, ptr %46, align 16, !tbaa !9
  %49 = load <2 x i32>, ptr %47, align 8, !tbaa !9
  %50 = sext <2 x i32> %48 to <2 x i64>
  %51 = sext <2 x i32> %49 to <2 x i64>
  %52 = add nsw <2 x i64> %44, %50
  %53 = add nsw <2 x i64> %45, %51
  %54 = getelementptr inbounds nuw i8, ptr %1, i64 64
  %55 = getelementptr inbounds nuw i8, ptr %1, i64 72
  %56 = load <2 x i32>, ptr %54, align 16, !tbaa !9
  %57 = load <2 x i32>, ptr %55, align 8, !tbaa !9
  %58 = sext <2 x i32> %56 to <2 x i64>
  %59 = sext <2 x i32> %57 to <2 x i64>
  %60 = add nsw <2 x i64> %52, %58
  %61 = add nsw <2 x i64> %53, %59
  %62 = getelementptr inbounds nuw i8, ptr %1, i64 80
  %63 = getelementptr inbounds nuw i8, ptr %1, i64 88
  %64 = load <2 x i32>, ptr %62, align 16, !tbaa !9
  %65 = load <2 x i32>, ptr %63, align 8, !tbaa !9
  %66 = sext <2 x i32> %64 to <2 x i64>
  %67 = sext <2 x i32> %65 to <2 x i64>
  %68 = add nsw <2 x i64> %60, %66
  %69 = add nsw <2 x i64> %61, %67
  %70 = getelementptr inbounds nuw i8, ptr %1, i64 96
  %71 = getelementptr inbounds nuw i8, ptr %1, i64 104
  %72 = load <2 x i32>, ptr %70, align 16, !tbaa !9
  %73 = load <2 x i32>, ptr %71, align 8, !tbaa !9
  %74 = sext <2 x i32> %72 to <2 x i64>
  %75 = sext <2 x i32> %73 to <2 x i64>
  %76 = add nsw <2 x i64> %68, %74
  %77 = add nsw <2 x i64> %69, %75
  %78 = getelementptr inbounds nuw i8, ptr %1, i64 112
  %79 = getelementptr inbounds nuw i8, ptr %1, i64 120
  %80 = load <2 x i32>, ptr %78, align 16, !tbaa !9
  %81 = load <2 x i32>, ptr %79, align 8, !tbaa !9
  %82 = sext <2 x i32> %80 to <2 x i64>
  %83 = sext <2 x i32> %81 to <2 x i64>
  %84 = add <2 x i64> %76, %82
  %85 = add <2 x i64> %77, %83
  %86 = getelementptr inbounds nuw i8, ptr %1, i64 128
  %87 = getelementptr inbounds nuw i8, ptr %1, i64 136
  %88 = load <2 x i32>, ptr %86, align 16, !tbaa !9
  %89 = load <2 x i32>, ptr %87, align 8, !tbaa !9
  %90 = sext <2 x i32> %88 to <2 x i64>
  %91 = sext <2 x i32> %89 to <2 x i64>
  %92 = add <2 x i64> %84, %90
  %93 = add <2 x i64> %85, %91
  %94 = getelementptr inbounds nuw i8, ptr %1, i64 144
  %95 = getelementptr inbounds nuw i8, ptr %1, i64 152
  %96 = load <2 x i32>, ptr %94, align 16, !tbaa !9
  %97 = load <2 x i32>, ptr %95, align 8, !tbaa !9
  %98 = sext <2 x i32> %96 to <2 x i64>
  %99 = sext <2 x i32> %97 to <2 x i64>
  %100 = add <2 x i64> %92, %98
  %101 = add <2 x i64> %93, %99
  %102 = getelementptr inbounds nuw i8, ptr %1, i64 160
  %103 = getelementptr inbounds nuw i8, ptr %1, i64 168
  %104 = load <2 x i32>, ptr %102, align 16, !tbaa !9
  %105 = load <2 x i32>, ptr %103, align 8, !tbaa !9
  %106 = sext <2 x i32> %104 to <2 x i64>
  %107 = sext <2 x i32> %105 to <2 x i64>
  %108 = add <2 x i64> %100, %106
  %109 = add <2 x i64> %101, %107
  %110 = getelementptr inbounds nuw i8, ptr %1, i64 176
  %111 = getelementptr inbounds nuw i8, ptr %1, i64 184
  %112 = load <2 x i32>, ptr %110, align 16, !tbaa !9
  %113 = load <2 x i32>, ptr %111, align 8, !tbaa !9
  %114 = sext <2 x i32> %112 to <2 x i64>
  %115 = sext <2 x i32> %113 to <2 x i64>
  %116 = add <2 x i64> %108, %114
  %117 = add <2 x i64> %109, %115
  %118 = getelementptr inbounds nuw i8, ptr %1, i64 192
  %119 = getelementptr inbounds nuw i8, ptr %1, i64 200
  %120 = load <2 x i32>, ptr %118, align 16, !tbaa !9
  %121 = load <2 x i32>, ptr %119, align 8, !tbaa !9
  %122 = sext <2 x i32> %120 to <2 x i64>
  %123 = sext <2 x i32> %121 to <2 x i64>
  %124 = add <2 x i64> %116, %122
  %125 = add <2 x i64> %117, %123
  %126 = getelementptr inbounds nuw i8, ptr %1, i64 208
  %127 = getelementptr inbounds nuw i8, ptr %1, i64 216
  %128 = load <2 x i32>, ptr %126, align 16, !tbaa !9
  %129 = load <2 x i32>, ptr %127, align 8, !tbaa !9
  %130 = sext <2 x i32> %128 to <2 x i64>
  %131 = sext <2 x i32> %129 to <2 x i64>
  %132 = add <2 x i64> %124, %130
  %133 = add <2 x i64> %125, %131
  %134 = getelementptr inbounds nuw i8, ptr %1, i64 224
  %135 = getelementptr inbounds nuw i8, ptr %1, i64 232
  %136 = load <2 x i32>, ptr %134, align 16, !tbaa !9
  %137 = load <2 x i32>, ptr %135, align 8, !tbaa !9
  %138 = sext <2 x i32> %136 to <2 x i64>
  %139 = sext <2 x i32> %137 to <2 x i64>
  %140 = add <2 x i64> %132, %138
  %141 = add <2 x i64> %133, %139
  %142 = getelementptr inbounds nuw i8, ptr %1, i64 240
  %143 = getelementptr inbounds nuw i8, ptr %1, i64 248
  %144 = load <2 x i32>, ptr %142, align 16, !tbaa !9
  %145 = load <2 x i32>, ptr %143, align 8, !tbaa !9
  %146 = sext <2 x i32> %144 to <2 x i64>
  %147 = sext <2 x i32> %145 to <2 x i64>
  %148 = add <2 x i64> %140, %146
  %149 = add <2 x i64> %141, %147
  %150 = add <2 x i64> %149, %148
  %151 = tail call i64 @llvm.vector.reduce.add.v2i64(<2 x i64> %150)
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #8
  call fastcc void @inner(ptr noundef %2)
  %152 = tail call fastcc i64 @callee()
  %153 = load ptr, ptr %2, align 8, !tbaa !12
  %154 = icmp ne ptr %153, null
  %155 = zext i1 %154 to i32
  %156 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %151, i64 noundef %152, i32 noundef %155)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #8
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #8
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @llvm.prefetch.p0(ptr readonly captures(none), i32 immarg range(i32 0, 2), i32 immarg range(i32 0, 4), i32 immarg range(i32 0, 2)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable
define internal fastcc void @inner(ptr nofree noundef nonnull writeonly captures(none) initializes((0, 8)) %0) unnamed_addr #3 {
  %2 = tail call ptr @llvm.frameaddress.p0(i32 0)
  store ptr %2, ptr %0, align 8, !tbaa !12
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc range(i64 0, 8) i64 @callee() unnamed_addr #5 {
  %1 = tail call fastcc ptr @frame0()
  %2 = tail call ptr @llvm.frameaddress.p0(i32 0)
  %3 = tail call fastcc ptr @frame1()
  %4 = tail call fastcc ptr @ret0()
  %5 = icmp ult ptr %1, %2
  %6 = zext i1 %5 to i64
  %7 = icmp eq ptr %3, %2
  %8 = select i1 %7, i64 2, i64 0
  %9 = or disjoint i64 %8, %6
  %10 = icmp eq ptr %4, null
  %11 = select i1 %10, i64 0, i64 4
  %12 = or disjoint i64 %9, %11
  ret i64 %12
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.frameaddress.p0(i32 immarg) #6

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc ptr @frame0() unnamed_addr #5 {
  %1 = tail call ptr @llvm.frameaddress.p0(i32 0)
  ret ptr %1
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc ptr @frame1() unnamed_addr #5 {
  %1 = tail call ptr @llvm.frameaddress.p0(i32 1)
  ret ptr %1
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable
define internal fastcc ptr @ret0() unnamed_addr #5 {
  %1 = tail call ptr @llvm.returnaddress.p0(i32 0)
  ret ptr %1
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.returnaddress.p0(i32 immarg) #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.add.v2i64(<2 x i64>) #7

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #3 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(argmem: write) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(none) }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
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
!9 = !{!6, !6, i64 0}
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.mustprogress"}
!12 = !{!13, !13, i64 0}
!13 = !{!"any pointer", !7, i64 0}
