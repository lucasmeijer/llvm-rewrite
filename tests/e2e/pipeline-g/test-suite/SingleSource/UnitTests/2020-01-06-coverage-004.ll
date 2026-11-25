; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.u = type { i16 }

@a = dso_local global i32 0, align 4, !dbg !0
@x = dso_local global i64 0, align 8, !dbg !52
@d = dso_local global %union.u zeroinitializer, align 2, !dbg !37
@g = internal global ptr @f, align 8, !dbg !58
@e = internal global ptr @b, align 8, !dbg !61
@y = dso_local global i64 0, align 8, !dbg !56
@h_call_argument_1 = dso_local global i32 0, align 4, !dbg !54
@f = dso_local global ptr null, align 8, !dbg !46
@b = dso_local global i32 0, align 4, !dbg !30
@.str = private unnamed_addr constant [8 x i8] c"a = %i\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"b = %i\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [11 x i8] c"d.c = %hu\0A\00", align 1, !dbg !13
@.str.3 = private unnamed_addr constant [9 x i8] c"y = %li\0A\00", align 1, !dbg !18
@.str.4 = private unnamed_addr constant [24 x i8] c"h_call_argument_1 = %i\0A\00", align 1, !dbg !23
@.str.5 = private unnamed_addr constant [9 x i8] c"x = %li\0A\00", align 1, !dbg !28

; Function Attrs: nounwind uwtable
define dso_local i64 @h(i32 noundef %0) #0 !dbg !75 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !80
    #dbg_declare(ptr %2, !79, !DIExpression(), !81)
  %3 = load i32, ptr %2, align 4, !dbg !82, !tbaa !80
  %4 = icmp ne i32 %3, 0, !dbg !84
  br i1 %4, label %5, label %13, !dbg !85

5:                                                ; preds = %1
  %6 = load i32, ptr @a, align 4, !dbg !86, !tbaa !80
  %7 = sext i32 %6 to i64, !dbg !86
  %8 = sdiv i64 2036854775807, %7, !dbg !87
  %9 = icmp ne i64 %8, 0, !dbg !88
  br i1 %9, label %10, label %13, !dbg !89

10:                                               ; preds = %5
  %11 = load i32, ptr %2, align 4, !dbg !90, !tbaa !80
  %12 = icmp ne i32 %11, 0, !dbg !91
  br label %13

13:                                               ; preds = %10, %5, %1
  %14 = phi i1 [ false, %5 ], [ false, %1 ], [ %12, %10 ], !dbg !92
  %15 = zext i1 %14 to i32, !dbg !93
  %16 = sext i32 %15 to i64, !dbg !94
  store i64 %16, ptr @x, align 8, !dbg !95, !tbaa !96
  %17 = load i64, ptr @x, align 8, !dbg !98, !tbaa !96
  ret i64 %17, !dbg !99
}

; Function Attrs: nounwind uwtable
define dso_local void @j() #0 !dbg !100 {
  br label %1, !dbg !103

1:                                                ; preds = %12, %0
  %2 = load i16, ptr @d, align 2, !dbg !104, !tbaa !107
  %3 = icmp ne i16 %2, 0, !dbg !108
  br i1 %3, label %4, label %15, !dbg !109

4:                                                ; preds = %1
  %5 = load ptr, ptr @g, align 8, !dbg !110, !tbaa !111
  %6 = load ptr, ptr %5, align 8, !dbg !115, !tbaa !116
  %7 = load i64, ptr %6, align 8, !dbg !118, !tbaa !96
  %8 = trunc i64 %7 to i32, !dbg !118
  %9 = call i64 @h(i32 noundef %8), !dbg !119
  %10 = trunc i64 %9 to i32, !dbg !120
  %11 = load ptr, ptr @e, align 8, !dbg !121, !tbaa !122
  store i32 %10, ptr %11, align 4, !dbg !124, !tbaa !80
  br label %12, !dbg !125

12:                                               ; preds = %4
  %13 = load i16, ptr @d, align 2, !dbg !126, !tbaa !107
  %14 = add i16 %13, 1, !dbg !127
  store i16 %14, ptr @d, align 2, !dbg !128, !tbaa !107
  br label %1, !dbg !129, !llvm.loop !130

15:                                               ; preds = %1
  ret void, !dbg !134
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !135 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i16, align 2
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !147
    #dbg_declare(ptr %2, !139, !DIExpression(), !148)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !149
    #dbg_declare(ptr %3, !140, !DIExpression(), !150)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !151
    #dbg_declare(ptr %4, !141, !DIExpression(), !152)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !153
    #dbg_declare(ptr %5, !142, !DIExpression(), !154)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !155
    #dbg_declare(ptr %6, !143, !DIExpression(), !156)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !157
    #dbg_declare(ptr %7, !144, !DIExpression(), !158)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !159
    #dbg_declare(ptr %8, !145, !DIExpression(), !160)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !161
    #dbg_declare(ptr %9, !146, !DIExpression(), !162)
  store i32 251, ptr %9, align 4, !dbg !163, !tbaa !80
  store i32 -2113601536, ptr %8, align 4, !dbg !164, !tbaa !80
  store i16 12027, ptr %7, align 2, !dbg !165, !tbaa !166
  store i64 0, ptr %5, align 8, !dbg !168, !tbaa !96
  store i64 70651297207679744, ptr %4, align 8, !dbg !169, !tbaa !96
  store i32 -7, ptr %3, align 4, !dbg !170, !tbaa !80
  store i64 2089739496336261183, ptr %2, align 8, !dbg !171, !tbaa !96
  %10 = load i64, ptr %5, align 8, !dbg !172, !tbaa !96
  store i64 %10, ptr %6, align 8, !dbg !173, !tbaa !96
  %11 = load i64, ptr %2, align 8, !dbg !174, !tbaa !96
  store i64 %11, ptr @y, align 8, !dbg !175, !tbaa !96
  %12 = load i32, ptr %3, align 4, !dbg !176, !tbaa !80
  store i32 %12, ptr @h_call_argument_1, align 4, !dbg !177, !tbaa !80
  %13 = load i64, ptr %4, align 8, !dbg !178, !tbaa !96
  store i64 %13, ptr @x, align 8, !dbg !179, !tbaa !96
  store ptr %6, ptr @f, align 8, !dbg !180, !tbaa !116
  %14 = load i16, ptr %7, align 2, !dbg !181, !tbaa !166
  store i16 %14, ptr @d, align 2, !dbg !182, !tbaa !107
  %15 = load i32, ptr %8, align 4, !dbg !183, !tbaa !80
  store i32 %15, ptr @b, align 4, !dbg !184, !tbaa !80
  %16 = load i32, ptr %9, align 4, !dbg !185, !tbaa !80
  store i32 %16, ptr @a, align 4, !dbg !186, !tbaa !80
  call void @j(), !dbg !187
  %17 = load i32, ptr @h_call_argument_1, align 4, !dbg !188, !tbaa !80
  %18 = call i64 @h(i32 noundef %17), !dbg !189
  store i64 %18, ptr @y, align 8, !dbg !190, !tbaa !96
  %19 = load i32, ptr @a, align 4, !dbg !191, !tbaa !80
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %19), !dbg !192
  %21 = load i32, ptr @b, align 4, !dbg !193, !tbaa !80
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21), !dbg !194
  %23 = load i16, ptr @d, align 2, !dbg !195, !tbaa !107
  %24 = zext i16 %23 to i32, !dbg !196
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %24), !dbg !197
  %26 = load i64, ptr @y, align 8, !dbg !198, !tbaa !96
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %26), !dbg !199
  %28 = load i32, ptr @h_call_argument_1, align 4, !dbg !200, !tbaa !80
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %28), !dbg !201
  %30 = load i64, ptr @x, align 8, !dbg !202, !tbaa !96
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %30), !dbg !203
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !204
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !204
  ret i32 0, !dbg !205
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !206 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!64, !65, !66, !67, !68}
!llvm.ident = !{!69}
!llvm.errno.tbaa = !{!70}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !32, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-004.c", directory: ".", checksumkind: CSK_MD5, checksum: "b97f66fdf4eb13354b4442103b885597")
!4 = !{!5, !11, !13, !18, !23, !28, !0, !30, !37, !46, !52, !54, !56, !58, !61}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 60, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 61, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 62, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 88, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 11)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 63, type: !20, isLocal: true, isDefinition: true)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !21)
!21 = !{!22}
!22 = !DISubrange(count: 9)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 64, type: !25, isLocal: true, isDefinition: true)
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 192, elements: !26)
!26 = !{!27}
!27 = !DISubrange(count: 24)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !3, line: 65, type: !20, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 5, type: !32, isLocal: false, isDefinition: true)
!32 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !33, line: 26, baseType: !34)
!33 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!34 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !35, line: 41, baseType: !36)
!35 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!36 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 9, type: !39, isLocal: false, isDefinition: true)
!39 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "u", file: !3, line: 7, size: 16, elements: !40)
!40 = !{!41}
!41 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !39, file: !3, line: 8, baseType: !42, size: 16)
!42 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint16_t", file: !43, line: 25, baseType: !44)
!43 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!44 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint16_t", file: !35, line: 40, baseType: !45)
!45 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 12, type: !48, isLocal: false, isDefinition: true)
!48 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !49, size: 64)
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !33, line: 27, baseType: !50)
!50 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !35, line: 44, baseType: !51)
!51 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 14, type: !49, isLocal: false, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(name: "h_call_argument_1", scope: !2, file: !3, line: 28, type: !32, isLocal: false, isDefinition: true)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "y", scope: !2, file: !3, line: 29, type: !49, isLocal: false, isDefinition: true)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "g", scope: !2, file: !3, line: 13, type: !60, isLocal: true, isDefinition: true)
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !48, size: 64)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 11, type: !63, isLocal: true, isDefinition: true)
!63 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!64 = !{i32 7, !"Dwarf Version", i32 5}
!65 = !{i32 2, !"Debug Info Version", i32 3}
!66 = !{i32 8, !"PIC Level", i32 2}
!67 = !{i32 7, !"PIE Level", i32 2}
!68 = !{i32 7, !"uwtable", i32 2}
!69 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!70 = !{!71, !72, i64 0}
!71 = !{!"__libc_errno", !72, i64 0}
!72 = !{!"int", !73, i64 0}
!73 = !{!"omnipotent char", !74, i64 0}
!74 = !{!"Simple C/C++ TBAA"}
!75 = distinct !DISubprogram(name: "h", scope: !3, file: !3, line: 16, type: !76, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !78, keyInstructions: true)
!76 = !DISubroutineType(types: !77)
!77 = !{!49, !32}
!78 = !{!79}
!79 = !DILocalVariable(name: "i", arg: 1, scope: !75, file: !3, line: 16, type: !32)
!80 = !{!72, !72, i64 0}
!81 = !DILocation(line: 16, column: 19, scope: !75)
!82 = !DILocation(line: 18, column: 9, scope: !83)
!83 = distinct !DILexicalBlock(scope: !75, file: !3, line: 17, column: 3)
!84 = !DILocation(line: 18, column: 9, scope: !83, atomGroup: 2, atomRank: 2)
!85 = !DILocation(line: 18, column: 11, scope: !83, atomGroup: 2, atomRank: 1)
!86 = !DILocation(line: 18, column: 31, scope: !83)
!87 = !DILocation(line: 18, column: 29, scope: !83)
!88 = !DILocation(line: 18, column: 29, scope: !83, atomGroup: 3, atomRank: 2)
!89 = !DILocation(line: 18, column: 34, scope: !83, atomGroup: 3, atomRank: 1)
!90 = !DILocation(line: 18, column: 37, scope: !83)
!91 = !DILocation(line: 18, column: 34, scope: !83)
!92 = !DILocation(line: 0, scope: !83)
!93 = !DILocation(line: 18, column: 34, scope: !83, atomGroup: 1, atomRank: 3)
!94 = !DILocation(line: 18, column: 9, scope: !83, atomGroup: 1, atomRank: 2)
!95 = !DILocation(line: 18, column: 7, scope: !83, atomGroup: 1, atomRank: 1)
!96 = !{!97, !97, i64 0}
!97 = !{!"long", !73, i64 0}
!98 = !DILocation(line: 19, column: 12, scope: !83, atomGroup: 4, atomRank: 2)
!99 = !DILocation(line: 19, column: 5, scope: !83, atomGroup: 4, atomRank: 1)
!100 = distinct !DISubprogram(name: "j", scope: !3, file: !3, line: 23, type: !101, scopeLine: 23, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!101 = !DISubroutineType(types: !102)
!102 = !{null}
!103 = !DILocation(line: 24, column: 3, scope: !100)
!104 = !DILocation(line: 24, column: 12, scope: !105)
!105 = distinct !DILexicalBlock(scope: !106, file: !3, line: 24, column: 3)
!106 = distinct !DILexicalBlock(scope: !100, file: !3, line: 24, column: 3)
!107 = !{!73, !73, i64 0}
!108 = !DILocation(line: 24, column: 3, scope: !106, atomGroup: 1, atomRank: 1)
!109 = !DILocation(line: 24, column: 3, scope: !106, atomGroup: 2, atomRank: 1)
!110 = !DILocation(line: 25, column: 14, scope: !105)
!111 = !{!112, !112, i64 0}
!112 = !{!"p2 long", !113, i64 0}
!113 = !{!"any p2 pointer", !114, i64 0}
!114 = !{!"any pointer", !73, i64 0}
!115 = !DILocation(line: 25, column: 13, scope: !105)
!116 = !{!117, !117, i64 0}
!117 = !{!"p1 long", !114, i64 0}
!118 = !DILocation(line: 25, column: 12, scope: !105)
!119 = !DILocation(line: 25, column: 10, scope: !105, atomGroup: 3, atomRank: 3)
!120 = !DILocation(line: 25, column: 10, scope: !105, atomGroup: 3, atomRank: 2)
!121 = !DILocation(line: 25, column: 6, scope: !105)
!122 = !{!123, !123, i64 0}
!123 = !{!"p1 int", !114, i64 0}
!124 = !DILocation(line: 25, column: 8, scope: !105, atomGroup: 3, atomRank: 1)
!125 = !DILocation(line: 25, column: 5, scope: !105, atomGroup: 5, atomRank: 1)
!126 = !DILocation(line: 24, column: 15, scope: !105)
!127 = !DILocation(line: 24, column: 15, scope: !105, atomGroup: 4, atomRank: 2)
!128 = !DILocation(line: 24, column: 15, scope: !105, atomGroup: 4, atomRank: 1)
!129 = !DILocation(line: 24, column: 3, scope: !105)
!130 = distinct !{!130, !131, !132, !133}
!131 = !DILocation(line: 24, column: 3, scope: !106)
!132 = !DILocation(line: 25, column: 15, scope: !106)
!133 = !{!"llvm.loop.mustprogress"}
!134 = !DILocation(line: 26, column: 1, scope: !100, atomGroup: 6, atomRank: 1)
!135 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 31, type: !136, scopeLine: 31, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !138, keyInstructions: true)
!136 = !DISubroutineType(types: !137)
!137 = !{!36}
!138 = !{!139, !140, !141, !142, !143, !144, !145, !146}
!139 = !DILocalVariable(name: "val_7", scope: !135, file: !3, line: 32, type: !49)
!140 = !DILocalVariable(name: "val_6", scope: !135, file: !3, line: 33, type: !32)
!141 = !DILocalVariable(name: "val_5", scope: !135, file: !3, line: 34, type: !49)
!142 = !DILocalVariable(name: "val_4", scope: !135, file: !3, line: 35, type: !49)
!143 = !DILocalVariable(name: "temp_1", scope: !135, file: !3, line: 36, type: !49)
!144 = !DILocalVariable(name: "val_3", scope: !135, file: !3, line: 37, type: !42)
!145 = !DILocalVariable(name: "val_2", scope: !135, file: !3, line: 38, type: !32)
!146 = !DILocalVariable(name: "val_1", scope: !135, file: !3, line: 39, type: !32)
!147 = !DILocation(line: 32, column: 3, scope: !135)
!148 = !DILocation(line: 32, column: 11, scope: !135)
!149 = !DILocation(line: 33, column: 3, scope: !135)
!150 = !DILocation(line: 33, column: 11, scope: !135)
!151 = !DILocation(line: 34, column: 3, scope: !135)
!152 = !DILocation(line: 34, column: 11, scope: !135)
!153 = !DILocation(line: 35, column: 3, scope: !135)
!154 = !DILocation(line: 35, column: 11, scope: !135)
!155 = !DILocation(line: 36, column: 3, scope: !135)
!156 = !DILocation(line: 36, column: 11, scope: !135)
!157 = !DILocation(line: 37, column: 3, scope: !135)
!158 = !DILocation(line: 37, column: 12, scope: !135)
!159 = !DILocation(line: 38, column: 3, scope: !135)
!160 = !DILocation(line: 38, column: 11, scope: !135)
!161 = !DILocation(line: 39, column: 3, scope: !135)
!162 = !DILocation(line: 39, column: 11, scope: !135)
!163 = !DILocation(line: 41, column: 9, scope: !135, atomGroup: 1, atomRank: 1)
!164 = !DILocation(line: 42, column: 9, scope: !135, atomGroup: 2, atomRank: 1)
!165 = !DILocation(line: 43, column: 9, scope: !135, atomGroup: 3, atomRank: 1)
!166 = !{!167, !167, i64 0}
!167 = !{!"short", !73, i64 0}
!168 = !DILocation(line: 44, column: 9, scope: !135, atomGroup: 4, atomRank: 1)
!169 = !DILocation(line: 45, column: 9, scope: !135, atomGroup: 5, atomRank: 1)
!170 = !DILocation(line: 46, column: 9, scope: !135, atomGroup: 6, atomRank: 1)
!171 = !DILocation(line: 47, column: 9, scope: !135, atomGroup: 7, atomRank: 1)
!172 = !DILocation(line: 48, column: 12, scope: !135, atomGroup: 8, atomRank: 2)
!173 = !DILocation(line: 48, column: 10, scope: !135, atomGroup: 8, atomRank: 1)
!174 = !DILocation(line: 50, column: 7, scope: !135, atomGroup: 9, atomRank: 2)
!175 = !DILocation(line: 50, column: 5, scope: !135, atomGroup: 9, atomRank: 1)
!176 = !DILocation(line: 51, column: 23, scope: !135, atomGroup: 10, atomRank: 2)
!177 = !DILocation(line: 51, column: 21, scope: !135, atomGroup: 10, atomRank: 1)
!178 = !DILocation(line: 52, column: 7, scope: !135, atomGroup: 11, atomRank: 2)
!179 = !DILocation(line: 52, column: 5, scope: !135, atomGroup: 11, atomRank: 1)
!180 = !DILocation(line: 53, column: 5, scope: !135, atomGroup: 12, atomRank: 1)
!181 = !DILocation(line: 54, column: 9, scope: !135, atomGroup: 13, atomRank: 2)
!182 = !DILocation(line: 54, column: 7, scope: !135, atomGroup: 13, atomRank: 1)
!183 = !DILocation(line: 55, column: 7, scope: !135, atomGroup: 14, atomRank: 2)
!184 = !DILocation(line: 55, column: 5, scope: !135, atomGroup: 14, atomRank: 1)
!185 = !DILocation(line: 56, column: 7, scope: !135, atomGroup: 15, atomRank: 2)
!186 = !DILocation(line: 56, column: 5, scope: !135, atomGroup: 15, atomRank: 1)
!187 = !DILocation(line: 57, column: 3, scope: !135)
!188 = !DILocation(line: 58, column: 9, scope: !135)
!189 = !DILocation(line: 58, column: 7, scope: !135, atomGroup: 16, atomRank: 2)
!190 = !DILocation(line: 58, column: 5, scope: !135, atomGroup: 16, atomRank: 1)
!191 = !DILocation(line: 60, column: 31, scope: !135)
!192 = !DILocation(line: 60, column: 3, scope: !135)
!193 = !DILocation(line: 61, column: 31, scope: !135)
!194 = !DILocation(line: 61, column: 3, scope: !135)
!195 = !DILocation(line: 62, column: 35, scope: !135)
!196 = !DILocation(line: 62, column: 33, scope: !135)
!197 = !DILocation(line: 62, column: 3, scope: !135)
!198 = !DILocation(line: 63, column: 31, scope: !135)
!199 = !DILocation(line: 63, column: 3, scope: !135)
!200 = !DILocation(line: 64, column: 47, scope: !135)
!201 = !DILocation(line: 64, column: 3, scope: !135)
!202 = !DILocation(line: 65, column: 31, scope: !135)
!203 = !DILocation(line: 65, column: 3, scope: !135)
!204 = !DILocation(line: 68, column: 1, scope: !135)
!205 = !DILocation(line: 67, column: 3, scope: !135, atomGroup: 18, atomRank: 1)
!206 = !DISubprogram(name: "printf", scope: !207, file: !207, line: 370, type: !208, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!207 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!208 = !DISubroutineType(types: !209)
!209 = !{!36, !210, null}
!210 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !211)
!211 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !212, size: 64)
!212 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
