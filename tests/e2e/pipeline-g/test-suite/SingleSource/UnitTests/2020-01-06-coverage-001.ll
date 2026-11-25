; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@b = dso_local global i8 7, align 1, !dbg !0
@c = internal global ptr @a, align 8, !dbg !33
@p = dso_local global ptr null, align 8, !dbg !24
@a = dso_local global ptr null, align 8, !dbg !16
@x = dso_local global i32 0, align 4, !dbg !31
@.str = private unnamed_addr constant [10 x i8] c"b = %hhu\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local void @d() #0 !dbg !47 {
  %1 = alloca ptr, align 8
  %2 = load ptr, ptr @c, align 8, !dbg !52, !tbaa !53
  %3 = load ptr, ptr %2, align 8, !dbg !57, !tbaa !58
  %4 = load i32, ptr %3, align 4, !dbg !60, !tbaa !61
  %5 = and i32 %4, 8, !dbg !62
  store i32 %5, ptr %3, align 4, !dbg !63, !tbaa !61
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !64
    #dbg_declare(ptr %1, !51, !DIExpression(), !65)
  store ptr @b, ptr %1, align 8, !dbg !66, !tbaa !67
  %6 = load ptr, ptr %1, align 8, !dbg !69, !tbaa !67
  store ptr %6, ptr @p, align 8, !dbg !70, !tbaa !67
  %7 = load ptr, ptr %1, align 8, !dbg !71, !tbaa !67
  %8 = load i8, ptr %7, align 1, !dbg !72, !tbaa !73
  %9 = zext i8 %8 to i32, !dbg !72
  %10 = and i32 %9, 1, !dbg !74
  %11 = trunc i32 %10 to i8, !dbg !75
  store i8 %11, ptr %7, align 1, !dbg !76, !tbaa !73
  %12 = zext i8 %11 to i32, !dbg !77
  %13 = icmp ne i32 %12, 0, !dbg !78
  br i1 %13, label %14, label %20, !dbg !79

14:                                               ; preds = %0
  %15 = load ptr, ptr @a, align 8, !dbg !80, !tbaa !58
  %16 = load i32, ptr %15, align 4, !dbg !81, !tbaa !61
  %17 = icmp ne i32 %16, 0, !dbg !82
  br i1 %17, label %18, label %20, !dbg !83

18:                                               ; preds = %14
  %19 = load ptr, ptr %1, align 8, !dbg !84, !tbaa !67
  store i8 0, ptr %19, align 1, !dbg !85, !tbaa !73
  br label %20

20:                                               ; preds = %18, %14, %0
  %21 = phi i1 [ false, %14 ], [ false, %0 ], [ false, %18 ], !dbg !86
  %22 = zext i1 %21 to i32, !dbg !87
  store i32 %22, ptr @x, align 4, !dbg !88, !tbaa !61
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !89
  ret void, !dbg !90
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !91 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !103
    #dbg_declare(ptr %2, !95, !DIExpression(), !104)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !105
    #dbg_declare(ptr %3, !96, !DIExpression(), !106)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !107
    #dbg_declare(ptr %4, !100, !DIExpression(), !108)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !109
    #dbg_declare(ptr %5, !101, !DIExpression(), !110)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !111
    #dbg_declare(ptr %6, !102, !DIExpression(), !112)
  store i32 1149798655, ptr %5, align 4, !dbg !113, !tbaa !61
  store i8 -125, ptr %3, align 1, !dbg !114, !tbaa !73
  store i32 -67108864, ptr %2, align 4, !dbg !115, !tbaa !61
  %7 = load i32, ptr %5, align 4, !dbg !116, !tbaa !61
  store i32 %7, ptr %6, align 4, !dbg !117, !tbaa !61
  %8 = load i8, ptr %3, align 1, !dbg !118, !tbaa !73
  store i8 %8, ptr %4, align 1, !dbg !119, !tbaa !73
  %9 = load i32, ptr %2, align 4, !dbg !120, !tbaa !61
  store i32 %9, ptr @x, align 4, !dbg !121, !tbaa !61
  store ptr %4, ptr @p, align 8, !dbg !122, !tbaa !67
  store ptr %6, ptr @a, align 8, !dbg !123, !tbaa !58
  call void @d(), !dbg !124
  %10 = load i8, ptr @b, align 1, !dbg !125, !tbaa !73
  %11 = zext i8 %10 to i32, !dbg !125
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %11), !dbg !126
  %13 = load i32, ptr @x, align 4, !dbg !127, !tbaa !61
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %13), !dbg !128
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !129
  ret i32 0, !dbg !130
}

declare !dbg !131 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!36, !37, !38, !39, !40}
!llvm.ident = !{!41}
!llvm.errno.tbaa = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !27, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c", directory: ".", checksumkind: CSK_MD5, checksum: "099342ddc08cb7350ae836a80280518f")
!4 = !{!0, !5, !11, !16, !24, !31, !33}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 10)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 37, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 8)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !18, isLocal: false, isDefinition: true)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!19 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !20, line: 26, baseType: !21)
!20 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !22, line: 41, baseType: !23)
!22 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 8, type: !26, isLocal: false, isDefinition: true)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint8_t", file: !28, line: 24, baseType: !29)
!28 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!29 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint8_t", file: !22, line: 38, baseType: !30)
!30 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 9, type: !19, isLocal: false, isDefinition: true)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 7, type: !35, isLocal: true, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!42 = !{!43, !44, i64 0}
!43 = !{!"__libc_errno", !44, i64 0}
!44 = !{!"int", !45, i64 0}
!45 = !{!"omnipotent char", !46, i64 0}
!46 = !{!"Simple C/C++ TBAA"}
!47 = distinct !DISubprogram(name: "d", scope: !3, file: !3, line: 11, type: !48, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !50, keyInstructions: true)
!48 = !DISubroutineType(types: !49)
!49 = !{null}
!50 = !{!51}
!51 = !DILocalVariable(name: "e", scope: !47, file: !3, line: 13, type: !26)
!52 = !DILocation(line: 12, column: 5, scope: !47)
!53 = !{!54, !54, i64 0}
!54 = !{!"p2 int", !55, i64 0}
!55 = !{!"any p2 pointer", !56, i64 0}
!56 = !{!"any pointer", !45, i64 0}
!57 = !DILocation(line: 12, column: 4, scope: !47)
!58 = !{!59, !59, i64 0}
!59 = !{!"p1 int", !56, i64 0}
!60 = !DILocation(line: 12, column: 7, scope: !47)
!61 = !{!44, !44, i64 0}
!62 = !DILocation(line: 12, column: 7, scope: !47, atomGroup: 1, atomRank: 2)
!63 = !DILocation(line: 12, column: 7, scope: !47, atomGroup: 1, atomRank: 1)
!64 = !DILocation(line: 13, column: 3, scope: !47)
!65 = !DILocation(line: 13, column: 12, scope: !47)
!66 = !DILocation(line: 13, column: 12, scope: !47, atomGroup: 2, atomRank: 1)
!67 = !{!68, !68, i64 0}
!68 = !{!"p1 omnipotent char", !56, i64 0}
!69 = !DILocation(line: 14, column: 7, scope: !47, atomGroup: 3, atomRank: 2)
!70 = !DILocation(line: 14, column: 5, scope: !47, atomGroup: 3, atomRank: 1)
!71 = !DILocation(line: 15, column: 9, scope: !47)
!72 = !DILocation(line: 15, column: 11, scope: !47)
!73 = !{!45, !45, i64 0}
!74 = !DILocation(line: 15, column: 11, scope: !47, atomGroup: 5, atomRank: 3)
!75 = !DILocation(line: 15, column: 11, scope: !47, atomGroup: 5, atomRank: 2)
!76 = !DILocation(line: 15, column: 11, scope: !47, atomGroup: 5, atomRank: 1)
!77 = !DILocation(line: 15, column: 7, scope: !47)
!78 = !DILocation(line: 15, column: 7, scope: !47, atomGroup: 6, atomRank: 2)
!79 = !DILocation(line: 15, column: 17, scope: !47, atomGroup: 6, atomRank: 1)
!80 = !DILocation(line: 15, column: 21, scope: !47)
!81 = !DILocation(line: 15, column: 20, scope: !47)
!82 = !DILocation(line: 15, column: 20, scope: !47, atomGroup: 7, atomRank: 2)
!83 = !DILocation(line: 15, column: 23, scope: !47, atomGroup: 7, atomRank: 1)
!84 = !DILocation(line: 15, column: 28, scope: !47)
!85 = !DILocation(line: 15, column: 30, scope: !47, atomGroup: 8, atomRank: 1)
!86 = !DILocation(line: 0, scope: !47)
!87 = !DILocation(line: 15, column: 23, scope: !47, atomGroup: 4, atomRank: 2)
!88 = !DILocation(line: 15, column: 5, scope: !47, atomGroup: 4, atomRank: 1)
!89 = !DILocation(line: 16, column: 1, scope: !47)
!90 = !DILocation(line: 16, column: 1, scope: !47, atomGroup: 9, atomRank: 1)
!91 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 18, type: !92, scopeLine: 18, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !94, keyInstructions: true)
!92 = !DISubroutineType(types: !93)
!93 = !{!23}
!94 = !{!95, !96, !100, !101, !102}
!95 = !DILocalVariable(name: "val_3", scope: !91, file: !3, line: 19, type: !19)
!96 = !DILocalVariable(name: "val_2", scope: !91, file: !3, line: 20, type: !97)
!97 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !20, line: 24, baseType: !98)
!98 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !22, line: 37, baseType: !99)
!99 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!100 = !DILocalVariable(name: "temp_2", scope: !91, file: !3, line: 21, type: !27)
!101 = !DILocalVariable(name: "val_1", scope: !91, file: !3, line: 22, type: !19)
!102 = !DILocalVariable(name: "temp_1", scope: !91, file: !3, line: 23, type: !19)
!103 = !DILocation(line: 19, column: 3, scope: !91)
!104 = !DILocation(line: 19, column: 11, scope: !91)
!105 = !DILocation(line: 20, column: 3, scope: !91)
!106 = !DILocation(line: 20, column: 10, scope: !91)
!107 = !DILocation(line: 21, column: 3, scope: !91)
!108 = !DILocation(line: 21, column: 11, scope: !91)
!109 = !DILocation(line: 22, column: 3, scope: !91)
!110 = !DILocation(line: 22, column: 11, scope: !91)
!111 = !DILocation(line: 23, column: 3, scope: !91)
!112 = !DILocation(line: 23, column: 11, scope: !91)
!113 = !DILocation(line: 25, column: 9, scope: !91, atomGroup: 1, atomRank: 1)
!114 = !DILocation(line: 26, column: 9, scope: !91, atomGroup: 2, atomRank: 1)
!115 = !DILocation(line: 27, column: 9, scope: !91, atomGroup: 3, atomRank: 1)
!116 = !DILocation(line: 28, column: 12, scope: !91, atomGroup: 4, atomRank: 2)
!117 = !DILocation(line: 28, column: 10, scope: !91, atomGroup: 4, atomRank: 1)
!118 = !DILocation(line: 29, column: 12, scope: !91, atomGroup: 5, atomRank: 2)
!119 = !DILocation(line: 29, column: 10, scope: !91, atomGroup: 5, atomRank: 1)
!120 = !DILocation(line: 31, column: 7, scope: !91, atomGroup: 6, atomRank: 2)
!121 = !DILocation(line: 31, column: 5, scope: !91, atomGroup: 6, atomRank: 1)
!122 = !DILocation(line: 32, column: 5, scope: !91, atomGroup: 7, atomRank: 1)
!123 = !DILocation(line: 33, column: 5, scope: !91, atomGroup: 8, atomRank: 1)
!124 = !DILocation(line: 34, column: 3, scope: !91)
!125 = !DILocation(line: 36, column: 30, scope: !91)
!126 = !DILocation(line: 36, column: 3, scope: !91)
!127 = !DILocation(line: 37, column: 31, scope: !91)
!128 = !DILocation(line: 37, column: 3, scope: !91)
!129 = !DILocation(line: 40, column: 1, scope: !91)
!130 = !DILocation(line: 39, column: 3, scope: !91, atomGroup: 10, atomRank: 1)
!131 = !DISubprogram(name: "printf", scope: !132, file: !132, line: 370, type: !133, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!132 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!133 = !DISubroutineType(types: !134)
!134 = !{!23, !135, null}
!135 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !136)
!136 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !137, size: 64)
!137 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
