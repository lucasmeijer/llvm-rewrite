; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.DummyStruct = type { ptr, i32 }

@.str = private unnamed_addr constant [28 x i8] c"&S1 = %p\09&S2 = %p\09&S3 = %p\0A\00", align 1, !dbg !0
@testAllocaOrder.count = internal global i32 0, align 4, !dbg !7
@.str.1 = private unnamed_addr constant [10 x i8] c"sum = %d\0A\00", align 1, !dbg !15
@.str.2 = private unnamed_addr constant [3 x i8] c"-d\00", align 1, !dbg !20

; Function Attrs: nounwind uwtable
define dso_local i32 @AddCounts(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) #0 !dbg !46 {
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %5, align 8, !tbaa !54
    #dbg_declare(ptr %5, !50, !DIExpression(), !57)
  store ptr %1, ptr %6, align 8, !tbaa !54
    #dbg_declare(ptr %6, !51, !DIExpression(), !58)
  store ptr %2, ptr %7, align 8, !tbaa !54
    #dbg_declare(ptr %7, !52, !DIExpression(), !59)
  store i32 %3, ptr %8, align 4, !tbaa !60
    #dbg_declare(ptr %8, !53, !DIExpression(), !61)
  %9 = load i32, ptr %8, align 4, !dbg !62, !tbaa !60
  %10 = icmp ne i32 %9, 0, !dbg !64
  br i1 %10, label %16, label %11, !dbg !65

11:                                               ; preds = %4
  %12 = load ptr, ptr %5, align 8, !dbg !66, !tbaa !54
  %13 = load ptr, ptr %6, align 8, !dbg !67, !tbaa !54
  %14 = load ptr, ptr %7, align 8, !dbg !68, !tbaa !54
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %12, ptr noundef %13, ptr noundef %14), !dbg !69
  br label %16, !dbg !69

16:                                               ; preds = %11, %4
  %17 = load ptr, ptr %5, align 8, !dbg !70, !tbaa !54
  %18 = getelementptr inbounds nuw %struct.DummyStruct, ptr %17, i32 0, i32 1, !dbg !71
  %19 = load i32, ptr %18, align 8, !dbg !71, !tbaa !72
  %20 = load ptr, ptr %6, align 8, !dbg !74, !tbaa !54
  %21 = getelementptr inbounds nuw %struct.DummyStruct, ptr %20, i32 0, i32 1, !dbg !75
  %22 = load i32, ptr %21, align 8, !dbg !75, !tbaa !72
  %23 = add nsw i32 %19, %22, !dbg !76
  %24 = load ptr, ptr %7, align 8, !dbg !77, !tbaa !54
  %25 = getelementptr inbounds nuw %struct.DummyStruct, ptr %24, i32 0, i32 1, !dbg !78
  %26 = load i32, ptr %25, align 8, !dbg !78, !tbaa !72
  %27 = add nsw i32 %23, %26, !dbg !79
  ret i32 %27, !dbg !80
}

declare !dbg !81 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @testAllocaOrder(i32 noundef %0) #0 !dbg !9 {
  %2 = alloca i32, align 4
  %3 = alloca %struct.DummyStruct, align 8
  %4 = alloca %struct.DummyStruct, align 8
  %5 = alloca %struct.DummyStruct, align 8
  store i32 %0, ptr %2, align 4, !tbaa !60
    #dbg_declare(ptr %2, !26, !DIExpression(), !88)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !89
    #dbg_declare(ptr %3, !27, !DIExpression(), !90)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !89
    #dbg_declare(ptr %4, !33, !DIExpression(), !91)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !89
    #dbg_declare(ptr %5, !34, !DIExpression(), !92)
  %6 = load i32, ptr @testAllocaOrder.count, align 4, !dbg !93, !tbaa !60
  %7 = add nsw i32 %6, 1, !dbg !94
  store i32 %7, ptr @testAllocaOrder.count, align 4, !dbg !95, !tbaa !60
  %8 = getelementptr inbounds nuw %struct.DummyStruct, ptr %3, i32 0, i32 1, !dbg !96
  store i32 %7, ptr %8, align 8, !dbg !97, !tbaa !72
  %9 = load i32, ptr @testAllocaOrder.count, align 4, !dbg !98, !tbaa !60
  %10 = add nsw i32 %9, 1, !dbg !99
  store i32 %10, ptr @testAllocaOrder.count, align 4, !dbg !100, !tbaa !60
  %11 = getelementptr inbounds nuw %struct.DummyStruct, ptr %4, i32 0, i32 1, !dbg !101
  store i32 %10, ptr %11, align 8, !dbg !102, !tbaa !72
  %12 = load i32, ptr @testAllocaOrder.count, align 4, !dbg !103, !tbaa !60
  %13 = add nsw i32 %12, 1, !dbg !104
  store i32 %13, ptr @testAllocaOrder.count, align 4, !dbg !105, !tbaa !60
  %14 = getelementptr inbounds nuw %struct.DummyStruct, ptr %5, i32 0, i32 1, !dbg !106
  store i32 %13, ptr %14, align 8, !dbg !107, !tbaa !72
  %15 = load i32, ptr %2, align 4, !dbg !108, !tbaa !60
  %16 = call i32 @AddCounts(ptr noundef %3, ptr noundef %4, ptr noundef %5, i32 noundef %15), !dbg !109
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %16), !dbg !110
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !111
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !111
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !111
  ret void, !dbg !112
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !113 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !60
    #dbg_declare(ptr %4, !119, !DIExpression(), !124)
  store ptr %1, ptr %5, align 8, !tbaa !125
    #dbg_declare(ptr %5, !120, !DIExpression(), !128)
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !129
    #dbg_declare(ptr %6, !121, !DIExpression(), !130)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !129
    #dbg_declare(ptr %7, !123, !DIExpression(), !131)
  store i32 1, ptr %7, align 4, !dbg !132, !tbaa !60
  %8 = load i32, ptr %4, align 4, !dbg !133, !tbaa !60
  %9 = icmp sgt i32 %8, 1, !dbg !135
  br i1 %9, label %10, label %17, !dbg !136

10:                                               ; preds = %2
  %11 = load ptr, ptr %5, align 8, !dbg !137, !tbaa !125
  %12 = getelementptr inbounds ptr, ptr %11, i64 1, !dbg !137
  %13 = load ptr, ptr %12, align 8, !dbg !137, !tbaa !138
  %14 = call i32 @strcmp(ptr noundef %13, ptr noundef @.str.2) #5, !dbg !140
  %15 = icmp ne i32 %14, 0, !dbg !141
  br i1 %15, label %17, label %16, !dbg !142

16:                                               ; preds = %10
  store i32 0, ptr %7, align 4, !dbg !143, !tbaa !60
  br label %17, !dbg !144

17:                                               ; preds = %16, %10, %2
  store i32 0, ptr %6, align 4, !dbg !145, !tbaa !60
  br label %18, !dbg !147

18:                                               ; preds = %23, %17
  %19 = load i32, ptr %6, align 4, !dbg !148, !tbaa !60
  %20 = icmp ult i32 %19, 10, !dbg !150
  br i1 %20, label %21, label %26, !dbg !151

21:                                               ; preds = %18
  %22 = load i32, ptr %7, align 4, !dbg !152, !tbaa !60
  call void @testAllocaOrder(i32 noundef %22), !dbg !153
  br label %23, !dbg !154

23:                                               ; preds = %21
  %24 = load i32, ptr %6, align 4, !dbg !155, !tbaa !60
  %25 = add i32 %24, 1, !dbg !156
  store i32 %25, ptr %6, align 4, !dbg !157, !tbaa !60
  br label %18, !dbg !158, !llvm.loop !159

26:                                               ; preds = %18
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !163
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !163
  ret i32 0, !dbg !164
}

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !165 i32 @strcmp(ptr noundef, ptr noundef) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!35, !36, !37, !38, !39}
!llvm.ident = !{!40}
!llvm.errno.tbaa = !{!41}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c", directory: ".", checksumkind: CSK_MD5, checksum: "25ece768bf1567ccdbdd7f2630450763")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 28)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "count", scope: !9, file: !2, line: 26, type: !12, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "testAllocaOrder", scope: !2, file: !2, line: 24, type: !10, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !25, keyInstructions: true)
!10 = !DISubroutineType(types: !11)
!11 = !{null, !12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
!14 = !{!0, !15, !20}
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(scope: null, file: !2, line: 33, type: !17, isLocal: true, isDefinition: true)
!17 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !18)
!18 = !{!19}
!19 = !DISubrange(count: 10)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !2, line: 40, type: !22, isLocal: true, isDefinition: true)
!22 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !23)
!23 = !{!24}
!24 = !DISubrange(count: 3)
!25 = !{!26, !7, !27, !33, !34}
!26 = !DILocalVariable(name: "noPrint", arg: 1, scope: !9, file: !2, line: 24, type: !12)
!27 = !DILocalVariable(name: "S1", scope: !9, file: !2, line: 27, type: !28)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DummyStruct", file: !2, line: 8, size: 128, elements: !29)
!29 = !{!30, !32}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !28, file: !2, line: 9, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !28, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "seqnum", scope: !28, file: !2, line: 10, baseType: !12, size: 32, offset: 64)
!33 = !DILocalVariable(name: "S2", scope: !9, file: !2, line: 27, type: !28)
!34 = !DILocalVariable(name: "S3", scope: !9, file: !2, line: 27, type: !28)
!35 = !{i32 7, !"Dwarf Version", i32 5}
!36 = !{i32 2, !"Debug Info Version", i32 3}
!37 = !{i32 8, !"PIC Level", i32 2}
!38 = !{i32 7, !"PIE Level", i32 2}
!39 = !{i32 7, !"uwtable", i32 2}
!40 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!41 = !{!42, !43, i64 0}
!42 = !{!"__libc_errno", !43, i64 0}
!43 = !{!"int", !44, i64 0}
!44 = !{!"omnipotent char", !45, i64 0}
!45 = !{!"Simple C/C++ TBAA"}
!46 = distinct !DISubprogram(name: "AddCounts", scope: !2, file: !2, line: 14, type: !47, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !49, keyInstructions: true)
!47 = !DISubroutineType(types: !48)
!48 = !{!12, !31, !31, !31, !12}
!49 = !{!50, !51, !52, !53}
!50 = !DILocalVariable(name: "S1", arg: 1, scope: !46, file: !2, line: 14, type: !31)
!51 = !DILocalVariable(name: "S2", arg: 2, scope: !46, file: !2, line: 15, type: !31)
!52 = !DILocalVariable(name: "S3", arg: 3, scope: !46, file: !2, line: 16, type: !31)
!53 = !DILocalVariable(name: "noPrint", arg: 4, scope: !46, file: !2, line: 16, type: !12)
!54 = !{!55, !55, i64 0}
!55 = !{!"p1 _ZTS11DummyStruct", !56, i64 0}
!56 = !{!"any pointer", !44, i64 0}
!57 = !DILocation(line: 14, column: 31, scope: !46)
!58 = !DILocation(line: 15, column: 31, scope: !46)
!59 = !DILocation(line: 16, column: 31, scope: !46)
!60 = !{!43, !43, i64 0}
!61 = !DILocation(line: 16, column: 39, scope: !46)
!62 = !DILocation(line: 18, column: 8, scope: !63)
!63 = distinct !DILexicalBlock(scope: !46, file: !2, line: 18, column: 7)
!64 = !DILocation(line: 18, column: 8, scope: !63, atomGroup: 1, atomRank: 2)
!65 = !DILocation(line: 18, column: 7, scope: !63, atomGroup: 1, atomRank: 1)
!66 = !DILocation(line: 19, column: 46, scope: !63)
!67 = !DILocation(line: 19, column: 50, scope: !63)
!68 = !DILocation(line: 19, column: 54, scope: !63)
!69 = !DILocation(line: 19, column: 5, scope: !63)
!70 = !DILocation(line: 20, column: 10, scope: !46)
!71 = !DILocation(line: 20, column: 14, scope: !46)
!72 = !{!73, !43, i64 8}
!73 = !{!"DummyStruct", !55, i64 0, !43, i64 8}
!74 = !DILocation(line: 20, column: 23, scope: !46)
!75 = !DILocation(line: 20, column: 27, scope: !46)
!76 = !DILocation(line: 20, column: 21, scope: !46)
!77 = !DILocation(line: 20, column: 36, scope: !46)
!78 = !DILocation(line: 20, column: 40, scope: !46)
!79 = !DILocation(line: 20, column: 34, scope: !46, atomGroup: 2, atomRank: 2)
!80 = !DILocation(line: 20, column: 3, scope: !46, atomGroup: 2, atomRank: 1)
!81 = !DISubprogram(name: "printf", scope: !82, file: !82, line: 370, type: !83, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!82 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!83 = !DISubroutineType(types: !84)
!84 = !{!12, !85, null}
!85 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !86)
!86 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !87, size: 64)
!87 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!88 = !DILocation(line: 24, column: 21, scope: !9)
!89 = !DILocation(line: 27, column: 3, scope: !9)
!90 = !DILocation(line: 27, column: 22, scope: !9)
!91 = !DILocation(line: 27, column: 26, scope: !9)
!92 = !DILocation(line: 27, column: 30, scope: !9)
!93 = !DILocation(line: 29, column: 15, scope: !9)
!94 = !DILocation(line: 29, column: 15, scope: !9, atomGroup: 1, atomRank: 2)
!95 = !DILocation(line: 29, column: 15, scope: !9, atomGroup: 2, atomRank: 1)
!96 = !DILocation(line: 29, column: 6, scope: !9)
!97 = !DILocation(line: 29, column: 13, scope: !9, atomGroup: 1, atomRank: 1)
!98 = !DILocation(line: 30, column: 15, scope: !9)
!99 = !DILocation(line: 30, column: 15, scope: !9, atomGroup: 3, atomRank: 2)
!100 = !DILocation(line: 30, column: 15, scope: !9, atomGroup: 4, atomRank: 1)
!101 = !DILocation(line: 30, column: 6, scope: !9)
!102 = !DILocation(line: 30, column: 13, scope: !9, atomGroup: 3, atomRank: 1)
!103 = !DILocation(line: 31, column: 15, scope: !9)
!104 = !DILocation(line: 31, column: 15, scope: !9, atomGroup: 5, atomRank: 2)
!105 = !DILocation(line: 31, column: 15, scope: !9, atomGroup: 6, atomRank: 1)
!106 = !DILocation(line: 31, column: 6, scope: !9)
!107 = !DILocation(line: 31, column: 13, scope: !9, atomGroup: 5, atomRank: 1)
!108 = !DILocation(line: 33, column: 49, scope: !9)
!109 = !DILocation(line: 33, column: 24, scope: !9)
!110 = !DILocation(line: 33, column: 3, scope: !9)
!111 = !DILocation(line: 34, column: 1, scope: !9)
!112 = !DILocation(line: 34, column: 1, scope: !9, atomGroup: 7, atomRank: 1)
!113 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 37, type: !114, scopeLine: 38, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !118, keyInstructions: true)
!114 = !DISubroutineType(types: !115)
!115 = !{!12, !12, !116}
!116 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !117, size: 64)
!117 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!118 = !{!119, !120, !121, !123}
!119 = !DILocalVariable(name: "argc", arg: 1, scope: !113, file: !2, line: 37, type: !12)
!120 = !DILocalVariable(name: "argv", arg: 2, scope: !113, file: !2, line: 37, type: !116)
!121 = !DILocalVariable(name: "i", scope: !113, file: !2, line: 39, type: !122)
!122 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!123 = !DILocalVariable(name: "noPrint", scope: !113, file: !2, line: 39, type: !122)
!124 = !DILocation(line: 37, column: 10, scope: !113)
!125 = !{!126, !126, i64 0}
!126 = !{!"p2 omnipotent char", !127, i64 0}
!127 = !{!"any p2 pointer", !56, i64 0}
!128 = !DILocation(line: 37, column: 23, scope: !113)
!129 = !DILocation(line: 39, column: 3, scope: !113)
!130 = !DILocation(line: 39, column: 16, scope: !113)
!131 = !DILocation(line: 39, column: 19, scope: !113)
!132 = !DILocation(line: 39, column: 19, scope: !113, atomGroup: 1, atomRank: 1)
!133 = !DILocation(line: 40, column: 7, scope: !134)
!134 = distinct !DILexicalBlock(scope: !113, file: !2, line: 40, column: 7)
!135 = !DILocation(line: 40, column: 12, scope: !134, atomGroup: 2, atomRank: 2)
!136 = !DILocation(line: 40, column: 16, scope: !134, atomGroup: 2, atomRank: 1)
!137 = !DILocation(line: 40, column: 28, scope: !134)
!138 = !{!139, !139, i64 0}
!139 = !{!"p1 omnipotent char", !56, i64 0}
!140 = !DILocation(line: 40, column: 21, scope: !134)
!141 = !DILocation(line: 40, column: 21, scope: !134, atomGroup: 3, atomRank: 2)
!142 = !DILocation(line: 40, column: 16, scope: !134, atomGroup: 3, atomRank: 1)
!143 = !DILocation(line: 41, column: 13, scope: !134, atomGroup: 4, atomRank: 1)
!144 = !DILocation(line: 41, column: 5, scope: !134)
!145 = !DILocation(line: 42, column: 9, scope: !146, atomGroup: 5, atomRank: 1)
!146 = distinct !DILexicalBlock(scope: !113, file: !2, line: 42, column: 3)
!147 = !DILocation(line: 42, column: 8, scope: !146)
!148 = !DILocation(line: 42, column: 13, scope: !149)
!149 = distinct !DILexicalBlock(scope: !146, file: !2, line: 42, column: 3)
!150 = !DILocation(line: 42, column: 15, scope: !149, atomGroup: 6, atomRank: 1)
!151 = !DILocation(line: 42, column: 3, scope: !146, atomGroup: 7, atomRank: 1)
!152 = !DILocation(line: 43, column: 21, scope: !149)
!153 = !DILocation(line: 43, column: 5, scope: !149)
!154 = !DILocation(line: 43, column: 5, scope: !149, atomGroup: 9, atomRank: 1)
!155 = !DILocation(line: 42, column: 21, scope: !149)
!156 = !DILocation(line: 42, column: 21, scope: !149, atomGroup: 8, atomRank: 2)
!157 = !DILocation(line: 42, column: 21, scope: !149, atomGroup: 8, atomRank: 1)
!158 = !DILocation(line: 42, column: 3, scope: !149)
!159 = distinct !{!159, !160, !161, !162}
!160 = !DILocation(line: 42, column: 3, scope: !146)
!161 = !DILocation(line: 43, column: 28, scope: !146)
!162 = !{!"llvm.loop.mustprogress"}
!163 = !DILocation(line: 45, column: 1, scope: !113)
!164 = !DILocation(line: 44, column: 3, scope: !113, atomGroup: 11, atomRank: 1)
!165 = !DISubprogram(name: "strcmp", scope: !166, file: !166, line: 171, type: !167, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!166 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!167 = !DISubroutineType(types: !168)
!168 = !{!12, !86, !86}
