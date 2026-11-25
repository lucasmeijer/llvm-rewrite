; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.sometimes.1 = type { i16, i16, i16, i16 }
%struct.sometimes = type { i32, i32 }
%struct.sometimes.0 = type { i8 }

@Y = dso_local global %struct.sometimes.1 zeroinitializer, align 2, !dbg !0
@.str = private unnamed_addr constant [14 x i8] c"Result is %d\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca %struct.sometimes, align 4
  %4 = alloca %struct.sometimes.0, align 1
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !38, !DIExpression(), !39)
    #dbg_declare(ptr %3, !40, !DIExpression(), !42)
  %5 = getelementptr inbounds nuw %struct.sometimes, ptr %3, i32 0, i32 0, !dbg !43
  store i32 1, ptr %5, align 4, !dbg !44
  %6 = getelementptr inbounds nuw %struct.sometimes, ptr %3, i32 0, i32 0, !dbg !45
  %7 = load i32, ptr %6, align 4, !dbg !45
  store i32 %7, ptr %2, align 4, !dbg !46
    #dbg_declare(ptr %4, !47, !DIExpression(), !49)
  %8 = getelementptr inbounds nuw %struct.sometimes.0, ptr %4, i32 0, i32 0, !dbg !50
  store i8 -1, ptr %8, align 1, !dbg !51
  %9 = getelementptr inbounds nuw %struct.sometimes.0, ptr %4, i32 0, i32 0, !dbg !52
  %10 = load i8, ptr %9, align 1, !dbg !52
  %11 = sext i8 %10 to i32, !dbg !53
  %12 = load i32, ptr %2, align 4, !dbg !54
  %13 = add nsw i32 %12, %11, !dbg !54
  store i32 %13, ptr %2, align 4, !dbg !54
  %14 = load i16, ptr @Y, align 2, !dbg !55
  %15 = sext i16 %14 to i32, !dbg !56
  %16 = load i32, ptr %2, align 4, !dbg !57
  %17 = add nsw i32 %16, %15, !dbg !57
  store i32 %17, ptr %2, align 4, !dbg !57
  %18 = load i32, ptr %2, align 4, !dbg !58
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18), !dbg !59
  %20 = load i32, ptr %2, align 4, !dbg !60
  ret i32 %20, !dbg !61
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!18, !19, !20, !21, !22, !23}
!llvm.ident = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Y", scope: !2, file: !3, line: 6, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "0300850a8a9c15d67f09cc826def6b73")
!4 = !{!5, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 112, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 14)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sometimes", file: !3, line: 3, size: 64, elements: !12)
!12 = !{!13, !15, !16, !17}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "offset", scope: !11, file: !3, line: 4, baseType: !14, size: 16)
!14 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!15 = !DIDerivedType(tag: DW_TAG_member, name: "bit", scope: !11, file: !3, line: 4, baseType: !14, size: 16, offset: 16)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "live_length", scope: !11, file: !3, line: 5, baseType: !14, size: 16, offset: 32)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "calls_crossed", scope: !11, file: !3, line: 5, baseType: !14, size: 16, offset: 48)
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{i32 7, !"frame-pointer", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 8, type: !26, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !29)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !34}
!30 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sometimes", scope: !25, file: !3, line: 11, size: 64, elements: !31)
!31 = !{!32, !33}
!32 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !30, file: !3, line: 11, baseType: !28, size: 32)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !30, file: !3, line: 11, baseType: !28, size: 32, offset: 32)
!34 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sometimes", scope: !25, file: !3, line: 16, size: 8, elements: !35)
!35 = !{!36}
!36 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !34, file: !3, line: 16, baseType: !37, size: 8)
!37 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!38 = !DILocalVariable(name: "X", scope: !25, file: !3, line: 9, type: !28)
!39 = !DILocation(line: 9, column: 7, scope: !25)
!40 = !DILocalVariable(name: "S", scope: !41, file: !3, line: 11, type: !30)
!41 = distinct !DILexicalBlock(scope: !25, file: !3, line: 10, column: 3)
!42 = !DILocation(line: 11, column: 36, scope: !41)
!43 = !DILocation(line: 12, column: 7, scope: !41)
!44 = !DILocation(line: 12, column: 9, scope: !41)
!45 = !DILocation(line: 13, column: 11, scope: !41)
!46 = !DILocation(line: 13, column: 7, scope: !41)
!47 = !DILocalVariable(name: "S", scope: !48, file: !3, line: 16, type: !34)
!48 = distinct !DILexicalBlock(scope: !25, file: !3, line: 15, column: 3)
!49 = !DILocation(line: 16, column: 41, scope: !48)
!50 = !DILocation(line: 17, column: 7, scope: !48)
!51 = !DILocation(line: 17, column: 9, scope: !48)
!52 = !DILocation(line: 18, column: 12, scope: !48)
!53 = !DILocation(line: 18, column: 10, scope: !48)
!54 = !DILocation(line: 18, column: 7, scope: !48)
!55 = !DILocation(line: 20, column: 10, scope: !25)
!56 = !DILocation(line: 20, column: 8, scope: !25)
!57 = !DILocation(line: 20, column: 5, scope: !25)
!58 = !DILocation(line: 22, column: 28, scope: !25)
!59 = !DILocation(line: 22, column: 3, scope: !25)
!60 = !DILocation(line: 23, column: 10, scope: !25)
!61 = !DILocation(line: 23, column: 3, scope: !25)
