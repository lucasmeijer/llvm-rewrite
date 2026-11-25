; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.test = type { i32, %struct.anon, i32, ptr }
%struct.anon = type { i32, i32 }

@TestArray = dso_local global [10 x %struct.test] zeroinitializer, align 16, !dbg !0
@TestArrayPtr = dso_local global ptr getelementptr (i8, ptr @TestArray, i64 72), align 8, !dbg !8
@Test1 = dso_local global %struct.test zeroinitializer, align 8, !dbg !58
@Aptr = dso_local global ptr @Test1, align 8, !dbg !22
@Yptr = dso_local global ptr getelementptr (i8, ptr @Test1, i64 8), align 8, !dbg !26
@NextPtr = dso_local global ptr getelementptr (i8, ptr @Test1, i64 16), align 8, !dbg !29
@.str = private unnamed_addr constant [4 x i8] c" %d\00", align 1, !dbg !32
@.str.1 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !38
@.str.2 = private unnamed_addr constant [35 x i8] c"&TestArray[3] - TestArray = 0x%lx\0A\00", align 1, !dbg !43
@.str.3 = private unnamed_addr constant [30 x i8] c"Xptr - Aptr          = 0x%lx\0A\00", align 1, !dbg !48
@.str.4 = private unnamed_addr constant [31 x i8] c"NextPtr - Xptr       = 0x%lx\0A\0A\00", align 1, !dbg !53

; Function Attrs: nounwind uwtable
define dso_local void @printdiff(ptr noundef %0, ptr noundef %1) #0 !dbg !74 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !81
    #dbg_declare(ptr %3, !79, !DIExpression(), !83)
  store ptr %1, ptr %4, align 8, !tbaa !81
    #dbg_declare(ptr %4, !80, !DIExpression(), !84)
  %5 = load ptr, ptr %3, align 8, !dbg !85, !tbaa !81
  %6 = ptrtoint ptr %5 to i64, !dbg !86
  %7 = load ptr, ptr %4, align 8, !dbg !87, !tbaa !81
  %8 = ptrtoint ptr %7 to i64, !dbg !88
  %9 = sub i64 %6, %8, !dbg !89
  %10 = trunc i64 %9 to i32, !dbg !90
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !91
  ret void, !dbg !92
}

declare !dbg !93 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !100 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i64, align 8
  %9 = alloca i64, align 8
  %10 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !112
    #dbg_declare(ptr %4, !106, !DIExpression(), !113)
  store ptr %1, ptr %5, align 8, !tbaa !114
    #dbg_declare(ptr %5, !107, !DIExpression(), !117)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !118
    #dbg_declare(ptr %6, !108, !DIExpression(), !119)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !118
    #dbg_declare(ptr %7, !109, !DIExpression(), !120)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !118
    #dbg_declare(ptr %8, !110, !DIExpression(), !121)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !118
    #dbg_declare(ptr %9, !111, !DIExpression(), !122)
  call void @printdiff(ptr noundef getelementptr inbounds nuw (i8, ptr @Test1, i64 8), ptr noundef @Test1), !dbg !123
  call void @printdiff(ptr noundef getelementptr inbounds nuw (i8, ptr @Test1, i64 16), ptr noundef getelementptr inbounds nuw (i8, ptr @Test1, i64 8)), !dbg !124
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !125
  store i64 72, ptr %6, align 8, !dbg !126, !tbaa !127
  store i64 8, ptr %8, align 8, !dbg !129, !tbaa !127
  store i64 8, ptr %9, align 8, !dbg !130, !tbaa !127
  %12 = load i64, ptr %6, align 8, !dbg !131, !tbaa !127
  %13 = load i64, ptr %6, align 8, !dbg !133, !tbaa !127
  %14 = udiv i64 %13, 24, !dbg !134
  %15 = mul i64 %14, 24, !dbg !135
  %16 = icmp ne i64 %12, %15, !dbg !136
  br i1 %16, label %17, label %18, !dbg !137

17:                                               ; preds = %2
  store i32 1, ptr %3, align 4, !dbg !138
  store i32 1, ptr %10, align 4
  br label %53, !dbg !138

18:                                               ; preds = %2
  %19 = load i64, ptr %6, align 8, !dbg !139, !tbaa !127
  %20 = udiv i64 %19, 24, !dbg !140
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %20), !dbg !141
  %22 = load i64, ptr %8, align 8, !dbg !142, !tbaa !127
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %22), !dbg !143
  %24 = load i64, ptr %9, align 8, !dbg !144, !tbaa !127
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %24), !dbg !145
  %26 = load ptr, ptr @TestArrayPtr, align 8, !dbg !146, !tbaa !147
  %27 = ptrtoint ptr %26 to i64, !dbg !149
  %28 = sub i64 %27, ptrtoint (ptr @TestArray to i64), !dbg !150
  store i64 %28, ptr %6, align 8, !dbg !151, !tbaa !127
  %29 = load ptr, ptr @Yptr, align 8, !dbg !152, !tbaa !153
  %30 = ptrtoint ptr %29 to i64, !dbg !155
  %31 = load ptr, ptr @Aptr, align 8, !dbg !156, !tbaa !157
  %32 = ptrtoint ptr %31 to i64, !dbg !159
  %33 = sub i64 %30, %32, !dbg !160
  store i64 %33, ptr %8, align 8, !dbg !161, !tbaa !127
  %34 = load ptr, ptr @NextPtr, align 8, !dbg !162, !tbaa !163
  %35 = ptrtoint ptr %34 to i64, !dbg !165
  %36 = load ptr, ptr @Yptr, align 8, !dbg !166, !tbaa !153
  %37 = ptrtoint ptr %36 to i64, !dbg !167
  %38 = sub i64 %35, %37, !dbg !168
  store i64 %38, ptr %9, align 8, !dbg !169, !tbaa !127
  %39 = load i64, ptr %6, align 8, !dbg !170, !tbaa !127
  %40 = load i64, ptr %6, align 8, !dbg !172, !tbaa !127
  %41 = udiv i64 %40, 24, !dbg !173
  %42 = mul i64 %41, 24, !dbg !174
  %43 = icmp ne i64 %39, %42, !dbg !175
  br i1 %43, label %44, label %45, !dbg !176

44:                                               ; preds = %18
  store i32 1, ptr %3, align 4, !dbg !177
  store i32 1, ptr %10, align 4
  br label %53, !dbg !177

45:                                               ; preds = %18
  %46 = load i64, ptr %6, align 8, !dbg !178, !tbaa !127
  %47 = udiv i64 %46, 24, !dbg !179
  %48 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %47), !dbg !180
  %49 = load i64, ptr %8, align 8, !dbg !181, !tbaa !127
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %49), !dbg !182
  %51 = load i64, ptr %9, align 8, !dbg !183, !tbaa !127
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %51), !dbg !184
  store i32 0, ptr %3, align 4, !dbg !185
  store i32 1, ptr %10, align 4
  br label %53, !dbg !185

53:                                               ; preds = %45, %44, %17
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !186
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !186
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !186
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !186
  %54 = load i32, ptr %3, align 4, !dbg !187
  ret i32 %54, !dbg !188
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!63, !64, !65, !66, !67}
!llvm.ident = !{!68}
!llvm.errno.tbaa = !{!69}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "TestArray", scope: !2, file: !3, line: 20, type: !60, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/globalrefs.c", directory: ".", checksumkind: CSK_MD5, checksum: "7534d76dfa325e778c4b197ea4491598")
!4 = !{!5, !6}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!7 = !{!8, !22, !26, !29, !32, !38, !43, !48, !53, !0, !58}
!8 = !DIGlobalVariableExpression(var: !9, expr: !DIExpression())
!9 = distinct !DIGlobalVariable(name: "TestArrayPtr", scope: !2, file: !3, line: 25, type: !10, isLocal: false, isDefinition: true)
!10 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "test", file: !3, line: 13, size: 192, elements: !12)
!12 = !{!13, !14, !20, !21}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !11, file: !3, line: 14, baseType: !5, size: 32)
!14 = !DIDerivedType(tag: DW_TAG_member, name: "S", scope: !11, file: !3, line: 15, baseType: !15, size: 64, offset: 32)
!15 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !11, file: !3, line: 15, size: 64, elements: !16)
!16 = !{!17, !19}
!17 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !15, file: !3, line: 15, baseType: !18, size: 32)
!18 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !15, file: !3, line: 15, baseType: !18, size: 32, offset: 32)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !11, file: !3, line: 16, baseType: !5, size: 32, offset: 96)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !11, file: !3, line: 17, baseType: !10, size: 64, offset: 128)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "Aptr", scope: !2, file: !3, line: 26, type: !24, isLocal: false, isDefinition: true)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(name: "Yptr", scope: !2, file: !3, line: 27, type: !28, isLocal: false, isDefinition: true)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(name: "NextPtr", scope: !2, file: !3, line: 28, type: !31, isLocal: false, isDefinition: true)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !3, line: 33, type: !34, isLocal: true, isDefinition: true)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 32, elements: !36)
!35 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!36 = !{!37}
!37 = !DISubrange(count: 4)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !3, line: 43, type: !40, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 16, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 2)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !3, line: 51, type: !45, isLocal: true, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 280, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 35)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !3, line: 52, type: !50, isLocal: true, isDefinition: true)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 240, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 30)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !3, line: 53, type: !55, isLocal: true, isDefinition: true)
!55 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 248, elements: !56)
!56 = !{!57}
!57 = !DISubrange(count: 31)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "Test1", scope: !2, file: !3, line: 21, type: !11, isLocal: false, isDefinition: true)
!60 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 1920, elements: !61)
!61 = !{!62}
!62 = !DISubrange(count: 10)
!63 = !{i32 7, !"Dwarf Version", i32 5}
!64 = !{i32 2, !"Debug Info Version", i32 3}
!65 = !{i32 8, !"PIC Level", i32 2}
!66 = !{i32 7, !"PIE Level", i32 2}
!67 = !{i32 7, !"uwtable", i32 2}
!68 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!69 = !{!70, !71, i64 0}
!70 = !{!"__libc_errno", !71, i64 0}
!71 = !{!"int", !72, i64 0}
!72 = !{!"omnipotent char", !73, i64 0}
!73 = !{!"Simple C/C++ TBAA"}
!74 = distinct !DISubprogram(name: "printdiff", scope: !3, file: !3, line: 31, type: !75, scopeLine: 32, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !78, keyInstructions: true)
!75 = !DISubroutineType(types: !76)
!76 = !{null, !77, !77}
!77 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!78 = !{!79, !80}
!79 = !DILocalVariable(name: "p1", arg: 1, scope: !74, file: !3, line: 31, type: !77)
!80 = !DILocalVariable(name: "p2", arg: 2, scope: !74, file: !3, line: 31, type: !77)
!81 = !{!82, !82, i64 0}
!82 = !{!"any pointer", !72, i64 0}
!83 = !DILocation(line: 31, column: 17, scope: !74)
!84 = !DILocation(line: 31, column: 27, scope: !74)
!85 = !DILocation(line: 33, column: 39, scope: !74)
!86 = !DILocation(line: 33, column: 23, scope: !74)
!87 = !DILocation(line: 33, column: 60, scope: !74)
!88 = !DILocation(line: 33, column: 44, scope: !74)
!89 = !DILocation(line: 33, column: 42, scope: !74)
!90 = !DILocation(line: 33, column: 17, scope: !74)
!91 = !DILocation(line: 33, column: 3, scope: !74)
!92 = !DILocation(line: 34, column: 1, scope: !74, atomGroup: 1, atomRank: 1)
!93 = !DISubprogram(name: "printf", scope: !94, file: !94, line: 370, type: !95, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!94 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!95 = !DISubroutineType(types: !96)
!96 = !{!5, !97, null}
!97 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !98)
!98 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !99, size: 64)
!99 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !35)
!100 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 37, type: !101, scopeLine: 38, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !105, keyInstructions: true)
!101 = !DISubroutineType(types: !102)
!102 = !{!5, !5, !103}
!103 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !104, size: 64)
!104 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !35, size: 64)
!105 = !{!106, !107, !108, !109, !110, !111}
!106 = !DILocalVariable(name: "argc", arg: 1, scope: !100, file: !3, line: 37, type: !5)
!107 = !DILocalVariable(name: "argv", arg: 2, scope: !100, file: !3, line: 37, type: !103)
!108 = !DILocalVariable(name: "diff1", scope: !100, file: !3, line: 39, type: !6)
!109 = !DILocalVariable(name: "diff2", scope: !100, file: !3, line: 39, type: !6)
!110 = !DILocalVariable(name: "diff3", scope: !100, file: !3, line: 39, type: !6)
!111 = !DILocalVariable(name: "diff4", scope: !100, file: !3, line: 39, type: !6)
!112 = !{!71, !71, i64 0}
!113 = !DILocation(line: 37, column: 10, scope: !100)
!114 = !{!115, !115, i64 0}
!115 = !{!"p2 omnipotent char", !116, i64 0}
!116 = !{!"any p2 pointer", !82, i64 0}
!117 = !DILocation(line: 37, column: 23, scope: !100)
!118 = !DILocation(line: 39, column: 3, scope: !100)
!119 = !DILocation(line: 39, column: 17, scope: !100)
!120 = !DILocation(line: 39, column: 24, scope: !100)
!121 = !DILocation(line: 39, column: 31, scope: !100)
!122 = !DILocation(line: 39, column: 38, scope: !100)
!123 = !DILocation(line: 41, column: 3, scope: !100)
!124 = !DILocation(line: 42, column: 3, scope: !100)
!125 = !DILocation(line: 43, column: 3, scope: !100)
!126 = !DILocation(line: 45, column: 9, scope: !100, atomGroup: 1, atomRank: 1)
!127 = !{!128, !128, i64 0}
!128 = !{!"long", !72, i64 0}
!129 = !DILocation(line: 46, column: 9, scope: !100, atomGroup: 2, atomRank: 1)
!130 = !DILocation(line: 47, column: 9, scope: !100, atomGroup: 3, atomRank: 1)
!131 = !DILocation(line: 49, column: 7, scope: !132)
!132 = distinct !DILexicalBlock(scope: !100, file: !3, line: 49, column: 7)
!133 = !DILocation(line: 49, column: 17, scope: !132)
!134 = !DILocation(line: 49, column: 23, scope: !132)
!135 = !DILocation(line: 49, column: 45, scope: !132)
!136 = !DILocation(line: 49, column: 13, scope: !132, atomGroup: 4, atomRank: 2)
!137 = !DILocation(line: 49, column: 13, scope: !132, atomGroup: 4, atomRank: 1)
!138 = !DILocation(line: 50, column: 5, scope: !132, atomGroup: 5, atomRank: 1)
!139 = !DILocation(line: 51, column: 49, scope: !100)
!140 = !DILocation(line: 51, column: 55, scope: !100)
!141 = !DILocation(line: 51, column: 3, scope: !100)
!142 = !DILocation(line: 52, column: 44, scope: !100)
!143 = !DILocation(line: 52, column: 3, scope: !100)
!144 = !DILocation(line: 53, column: 46, scope: !100)
!145 = !DILocation(line: 53, column: 3, scope: !100)
!146 = !DILocation(line: 55, column: 27, scope: !100)
!147 = !{!148, !148, i64 0}
!148 = !{!"p1 _ZTS4test", !82, i64 0}
!149 = !DILocation(line: 55, column: 11, scope: !100)
!150 = !DILocation(line: 55, column: 40, scope: !100, atomGroup: 6, atomRank: 2)
!151 = !DILocation(line: 55, column: 9, scope: !100, atomGroup: 6, atomRank: 1)
!152 = !DILocation(line: 56, column: 27, scope: !100)
!153 = !{!154, !154, i64 0}
!154 = !{!"p1 int", !82, i64 0}
!155 = !DILocation(line: 56, column: 11, scope: !100)
!156 = !DILocation(line: 56, column: 50, scope: !100)
!157 = !{!158, !158, i64 0}
!158 = !{!"p1 long", !82, i64 0}
!159 = !DILocation(line: 56, column: 34, scope: !100)
!160 = !DILocation(line: 56, column: 32, scope: !100, atomGroup: 7, atomRank: 2)
!161 = !DILocation(line: 56, column: 9, scope: !100, atomGroup: 7, atomRank: 1)
!162 = !DILocation(line: 57, column: 27, scope: !100)
!163 = !{!164, !164, i64 0}
!164 = !{!"p2 _ZTS4test", !116, i64 0}
!165 = !DILocation(line: 57, column: 11, scope: !100)
!166 = !DILocation(line: 57, column: 53, scope: !100)
!167 = !DILocation(line: 57, column: 37, scope: !100)
!168 = !DILocation(line: 57, column: 35, scope: !100, atomGroup: 8, atomRank: 2)
!169 = !DILocation(line: 57, column: 9, scope: !100, atomGroup: 8, atomRank: 1)
!170 = !DILocation(line: 59, column: 7, scope: !171)
!171 = distinct !DILexicalBlock(scope: !100, file: !3, line: 59, column: 7)
!172 = !DILocation(line: 59, column: 17, scope: !171)
!173 = !DILocation(line: 59, column: 23, scope: !171)
!174 = !DILocation(line: 59, column: 45, scope: !171)
!175 = !DILocation(line: 59, column: 13, scope: !171, atomGroup: 9, atomRank: 2)
!176 = !DILocation(line: 59, column: 13, scope: !171, atomGroup: 9, atomRank: 1)
!177 = !DILocation(line: 60, column: 5, scope: !171, atomGroup: 10, atomRank: 1)
!178 = !DILocation(line: 61, column: 49, scope: !100)
!179 = !DILocation(line: 61, column: 55, scope: !100)
!180 = !DILocation(line: 61, column: 3, scope: !100)
!181 = !DILocation(line: 62, column: 44, scope: !100)
!182 = !DILocation(line: 62, column: 3, scope: !100)
!183 = !DILocation(line: 63, column: 46, scope: !100)
!184 = !DILocation(line: 63, column: 3, scope: !100)
!185 = !DILocation(line: 65, column: 3, scope: !100, atomGroup: 11, atomRank: 1)
!186 = !DILocation(line: 66, column: 1, scope: !100)
!187 = !DILocation(line: 66, column: 1, scope: !100, atomGroup: 12, atomRank: 2)
!188 = !DILocation(line: 66, column: 1, scope: !100, atomGroup: 12, atomRank: 1)
