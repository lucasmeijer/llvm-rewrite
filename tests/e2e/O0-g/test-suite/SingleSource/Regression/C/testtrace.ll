; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.DummyStruct = type { ptr, i32 }

@.str = private unnamed_addr constant [28 x i8] c"&S1 = %p\09&S2 = %p\09&S3 = %p\0A\00", align 1, !dbg !0
@testAllocaOrder.count = internal global i32 0, align 4, !dbg !7
@.str.1 = private unnamed_addr constant [10 x i8] c"sum = %d\0A\00", align 1, !dbg !15
@.str.2 = private unnamed_addr constant [3 x i8] c"-d\00", align 1, !dbg !20

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @AddCounts(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3) #0 !dbg !33 {
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
    #dbg_declare(ptr %5, !42, !DIExpression(), !43)
  store ptr %1, ptr %6, align 8
    #dbg_declare(ptr %6, !44, !DIExpression(), !45)
  store ptr %2, ptr %7, align 8
    #dbg_declare(ptr %7, !46, !DIExpression(), !47)
  store i32 %3, ptr %8, align 4
    #dbg_declare(ptr %8, !48, !DIExpression(), !49)
  %9 = load i32, ptr %8, align 4, !dbg !50
  %10 = icmp ne i32 %9, 0, !dbg !50
  br i1 %10, label %16, label %11, !dbg !52

11:                                               ; preds = %4
  %12 = load ptr, ptr %5, align 8, !dbg !53
  %13 = load ptr, ptr %6, align 8, !dbg !54
  %14 = load ptr, ptr %7, align 8, !dbg !55
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %12, ptr noundef %13, ptr noundef %14), !dbg !56
  br label %16, !dbg !56

16:                                               ; preds = %11, %4
  %17 = load ptr, ptr %5, align 8, !dbg !57
  %18 = getelementptr inbounds nuw %struct.DummyStruct, ptr %17, i32 0, i32 1, !dbg !58
  %19 = load i32, ptr %18, align 8, !dbg !58
  %20 = load ptr, ptr %6, align 8, !dbg !59
  %21 = getelementptr inbounds nuw %struct.DummyStruct, ptr %20, i32 0, i32 1, !dbg !60
  %22 = load i32, ptr %21, align 8, !dbg !60
  %23 = add nsw i32 %19, %22, !dbg !61
  %24 = load ptr, ptr %7, align 8, !dbg !62
  %25 = getelementptr inbounds nuw %struct.DummyStruct, ptr %24, i32 0, i32 1, !dbg !63
  %26 = load i32, ptr %25, align 8, !dbg !63
  %27 = add nsw i32 %23, %26, !dbg !64
  ret i32 %27, !dbg !65
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @testAllocaOrder(i32 noundef %0) #0 !dbg !9 {
  %2 = alloca i32, align 4
  %3 = alloca %struct.DummyStruct, align 8
  %4 = alloca %struct.DummyStruct, align 8
  %5 = alloca %struct.DummyStruct, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !66, !DIExpression(), !67)
    #dbg_declare(ptr %3, !68, !DIExpression(), !69)
    #dbg_declare(ptr %4, !70, !DIExpression(), !71)
    #dbg_declare(ptr %5, !72, !DIExpression(), !73)
  %6 = load i32, ptr @testAllocaOrder.count, align 4, !dbg !74
  %7 = add nsw i32 %6, 1, !dbg !74
  store i32 %7, ptr @testAllocaOrder.count, align 4, !dbg !74
  %8 = getelementptr inbounds nuw %struct.DummyStruct, ptr %3, i32 0, i32 1, !dbg !75
  store i32 %7, ptr %8, align 8, !dbg !76
  %9 = load i32, ptr @testAllocaOrder.count, align 4, !dbg !77
  %10 = add nsw i32 %9, 1, !dbg !77
  store i32 %10, ptr @testAllocaOrder.count, align 4, !dbg !77
  %11 = getelementptr inbounds nuw %struct.DummyStruct, ptr %4, i32 0, i32 1, !dbg !78
  store i32 %10, ptr %11, align 8, !dbg !79
  %12 = load i32, ptr @testAllocaOrder.count, align 4, !dbg !80
  %13 = add nsw i32 %12, 1, !dbg !80
  store i32 %13, ptr @testAllocaOrder.count, align 4, !dbg !80
  %14 = getelementptr inbounds nuw %struct.DummyStruct, ptr %5, i32 0, i32 1, !dbg !81
  store i32 %13, ptr %14, align 8, !dbg !82
  %15 = load i32, ptr %2, align 4, !dbg !83
  %16 = call i32 @AddCounts(ptr noundef %3, ptr noundef %4, ptr noundef %5, i32 noundef %15), !dbg !84
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %16), !dbg !85
  ret void, !dbg !86
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !87 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !92, !DIExpression(), !93)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !94, !DIExpression(), !95)
    #dbg_declare(ptr %6, !96, !DIExpression(), !98)
    #dbg_declare(ptr %7, !99, !DIExpression(), !100)
  store i32 1, ptr %7, align 4, !dbg !100
  %8 = load i32, ptr %4, align 4, !dbg !101
  %9 = icmp sgt i32 %8, 1, !dbg !103
  br i1 %9, label %10, label %17, !dbg !104

10:                                               ; preds = %2
  %11 = load ptr, ptr %5, align 8, !dbg !105
  %12 = getelementptr inbounds ptr, ptr %11, i64 1, !dbg !105
  %13 = load ptr, ptr %12, align 8, !dbg !105
  %14 = call i32 @strcmp(ptr noundef %13, ptr noundef @.str.2) #3, !dbg !106
  %15 = icmp ne i32 %14, 0, !dbg !106
  br i1 %15, label %17, label %16, !dbg !104

16:                                               ; preds = %10
  store i32 0, ptr %7, align 4, !dbg !107
  br label %17, !dbg !108

17:                                               ; preds = %16, %10, %2
  store i32 0, ptr %6, align 4, !dbg !109
  br label %18, !dbg !111

18:                                               ; preds = %23, %17
  %19 = load i32, ptr %6, align 4, !dbg !112
  %20 = icmp ult i32 %19, 10, !dbg !114
  br i1 %20, label %21, label %26, !dbg !115

21:                                               ; preds = %18
  %22 = load i32, ptr %7, align 4, !dbg !116
  call void @testAllocaOrder(i32 noundef %22), !dbg !117
  br label %23, !dbg !117

23:                                               ; preds = %21
  %24 = load i32, ptr %6, align 4, !dbg !118
  %25 = add i32 %24, 1, !dbg !118
  store i32 %25, ptr %6, align 4, !dbg !118
  br label %18, !dbg !119, !llvm.loop !120

26:                                               ; preds = %18
  ret i32 0, !dbg !123
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!26, !27, !28, !29, !30, !31}
!llvm.ident = !{!32}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/testtrace.c", directory: ".", checksumkind: CSK_MD5, checksum: "25ece768bf1567ccdbdd7f2630450763")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 28)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "count", scope: !9, file: !2, line: 26, type: !12, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "testAllocaOrder", scope: !2, file: !2, line: 24, type: !10, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !25)
!10 = !DISubroutineType(types: !11)
!11 = !{null, !12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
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
!25 = !{!7}
!26 = !{i32 7, !"Dwarf Version", i32 5}
!27 = !{i32 2, !"Debug Info Version", i32 3}
!28 = !{i32 8, !"PIC Level", i32 2}
!29 = !{i32 7, !"PIE Level", i32 2}
!30 = !{i32 7, !"uwtable", i32 2}
!31 = !{i32 7, !"frame-pointer", i32 2}
!32 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!33 = distinct !DISubprogram(name: "AddCounts", scope: !2, file: !2, line: 14, type: !34, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !41)
!34 = !DISubroutineType(types: !35)
!35 = !{!12, !36, !36, !36, !12}
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !37, size: 64)
!37 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DummyStruct", file: !2, line: 8, size: 128, elements: !38)
!38 = !{!39, !40}
!39 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !37, file: !2, line: 9, baseType: !36, size: 64)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "seqnum", scope: !37, file: !2, line: 10, baseType: !12, size: 32, offset: 64)
!41 = !{}
!42 = !DILocalVariable(name: "S1", arg: 1, scope: !33, file: !2, line: 14, type: !36)
!43 = !DILocation(line: 14, column: 31, scope: !33)
!44 = !DILocalVariable(name: "S2", arg: 2, scope: !33, file: !2, line: 15, type: !36)
!45 = !DILocation(line: 15, column: 31, scope: !33)
!46 = !DILocalVariable(name: "S3", arg: 3, scope: !33, file: !2, line: 16, type: !36)
!47 = !DILocation(line: 16, column: 31, scope: !33)
!48 = !DILocalVariable(name: "noPrint", arg: 4, scope: !33, file: !2, line: 16, type: !12)
!49 = !DILocation(line: 16, column: 39, scope: !33)
!50 = !DILocation(line: 18, column: 8, scope: !51)
!51 = distinct !DILexicalBlock(scope: !33, file: !2, line: 18, column: 7)
!52 = !DILocation(line: 18, column: 7, scope: !51)
!53 = !DILocation(line: 19, column: 46, scope: !51)
!54 = !DILocation(line: 19, column: 50, scope: !51)
!55 = !DILocation(line: 19, column: 54, scope: !51)
!56 = !DILocation(line: 19, column: 5, scope: !51)
!57 = !DILocation(line: 20, column: 10, scope: !33)
!58 = !DILocation(line: 20, column: 14, scope: !33)
!59 = !DILocation(line: 20, column: 23, scope: !33)
!60 = !DILocation(line: 20, column: 27, scope: !33)
!61 = !DILocation(line: 20, column: 21, scope: !33)
!62 = !DILocation(line: 20, column: 36, scope: !33)
!63 = !DILocation(line: 20, column: 40, scope: !33)
!64 = !DILocation(line: 20, column: 34, scope: !33)
!65 = !DILocation(line: 20, column: 3, scope: !33)
!66 = !DILocalVariable(name: "noPrint", arg: 1, scope: !9, file: !2, line: 24, type: !12)
!67 = !DILocation(line: 24, column: 21, scope: !9)
!68 = !DILocalVariable(name: "S1", scope: !9, file: !2, line: 27, type: !37)
!69 = !DILocation(line: 27, column: 22, scope: !9)
!70 = !DILocalVariable(name: "S2", scope: !9, file: !2, line: 27, type: !37)
!71 = !DILocation(line: 27, column: 26, scope: !9)
!72 = !DILocalVariable(name: "S3", scope: !9, file: !2, line: 27, type: !37)
!73 = !DILocation(line: 27, column: 30, scope: !9)
!74 = !DILocation(line: 29, column: 15, scope: !9)
!75 = !DILocation(line: 29, column: 6, scope: !9)
!76 = !DILocation(line: 29, column: 13, scope: !9)
!77 = !DILocation(line: 30, column: 15, scope: !9)
!78 = !DILocation(line: 30, column: 6, scope: !9)
!79 = !DILocation(line: 30, column: 13, scope: !9)
!80 = !DILocation(line: 31, column: 15, scope: !9)
!81 = !DILocation(line: 31, column: 6, scope: !9)
!82 = !DILocation(line: 31, column: 13, scope: !9)
!83 = !DILocation(line: 33, column: 49, scope: !9)
!84 = !DILocation(line: 33, column: 24, scope: !9)
!85 = !DILocation(line: 33, column: 3, scope: !9)
!86 = !DILocation(line: 34, column: 1, scope: !9)
!87 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 37, type: !88, scopeLine: 38, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !41)
!88 = !DISubroutineType(types: !89)
!89 = !{!12, !12, !90}
!90 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !91, size: 64)
!91 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!92 = !DILocalVariable(name: "argc", arg: 1, scope: !87, file: !2, line: 37, type: !12)
!93 = !DILocation(line: 37, column: 10, scope: !87)
!94 = !DILocalVariable(name: "argv", arg: 2, scope: !87, file: !2, line: 37, type: !90)
!95 = !DILocation(line: 37, column: 23, scope: !87)
!96 = !DILocalVariable(name: "i", scope: !87, file: !2, line: 39, type: !97)
!97 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!98 = !DILocation(line: 39, column: 16, scope: !87)
!99 = !DILocalVariable(name: "noPrint", scope: !87, file: !2, line: 39, type: !97)
!100 = !DILocation(line: 39, column: 19, scope: !87)
!101 = !DILocation(line: 40, column: 7, scope: !102)
!102 = distinct !DILexicalBlock(scope: !87, file: !2, line: 40, column: 7)
!103 = !DILocation(line: 40, column: 12, scope: !102)
!104 = !DILocation(line: 40, column: 16, scope: !102)
!105 = !DILocation(line: 40, column: 28, scope: !102)
!106 = !DILocation(line: 40, column: 21, scope: !102)
!107 = !DILocation(line: 41, column: 13, scope: !102)
!108 = !DILocation(line: 41, column: 5, scope: !102)
!109 = !DILocation(line: 42, column: 9, scope: !110)
!110 = distinct !DILexicalBlock(scope: !87, file: !2, line: 42, column: 3)
!111 = !DILocation(line: 42, column: 8, scope: !110)
!112 = !DILocation(line: 42, column: 13, scope: !113)
!113 = distinct !DILexicalBlock(scope: !110, file: !2, line: 42, column: 3)
!114 = !DILocation(line: 42, column: 15, scope: !113)
!115 = !DILocation(line: 42, column: 3, scope: !110)
!116 = !DILocation(line: 43, column: 21, scope: !113)
!117 = !DILocation(line: 43, column: 5, scope: !113)
!118 = !DILocation(line: 42, column: 21, scope: !113)
!119 = !DILocation(line: 42, column: 3, scope: !113)
!120 = distinct !{!120, !115, !121, !122}
!121 = !DILocation(line: 43, column: 28, scope: !110)
!122 = !{!"llvm.loop.mustprogress"}
!123 = !DILocation(line: 44, column: 3, scope: !87)
