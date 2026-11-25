; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.List = type { ptr, i32 }

@Node0 = dso_local global { ptr, i32, [4 x i8] } { ptr null, i32 5, [4 x i8] zeroinitializer }, align 8, !dbg !0
@Node1 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node0, i32 4, [4 x i8] zeroinitializer }, align 8, !dbg !5
@Node2 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node1, i32 3, [4 x i8] zeroinitializer }, align 8, !dbg !14
@Node3 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node2, i32 2, [4 x i8] zeroinitializer }, align 8, !dbg !16
@Node4 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node3, i32 1, [4 x i8] zeroinitializer }, align 8, !dbg !18
@Node5 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node4, i32 0, [4 x i8] zeroinitializer }, align 8, !dbg !20
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !22

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !39, !DIExpression(), !41)
    #dbg_declare(ptr %3, !42, !DIExpression(), !43)
  store ptr null, ptr %2, align 8, !dbg !44
  store ptr @Node5, ptr %3, align 8, !dbg !46
  br label %4, !dbg !47

4:                                                ; preds = %21, %0
  %5 = load ptr, ptr %3, align 8, !dbg !48
  %6 = icmp ne ptr %5, null, !dbg !50
  br i1 %6, label %7, label %26, !dbg !50

7:                                                ; preds = %4
  %8 = load ptr, ptr %3, align 8, !dbg !51
  %9 = getelementptr inbounds nuw %struct.List, ptr %8, i32 0, i32 1, !dbg !53
  %10 = load i32, ptr %9, align 8, !dbg !53
  %11 = load ptr, ptr %2, align 8, !dbg !54
  %12 = icmp ne ptr %11, null, !dbg !54
  br i1 %12, label %13, label %17, !dbg !54

13:                                               ; preds = %7
  %14 = load ptr, ptr %2, align 8, !dbg !55
  %15 = getelementptr inbounds nuw %struct.List, ptr %14, i32 0, i32 1, !dbg !56
  %16 = load i32, ptr %15, align 8, !dbg !56
  br label %18, !dbg !54

17:                                               ; preds = %7
  br label %18, !dbg !54

18:                                               ; preds = %17, %13
  %19 = phi i32 [ %16, %13 ], [ -1, %17 ], !dbg !54
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10, i32 noundef %19), !dbg !57
  br label %21, !dbg !58

21:                                               ; preds = %18
  %22 = load ptr, ptr %3, align 8, !dbg !59
  store ptr %22, ptr %2, align 8, !dbg !60
  %23 = load ptr, ptr %3, align 8, !dbg !61
  %24 = getelementptr inbounds nuw %struct.List, ptr %23, i32 0, i32 0, !dbg !62
  %25 = load ptr, ptr %24, align 8, !dbg !62
  store ptr %25, ptr %3, align 8, !dbg !63
  br label %4, !dbg !64, !llvm.loop !65

26:                                               ; preds = %4
  ret i32 0, !dbg !68
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!28, !29, !30, !31, !32, !33}
!llvm.ident = !{!34}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Node0", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c", directory: ".", checksumkind: CSK_MD5, checksum: "379089e3a16c1e49f34c525fe2f73b1d")
!4 = !{!0, !5, !14, !16, !18, !20, !22}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "Node1", scope: !2, file: !3, line: 9, type: !7, isLocal: false, isDefinition: true)
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "List", file: !3, line: 6, baseType: !8)
!8 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "List", file: !3, line: 3, size: 128, elements: !9)
!9 = !{!10, !12}
!10 = !DIDerivedType(tag: DW_TAG_member, name: "Next", scope: !8, file: !3, line: 4, baseType: !11, size: 64)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "Data", scope: !8, file: !3, line: 5, baseType: !13, size: 32, offset: 64)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(name: "Node2", scope: !2, file: !3, line: 10, type: !7, isLocal: false, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "Node3", scope: !2, file: !3, line: 11, type: !7, isLocal: false, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "Node4", scope: !2, file: !3, line: 12, type: !7, isLocal: false, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(name: "Node5", scope: !2, file: !3, line: 13, type: !7, isLocal: false, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !3, line: 19, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 56, elements: !26)
!25 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!26 = !{!27}
!27 = !DISubrange(count: 7)
!28 = !{i32 7, !"Dwarf Version", i32 5}
!29 = !{i32 2, !"Debug Info Version", i32 3}
!30 = !{i32 8, !"PIC Level", i32 2}
!31 = !{i32 7, !"PIE Level", i32 2}
!32 = !{i32 7, !"uwtable", i32 2}
!33 = !{i32 7, !"frame-pointer", i32 2}
!34 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!35 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !36, scopeLine: 16, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !38)
!36 = !DISubroutineType(types: !37)
!37 = !{!13}
!38 = !{}
!39 = !DILocalVariable(name: "PrevL", scope: !35, file: !3, line: 17, type: !40)
!40 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !7, size: 64)
!41 = !DILocation(line: 17, column: 11, scope: !35)
!42 = !DILocalVariable(name: "CurL", scope: !35, file: !3, line: 17, type: !40)
!43 = !DILocation(line: 17, column: 19, scope: !35)
!44 = !DILocation(line: 18, column: 16, scope: !45)
!45 = distinct !DILexicalBlock(scope: !35, file: !3, line: 18, column: 5)
!46 = !DILocation(line: 18, column: 26, scope: !45)
!47 = !DILocation(line: 18, column: 10, scope: !45)
!48 = !DILocation(line: 18, column: 36, scope: !49)
!49 = distinct !DILexicalBlock(scope: !45, file: !3, line: 18, column: 5)
!50 = !DILocation(line: 18, column: 5, scope: !45)
!51 = !DILocation(line: 19, column: 20, scope: !52)
!52 = distinct !DILexicalBlock(scope: !49, file: !3, line: 18, column: 75)
!53 = !DILocation(line: 19, column: 26, scope: !52)
!54 = !DILocation(line: 19, column: 32, scope: !52)
!55 = !DILocation(line: 19, column: 40, scope: !52)
!56 = !DILocation(line: 19, column: 47, scope: !52)
!57 = !DILocation(line: 19, column: 2, scope: !52)
!58 = !DILocation(line: 20, column: 5, scope: !52)
!59 = !DILocation(line: 18, column: 50, scope: !49)
!60 = !DILocation(line: 18, column: 48, scope: !49)
!61 = !DILocation(line: 18, column: 63, scope: !49)
!62 = !DILocation(line: 18, column: 69, scope: !49)
!63 = !DILocation(line: 18, column: 61, scope: !49)
!64 = !DILocation(line: 18, column: 5, scope: !49)
!65 = distinct !{!65, !50, !66, !67}
!66 = !DILocation(line: 20, column: 5, scope: !45)
!67 = !{!"llvm.loop.mustprogress"}
!68 = !DILocation(line: 21, column: 5, scope: !35)
