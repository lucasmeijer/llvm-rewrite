; @source: tests/function/src/abi/odd_ints.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/odd_ints.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/odd_ints.c'
source_filename = "tests/function/src/abi/odd_ints.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.c3 = type { i8, i8, i8 }
%struct.c5 = type { [5 x i8] }
%struct.s6 = type { i16, i16, i16 }
%struct.c7 = type { [7 x i8] }

@g_bf = dso_local global { i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 5, i8 0, i8 0, i8 64, i8 -2, i8 -1, i8 -1, i8 127, i8 50 }, align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_c3(i24 %0) #0 !dbg !25 {
  %2 = alloca %struct.c3, align 1
  store i24 %0, ptr %2, align 1
    #dbg_declare(ptr %2, !35, !DIExpression(), !36)
  %3 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !37
  %4 = load i8, ptr %3, align 1, !dbg !37, !tbaa !38
  %5 = sext i8 %4 to i32, !dbg !40
  %6 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !41
  %7 = load i8, ptr %6, align 1, !dbg !41, !tbaa !42
  %8 = sext i8 %7 to i32, !dbg !43
  %9 = mul nsw i32 %8, 3, !dbg !44
  %10 = add nsw i32 %5, %9, !dbg !45
  %11 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !46
  %12 = load i8, ptr %11, align 1, !dbg !46, !tbaa !47
  %13 = sext i8 %12 to i32, !dbg !48
  %14 = mul nsw i32 %13, 5, !dbg !49
  %15 = add nsw i32 %10, %14, !dbg !50
  ret i32 %15, !dbg !51
}

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_c5(i40 %0) #0 !dbg !52 {
  %2 = alloca %struct.c5, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = getelementptr inbounds nuw %struct.c5, ptr %2, i32 0, i32 0
  store i40 %0, ptr %5, align 1
    #dbg_declare(ptr %2, !62, !DIExpression(), !66)
  call void @llvm.lifetime.start.p0(ptr %3) #2, !dbg !67
    #dbg_declare(ptr %3, !63, !DIExpression(), !68)
  store i32 0, ptr %3, align 4, !dbg !69, !tbaa !70
  call void @llvm.lifetime.start.p0(ptr %4) #2, !dbg !71
    #dbg_declare(ptr %4, !64, !DIExpression(), !72)
  store i32 0, ptr %4, align 4, !dbg !73, !tbaa !70
  br label %6, !dbg !71

6:                                                ; preds = %20, %1
  %7 = load i32, ptr %4, align 4, !dbg !74, !tbaa !70
  %8 = icmp slt i32 %7, 5, !dbg !76
  br i1 %8, label %10, label %9, !dbg !77

9:                                                ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %4) #2, !dbg !78
  br label %23

10:                                               ; preds = %6
  %11 = load i32, ptr %3, align 4, !dbg !79, !tbaa !70
  %12 = mul nsw i32 %11, 3, !dbg !80
  %13 = getelementptr inbounds nuw %struct.c5, ptr %2, i32 0, i32 0, !dbg !81
  %14 = load i32, ptr %4, align 4, !dbg !82, !tbaa !70
  %15 = sext i32 %14 to i64, !dbg !83
  %16 = getelementptr inbounds [5 x i8], ptr %13, i64 0, i64 %15, !dbg !83
  %17 = load i8, ptr %16, align 1, !dbg !83, !tbaa !84
  %18 = sext i8 %17 to i32, !dbg !83
  %19 = add nsw i32 %12, %18, !dbg !85
  store i32 %19, ptr %3, align 4, !dbg !86, !tbaa !70
  br label %20, !dbg !87

20:                                               ; preds = %10
  %21 = load i32, ptr %4, align 4, !dbg !88, !tbaa !70
  %22 = add nsw i32 %21, 1, !dbg !89
  store i32 %22, ptr %4, align 4, !dbg !90, !tbaa !70
  br label %6, !dbg !78, !llvm.loop !91

23:                                               ; preds = %9
  %24 = load i32, ptr %3, align 4, !dbg !95, !tbaa !70
  call void @llvm.lifetime.end.p0(ptr %3) #2, !dbg !96
  ret i32 %24, !dbg !97
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_s6(i48 %0) #0 !dbg !98 {
  %2 = alloca %struct.s6, align 2
  store i48 %0, ptr %2, align 2
    #dbg_declare(ptr %2, !107, !DIExpression(), !108)
  %3 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 0, !dbg !109
  %4 = load i16, ptr %3, align 2, !dbg !109, !tbaa !110
  %5 = sext i16 %4 to i32, !dbg !113
  %6 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 1, !dbg !114
  %7 = load i16, ptr %6, align 2, !dbg !114, !tbaa !115
  %8 = sext i16 %7 to i32, !dbg !116
  %9 = mul nsw i32 %8, 2, !dbg !117
  %10 = sub nsw i32 %5, %9, !dbg !118
  %11 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 2, !dbg !119
  %12 = load i16, ptr %11, align 2, !dbg !119, !tbaa !120
  %13 = sext i16 %12 to i32, !dbg !121
  %14 = mul nsw i32 %13, 4, !dbg !122
  %15 = add nsw i32 %10, %14, !dbg !123
  ret i32 %15, !dbg !124
}

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_c7(i56 %0) #0 !dbg !125 {
  %2 = alloca %struct.c7, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0
  store i56 %0, ptr %5, align 1
    #dbg_declare(ptr %2, !135, !DIExpression(), !139)
  call void @llvm.lifetime.start.p0(ptr %3) #2, !dbg !140
    #dbg_declare(ptr %3, !136, !DIExpression(), !141)
  store i32 0, ptr %3, align 4, !dbg !142, !tbaa !70
  call void @llvm.lifetime.start.p0(ptr %4) #2, !dbg !143
    #dbg_declare(ptr %4, !137, !DIExpression(), !144)
  store i32 0, ptr %4, align 4, !dbg !145, !tbaa !70
  br label %6, !dbg !143

6:                                                ; preds = %20, %1
  %7 = load i32, ptr %4, align 4, !dbg !146, !tbaa !70
  %8 = icmp slt i32 %7, 7, !dbg !148
  br i1 %8, label %10, label %9, !dbg !149

9:                                                ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %4) #2, !dbg !150
  br label %23

10:                                               ; preds = %6
  %11 = load i32, ptr %3, align 4, !dbg !151, !tbaa !70
  %12 = mul nsw i32 %11, 2, !dbg !152
  %13 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0, !dbg !153
  %14 = load i32, ptr %4, align 4, !dbg !154, !tbaa !70
  %15 = sext i32 %14 to i64, !dbg !155
  %16 = getelementptr inbounds [7 x i8], ptr %13, i64 0, i64 %15, !dbg !155
  %17 = load i8, ptr %16, align 1, !dbg !155, !tbaa !84
  %18 = sext i8 %17 to i32, !dbg !155
  %19 = add nsw i32 %12, %18, !dbg !156
  store i32 %19, ptr %3, align 4, !dbg !157, !tbaa !70
  br label %20, !dbg !158

20:                                               ; preds = %10
  %21 = load i32, ptr %4, align 4, !dbg !159, !tbaa !70
  %22 = add nsw i32 %21, 1, !dbg !160
  store i32 %22, ptr %4, align 4, !dbg !161, !tbaa !70
  br label %6, !dbg !150, !llvm.loop !162

23:                                               ; preds = %9
  %24 = load i32, ptr %3, align 4, !dbg !165, !tbaa !70
  call void @llvm.lifetime.end.p0(ptr %3) #2, !dbg !166
  ret i32 %24, !dbg !167
}

; Function Attrs: nounwind uwtable
define dso_local i24 @mk_c3(i32 noundef %0) #0 !dbg !168 {
  %2 = alloca %struct.c3, align 1
  %3 = alloca i32, align 4
  %4 = alloca i24, align 4
  store i32 %0, ptr %3, align 4, !tbaa !70
    #dbg_declare(ptr %3, !172, !DIExpression(), !174)
    #dbg_declare(ptr %2, !173, !DIExpression(), !175)
  %5 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !176
  %6 = load i32, ptr %3, align 4, !dbg !177, !tbaa !70
  %7 = trunc i32 %6 to i8, !dbg !178
  store i8 %7, ptr %5, align 1, !dbg !179, !tbaa !38
  %8 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !176
  %9 = load i32, ptr %3, align 4, !dbg !180, !tbaa !70
  %10 = add nsw i32 %9, 1, !dbg !181
  %11 = trunc i32 %10 to i8, !dbg !182
  store i8 %11, ptr %8, align 1, !dbg !179, !tbaa !42
  %12 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !176
  %13 = load i32, ptr %3, align 4, !dbg !183, !tbaa !70
  %14 = add nsw i32 %13, 2, !dbg !184
  %15 = trunc i32 %14 to i8, !dbg !185
  store i8 %15, ptr %12, align 1, !dbg !179, !tbaa !47
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 1 %2, i64 3, i1 false), !dbg !186
  %16 = load i24, ptr %4, align 4, !dbg !187
  ret i24 %16, !dbg !188
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind uwtable
define dso_local i48 @mk_s6(i32 noundef %0) #0 !dbg !189 {
  %2 = alloca %struct.s6, align 2
  %3 = alloca i32, align 4
  %4 = alloca i48, align 8
  store i32 %0, ptr %3, align 4, !tbaa !70
    #dbg_declare(ptr %3, !193, !DIExpression(), !195)
    #dbg_declare(ptr %2, !194, !DIExpression(), !196)
  %5 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 0, !dbg !197
  %6 = load i32, ptr %3, align 4, !dbg !198, !tbaa !70
  %7 = trunc i32 %6 to i16, !dbg !199
  store i16 %7, ptr %5, align 2, !dbg !200, !tbaa !110
  %8 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 1, !dbg !197
  %9 = load i32, ptr %3, align 4, !dbg !201, !tbaa !70
  %10 = sub nsw i32 0, %9, !dbg !202
  %11 = trunc i32 %10 to i16, !dbg !203
  store i16 %11, ptr %8, align 2, !dbg !200, !tbaa !115
  %12 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 2, !dbg !197
  %13 = load i32, ptr %3, align 4, !dbg !204, !tbaa !70
  %14 = mul nsw i32 %13, 3, !dbg !205
  %15 = trunc i32 %14 to i16, !dbg !206
  store i16 %15, ptr %12, align 2, !dbg !200, !tbaa !120
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 2 %2, i64 6, i1 false), !dbg !207
  %16 = load i48, ptr %4, align 8, !dbg !208
  ret i48 %16, !dbg !209
}

; Function Attrs: nounwind uwtable
define dso_local i56 @mk_c7(i32 noundef %0) #0 !dbg !210 {
  %2 = alloca %struct.c7, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i56, align 8
  store i32 %0, ptr %3, align 4, !tbaa !70
    #dbg_declare(ptr %3, !214, !DIExpression(), !218)
    #dbg_declare(ptr %2, !215, !DIExpression(), !219)
  call void @llvm.lifetime.start.p0(ptr %4) #2, !dbg !220
    #dbg_declare(ptr %4, !216, !DIExpression(), !221)
  store i32 0, ptr %4, align 4, !dbg !222, !tbaa !70
  br label %6, !dbg !220

6:                                                ; preds = %19, %1
  %7 = load i32, ptr %4, align 4, !dbg !223, !tbaa !70
  %8 = icmp slt i32 %7, 7, !dbg !225
  br i1 %8, label %10, label %9, !dbg !226

9:                                                ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %4) #2, !dbg !227
  br label %22

10:                                               ; preds = %6
  %11 = load i32, ptr %3, align 4, !dbg !228, !tbaa !70
  %12 = load i32, ptr %4, align 4, !dbg !229, !tbaa !70
  %13 = add nsw i32 %11, %12, !dbg !230
  %14 = trunc i32 %13 to i8, !dbg !231
  %15 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0, !dbg !232
  %16 = load i32, ptr %4, align 4, !dbg !233, !tbaa !70
  %17 = sext i32 %16 to i64, !dbg !234
  %18 = getelementptr inbounds [7 x i8], ptr %15, i64 0, i64 %17, !dbg !234
  store i8 %14, ptr %18, align 1, !dbg !235, !tbaa !84
  br label %19, !dbg !236

19:                                               ; preds = %10
  %20 = load i32, ptr %4, align 4, !dbg !237, !tbaa !70
  %21 = add nsw i32 %20, 1, !dbg !238
  store i32 %21, ptr %4, align 4, !dbg !239, !tbaa !70
  br label %6, !dbg !227, !llvm.loop !240

22:                                               ; preds = %9
  %23 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0, !dbg !243
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %5, ptr align 1 %23, i64 7, i1 false), !dbg !243
  %24 = load i56, ptr %5, align 8, !dbg !244
  ret i56 %24, !dbg !245
}

; Function Attrs: nounwind uwtable
define dso_local i32 @pass_c3(ptr noundef %0, i32 noundef %1) #0 !dbg !246 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca %struct.c3, align 1
  %6 = alloca i24, align 4
  store ptr %0, ptr %3, align 8, !tbaa !253
    #dbg_declare(ptr %3, !251, !DIExpression(), !255)
  store i32 %1, ptr %4, align 4, !tbaa !70
    #dbg_declare(ptr %4, !252, !DIExpression(), !256)
  %7 = load ptr, ptr %3, align 8, !dbg !257, !tbaa !253
  %8 = load i32, ptr %4, align 4, !dbg !258, !tbaa !70
  %9 = call i24 @mk_c3(i32 noundef %8), !dbg !259
  store i24 %9, ptr %5, align 1, !dbg !260
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 1 %5, i64 3, i1 false), !dbg !257
  %10 = load i24, ptr %6, align 4, !dbg !257
  %11 = call i32 %7(i24 %10), !dbg !261
  ret i32 %11, !dbg !262
}

; Function Attrs: nounwind uwtable
define dso_local i64 @bf_read() #0 !dbg !263 {
  %1 = load i72, ptr @g_bf, align 1, !dbg !266
  %2 = shl i72 %1, 42, !dbg !266
  %3 = ashr i72 %2, 42, !dbg !266
  %4 = trunc i72 %3 to i64, !dbg !266
  %5 = load i72, ptr @g_bf, align 1, !dbg !267
  %6 = shl i72 %5, 9, !dbg !267
  %7 = ashr i72 %6, 39, !dbg !267
  %8 = trunc i72 %7 to i64, !dbg !267
  %9 = mul nsw i64 %8, 3, !dbg !268
  %10 = add nsw i64 %4, %9, !dbg !269
  %11 = load i72, ptr @g_bf, align 1, !dbg !270
  %12 = ashr i72 %11, 63, !dbg !270
  %13 = trunc i72 %12 to i64, !dbg !270
  %14 = trunc i64 %13 to i32, !dbg !271
  %15 = mul nsw i32 %14, 7, !dbg !272
  %16 = sext i32 %15 to i64, !dbg !271
  %17 = add nsw i64 %10, %16, !dbg !273
  ret i64 %17, !dbg !274
}

; Function Attrs: nounwind uwtable
define dso_local void @bf_write(i64 noundef %0) #0 !dbg !275 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !280
    #dbg_declare(ptr %2, !279, !DIExpression(), !282)
  %3 = load i64, ptr %2, align 8, !dbg !283, !tbaa !280
  %4 = zext i64 %3 to i72, !dbg !284
  %5 = load i72, ptr @g_bf, align 1, !dbg !284
  %6 = and i72 %4, 1073741823, !dbg !284
  %7 = and i72 %5, -1073741824, !dbg !284
  %8 = or i72 %7, %6, !dbg !285
  store i72 %8, ptr @g_bf, align 1, !dbg !286
  %9 = shl i72 %6, 42, !dbg !284
  %10 = ashr i72 %9, 42, !dbg !284
  %11 = trunc i72 %10 to i64, !dbg !284
  %12 = load i64, ptr %2, align 8, !dbg !287, !tbaa !280
  %13 = sub nsw i64 0, %12, !dbg !288
  %14 = mul nsw i64 %13, 3, !dbg !289
  %15 = zext i64 %14 to i72, !dbg !290
  %16 = load i72, ptr @g_bf, align 1, !dbg !290
  %17 = and i72 %15, 8589934591, !dbg !290
  %18 = shl i72 %17, 30, !dbg !290
  %19 = and i72 %16, -9223372035781033985, !dbg !290
  %20 = or i72 %19, %18, !dbg !291
  store i72 %20, ptr @g_bf, align 1, !dbg !292
  %21 = shl i72 %17, 39, !dbg !290
  %22 = ashr i72 %21, 39, !dbg !290
  %23 = trunc i72 %22 to i64, !dbg !290
  %24 = load i64, ptr %2, align 8, !dbg !293, !tbaa !280
  %25 = zext i64 %24 to i72, !dbg !294
  %26 = load i72, ptr @g_bf, align 1, !dbg !294
  %27 = and i72 %25, 511, !dbg !294
  %28 = shl i72 %27, 63, !dbg !294
  %29 = and i72 %26, 9223372036854775807, !dbg !294
  %30 = or i72 %29, %28, !dbg !295
  store i72 %30, ptr @g_bf, align 1, !dbg !296
  %31 = shl i72 %27, 63, !dbg !294
  %32 = ashr i72 %31, 63, !dbg !294
  %33 = trunc i72 %32 to i64, !dbg !294
  ret void, !dbg !297
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "g_bf", scope: !2, file: !3, line: 15, type: !8, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/function/src/abi/odd_ints.c", directory: ".", checksumkind: CSK_MD5, checksum: "251727173f342493d494af8127a83efa")
!4 = !{!5, !6}
!5 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!6 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!7 = !{!0}
!8 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "bf", file: !3, line: 14, size: 72, elements: !9)
!9 = !{!10, !12, !13}
!10 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !8, file: !3, line: 14, baseType: !11, size: 30, flags: DIFlagBitField, extraData: i64 0)
!11 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !8, file: !3, line: 14, baseType: !11, size: 33, offset: 30, flags: DIFlagBitField, extraData: i64 0)
!13 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !8, file: !3, line: 14, baseType: !11, size: 9, offset: 63, flags: DIFlagBitField, extraData: i64 0)
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "sum_c3", scope: !3, file: !3, line: 6, type: !26, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !34, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28, !29}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c3", file: !3, line: 2, size: 24, elements: !30)
!30 = !{!31, !32, !33}
!31 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !29, file: !3, line: 2, baseType: !5, size: 8)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !29, file: !3, line: 2, baseType: !5, size: 8, offset: 8)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !29, file: !3, line: 2, baseType: !5, size: 8, offset: 16)
!34 = !{!35}
!35 = !DILocalVariable(name: "s", arg: 1, scope: !25, file: !3, line: 6, type: !29)
!36 = !DILocation(line: 6, column: 22, scope: !25)
!37 = !DILocation(line: 6, column: 36, scope: !25)
!38 = !{!39, !23, i64 0}
!39 = !{!"c3", !23, i64 0, !23, i64 1, !23, i64 2}
!40 = !DILocation(line: 6, column: 34, scope: !25)
!41 = !DILocation(line: 6, column: 42, scope: !25)
!42 = !{!39, !23, i64 1}
!43 = !DILocation(line: 6, column: 40, scope: !25)
!44 = !DILocation(line: 6, column: 44, scope: !25)
!45 = !DILocation(line: 6, column: 38, scope: !25)
!46 = !DILocation(line: 6, column: 52, scope: !25)
!47 = !{!39, !23, i64 2}
!48 = !DILocation(line: 6, column: 50, scope: !25)
!49 = !DILocation(line: 6, column: 54, scope: !25)
!50 = !DILocation(line: 6, column: 48, scope: !25, atomGroup: 1, atomRank: 2)
!51 = !DILocation(line: 6, column: 27, scope: !25, atomGroup: 1, atomRank: 1)
!52 = distinct !DISubprogram(name: "sum_c5", scope: !3, file: !3, line: 7, type: !53, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !61, keyInstructions: true)
!53 = !DISubroutineType(types: !54)
!54 = !{!28, !55}
!55 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c5", file: !3, line: 3, size: 40, elements: !56)
!56 = !{!57}
!57 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !55, file: !3, line: 3, baseType: !58, size: 40)
!58 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 40, elements: !59)
!59 = !{!60}
!60 = !DISubrange(count: 5)
!61 = !{!62, !63, !64}
!62 = !DILocalVariable(name: "s", arg: 1, scope: !52, file: !3, line: 7, type: !55)
!63 = !DILocalVariable(name: "t", scope: !52, file: !3, line: 7, type: !28)
!64 = !DILocalVariable(name: "i", scope: !65, file: !3, line: 7, type: !28)
!65 = distinct !DILexicalBlock(scope: !52, file: !3, line: 7, column: 38)
!66 = !DILocation(line: 7, column: 22, scope: !52)
!67 = !DILocation(line: 7, column: 27, scope: !52)
!68 = !DILocation(line: 7, column: 31, scope: !52)
!69 = !DILocation(line: 7, column: 31, scope: !52, atomGroup: 1, atomRank: 1)
!70 = !{!22, !22, i64 0}
!71 = !DILocation(line: 7, column: 43, scope: !65)
!72 = !DILocation(line: 7, column: 47, scope: !65)
!73 = !DILocation(line: 7, column: 47, scope: !65, atomGroup: 2, atomRank: 1)
!74 = !DILocation(line: 7, column: 54, scope: !75)
!75 = distinct !DILexicalBlock(scope: !65, file: !3, line: 7, column: 38)
!76 = !DILocation(line: 7, column: 56, scope: !75, atomGroup: 3, atomRank: 1)
!77 = !DILocation(line: 7, column: 38, scope: !65, atomGroup: 4, atomRank: 1)
!78 = !DILocation(line: 7, column: 38, scope: !75)
!79 = !DILocation(line: 7, column: 70, scope: !75)
!80 = !DILocation(line: 7, column: 72, scope: !75)
!81 = !DILocation(line: 7, column: 80, scope: !75)
!82 = !DILocation(line: 7, column: 82, scope: !75)
!83 = !DILocation(line: 7, column: 78, scope: !75)
!84 = !{!23, !23, i64 0}
!85 = !DILocation(line: 7, column: 76, scope: !75, atomGroup: 5, atomRank: 2)
!86 = !DILocation(line: 7, column: 68, scope: !75, atomGroup: 5, atomRank: 1)
!87 = !DILocation(line: 7, column: 66, scope: !75, atomGroup: 7, atomRank: 1)
!88 = !DILocation(line: 7, column: 62, scope: !75)
!89 = !DILocation(line: 7, column: 62, scope: !75, atomGroup: 6, atomRank: 2)
!90 = !DILocation(line: 7, column: 62, scope: !75, atomGroup: 6, atomRank: 1)
!91 = distinct !{!91, !92, !93, !94}
!92 = !DILocation(line: 7, column: 38, scope: !65)
!93 = !DILocation(line: 7, column: 83, scope: !65)
!94 = !{!"llvm.loop.mustprogress"}
!95 = !DILocation(line: 7, column: 93, scope: !52, atomGroup: 9, atomRank: 2)
!96 = !DILocation(line: 7, column: 96, scope: !52)
!97 = !DILocation(line: 7, column: 86, scope: !52, atomGroup: 9, atomRank: 1)
!98 = distinct !DISubprogram(name: "sum_s6", scope: !3, file: !3, line: 8, type: !99, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !106, keyInstructions: true)
!99 = !DISubroutineType(types: !100)
!100 = !{!28, !101}
!101 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s6", file: !3, line: 4, size: 48, elements: !102)
!102 = !{!103, !104, !105}
!103 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !101, file: !3, line: 4, baseType: !6, size: 16)
!104 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !101, file: !3, line: 4, baseType: !6, size: 16, offset: 16)
!105 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !101, file: !3, line: 4, baseType: !6, size: 16, offset: 32)
!106 = !{!107}
!107 = !DILocalVariable(name: "s", arg: 1, scope: !98, file: !3, line: 8, type: !101)
!108 = !DILocation(line: 8, column: 22, scope: !98)
!109 = !DILocation(line: 8, column: 36, scope: !98)
!110 = !{!111, !112, i64 0}
!111 = !{!"s6", !112, i64 0, !112, i64 2, !112, i64 4}
!112 = !{!"short", !23, i64 0}
!113 = !DILocation(line: 8, column: 34, scope: !98)
!114 = !DILocation(line: 8, column: 42, scope: !98)
!115 = !{!111, !112, i64 2}
!116 = !DILocation(line: 8, column: 40, scope: !98)
!117 = !DILocation(line: 8, column: 44, scope: !98)
!118 = !DILocation(line: 8, column: 38, scope: !98)
!119 = !DILocation(line: 8, column: 52, scope: !98)
!120 = !{!111, !112, i64 4}
!121 = !DILocation(line: 8, column: 50, scope: !98)
!122 = !DILocation(line: 8, column: 54, scope: !98)
!123 = !DILocation(line: 8, column: 48, scope: !98, atomGroup: 1, atomRank: 2)
!124 = !DILocation(line: 8, column: 27, scope: !98, atomGroup: 1, atomRank: 1)
!125 = distinct !DISubprogram(name: "sum_c7", scope: !3, file: !3, line: 9, type: !126, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !134, keyInstructions: true)
!126 = !DISubroutineType(types: !127)
!127 = !{!28, !128}
!128 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c7", file: !3, line: 5, size: 56, elements: !129)
!129 = !{!130}
!130 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !128, file: !3, line: 5, baseType: !131, size: 56)
!131 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 56, elements: !132)
!132 = !{!133}
!133 = !DISubrange(count: 7)
!134 = !{!135, !136, !137}
!135 = !DILocalVariable(name: "s", arg: 1, scope: !125, file: !3, line: 9, type: !128)
!136 = !DILocalVariable(name: "t", scope: !125, file: !3, line: 9, type: !28)
!137 = !DILocalVariable(name: "i", scope: !138, file: !3, line: 9, type: !28)
!138 = distinct !DILexicalBlock(scope: !125, file: !3, line: 9, column: 38)
!139 = !DILocation(line: 9, column: 22, scope: !125)
!140 = !DILocation(line: 9, column: 27, scope: !125)
!141 = !DILocation(line: 9, column: 31, scope: !125)
!142 = !DILocation(line: 9, column: 31, scope: !125, atomGroup: 1, atomRank: 1)
!143 = !DILocation(line: 9, column: 43, scope: !138)
!144 = !DILocation(line: 9, column: 47, scope: !138)
!145 = !DILocation(line: 9, column: 47, scope: !138, atomGroup: 2, atomRank: 1)
!146 = !DILocation(line: 9, column: 54, scope: !147)
!147 = distinct !DILexicalBlock(scope: !138, file: !3, line: 9, column: 38)
!148 = !DILocation(line: 9, column: 56, scope: !147, atomGroup: 3, atomRank: 1)
!149 = !DILocation(line: 9, column: 38, scope: !138, atomGroup: 4, atomRank: 1)
!150 = !DILocation(line: 9, column: 38, scope: !147)
!151 = !DILocation(line: 9, column: 70, scope: !147)
!152 = !DILocation(line: 9, column: 72, scope: !147)
!153 = !DILocation(line: 9, column: 80, scope: !147)
!154 = !DILocation(line: 9, column: 82, scope: !147)
!155 = !DILocation(line: 9, column: 78, scope: !147)
!156 = !DILocation(line: 9, column: 76, scope: !147, atomGroup: 5, atomRank: 2)
!157 = !DILocation(line: 9, column: 68, scope: !147, atomGroup: 5, atomRank: 1)
!158 = !DILocation(line: 9, column: 66, scope: !147, atomGroup: 7, atomRank: 1)
!159 = !DILocation(line: 9, column: 62, scope: !147)
!160 = !DILocation(line: 9, column: 62, scope: !147, atomGroup: 6, atomRank: 2)
!161 = !DILocation(line: 9, column: 62, scope: !147, atomGroup: 6, atomRank: 1)
!162 = distinct !{!162, !163, !164, !94}
!163 = !DILocation(line: 9, column: 38, scope: !138)
!164 = !DILocation(line: 9, column: 83, scope: !138)
!165 = !DILocation(line: 9, column: 93, scope: !125, atomGroup: 9, atomRank: 2)
!166 = !DILocation(line: 9, column: 96, scope: !125)
!167 = !DILocation(line: 9, column: 86, scope: !125, atomGroup: 9, atomRank: 1)
!168 = distinct !DISubprogram(name: "mk_c3", scope: !3, file: !3, line: 10, type: !169, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !171, keyInstructions: true)
!169 = !DISubroutineType(types: !170)
!170 = !{!29, !28}
!171 = !{!172, !173}
!172 = !DILocalVariable(name: "x", arg: 1, scope: !168, file: !3, line: 10, type: !28)
!173 = !DILocalVariable(name: "s", scope: !168, file: !3, line: 10, type: !29)
!174 = !DILocation(line: 10, column: 21, scope: !168)
!175 = !DILocation(line: 10, column: 36, scope: !168)
!176 = !DILocation(line: 10, column: 40, scope: !168)
!177 = !DILocation(line: 10, column: 47, scope: !168, atomGroup: 1, atomRank: 3)
!178 = !DILocation(line: 10, column: 41, scope: !168, atomGroup: 1, atomRank: 2)
!179 = !DILocation(line: 10, column: 40, scope: !168, atomGroup: 1, atomRank: 1)
!180 = !DILocation(line: 10, column: 57, scope: !168)
!181 = !DILocation(line: 10, column: 59, scope: !168, atomGroup: 1, atomRank: 3)
!182 = !DILocation(line: 10, column: 50, scope: !168, atomGroup: 1, atomRank: 2)
!183 = !DILocation(line: 10, column: 72, scope: !168)
!184 = !DILocation(line: 10, column: 74, scope: !168, atomGroup: 1, atomRank: 3)
!185 = !DILocation(line: 10, column: 65, scope: !168, atomGroup: 1, atomRank: 2)
!186 = !DILocation(line: 10, column: 81, scope: !168)
!187 = !DILocation(line: 10, column: 81, scope: !168, atomGroup: 2, atomRank: 2)
!188 = !DILocation(line: 10, column: 81, scope: !168, atomGroup: 2, atomRank: 1)
!189 = distinct !DISubprogram(name: "mk_s6", scope: !3, file: !3, line: 11, type: !190, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !192, keyInstructions: true)
!190 = !DISubroutineType(types: !191)
!191 = !{!101, !28}
!192 = !{!193, !194}
!193 = !DILocalVariable(name: "x", arg: 1, scope: !189, file: !3, line: 11, type: !28)
!194 = !DILocalVariable(name: "s", scope: !189, file: !3, line: 11, type: !101)
!195 = !DILocation(line: 11, column: 21, scope: !189)
!196 = !DILocation(line: 11, column: 36, scope: !189)
!197 = !DILocation(line: 11, column: 40, scope: !189)
!198 = !DILocation(line: 11, column: 48, scope: !189, atomGroup: 1, atomRank: 3)
!199 = !DILocation(line: 11, column: 41, scope: !189, atomGroup: 1, atomRank: 2)
!200 = !DILocation(line: 11, column: 40, scope: !189, atomGroup: 1, atomRank: 1)
!201 = !DILocation(line: 11, column: 59, scope: !189)
!202 = !DILocation(line: 11, column: 58, scope: !189, atomGroup: 1, atomRank: 3)
!203 = !DILocation(line: 11, column: 51, scope: !189, atomGroup: 1, atomRank: 2)
!204 = !DILocation(line: 11, column: 70, scope: !189)
!205 = !DILocation(line: 11, column: 72, scope: !189, atomGroup: 1, atomRank: 3)
!206 = !DILocation(line: 11, column: 62, scope: !189, atomGroup: 1, atomRank: 2)
!207 = !DILocation(line: 11, column: 79, scope: !189)
!208 = !DILocation(line: 11, column: 79, scope: !189, atomGroup: 2, atomRank: 2)
!209 = !DILocation(line: 11, column: 79, scope: !189, atomGroup: 2, atomRank: 1)
!210 = distinct !DISubprogram(name: "mk_c7", scope: !3, file: !3, line: 12, type: !211, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !213, keyInstructions: true)
!211 = !DISubroutineType(types: !212)
!212 = !{!128, !28}
!213 = !{!214, !215, !216}
!214 = !DILocalVariable(name: "x", arg: 1, scope: !210, file: !3, line: 12, type: !28)
!215 = !DILocalVariable(name: "s", scope: !210, file: !3, line: 12, type: !128)
!216 = !DILocalVariable(name: "i", scope: !217, file: !3, line: 12, type: !28)
!217 = distinct !DILexicalBlock(scope: !210, file: !3, line: 12, column: 39)
!218 = !DILocation(line: 12, column: 21, scope: !210)
!219 = !DILocation(line: 12, column: 36, scope: !210)
!220 = !DILocation(line: 12, column: 44, scope: !217)
!221 = !DILocation(line: 12, column: 48, scope: !217)
!222 = !DILocation(line: 12, column: 48, scope: !217, atomGroup: 1, atomRank: 1)
!223 = !DILocation(line: 12, column: 55, scope: !224)
!224 = distinct !DILexicalBlock(scope: !217, file: !3, line: 12, column: 39)
!225 = !DILocation(line: 12, column: 57, scope: !224, atomGroup: 2, atomRank: 1)
!226 = !DILocation(line: 12, column: 39, scope: !217, atomGroup: 3, atomRank: 1)
!227 = !DILocation(line: 12, column: 39, scope: !224)
!228 = !DILocation(line: 12, column: 83, scope: !224)
!229 = !DILocation(line: 12, column: 87, scope: !224)
!230 = !DILocation(line: 12, column: 85, scope: !224, atomGroup: 4, atomRank: 3)
!231 = !DILocation(line: 12, column: 76, scope: !224, atomGroup: 4, atomRank: 2)
!232 = !DILocation(line: 12, column: 69, scope: !224)
!233 = !DILocation(line: 12, column: 71, scope: !224)
!234 = !DILocation(line: 12, column: 67, scope: !224)
!235 = !DILocation(line: 12, column: 74, scope: !224, atomGroup: 4, atomRank: 1)
!236 = !DILocation(line: 12, column: 67, scope: !224, atomGroup: 6, atomRank: 1)
!237 = !DILocation(line: 12, column: 63, scope: !224)
!238 = !DILocation(line: 12, column: 63, scope: !224, atomGroup: 5, atomRank: 2)
!239 = !DILocation(line: 12, column: 63, scope: !224, atomGroup: 5, atomRank: 1)
!240 = distinct !{!240, !241, !242, !94}
!241 = !DILocation(line: 12, column: 39, scope: !217)
!242 = !DILocation(line: 12, column: 88, scope: !217)
!243 = !DILocation(line: 12, column: 91, scope: !210)
!244 = !DILocation(line: 12, column: 91, scope: !210, atomGroup: 7, atomRank: 2)
!245 = !DILocation(line: 12, column: 91, scope: !210, atomGroup: 7, atomRank: 1)
!246 = distinct !DISubprogram(name: "pass_c3", scope: !3, file: !3, line: 13, type: !247, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !250, keyInstructions: true)
!247 = !DISubroutineType(types: !248)
!248 = !{!28, !249, !28}
!249 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!250 = !{!251, !252}
!251 = !DILocalVariable(name: "f", arg: 1, scope: !246, file: !3, line: 13, type: !249)
!252 = !DILocalVariable(name: "x", arg: 2, scope: !246, file: !3, line: 13, type: !28)
!253 = !{!254, !254, i64 0}
!254 = !{!"any pointer", !23, i64 0}
!255 = !DILocation(line: 13, column: 19, scope: !246)
!256 = !DILocation(line: 13, column: 38, scope: !246)
!257 = !DILocation(line: 13, column: 50, scope: !246)
!258 = !DILocation(line: 13, column: 58, scope: !246)
!259 = !DILocation(line: 13, column: 52, scope: !246, atomGroup: 1, atomRank: 2)
!260 = !DILocation(line: 13, column: 52, scope: !246, atomGroup: 1, atomRank: 1)
!261 = !DILocation(line: 13, column: 50, scope: !246, atomGroup: 1, atomRank: 2)
!262 = !DILocation(line: 13, column: 43, scope: !246, atomGroup: 1, atomRank: 1)
!263 = distinct !DISubprogram(name: "bf_read", scope: !3, file: !3, line: 16, type: !264, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!264 = !DISubroutineType(types: !265)
!265 = !{!11}
!266 = !DILocation(line: 16, column: 34, scope: !263)
!267 = !DILocation(line: 16, column: 43, scope: !263)
!268 = !DILocation(line: 16, column: 45, scope: !263)
!269 = !DILocation(line: 16, column: 36, scope: !263)
!270 = !DILocation(line: 16, column: 56, scope: !263)
!271 = !DILocation(line: 16, column: 51, scope: !263)
!272 = !DILocation(line: 16, column: 58, scope: !263)
!273 = !DILocation(line: 16, column: 49, scope: !263, atomGroup: 1, atomRank: 2)
!274 = !DILocation(line: 16, column: 22, scope: !263, atomGroup: 1, atomRank: 1)
!275 = distinct !DISubprogram(name: "bf_write", scope: !3, file: !3, line: 17, type: !276, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !278, keyInstructions: true)
!276 = !DISubroutineType(types: !277)
!277 = !{null, !11}
!278 = !{!279}
!279 = !DILocalVariable(name: "x", arg: 1, scope: !275, file: !3, line: 17, type: !11)
!280 = !{!281, !281, i64 0}
!281 = !{!"long", !23, i64 0}
!282 = !DILocation(line: 17, column: 20, scope: !275)
!283 = !DILocation(line: 17, column: 34, scope: !275)
!284 = !DILocation(line: 17, column: 32, scope: !275)
!285 = !DILocation(line: 17, column: 32, scope: !275, atomGroup: 1, atomRank: 2)
!286 = !DILocation(line: 17, column: 32, scope: !275, atomGroup: 1, atomRank: 1)
!287 = !DILocation(line: 17, column: 47, scope: !275)
!288 = !DILocation(line: 17, column: 46, scope: !275)
!289 = !DILocation(line: 17, column: 49, scope: !275)
!290 = !DILocation(line: 17, column: 44, scope: !275)
!291 = !DILocation(line: 17, column: 44, scope: !275, atomGroup: 2, atomRank: 2)
!292 = !DILocation(line: 17, column: 44, scope: !275, atomGroup: 2, atomRank: 1)
!293 = !DILocation(line: 17, column: 63, scope: !275)
!294 = !DILocation(line: 17, column: 61, scope: !275)
!295 = !DILocation(line: 17, column: 61, scope: !275, atomGroup: 3, atomRank: 2)
!296 = !DILocation(line: 17, column: 61, scope: !275, atomGroup: 3, atomRank: 1)
!297 = !DILocation(line: 17, column: 66, scope: !275, atomGroup: 4, atomRank: 1)
