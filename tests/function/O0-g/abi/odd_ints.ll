; @source: tests/function/src/abi/odd_ints.c
; @llc: -O0
; @driver: tests/function/src/abi/odd_ints.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/odd_ints.c'
source_filename = "tests/function/src/abi/odd_ints.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.c3 = type { i8, i8, i8 }
%struct.c5 = type { [5 x i8] }
%struct.s6 = type { i16, i16, i16 }
%struct.c7 = type { [7 x i8] }

@g_bf = dso_local global { i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 5, i8 0, i8 0, i8 64, i8 -2, i8 -1, i8 -1, i8 127, i8 50 }, align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c3(i24 %0) #0 !dbg !21 {
  %2 = alloca %struct.c3, align 1
  store i24 %0, ptr %2, align 1
    #dbg_declare(ptr %2, !31, !DIExpression(), !32)
  %3 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !33
  %4 = load i8, ptr %3, align 1, !dbg !33
  %5 = sext i8 %4 to i32, !dbg !34
  %6 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !35
  %7 = load i8, ptr %6, align 1, !dbg !35
  %8 = sext i8 %7 to i32, !dbg !36
  %9 = mul nsw i32 %8, 3, !dbg !37
  %10 = add nsw i32 %5, %9, !dbg !38
  %11 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !39
  %12 = load i8, ptr %11, align 1, !dbg !39
  %13 = sext i8 %12 to i32, !dbg !40
  %14 = mul nsw i32 %13, 5, !dbg !41
  %15 = add nsw i32 %10, %14, !dbg !42
  ret i32 %15, !dbg !43
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c5(i40 %0) #0 !dbg !44 {
  %2 = alloca %struct.c5, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = getelementptr inbounds nuw %struct.c5, ptr %2, i32 0, i32 0
  store i40 %0, ptr %5, align 1
    #dbg_declare(ptr %2, !53, !DIExpression(), !54)
    #dbg_declare(ptr %3, !55, !DIExpression(), !56)
  store i32 0, ptr %3, align 4, !dbg !56
    #dbg_declare(ptr %4, !57, !DIExpression(), !59)
  store i32 0, ptr %4, align 4, !dbg !59
  br label %6, !dbg !60

6:                                                ; preds = %19, %1
  %7 = load i32, ptr %4, align 4, !dbg !61
  %8 = icmp slt i32 %7, 5, !dbg !63
  br i1 %8, label %9, label %22, !dbg !64

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !65
  %11 = mul nsw i32 %10, 3, !dbg !66
  %12 = getelementptr inbounds nuw %struct.c5, ptr %2, i32 0, i32 0, !dbg !67
  %13 = load i32, ptr %4, align 4, !dbg !68
  %14 = sext i32 %13 to i64, !dbg !69
  %15 = getelementptr inbounds [5 x i8], ptr %12, i64 0, i64 %14, !dbg !69
  %16 = load i8, ptr %15, align 1, !dbg !69
  %17 = sext i8 %16 to i32, !dbg !69
  %18 = add nsw i32 %11, %17, !dbg !70
  store i32 %18, ptr %3, align 4, !dbg !71
  br label %19, !dbg !72

19:                                               ; preds = %9
  %20 = load i32, ptr %4, align 4, !dbg !73
  %21 = add nsw i32 %20, 1, !dbg !73
  store i32 %21, ptr %4, align 4, !dbg !73
  br label %6, !dbg !74, !llvm.loop !75

22:                                               ; preds = %6
  %23 = load i32, ptr %3, align 4, !dbg !78
  ret i32 %23, !dbg !79
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_s6(i48 %0) #0 !dbg !80 {
  %2 = alloca %struct.s6, align 2
  store i48 %0, ptr %2, align 2
    #dbg_declare(ptr %2, !88, !DIExpression(), !89)
  %3 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 0, !dbg !90
  %4 = load i16, ptr %3, align 2, !dbg !90
  %5 = sext i16 %4 to i32, !dbg !91
  %6 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 1, !dbg !92
  %7 = load i16, ptr %6, align 2, !dbg !92
  %8 = sext i16 %7 to i32, !dbg !93
  %9 = mul nsw i32 %8, 2, !dbg !94
  %10 = sub nsw i32 %5, %9, !dbg !95
  %11 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 2, !dbg !96
  %12 = load i16, ptr %11, align 2, !dbg !96
  %13 = sext i16 %12 to i32, !dbg !97
  %14 = mul nsw i32 %13, 4, !dbg !98
  %15 = add nsw i32 %10, %14, !dbg !99
  ret i32 %15, !dbg !100
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c7(i56 %0) #0 !dbg !101 {
  %2 = alloca %struct.c7, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0
  store i56 %0, ptr %5, align 1
    #dbg_declare(ptr %2, !110, !DIExpression(), !111)
    #dbg_declare(ptr %3, !112, !DIExpression(), !113)
  store i32 0, ptr %3, align 4, !dbg !113
    #dbg_declare(ptr %4, !114, !DIExpression(), !116)
  store i32 0, ptr %4, align 4, !dbg !116
  br label %6, !dbg !117

6:                                                ; preds = %19, %1
  %7 = load i32, ptr %4, align 4, !dbg !118
  %8 = icmp slt i32 %7, 7, !dbg !120
  br i1 %8, label %9, label %22, !dbg !121

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !122
  %11 = mul nsw i32 %10, 2, !dbg !123
  %12 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0, !dbg !124
  %13 = load i32, ptr %4, align 4, !dbg !125
  %14 = sext i32 %13 to i64, !dbg !126
  %15 = getelementptr inbounds [7 x i8], ptr %12, i64 0, i64 %14, !dbg !126
  %16 = load i8, ptr %15, align 1, !dbg !126
  %17 = sext i8 %16 to i32, !dbg !126
  %18 = add nsw i32 %11, %17, !dbg !127
  store i32 %18, ptr %3, align 4, !dbg !128
  br label %19, !dbg !129

19:                                               ; preds = %9
  %20 = load i32, ptr %4, align 4, !dbg !130
  %21 = add nsw i32 %20, 1, !dbg !130
  store i32 %21, ptr %4, align 4, !dbg !130
  br label %6, !dbg !131, !llvm.loop !132

22:                                               ; preds = %6
  %23 = load i32, ptr %3, align 4, !dbg !134
  ret i32 %23, !dbg !135
}

; Function Attrs: noinline nounwind uwtable
define dso_local i24 @mk_c3(i32 noundef %0) #0 !dbg !136 {
  %2 = alloca %struct.c3, align 1
  %3 = alloca i32, align 4
  %4 = alloca i24, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !139, !DIExpression(), !140)
    #dbg_declare(ptr %2, !141, !DIExpression(), !142)
  %5 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !143
  %6 = load i32, ptr %3, align 4, !dbg !144
  %7 = trunc i32 %6 to i8, !dbg !145
  store i8 %7, ptr %5, align 1, !dbg !143
  %8 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !143
  %9 = load i32, ptr %3, align 4, !dbg !146
  %10 = add nsw i32 %9, 1, !dbg !147
  %11 = trunc i32 %10 to i8, !dbg !148
  store i8 %11, ptr %8, align 1, !dbg !143
  %12 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !143
  %13 = load i32, ptr %3, align 4, !dbg !149
  %14 = add nsw i32 %13, 2, !dbg !150
  %15 = trunc i32 %14 to i8, !dbg !151
  store i8 %15, ptr %12, align 1, !dbg !143
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 1 %2, i64 3, i1 false), !dbg !152
  %16 = load i24, ptr %4, align 4, !dbg !152
  ret i24 %16, !dbg !152
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i48 @mk_s6(i32 noundef %0) #0 !dbg !153 {
  %2 = alloca %struct.s6, align 2
  %3 = alloca i32, align 4
  %4 = alloca i48, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !156, !DIExpression(), !157)
    #dbg_declare(ptr %2, !158, !DIExpression(), !159)
  %5 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 0, !dbg !160
  %6 = load i32, ptr %3, align 4, !dbg !161
  %7 = trunc i32 %6 to i16, !dbg !162
  store i16 %7, ptr %5, align 2, !dbg !160
  %8 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 1, !dbg !160
  %9 = load i32, ptr %3, align 4, !dbg !163
  %10 = sub nsw i32 0, %9, !dbg !164
  %11 = trunc i32 %10 to i16, !dbg !165
  store i16 %11, ptr %8, align 2, !dbg !160
  %12 = getelementptr inbounds nuw %struct.s6, ptr %2, i32 0, i32 2, !dbg !160
  %13 = load i32, ptr %3, align 4, !dbg !166
  %14 = mul nsw i32 %13, 3, !dbg !167
  %15 = trunc i32 %14 to i16, !dbg !168
  store i16 %15, ptr %12, align 2, !dbg !160
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 2 %2, i64 6, i1 false), !dbg !169
  %16 = load i48, ptr %4, align 8, !dbg !169
  ret i48 %16, !dbg !169
}

; Function Attrs: noinline nounwind uwtable
define dso_local i56 @mk_c7(i32 noundef %0) #0 !dbg !170 {
  %2 = alloca %struct.c7, align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i56, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !173, !DIExpression(), !174)
    #dbg_declare(ptr %2, !175, !DIExpression(), !176)
    #dbg_declare(ptr %4, !177, !DIExpression(), !179)
  store i32 0, ptr %4, align 4, !dbg !179
  br label %6, !dbg !180

6:                                                ; preds = %18, %1
  %7 = load i32, ptr %4, align 4, !dbg !181
  %8 = icmp slt i32 %7, 7, !dbg !183
  br i1 %8, label %9, label %21, !dbg !184

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !185
  %11 = load i32, ptr %4, align 4, !dbg !186
  %12 = add nsw i32 %10, %11, !dbg !187
  %13 = trunc i32 %12 to i8, !dbg !188
  %14 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0, !dbg !189
  %15 = load i32, ptr %4, align 4, !dbg !190
  %16 = sext i32 %15 to i64, !dbg !191
  %17 = getelementptr inbounds [7 x i8], ptr %14, i64 0, i64 %16, !dbg !191
  store i8 %13, ptr %17, align 1, !dbg !192
  br label %18, !dbg !191

18:                                               ; preds = %9
  %19 = load i32, ptr %4, align 4, !dbg !193
  %20 = add nsw i32 %19, 1, !dbg !193
  store i32 %20, ptr %4, align 4, !dbg !193
  br label %6, !dbg !194, !llvm.loop !195

21:                                               ; preds = %6
  %22 = getelementptr inbounds nuw %struct.c7, ptr %2, i32 0, i32 0, !dbg !197
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %5, ptr align 1 %22, i64 7, i1 false), !dbg !197
  %23 = load i56, ptr %5, align 8, !dbg !197
  ret i56 %23, !dbg !197
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @pass_c3(ptr noundef %0, i32 noundef %1) #0 !dbg !198 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca %struct.c3, align 1
  %6 = alloca i24, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !202, !DIExpression(), !203)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !204, !DIExpression(), !205)
  %7 = load ptr, ptr %3, align 8, !dbg !206
  %8 = load i32, ptr %4, align 4, !dbg !207
  %9 = call i24 @mk_c3(i32 noundef %8), !dbg !208
  store i24 %9, ptr %5, align 1, !dbg !208
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 1 %5, i64 3, i1 false), !dbg !206
  %10 = load i24, ptr %6, align 4, !dbg !206
  %11 = call i32 %7(i24 %10), !dbg !206
  ret i32 %11, !dbg !209
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @bf_read() #0 !dbg !210 {
  %1 = load i72, ptr @g_bf, align 1, !dbg !213
  %2 = shl i72 %1, 42, !dbg !213
  %3 = ashr i72 %2, 42, !dbg !213
  %4 = trunc i72 %3 to i64, !dbg !213
  %5 = load i72, ptr @g_bf, align 1, !dbg !214
  %6 = shl i72 %5, 9, !dbg !214
  %7 = ashr i72 %6, 39, !dbg !214
  %8 = trunc i72 %7 to i64, !dbg !214
  %9 = mul nsw i64 %8, 3, !dbg !215
  %10 = add nsw i64 %4, %9, !dbg !216
  %11 = load i72, ptr @g_bf, align 1, !dbg !217
  %12 = ashr i72 %11, 63, !dbg !217
  %13 = trunc i72 %12 to i64, !dbg !217
  %14 = trunc i64 %13 to i32, !dbg !218
  %15 = mul nsw i32 %14, 7, !dbg !219
  %16 = sext i32 %15 to i64, !dbg !218
  %17 = add nsw i64 %10, %16, !dbg !220
  ret i64 %17, !dbg !221
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @bf_write(i64 noundef %0) #0 !dbg !222 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !225, !DIExpression(), !226)
  %3 = load i64, ptr %2, align 8, !dbg !227
  %4 = zext i64 %3 to i72, !dbg !228
  %5 = load i72, ptr @g_bf, align 1, !dbg !228
  %6 = and i72 %4, 1073741823, !dbg !228
  %7 = and i72 %5, -1073741824, !dbg !228
  %8 = or i72 %7, %6, !dbg !228
  store i72 %8, ptr @g_bf, align 1, !dbg !228
  %9 = shl i72 %6, 42, !dbg !228
  %10 = ashr i72 %9, 42, !dbg !228
  %11 = trunc i72 %10 to i64, !dbg !228
  %12 = load i64, ptr %2, align 8, !dbg !229
  %13 = sub nsw i64 0, %12, !dbg !230
  %14 = mul nsw i64 %13, 3, !dbg !231
  %15 = zext i64 %14 to i72, !dbg !232
  %16 = load i72, ptr @g_bf, align 1, !dbg !232
  %17 = and i72 %15, 8589934591, !dbg !232
  %18 = shl i72 %17, 30, !dbg !232
  %19 = and i72 %16, -9223372035781033985, !dbg !232
  %20 = or i72 %19, %18, !dbg !232
  store i72 %20, ptr @g_bf, align 1, !dbg !232
  %21 = shl i72 %17, 39, !dbg !232
  %22 = ashr i72 %21, 39, !dbg !232
  %23 = trunc i72 %22 to i64, !dbg !232
  %24 = load i64, ptr %2, align 8, !dbg !233
  %25 = zext i64 %24 to i72, !dbg !234
  %26 = load i72, ptr @g_bf, align 1, !dbg !234
  %27 = and i72 %25, 511, !dbg !234
  %28 = shl i72 %27, 63, !dbg !234
  %29 = and i72 %26, 9223372036854775807, !dbg !234
  %30 = or i72 %29, %28, !dbg !234
  store i72 %30, ptr @g_bf, align 1, !dbg !234
  %31 = shl i72 %27, 63, !dbg !234
  %32 = ashr i72 %31, 63, !dbg !234
  %33 = trunc i72 %32 to i64, !dbg !234
  ret void, !dbg !235
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "g_bf", scope: !2, file: !3, line: 15, type: !8, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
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
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "sum_c3", scope: !3, file: !3, line: 6, type: !22, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!22 = !DISubroutineType(types: !23)
!23 = !{!24, !25}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c3", file: !3, line: 2, size: 24, elements: !26)
!26 = !{!27, !28, !29}
!27 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !25, file: !3, line: 2, baseType: !5, size: 8)
!28 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !25, file: !3, line: 2, baseType: !5, size: 8, offset: 8)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !25, file: !3, line: 2, baseType: !5, size: 8, offset: 16)
!30 = !{}
!31 = !DILocalVariable(name: "s", arg: 1, scope: !21, file: !3, line: 6, type: !25)
!32 = !DILocation(line: 6, column: 22, scope: !21)
!33 = !DILocation(line: 6, column: 36, scope: !21)
!34 = !DILocation(line: 6, column: 34, scope: !21)
!35 = !DILocation(line: 6, column: 42, scope: !21)
!36 = !DILocation(line: 6, column: 40, scope: !21)
!37 = !DILocation(line: 6, column: 44, scope: !21)
!38 = !DILocation(line: 6, column: 38, scope: !21)
!39 = !DILocation(line: 6, column: 52, scope: !21)
!40 = !DILocation(line: 6, column: 50, scope: !21)
!41 = !DILocation(line: 6, column: 54, scope: !21)
!42 = !DILocation(line: 6, column: 48, scope: !21)
!43 = !DILocation(line: 6, column: 27, scope: !21)
!44 = distinct !DISubprogram(name: "sum_c5", scope: !3, file: !3, line: 7, type: !45, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!45 = !DISubroutineType(types: !46)
!46 = !{!24, !47}
!47 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c5", file: !3, line: 3, size: 40, elements: !48)
!48 = !{!49}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !47, file: !3, line: 3, baseType: !50, size: 40)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 40, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 5)
!53 = !DILocalVariable(name: "s", arg: 1, scope: !44, file: !3, line: 7, type: !47)
!54 = !DILocation(line: 7, column: 22, scope: !44)
!55 = !DILocalVariable(name: "t", scope: !44, file: !3, line: 7, type: !24)
!56 = !DILocation(line: 7, column: 31, scope: !44)
!57 = !DILocalVariable(name: "i", scope: !58, file: !3, line: 7, type: !24)
!58 = distinct !DILexicalBlock(scope: !44, file: !3, line: 7, column: 38)
!59 = !DILocation(line: 7, column: 47, scope: !58)
!60 = !DILocation(line: 7, column: 43, scope: !58)
!61 = !DILocation(line: 7, column: 54, scope: !62)
!62 = distinct !DILexicalBlock(scope: !58, file: !3, line: 7, column: 38)
!63 = !DILocation(line: 7, column: 56, scope: !62)
!64 = !DILocation(line: 7, column: 38, scope: !58)
!65 = !DILocation(line: 7, column: 70, scope: !62)
!66 = !DILocation(line: 7, column: 72, scope: !62)
!67 = !DILocation(line: 7, column: 80, scope: !62)
!68 = !DILocation(line: 7, column: 82, scope: !62)
!69 = !DILocation(line: 7, column: 78, scope: !62)
!70 = !DILocation(line: 7, column: 76, scope: !62)
!71 = !DILocation(line: 7, column: 68, scope: !62)
!72 = !DILocation(line: 7, column: 66, scope: !62)
!73 = !DILocation(line: 7, column: 62, scope: !62)
!74 = !DILocation(line: 7, column: 38, scope: !62)
!75 = distinct !{!75, !64, !76, !77}
!76 = !DILocation(line: 7, column: 83, scope: !58)
!77 = !{!"llvm.loop.mustprogress"}
!78 = !DILocation(line: 7, column: 93, scope: !44)
!79 = !DILocation(line: 7, column: 86, scope: !44)
!80 = distinct !DISubprogram(name: "sum_s6", scope: !3, file: !3, line: 8, type: !81, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!81 = !DISubroutineType(types: !82)
!82 = !{!24, !83}
!83 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s6", file: !3, line: 4, size: 48, elements: !84)
!84 = !{!85, !86, !87}
!85 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !83, file: !3, line: 4, baseType: !6, size: 16)
!86 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !83, file: !3, line: 4, baseType: !6, size: 16, offset: 16)
!87 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !83, file: !3, line: 4, baseType: !6, size: 16, offset: 32)
!88 = !DILocalVariable(name: "s", arg: 1, scope: !80, file: !3, line: 8, type: !83)
!89 = !DILocation(line: 8, column: 22, scope: !80)
!90 = !DILocation(line: 8, column: 36, scope: !80)
!91 = !DILocation(line: 8, column: 34, scope: !80)
!92 = !DILocation(line: 8, column: 42, scope: !80)
!93 = !DILocation(line: 8, column: 40, scope: !80)
!94 = !DILocation(line: 8, column: 44, scope: !80)
!95 = !DILocation(line: 8, column: 38, scope: !80)
!96 = !DILocation(line: 8, column: 52, scope: !80)
!97 = !DILocation(line: 8, column: 50, scope: !80)
!98 = !DILocation(line: 8, column: 54, scope: !80)
!99 = !DILocation(line: 8, column: 48, scope: !80)
!100 = !DILocation(line: 8, column: 27, scope: !80)
!101 = distinct !DISubprogram(name: "sum_c7", scope: !3, file: !3, line: 9, type: !102, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!102 = !DISubroutineType(types: !103)
!103 = !{!24, !104}
!104 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c7", file: !3, line: 5, size: 56, elements: !105)
!105 = !{!106}
!106 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !104, file: !3, line: 5, baseType: !107, size: 56)
!107 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 56, elements: !108)
!108 = !{!109}
!109 = !DISubrange(count: 7)
!110 = !DILocalVariable(name: "s", arg: 1, scope: !101, file: !3, line: 9, type: !104)
!111 = !DILocation(line: 9, column: 22, scope: !101)
!112 = !DILocalVariable(name: "t", scope: !101, file: !3, line: 9, type: !24)
!113 = !DILocation(line: 9, column: 31, scope: !101)
!114 = !DILocalVariable(name: "i", scope: !115, file: !3, line: 9, type: !24)
!115 = distinct !DILexicalBlock(scope: !101, file: !3, line: 9, column: 38)
!116 = !DILocation(line: 9, column: 47, scope: !115)
!117 = !DILocation(line: 9, column: 43, scope: !115)
!118 = !DILocation(line: 9, column: 54, scope: !119)
!119 = distinct !DILexicalBlock(scope: !115, file: !3, line: 9, column: 38)
!120 = !DILocation(line: 9, column: 56, scope: !119)
!121 = !DILocation(line: 9, column: 38, scope: !115)
!122 = !DILocation(line: 9, column: 70, scope: !119)
!123 = !DILocation(line: 9, column: 72, scope: !119)
!124 = !DILocation(line: 9, column: 80, scope: !119)
!125 = !DILocation(line: 9, column: 82, scope: !119)
!126 = !DILocation(line: 9, column: 78, scope: !119)
!127 = !DILocation(line: 9, column: 76, scope: !119)
!128 = !DILocation(line: 9, column: 68, scope: !119)
!129 = !DILocation(line: 9, column: 66, scope: !119)
!130 = !DILocation(line: 9, column: 62, scope: !119)
!131 = !DILocation(line: 9, column: 38, scope: !119)
!132 = distinct !{!132, !121, !133, !77}
!133 = !DILocation(line: 9, column: 83, scope: !115)
!134 = !DILocation(line: 9, column: 93, scope: !101)
!135 = !DILocation(line: 9, column: 86, scope: !101)
!136 = distinct !DISubprogram(name: "mk_c3", scope: !3, file: !3, line: 10, type: !137, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!137 = !DISubroutineType(types: !138)
!138 = !{!25, !24}
!139 = !DILocalVariable(name: "x", arg: 1, scope: !136, file: !3, line: 10, type: !24)
!140 = !DILocation(line: 10, column: 21, scope: !136)
!141 = !DILocalVariable(name: "s", scope: !136, file: !3, line: 10, type: !25)
!142 = !DILocation(line: 10, column: 36, scope: !136)
!143 = !DILocation(line: 10, column: 40, scope: !136)
!144 = !DILocation(line: 10, column: 47, scope: !136)
!145 = !DILocation(line: 10, column: 41, scope: !136)
!146 = !DILocation(line: 10, column: 57, scope: !136)
!147 = !DILocation(line: 10, column: 59, scope: !136)
!148 = !DILocation(line: 10, column: 50, scope: !136)
!149 = !DILocation(line: 10, column: 72, scope: !136)
!150 = !DILocation(line: 10, column: 74, scope: !136)
!151 = !DILocation(line: 10, column: 65, scope: !136)
!152 = !DILocation(line: 10, column: 81, scope: !136)
!153 = distinct !DISubprogram(name: "mk_s6", scope: !3, file: !3, line: 11, type: !154, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!154 = !DISubroutineType(types: !155)
!155 = !{!83, !24}
!156 = !DILocalVariable(name: "x", arg: 1, scope: !153, file: !3, line: 11, type: !24)
!157 = !DILocation(line: 11, column: 21, scope: !153)
!158 = !DILocalVariable(name: "s", scope: !153, file: !3, line: 11, type: !83)
!159 = !DILocation(line: 11, column: 36, scope: !153)
!160 = !DILocation(line: 11, column: 40, scope: !153)
!161 = !DILocation(line: 11, column: 48, scope: !153)
!162 = !DILocation(line: 11, column: 41, scope: !153)
!163 = !DILocation(line: 11, column: 59, scope: !153)
!164 = !DILocation(line: 11, column: 58, scope: !153)
!165 = !DILocation(line: 11, column: 51, scope: !153)
!166 = !DILocation(line: 11, column: 70, scope: !153)
!167 = !DILocation(line: 11, column: 72, scope: !153)
!168 = !DILocation(line: 11, column: 62, scope: !153)
!169 = !DILocation(line: 11, column: 79, scope: !153)
!170 = distinct !DISubprogram(name: "mk_c7", scope: !3, file: !3, line: 12, type: !171, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!171 = !DISubroutineType(types: !172)
!172 = !{!104, !24}
!173 = !DILocalVariable(name: "x", arg: 1, scope: !170, file: !3, line: 12, type: !24)
!174 = !DILocation(line: 12, column: 21, scope: !170)
!175 = !DILocalVariable(name: "s", scope: !170, file: !3, line: 12, type: !104)
!176 = !DILocation(line: 12, column: 36, scope: !170)
!177 = !DILocalVariable(name: "i", scope: !178, file: !3, line: 12, type: !24)
!178 = distinct !DILexicalBlock(scope: !170, file: !3, line: 12, column: 39)
!179 = !DILocation(line: 12, column: 48, scope: !178)
!180 = !DILocation(line: 12, column: 44, scope: !178)
!181 = !DILocation(line: 12, column: 55, scope: !182)
!182 = distinct !DILexicalBlock(scope: !178, file: !3, line: 12, column: 39)
!183 = !DILocation(line: 12, column: 57, scope: !182)
!184 = !DILocation(line: 12, column: 39, scope: !178)
!185 = !DILocation(line: 12, column: 83, scope: !182)
!186 = !DILocation(line: 12, column: 87, scope: !182)
!187 = !DILocation(line: 12, column: 85, scope: !182)
!188 = !DILocation(line: 12, column: 76, scope: !182)
!189 = !DILocation(line: 12, column: 69, scope: !182)
!190 = !DILocation(line: 12, column: 71, scope: !182)
!191 = !DILocation(line: 12, column: 67, scope: !182)
!192 = !DILocation(line: 12, column: 74, scope: !182)
!193 = !DILocation(line: 12, column: 63, scope: !182)
!194 = !DILocation(line: 12, column: 39, scope: !182)
!195 = distinct !{!195, !184, !196, !77}
!196 = !DILocation(line: 12, column: 88, scope: !178)
!197 = !DILocation(line: 12, column: 91, scope: !170)
!198 = distinct !DISubprogram(name: "pass_c3", scope: !3, file: !3, line: 13, type: !199, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!199 = !DISubroutineType(types: !200)
!200 = !{!24, !201, !24}
!201 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!202 = !DILocalVariable(name: "f", arg: 1, scope: !198, file: !3, line: 13, type: !201)
!203 = !DILocation(line: 13, column: 19, scope: !198)
!204 = !DILocalVariable(name: "x", arg: 2, scope: !198, file: !3, line: 13, type: !24)
!205 = !DILocation(line: 13, column: 38, scope: !198)
!206 = !DILocation(line: 13, column: 50, scope: !198)
!207 = !DILocation(line: 13, column: 58, scope: !198)
!208 = !DILocation(line: 13, column: 52, scope: !198)
!209 = !DILocation(line: 13, column: 43, scope: !198)
!210 = distinct !DISubprogram(name: "bf_read", scope: !3, file: !3, line: 16, type: !211, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2)
!211 = !DISubroutineType(types: !212)
!212 = !{!11}
!213 = !DILocation(line: 16, column: 34, scope: !210)
!214 = !DILocation(line: 16, column: 43, scope: !210)
!215 = !DILocation(line: 16, column: 45, scope: !210)
!216 = !DILocation(line: 16, column: 36, scope: !210)
!217 = !DILocation(line: 16, column: 56, scope: !210)
!218 = !DILocation(line: 16, column: 51, scope: !210)
!219 = !DILocation(line: 16, column: 58, scope: !210)
!220 = !DILocation(line: 16, column: 49, scope: !210)
!221 = !DILocation(line: 16, column: 22, scope: !210)
!222 = distinct !DISubprogram(name: "bf_write", scope: !3, file: !3, line: 17, type: !223, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!223 = !DISubroutineType(types: !224)
!224 = !{null, !11}
!225 = !DILocalVariable(name: "x", arg: 1, scope: !222, file: !3, line: 17, type: !11)
!226 = !DILocation(line: 17, column: 20, scope: !222)
!227 = !DILocation(line: 17, column: 34, scope: !222)
!228 = !DILocation(line: 17, column: 32, scope: !222)
!229 = !DILocation(line: 17, column: 47, scope: !222)
!230 = !DILocation(line: 17, column: 46, scope: !222)
!231 = !DILocation(line: 17, column: 49, scope: !222)
!232 = !DILocation(line: 17, column: 44, scope: !222)
!233 = !DILocation(line: 17, column: 63, scope: !222)
!234 = !DILocation(line: 17, column: 61, scope: !222)
!235 = !DILocation(line: 17, column: 66, scope: !222)
