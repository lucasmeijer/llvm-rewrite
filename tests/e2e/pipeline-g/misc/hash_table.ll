; @source: tests/e2e/src/misc/hash_table.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/hash_table.c'
source_filename = "tests/e2e/src/misc/hash_table.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.entry = type { [16 x i8], i32, i32 }

@.str = private unnamed_addr constant [6 x i8] c"key%d\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"key13\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"%ld %d %d\0A\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [5 x i8] c"nope\00", align 1, !dbg !14
@table = internal global [64 x %struct.entry] zeroinitializer, align 16, !dbg !19

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !48 {
  %1 = alloca i32, align 4
  %2 = alloca [16 x i8], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !59
    #dbg_declare(ptr %2, !52, !DIExpression(), !60)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !61
    #dbg_declare(ptr %3, !53, !DIExpression(), !62)
  store i32 0, ptr %3, align 4, !dbg !63, !tbaa !64
  br label %6, !dbg !61

6:                                                ; preds = %19, %0
  %7 = load i32, ptr %3, align 4, !dbg !65, !tbaa !64
  %8 = icmp slt i32 %7, 40, !dbg !67
  br i1 %8, label %10, label %9, !dbg !68

9:                                                ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !69
  br label %22

10:                                               ; preds = %6
  %11 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !70
  %12 = load i32, ptr %3, align 4, !dbg !72, !tbaa !64
  %13 = mul nsw i32 %12, 13, !dbg !73
  %14 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef %11, i64 noundef 16, ptr noundef @.str, i32 noundef %13) #5, !dbg !74
  %15 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !75
  %16 = load i32, ptr %3, align 4, !dbg !76, !tbaa !64
  %17 = load i32, ptr %3, align 4, !dbg !77, !tbaa !64
  %18 = mul nsw i32 %16, %17, !dbg !78
  call void @put(ptr noundef %15, i32 noundef %18), !dbg !79
  br label %19, !dbg !80

19:                                               ; preds = %10
  %20 = load i32, ptr %3, align 4, !dbg !81, !tbaa !64
  %21 = add nsw i32 %20, 1, !dbg !82
  store i32 %21, ptr %3, align 4, !dbg !83, !tbaa !64
  br label %6, !dbg !69, !llvm.loop !84

22:                                               ; preds = %9
  call void @put(ptr noundef @.str.1, i32 noundef -5), !dbg !88
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !89
    #dbg_declare(ptr %4, !55, !DIExpression(), !90)
  store i64 0, ptr %4, align 8, !dbg !91, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !94
    #dbg_declare(ptr %5, !57, !DIExpression(), !95)
  store i32 0, ptr %5, align 4, !dbg !96, !tbaa !64
  br label %23, !dbg !94

23:                                               ; preds = %37, %22
  %24 = load i32, ptr %5, align 4, !dbg !97, !tbaa !64
  %25 = icmp slt i32 %24, 60, !dbg !99
  br i1 %25, label %27, label %26, !dbg !100

26:                                               ; preds = %23
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !101
  br label %40

27:                                               ; preds = %23
  %28 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !102
  %29 = load i32, ptr %5, align 4, !dbg !104, !tbaa !64
  %30 = mul nsw i32 %29, 13, !dbg !105
  %31 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef %28, i64 noundef 16, ptr noundef @.str, i32 noundef %30) #5, !dbg !106
  %32 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !107
  %33 = call i32 @get(ptr noundef %32), !dbg !108
  %34 = sext i32 %33 to i64, !dbg !108
  %35 = load i64, ptr %4, align 8, !dbg !109, !tbaa !92
  %36 = add nsw i64 %35, %34, !dbg !110
  store i64 %36, ptr %4, align 8, !dbg !111, !tbaa !92
  br label %37, !dbg !112

37:                                               ; preds = %27
  %38 = load i32, ptr %5, align 4, !dbg !113, !tbaa !64
  %39 = add nsw i32 %38, 1, !dbg !114
  store i32 %39, ptr %5, align 4, !dbg !115, !tbaa !64
  br label %23, !dbg !101, !llvm.loop !116

40:                                               ; preds = %26
  %41 = load i64, ptr %4, align 8, !dbg !119, !tbaa !92
  %42 = call i32 @get(ptr noundef @.str.1), !dbg !120
  %43 = call i32 @get(ptr noundef @.str.3), !dbg !121
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %41, i32 noundef %42, i32 noundef %43), !dbg !122
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !123
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !123
  ret i32 0, !dbg !124
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !125 i32 @snprintf(ptr noundef, i64 noundef, ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal void @put(ptr noundef %0, i32 noundef %1) #0 !dbg !137 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !145
    #dbg_declare(ptr %3, !141, !DIExpression(), !148)
  store i32 %1, ptr %4, align 4, !tbaa !64
    #dbg_declare(ptr %4, !142, !DIExpression(), !149)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !150
    #dbg_declare(ptr %5, !143, !DIExpression(), !151)
  %6 = load ptr, ptr %3, align 8, !dbg !152, !tbaa !145
  %7 = call i32 @hash(ptr noundef %6), !dbg !153
  %8 = urem i32 %7, 64, !dbg !154
  store i32 %8, ptr %5, align 4, !dbg !155, !tbaa !64
  br label %9, !dbg !156

9:                                                ; preds = %27, %2
  %10 = load i32, ptr %5, align 4, !dbg !157, !tbaa !64
  %11 = zext i32 %10 to i64, !dbg !158
  %12 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %11, !dbg !158
  %13 = getelementptr inbounds nuw %struct.entry, ptr %12, i32 0, i32 2, !dbg !159
  %14 = load i32, ptr %13, align 4, !dbg !159, !tbaa !160
  %15 = icmp ne i32 %14, 0, !dbg !162
  br i1 %15, label %16, label %25, !dbg !163

16:                                               ; preds = %9
  %17 = load i32, ptr %5, align 4, !dbg !164, !tbaa !64
  %18 = zext i32 %17 to i64, !dbg !165
  %19 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %18, !dbg !165
  %20 = getelementptr inbounds nuw %struct.entry, ptr %19, i32 0, i32 0, !dbg !166
  %21 = getelementptr inbounds [16 x i8], ptr %20, i64 0, i64 0, !dbg !165
  %22 = load ptr, ptr %3, align 8, !dbg !167, !tbaa !145
  %23 = call i32 @strcmp(ptr noundef %21, ptr noundef %22) #6, !dbg !168
  %24 = icmp ne i32 %23, 0, !dbg !169
  br label %25

25:                                               ; preds = %16, %9
  %26 = phi i1 [ false, %9 ], [ %24, %16 ], !dbg !170
  br i1 %26, label %27, label %31, !dbg !171

27:                                               ; preds = %25
  %28 = load i32, ptr %5, align 4, !dbg !172, !tbaa !64
  %29 = add i32 %28, 1, !dbg !173
  %30 = urem i32 %29, 64, !dbg !174
  store i32 %30, ptr %5, align 4, !dbg !175, !tbaa !64
  br label %9, !dbg !156, !llvm.loop !176

31:                                               ; preds = %25
  %32 = load i32, ptr %5, align 4, !dbg !178, !tbaa !64
  %33 = zext i32 %32 to i64, !dbg !179
  %34 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %33, !dbg !179
  %35 = getelementptr inbounds nuw %struct.entry, ptr %34, i32 0, i32 0, !dbg !180
  %36 = getelementptr inbounds [16 x i8], ptr %35, i64 0, i64 0, !dbg !179
  %37 = load ptr, ptr %3, align 8, !dbg !181, !tbaa !145
  %38 = call ptr @strcpy(ptr noundef %36, ptr noundef %37) #5, !dbg !182
  %39 = load i32, ptr %4, align 4, !dbg !183, !tbaa !64
  %40 = load i32, ptr %5, align 4, !dbg !184, !tbaa !64
  %41 = zext i32 %40 to i64, !dbg !185
  %42 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %41, !dbg !185
  %43 = getelementptr inbounds nuw %struct.entry, ptr %42, i32 0, i32 1, !dbg !186
  store i32 %39, ptr %43, align 8, !dbg !187, !tbaa !188
  %44 = load i32, ptr %5, align 4, !dbg !189, !tbaa !64
  %45 = zext i32 %44 to i64, !dbg !190
  %46 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %45, !dbg !190
  %47 = getelementptr inbounds nuw %struct.entry, ptr %46, i32 0, i32 2, !dbg !191
  store i32 1, ptr %47, align 4, !dbg !192, !tbaa !160
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !193
  ret void, !dbg !194
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @get(ptr noundef %0) #0 !dbg !195 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !145
    #dbg_declare(ptr %3, !199, !DIExpression(), !201)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !202
    #dbg_declare(ptr %4, !200, !DIExpression(), !203)
  %6 = load ptr, ptr %3, align 8, !dbg !204, !tbaa !145
  %7 = call i32 @hash(ptr noundef %6), !dbg !205
  %8 = urem i32 %7, 64, !dbg !206
  store i32 %8, ptr %4, align 4, !dbg !207, !tbaa !64
  br label %9, !dbg !208

9:                                                ; preds = %31, %1
  %10 = load i32, ptr %4, align 4, !dbg !209, !tbaa !64
  %11 = zext i32 %10 to i64, !dbg !210
  %12 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %11, !dbg !210
  %13 = getelementptr inbounds nuw %struct.entry, ptr %12, i32 0, i32 2, !dbg !211
  %14 = load i32, ptr %13, align 4, !dbg !211, !tbaa !160
  %15 = icmp ne i32 %14, 0, !dbg !212
  br i1 %15, label %16, label %35, !dbg !213

16:                                               ; preds = %9
  %17 = load i32, ptr %4, align 4, !dbg !214, !tbaa !64
  %18 = zext i32 %17 to i64, !dbg !217
  %19 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %18, !dbg !217
  %20 = getelementptr inbounds nuw %struct.entry, ptr %19, i32 0, i32 0, !dbg !218
  %21 = getelementptr inbounds [16 x i8], ptr %20, i64 0, i64 0, !dbg !217
  %22 = load ptr, ptr %3, align 8, !dbg !219, !tbaa !145
  %23 = call i32 @strcmp(ptr noundef %21, ptr noundef %22) #6, !dbg !220
  %24 = icmp ne i32 %23, 0, !dbg !221
  br i1 %24, label %31, label %25, !dbg !222

25:                                               ; preds = %16
  %26 = load i32, ptr %4, align 4, !dbg !223, !tbaa !64
  %27 = zext i32 %26 to i64, !dbg !224
  %28 = getelementptr inbounds nuw [64 x %struct.entry], ptr @table, i64 0, i64 %27, !dbg !224
  %29 = getelementptr inbounds nuw %struct.entry, ptr %28, i32 0, i32 1, !dbg !225
  %30 = load i32, ptr %29, align 8, !dbg !226, !tbaa !188
  store i32 %30, ptr %2, align 4, !dbg !227
  store i32 1, ptr %5, align 4
  br label %36, !dbg !227

31:                                               ; preds = %16
  %32 = load i32, ptr %4, align 4, !dbg !228, !tbaa !64
  %33 = add i32 %32, 1, !dbg !229
  %34 = urem i32 %33, 64, !dbg !230
  store i32 %34, ptr %4, align 4, !dbg !231, !tbaa !64
  br label %9, !dbg !208, !llvm.loop !232

35:                                               ; preds = %9
  store i32 -1, ptr %2, align 4, !dbg !234
  store i32 1, ptr %5, align 4
  br label %36, !dbg !234

36:                                               ; preds = %35, %25
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !235
  %37 = load i32, ptr %2, align 4, !dbg !236
  ret i32 %37, !dbg !237
}

declare !dbg !238 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind uwtable
define internal i32 @hash(ptr noundef %0) #0 !dbg !241 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store ptr %0, ptr %2, align 8, !tbaa !145
    #dbg_declare(ptr %2, !245, !DIExpression(), !247)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !248
    #dbg_declare(ptr %3, !246, !DIExpression(), !249)
  store i32 5381, ptr %3, align 4, !dbg !250, !tbaa !64
  br label %4, !dbg !251

4:                                                ; preds = %8, %1
  %5 = load ptr, ptr %2, align 8, !dbg !252, !tbaa !145
  %6 = load i8, ptr %5, align 1, !dbg !253, !tbaa !254
  %7 = icmp ne i8 %6, 0, !dbg !255
  br i1 %7, label %8, label %16, !dbg !256

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !dbg !257, !tbaa !64
  %10 = mul i32 %9, 33, !dbg !258
  %11 = load ptr, ptr %2, align 8, !dbg !259, !tbaa !145
  %12 = getelementptr inbounds nuw i8, ptr %11, i32 1, !dbg !260
  store ptr %12, ptr %2, align 8, !dbg !261, !tbaa !145
  %13 = load i8, ptr %11, align 1, !dbg !262, !tbaa !254
  %14 = zext i8 %13 to i32, !dbg !263
  %15 = add i32 %10, %14, !dbg !264
  store i32 %15, ptr %3, align 4, !dbg !265, !tbaa !64
  br label %4, !dbg !251, !llvm.loop !266

16:                                               ; preds = %4
  %17 = load i32, ptr %3, align 4, !dbg !267, !tbaa !64
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !268
  ret i32 %17, !dbg !269
}

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !270 i32 @strcmp(ptr noundef, ptr noundef) #4

; Function Attrs: nounwind
declare !dbg !274 ptr @strcpy(ptr noundef, ptr noundef) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!21}
!llvm.module.flags = !{!37, !38, !39, !40, !41}
!llvm.ident = !{!42}
!llvm.errno.tbaa = !{!43}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/hash_table.c", directory: ".", checksumkind: CSK_MD5, checksum: "06e320d116fe28c20ca5afeab03ee08d")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 21, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !12)
!12 = !{!13}
!13 = !DISubrange(count: 11)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 5)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "table", scope: !21, file: !2, line: 6, type: !25, isLocal: true, isDefinition: true)
!21 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !22, globals: !24, splitDebugInlining: false, nameTableKind: None)
!22 = !{!23}
!23 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!24 = !{!0, !7, !9, !14, !19}
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 12288, elements: !35)
!26 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "entry", file: !2, line: 5, size: 192, elements: !27)
!27 = !{!28, !32, !34}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "key", scope: !26, file: !2, line: 5, baseType: !29, size: 128)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 16)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "value", scope: !26, file: !2, line: 5, baseType: !33, size: 32, offset: 128)
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "used", scope: !26, file: !2, line: 5, baseType: !33, size: 32, offset: 160)
!35 = !{!36}
!36 = !DISubrange(count: 64)
!37 = !{i32 7, !"Dwarf Version", i32 5}
!38 = !{i32 2, !"Debug Info Version", i32 3}
!39 = !{i32 8, !"PIC Level", i32 2}
!40 = !{i32 7, !"PIE Level", i32 2}
!41 = !{i32 7, !"uwtable", i32 2}
!42 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!43 = !{!44, !45, i64 0}
!44 = !{!"__libc_errno", !45, i64 0}
!45 = !{!"int", !46, i64 0}
!46 = !{!"omnipotent char", !47, i64 0}
!47 = !{!"Simple C/C++ TBAA"}
!48 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 18, type: !49, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !21, retainedNodes: !51, keyInstructions: true)
!49 = !DISubroutineType(types: !50)
!50 = !{!33}
!51 = !{!52, !53, !55, !57}
!52 = !DILocalVariable(name: "k", scope: !48, file: !2, line: 19, type: !29)
!53 = !DILocalVariable(name: "i", scope: !54, file: !2, line: 20, type: !33)
!54 = distinct !DILexicalBlock(scope: !48, file: !2, line: 20, column: 3)
!55 = !DILocalVariable(name: "s", scope: !48, file: !2, line: 22, type: !56)
!56 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!57 = !DILocalVariable(name: "i", scope: !58, file: !2, line: 23, type: !33)
!58 = distinct !DILexicalBlock(scope: !48, file: !2, line: 23, column: 3)
!59 = !DILocation(line: 19, column: 3, scope: !48)
!60 = !DILocation(line: 19, column: 8, scope: !48)
!61 = !DILocation(line: 20, column: 8, scope: !54)
!62 = !DILocation(line: 20, column: 12, scope: !54)
!63 = !DILocation(line: 20, column: 12, scope: !54, atomGroup: 1, atomRank: 1)
!64 = !{!45, !45, i64 0}
!65 = !DILocation(line: 20, column: 19, scope: !66)
!66 = distinct !DILexicalBlock(scope: !54, file: !2, line: 20, column: 3)
!67 = !DILocation(line: 20, column: 21, scope: !66, atomGroup: 2, atomRank: 1)
!68 = !DILocation(line: 20, column: 3, scope: !54, atomGroup: 3, atomRank: 1)
!69 = !DILocation(line: 20, column: 3, scope: !66)
!70 = !DILocation(line: 20, column: 43, scope: !71)
!71 = distinct !DILexicalBlock(scope: !66, file: !2, line: 20, column: 32)
!72 = !DILocation(line: 20, column: 65, scope: !71)
!73 = !DILocation(line: 20, column: 67, scope: !71)
!74 = !DILocation(line: 20, column: 34, scope: !71)
!75 = !DILocation(line: 20, column: 78, scope: !71)
!76 = !DILocation(line: 20, column: 81, scope: !71)
!77 = !DILocation(line: 20, column: 85, scope: !71)
!78 = !DILocation(line: 20, column: 83, scope: !71)
!79 = !DILocation(line: 20, column: 74, scope: !71)
!80 = !DILocation(line: 20, column: 89, scope: !71, atomGroup: 5, atomRank: 1)
!81 = !DILocation(line: 20, column: 28, scope: !66)
!82 = !DILocation(line: 20, column: 28, scope: !66, atomGroup: 4, atomRank: 2)
!83 = !DILocation(line: 20, column: 28, scope: !66, atomGroup: 4, atomRank: 1)
!84 = distinct !{!84, !85, !86, !87}
!85 = !DILocation(line: 20, column: 3, scope: !54)
!86 = !DILocation(line: 20, column: 89, scope: !54)
!87 = !{!"llvm.loop.mustprogress"}
!88 = !DILocation(line: 21, column: 3, scope: !48)
!89 = !DILocation(line: 22, column: 3, scope: !48)
!90 = !DILocation(line: 22, column: 8, scope: !48)
!91 = !DILocation(line: 22, column: 8, scope: !48, atomGroup: 6, atomRank: 1)
!92 = !{!93, !93, i64 0}
!93 = !{!"long", !46, i64 0}
!94 = !DILocation(line: 23, column: 8, scope: !58)
!95 = !DILocation(line: 23, column: 12, scope: !58)
!96 = !DILocation(line: 23, column: 12, scope: !58, atomGroup: 7, atomRank: 1)
!97 = !DILocation(line: 23, column: 19, scope: !98)
!98 = distinct !DILexicalBlock(scope: !58, file: !2, line: 23, column: 3)
!99 = !DILocation(line: 23, column: 21, scope: !98, atomGroup: 8, atomRank: 1)
!100 = !DILocation(line: 23, column: 3, scope: !58, atomGroup: 9, atomRank: 1)
!101 = !DILocation(line: 23, column: 3, scope: !98)
!102 = !DILocation(line: 23, column: 43, scope: !103)
!103 = distinct !DILexicalBlock(scope: !98, file: !2, line: 23, column: 32)
!104 = !DILocation(line: 23, column: 65, scope: !103)
!105 = !DILocation(line: 23, column: 67, scope: !103)
!106 = !DILocation(line: 23, column: 34, scope: !103)
!107 = !DILocation(line: 23, column: 83, scope: !103)
!108 = !DILocation(line: 23, column: 79, scope: !103)
!109 = !DILocation(line: 23, column: 76, scope: !103)
!110 = !DILocation(line: 23, column: 76, scope: !103, atomGroup: 10, atomRank: 2)
!111 = !DILocation(line: 23, column: 76, scope: !103, atomGroup: 10, atomRank: 1)
!112 = !DILocation(line: 23, column: 87, scope: !103, atomGroup: 12, atomRank: 1)
!113 = !DILocation(line: 23, column: 28, scope: !98)
!114 = !DILocation(line: 23, column: 28, scope: !98, atomGroup: 11, atomRank: 2)
!115 = !DILocation(line: 23, column: 28, scope: !98, atomGroup: 11, atomRank: 1)
!116 = distinct !{!116, !117, !118, !87}
!117 = !DILocation(line: 23, column: 3, scope: !58)
!118 = !DILocation(line: 23, column: 87, scope: !58)
!119 = !DILocation(line: 24, column: 25, scope: !48)
!120 = !DILocation(line: 24, column: 28, scope: !48)
!121 = !DILocation(line: 24, column: 42, scope: !48)
!122 = !DILocation(line: 24, column: 3, scope: !48)
!123 = !DILocation(line: 26, column: 1, scope: !48)
!124 = !DILocation(line: 25, column: 3, scope: !48, atomGroup: 14, atomRank: 1)
!125 = !DISubprogram(name: "snprintf", scope: !126, file: !126, line: 392, type: !127, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!126 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!127 = !DISubroutineType(types: !128)
!128 = !{!33, !129, !131, !134, null}
!129 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !130)
!130 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!131 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !132, line: 18, baseType: !133)
!132 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!133 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!134 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !135)
!135 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !136, size: 64)
!136 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!137 = distinct !DISubprogram(name: "put", scope: !2, file: !2, line: 8, type: !138, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !21, retainedNodes: !140, keyInstructions: true)
!138 = !DISubroutineType(types: !139)
!139 = !{null, !135, !33}
!140 = !{!141, !142, !143}
!141 = !DILocalVariable(name: "k", arg: 1, scope: !137, file: !2, line: 8, type: !135)
!142 = !DILocalVariable(name: "v", arg: 2, scope: !137, file: !2, line: 8, type: !33)
!143 = !DILocalVariable(name: "i", scope: !137, file: !2, line: 9, type: !144)
!144 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!145 = !{!146, !146, i64 0}
!146 = !{!"p1 omnipotent char", !147, i64 0}
!147 = !{!"any pointer", !46, i64 0}
!148 = !DILocation(line: 8, column: 29, scope: !137)
!149 = !DILocation(line: 8, column: 36, scope: !137)
!150 = !DILocation(line: 9, column: 3, scope: !137)
!151 = !DILocation(line: 9, column: 12, scope: !137)
!152 = !DILocation(line: 9, column: 21, scope: !137)
!153 = !DILocation(line: 9, column: 16, scope: !137)
!154 = !DILocation(line: 9, column: 24, scope: !137, atomGroup: 1, atomRank: 2)
!155 = !DILocation(line: 9, column: 12, scope: !137, atomGroup: 1, atomRank: 1)
!156 = !DILocation(line: 10, column: 3, scope: !137)
!157 = !DILocation(line: 10, column: 16, scope: !137)
!158 = !DILocation(line: 10, column: 10, scope: !137)
!159 = !DILocation(line: 10, column: 19, scope: !137)
!160 = !{!161, !45, i64 20}
!161 = !{!"entry", !46, i64 0, !45, i64 16, !45, i64 20}
!162 = !DILocation(line: 10, column: 10, scope: !137, atomGroup: 2, atomRank: 2)
!163 = !DILocation(line: 10, column: 24, scope: !137, atomGroup: 2, atomRank: 1)
!164 = !DILocation(line: 10, column: 40, scope: !137)
!165 = !DILocation(line: 10, column: 34, scope: !137)
!166 = !DILocation(line: 10, column: 43, scope: !137)
!167 = !DILocation(line: 10, column: 48, scope: !137)
!168 = !DILocation(line: 10, column: 27, scope: !137)
!169 = !DILocation(line: 10, column: 24, scope: !137)
!170 = !DILocation(line: 0, scope: !137)
!171 = !DILocation(line: 10, column: 3, scope: !137, atomGroup: 3, atomRank: 1)
!172 = !DILocation(line: 10, column: 57, scope: !137)
!173 = !DILocation(line: 10, column: 59, scope: !137)
!174 = !DILocation(line: 10, column: 64, scope: !137, atomGroup: 4, atomRank: 2)
!175 = !DILocation(line: 10, column: 54, scope: !137, atomGroup: 4, atomRank: 1)
!176 = distinct !{!176, !156, !177, !87}
!177 = !DILocation(line: 10, column: 66, scope: !137)
!178 = !DILocation(line: 11, column: 16, scope: !137)
!179 = !DILocation(line: 11, column: 10, scope: !137)
!180 = !DILocation(line: 11, column: 19, scope: !137)
!181 = !DILocation(line: 11, column: 24, scope: !137)
!182 = !DILocation(line: 11, column: 3, scope: !137)
!183 = !DILocation(line: 11, column: 45, scope: !137, atomGroup: 5, atomRank: 2)
!184 = !DILocation(line: 11, column: 34, scope: !137)
!185 = !DILocation(line: 11, column: 28, scope: !137)
!186 = !DILocation(line: 11, column: 37, scope: !137)
!187 = !DILocation(line: 11, column: 43, scope: !137, atomGroup: 5, atomRank: 1)
!188 = !{!161, !45, i64 16}
!189 = !DILocation(line: 11, column: 54, scope: !137)
!190 = !DILocation(line: 11, column: 48, scope: !137)
!191 = !DILocation(line: 11, column: 57, scope: !137)
!192 = !DILocation(line: 11, column: 62, scope: !137, atomGroup: 6, atomRank: 1)
!193 = !DILocation(line: 12, column: 1, scope: !137)
!194 = !DILocation(line: 12, column: 1, scope: !137, atomGroup: 7, atomRank: 1)
!195 = distinct !DISubprogram(name: "get", scope: !2, file: !2, line: 13, type: !196, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !21, retainedNodes: !198, keyInstructions: true)
!196 = !DISubroutineType(types: !197)
!197 = !{!33, !135}
!198 = !{!199, !200}
!199 = !DILocalVariable(name: "k", arg: 1, scope: !195, file: !2, line: 13, type: !135)
!200 = !DILocalVariable(name: "i", scope: !195, file: !2, line: 14, type: !144)
!201 = !DILocation(line: 13, column: 28, scope: !195)
!202 = !DILocation(line: 14, column: 3, scope: !195)
!203 = !DILocation(line: 14, column: 12, scope: !195)
!204 = !DILocation(line: 14, column: 21, scope: !195)
!205 = !DILocation(line: 14, column: 16, scope: !195)
!206 = !DILocation(line: 14, column: 24, scope: !195, atomGroup: 1, atomRank: 2)
!207 = !DILocation(line: 14, column: 12, scope: !195, atomGroup: 1, atomRank: 1)
!208 = !DILocation(line: 15, column: 3, scope: !195)
!209 = !DILocation(line: 15, column: 16, scope: !195)
!210 = !DILocation(line: 15, column: 10, scope: !195)
!211 = !DILocation(line: 15, column: 19, scope: !195)
!212 = !DILocation(line: 15, column: 3, scope: !195, atomGroup: 2, atomRank: 1)
!213 = !DILocation(line: 15, column: 3, scope: !195, atomGroup: 3, atomRank: 1)
!214 = !DILocation(line: 15, column: 45, scope: !215)
!215 = distinct !DILexicalBlock(scope: !216, file: !2, line: 15, column: 31)
!216 = distinct !DILexicalBlock(scope: !195, file: !2, line: 15, column: 25)
!217 = !DILocation(line: 15, column: 39, scope: !215)
!218 = !DILocation(line: 15, column: 48, scope: !215)
!219 = !DILocation(line: 15, column: 53, scope: !215)
!220 = !DILocation(line: 15, column: 32, scope: !215)
!221 = !DILocation(line: 15, column: 32, scope: !215, atomGroup: 4, atomRank: 2)
!222 = !DILocation(line: 15, column: 31, scope: !215, atomGroup: 4, atomRank: 1)
!223 = !DILocation(line: 15, column: 70, scope: !215)
!224 = !DILocation(line: 15, column: 64, scope: !215)
!225 = !DILocation(line: 15, column: 73, scope: !215)
!226 = !DILocation(line: 15, column: 73, scope: !215, atomGroup: 5, atomRank: 2)
!227 = !DILocation(line: 15, column: 57, scope: !215, atomGroup: 5, atomRank: 1)
!228 = !DILocation(line: 15, column: 85, scope: !216)
!229 = !DILocation(line: 15, column: 87, scope: !216)
!230 = !DILocation(line: 15, column: 92, scope: !216, atomGroup: 6, atomRank: 2)
!231 = !DILocation(line: 15, column: 82, scope: !216, atomGroup: 6, atomRank: 1)
!232 = distinct !{!232, !208, !233, !87}
!233 = !DILocation(line: 15, column: 99, scope: !195)
!234 = !DILocation(line: 16, column: 3, scope: !195, atomGroup: 7, atomRank: 1)
!235 = !DILocation(line: 17, column: 1, scope: !195)
!236 = !DILocation(line: 17, column: 1, scope: !195, atomGroup: 8, atomRank: 2)
!237 = !DILocation(line: 17, column: 1, scope: !195, atomGroup: 8, atomRank: 1)
!238 = !DISubprogram(name: "printf", scope: !126, file: !126, line: 370, type: !239, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!239 = !DISubroutineType(types: !240)
!240 = !{!33, !134, null}
!241 = distinct !DISubprogram(name: "hash", scope: !2, file: !2, line: 7, type: !242, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !21, retainedNodes: !244, keyInstructions: true)
!242 = !DISubroutineType(types: !243)
!243 = !{!144, !135}
!244 = !{!245, !246}
!245 = !DILocalVariable(name: "s", arg: 1, scope: !241, file: !2, line: 7, type: !135)
!246 = !DILocalVariable(name: "h", scope: !241, file: !2, line: 7, type: !144)
!247 = !DILocation(line: 7, column: 34, scope: !241)
!248 = !DILocation(line: 7, column: 39, scope: !241)
!249 = !DILocation(line: 7, column: 48, scope: !241)
!250 = !DILocation(line: 7, column: 48, scope: !241, atomGroup: 1, atomRank: 1)
!251 = !DILocation(line: 7, column: 58, scope: !241)
!252 = !DILocation(line: 7, column: 66, scope: !241)
!253 = !DILocation(line: 7, column: 65, scope: !241)
!254 = !{!46, !46, i64 0}
!255 = !DILocation(line: 7, column: 58, scope: !241, atomGroup: 2, atomRank: 1)
!256 = !DILocation(line: 7, column: 58, scope: !241, atomGroup: 3, atomRank: 1)
!257 = !DILocation(line: 7, column: 73, scope: !241)
!258 = !DILocation(line: 7, column: 75, scope: !241)
!259 = !DILocation(line: 7, column: 99, scope: !241)
!260 = !DILocation(line: 7, column: 99, scope: !241, atomGroup: 5, atomRank: 2)
!261 = !DILocation(line: 7, column: 99, scope: !241, atomGroup: 5, atomRank: 1)
!262 = !DILocation(line: 7, column: 97, scope: !241)
!263 = !DILocation(line: 7, column: 82, scope: !241)
!264 = !DILocation(line: 7, column: 80, scope: !241, atomGroup: 4, atomRank: 2)
!265 = !DILocation(line: 7, column: 71, scope: !241, atomGroup: 4, atomRank: 1)
!266 = distinct !{!266, !251, !259, !87}
!267 = !DILocation(line: 7, column: 110, scope: !241, atomGroup: 7, atomRank: 2)
!268 = !DILocation(line: 7, column: 113, scope: !241)
!269 = !DILocation(line: 7, column: 103, scope: !241, atomGroup: 7, atomRank: 1)
!270 = !DISubprogram(name: "strcmp", scope: !271, file: !271, line: 171, type: !272, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!271 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!272 = !DISubroutineType(types: !273)
!273 = !{!33, !135, !135}
!274 = !DISubprogram(name: "strcpy", scope: !271, file: !271, line: 156, type: !275, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!275 = !DISubroutineType(types: !276)
!276 = !{!130, !129, !134}
