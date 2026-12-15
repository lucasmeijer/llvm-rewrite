; @source: tests/e2e/src/intrinsics/bits_sizes.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/bits_sizes.c'
source_filename = "tests/e2e/src/intrinsics/bits_sizes.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@c8 = internal unnamed_addr constant [6 x i8] c"\00\01\80\7F\FFZ", align 1
@c16 = internal unnamed_addr constant [6 x i16] [i16 0, i16 1, i16 -32768, i16 32767, i16 -1, i16 4660], align 2
@c32 = internal unnamed_addr constant [6 x i32] [i32 0, i32 1, i32 -2147483648, i32 2147483647, i32 -1, i32 305419896], align 16
@c64 = internal unnamed_addr constant [6 x i64] [i64 0, i64 1, i64 -9223372036854775808, i64 9223372036854775807, i64 -1, i64 81985529216486895], align 16
@.str = private unnamed_addr constant [15 x i8] c"%d %d %d %d | \00", align 1
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d \00", align 1
@.str.2 = private unnamed_addr constant [21 x i8] c"| %04x %08x %016llx \00", align 1
@.str.3 = private unnamed_addr constant [26 x i8] c"| %02x %04x %08x %016llx \00", align 1
@.str.4 = private unnamed_addr constant [21 x i8] c"| %08x %08x %016llx\0A\00", align 1
@.str.5 = private unnamed_addr constant [23 x i8] c"%x %d %d %lld %u %llu\0A\00", align 1
@.str.6 = private unnamed_addr constant [13 x i8] c"%d %ld %lld \00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  br label %1

1:                                                ; preds = %0, %37
  %2 = phi i64 [ 0, %0 ], [ %59, %37 ]
  %3 = getelementptr inbounds nuw i8, ptr @c8, i64 %2
  %4 = load i8, ptr %3, align 1, !tbaa !9
  %5 = getelementptr inbounds nuw [2 x i8], ptr @c16, i64 %2
  %6 = load i16, ptr %5, align 2, !tbaa !10
  %7 = getelementptr inbounds nuw [4 x i8], ptr @c32, i64 %2
  %8 = load i32, ptr %7, align 4, !tbaa !12
  %9 = getelementptr inbounds nuw [8 x i8], ptr @c64, i64 %2
  %10 = load i64, ptr %9, align 8, !tbaa !13
  %11 = zext i8 %4 to i32
  %12 = tail call range(i32 0, 9) i32 @llvm.ctpop.i32(i32 %11)
  %13 = tail call range(i16 0, 17) i16 @llvm.ctpop.i16(i16 %6)
  %14 = zext nneg i16 %13 to i32
  %15 = tail call range(i32 0, 33) i32 @llvm.ctpop.i32(i32 %8)
  %16 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %10)
  %17 = trunc nuw nsw i64 %16 to i32
  %18 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %12, i32 noundef %14, i32 noundef %15, i32 noundef %17)
  %19 = icmp eq i64 %2, 0
  br i1 %19, label %37, label %20

20:                                               ; preds = %1
  %21 = tail call range(i32 0, 33) i32 @llvm.cttz.i32(i32 %11, i1 true)
  %22 = tail call range(i32 24, 33) i32 @llvm.ctlz.i32(i32 %11, i1 true)
  %23 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %21, i32 noundef %22)
  %24 = tail call range(i16 0, 17) i16 @llvm.cttz.i16(i16 %6, i1 true)
  %25 = zext nneg i16 %24 to i32
  %26 = tail call range(i16 0, 17) i16 @llvm.ctlz.i16(i16 %6, i1 true)
  %27 = zext nneg i16 %26 to i32
  %28 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %25, i32 noundef %27)
  %29 = tail call range(i32 0, 33) i32 @llvm.cttz.i32(i32 %8, i1 true)
  %30 = tail call range(i32 0, 33) i32 @llvm.ctlz.i32(i32 %8, i1 true)
  %31 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %29, i32 noundef %30)
  %32 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %10, i1 true)
  %33 = trunc nuw nsw i64 %32 to i32
  %34 = tail call range(i64 0, 65) i64 @llvm.ctlz.i64(i64 %10, i1 true)
  %35 = trunc nuw nsw i64 %34 to i32
  %36 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %33, i32 noundef %35)
  br label %37

37:                                               ; preds = %1, %20
  %38 = tail call i16 @llvm.bswap.i16(i16 %6)
  %39 = zext i16 %38 to i32
  %40 = tail call i32 @llvm.bswap.i32(i32 %8)
  %41 = tail call i64 @llvm.bswap.i64(i64 %10)
  %42 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %39, i32 noundef %40, i64 noundef %41)
  %43 = tail call i8 @llvm.bitreverse.i8(i8 %4)
  %44 = zext i8 %43 to i32
  %45 = tail call i16 @llvm.bitreverse.i16(i16 %6)
  %46 = zext i16 %45 to i32
  %47 = tail call i32 @llvm.bitreverse.i32(i32 %8)
  %48 = tail call i64 @llvm.bitreverse.i64(i64 %10)
  %49 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i32 noundef %44, i32 noundef %46, i32 noundef %47, i64 noundef %48)
  %50 = trunc i64 %2 to i32
  %51 = mul i32 %50, 5
  %52 = tail call i32 @llvm.fshl.i32(i32 %8, i32 %8, i32 %51)
  %53 = trunc i64 %2 to i32
  %54 = mul i32 %53, 7
  %55 = tail call i32 @llvm.fshr.i32(i32 %8, i32 %8, i32 %54)
  %56 = mul nuw nsw i64 %2, 11
  %57 = tail call i64 @llvm.fshl.i64(i64 %10, i64 %10, i64 %56)
  %58 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, i32 noundef %52, i32 noundef %55, i64 noundef %57)
  %59 = add nuw nsw i64 %2, 1
  %60 = icmp eq i64 %59, 6
  br i1 %60, label %61, label %1, !llvm.loop !15

61:                                               ; preds = %37, %71
  %62 = phi i64 [ %72, %71 ], [ 0, %37 ]
  %63 = getelementptr inbounds nuw i8, ptr @c8, i64 %62
  %64 = load i8, ptr %63, align 1, !tbaa !9
  %65 = getelementptr inbounds nuw [2 x i8], ptr @c16, i64 %62
  %66 = load i16, ptr %65, align 2, !tbaa !10
  %67 = getelementptr inbounds nuw [4 x i8], ptr @c32, i64 %62
  %68 = load i32, ptr %67, align 4, !tbaa !12
  %69 = getelementptr inbounds nuw [8 x i8], ptr @c64, i64 %62
  %70 = load i64, ptr %69, align 8, !tbaa !13
  br label %82

71:                                               ; preds = %82
  %72 = add nuw nsw i64 %62, 1
  %73 = icmp eq i64 %72, 6
  br i1 %73, label %74, label %61, !llvm.loop !17

74:                                               ; preds = %71
  %75 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef 0, i64 noundef 0, i64 noundef 0)
  %76 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef 1, i64 noundef 3, i64 noundef 5)
  %77 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef 1, i64 noundef 3, i64 noundef 5)
  %78 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef 2147483647, i64 noundef 6442450941, i64 noundef 10737418235)
  %79 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef 2147483647, i64 noundef 6442450941, i64 noundef 10737418235)
  %80 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef 42, i64 noundef 126, i64 noundef 210)
  %81 = tail call i32 @putchar(i32 10)
  ret i32 0

82:                                               ; preds = %61, %82
  %83 = phi i64 [ 0, %61 ], [ %206, %82 ]
  %84 = getelementptr inbounds nuw i8, ptr @c8, i64 %83
  %85 = load i8, ptr %84, align 1, !tbaa !9
  %86 = getelementptr inbounds nuw [2 x i8], ptr @c16, i64 %83
  %87 = load i16, ptr %86, align 2, !tbaa !10
  %88 = getelementptr inbounds nuw [4 x i8], ptr @c32, i64 %83
  %89 = load i32, ptr %88, align 4, !tbaa !12
  %90 = getelementptr inbounds nuw [8 x i8], ptr @c64, i64 %83
  %91 = load i64, ptr %90, align 8, !tbaa !13
  %92 = tail call { i8, i1 } @llvm.sadd.with.overflow.i8(i8 %64, i8 %85)
  %93 = extractvalue { i8, i1 } %92, 1
  %94 = select i1 %93, i32 2, i32 0
  %95 = tail call { i8, i1 } @llvm.ssub.with.overflow.i8(i8 %64, i8 %85)
  %96 = extractvalue { i8, i1 } %95, 1
  %97 = zext i1 %96 to i32
  %98 = or disjoint i32 %94, %97
  %99 = tail call { i8, i1 } @llvm.smul.with.overflow.i8(i8 %64, i8 %85)
  %100 = extractvalue { i8, i1 } %99, 1
  %101 = extractvalue { i8, i1 } %99, 0
  %102 = shl nuw nsw i32 %98, 2
  %103 = select i1 %100, i32 2, i32 0
  %104 = or disjoint i32 %102, %103
  %105 = tail call { i16, i1 } @llvm.sadd.with.overflow.i16(i16 %66, i16 %87)
  %106 = extractvalue { i16, i1 } %105, 1
  %107 = zext i1 %106 to i32
  %108 = or disjoint i32 %104, %107
  %109 = tail call { i16, i1 } @llvm.ssub.with.overflow.i16(i16 %66, i16 %87)
  %110 = extractvalue { i16, i1 } %109, 1
  %111 = shl nuw nsw i32 %108, 2
  %112 = select i1 %110, i32 2, i32 0
  %113 = or disjoint i32 %111, %112
  %114 = tail call { i16, i1 } @llvm.smul.with.overflow.i16(i16 %66, i16 %87)
  %115 = extractvalue { i16, i1 } %114, 1
  %116 = extractvalue { i16, i1 } %114, 0
  %117 = zext i1 %115 to i32
  %118 = or disjoint i32 %113, %117
  %119 = tail call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %68, i32 %89)
  %120 = extractvalue { i32, i1 } %119, 1
  %121 = shl nuw nsw i32 %118, 2
  %122 = select i1 %120, i32 2, i32 0
  %123 = or disjoint i32 %121, %122
  %124 = tail call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %68, i32 %89)
  %125 = extractvalue { i32, i1 } %124, 1
  %126 = zext i1 %125 to i32
  %127 = or disjoint i32 %123, %126
  %128 = tail call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %68, i32 %89)
  %129 = extractvalue { i32, i1 } %128, 1
  %130 = extractvalue { i32, i1 } %128, 0
  %131 = shl nuw nsw i32 %127, 2
  %132 = select i1 %129, i32 2, i32 0
  %133 = or disjoint i32 %131, %132
  %134 = tail call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %70, i64 %91)
  %135 = extractvalue { i64, i1 } %134, 1
  %136 = zext i1 %135 to i32
  %137 = or disjoint i32 %133, %136
  %138 = tail call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %70, i64 %91)
  %139 = extractvalue { i64, i1 } %138, 1
  %140 = shl nuw nsw i32 %137, 2
  %141 = select i1 %139, i32 2, i32 0
  %142 = or disjoint i32 %140, %141
  %143 = tail call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %70, i64 %91)
  %144 = extractvalue { i64, i1 } %143, 1
  %145 = extractvalue { i64, i1 } %143, 0
  %146 = zext i1 %144 to i32
  %147 = or disjoint i32 %142, %146
  %148 = tail call { i8, i1 } @llvm.uadd.with.overflow.i8(i8 %64, i8 %85)
  %149 = extractvalue { i8, i1 } %148, 1
  %150 = shl nuw nsw i32 %147, 2
  %151 = select i1 %149, i32 2, i32 0
  %152 = or disjoint i32 %150, %151
  %153 = icmp ult i8 %64, %85
  %154 = zext i1 %153 to i32
  %155 = or disjoint i32 %152, %154
  %156 = tail call { i8, i1 } @llvm.umul.with.overflow.i8(i8 %64, i8 %85)
  %157 = extractvalue { i8, i1 } %156, 1
  %158 = shl nuw nsw i32 %155, 2
  %159 = select i1 %157, i32 2, i32 0
  %160 = or disjoint i32 %158, %159
  %161 = tail call { i16, i1 } @llvm.uadd.with.overflow.i16(i16 %66, i16 %87)
  %162 = extractvalue { i16, i1 } %161, 1
  %163 = zext i1 %162 to i32
  %164 = or disjoint i32 %160, %163
  %165 = icmp ult i16 %66, %87
  %166 = shl nuw nsw i32 %164, 2
  %167 = select i1 %165, i32 2, i32 0
  %168 = or disjoint i32 %166, %167
  %169 = tail call { i16, i1 } @llvm.umul.with.overflow.i16(i16 %66, i16 %87)
  %170 = extractvalue { i16, i1 } %169, 1
  %171 = zext i1 %170 to i32
  %172 = or disjoint i32 %168, %171
  %173 = tail call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 %68, i32 %89)
  %174 = extractvalue { i32, i1 } %173, 1
  %175 = shl nuw nsw i32 %172, 2
  %176 = select i1 %174, i32 2, i32 0
  %177 = or disjoint i32 %175, %176
  %178 = icmp ult i32 %68, %89
  %179 = zext i1 %178 to i32
  %180 = or disjoint i32 %177, %179
  %181 = tail call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %68, i32 %89)
  %182 = extractvalue { i32, i1 } %181, 1
  %183 = shl nuw nsw i32 %180, 2
  %184 = select i1 %182, i32 2, i32 0
  %185 = or disjoint i32 %183, %184
  %186 = tail call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %70, i64 %91)
  %187 = extractvalue { i64, i1 } %186, 1
  %188 = zext i1 %187 to i32
  %189 = or disjoint i32 %185, %188
  %190 = icmp ult i64 %70, %91
  %191 = shl nuw nsw i32 %189, 2
  %192 = select i1 %190, i32 2, i32 0
  %193 = or disjoint i32 %191, %192
  %194 = tail call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %70, i64 %91)
  %195 = extractvalue { i64, i1 } %194, 1
  %196 = zext i1 %195 to i32
  %197 = or disjoint i32 %193, %196
  %198 = sext i8 %101 to i32
  %199 = sext i16 %116 to i32
  %200 = add nsw i32 %199, %198
  %201 = zext i8 %101 to i32
  %202 = zext i16 %116 to i32
  %203 = add nuw nsw i32 %202, %201
  %204 = add i32 %203, %130
  %205 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef %197, i32 noundef %200, i32 noundef %130, i64 noundef %145, i32 noundef %204, i64 noundef %145)
  %206 = add nuw nsw i64 %83, 1
  %207 = icmp eq i64 %206, 6
  br i1 %207, label %71, label %82, !llvm.loop !18
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.cttz.i16(i16, i1 immarg) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctlz.i16(i16, i1 immarg) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.sadd.with.overflow.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.ssub.with.overflow.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.smul.with.overflow.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.sadd.with.overflow.i16(i16, i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.ssub.with.overflow.i16(i16, i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.smul.with.overflow.i16(i16, i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.uadd.with.overflow.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.umul.with.overflow.i8(i8, i8) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.uadd.with.overflow.i16(i16, i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.umul.with.overflow.i16(i16, i16) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64) #2

; Function Attrs: nofree nounwind
declare noundef i32 @putchar(i32 noundef) local_unnamed_addr #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctpop.i16(i16) #5

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nofree nounwind }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
!9 = !{!7, !7, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"short", !7, i64 0}
!12 = !{!6, !6, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"long long", !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
!18 = distinct !{!18, !16}
