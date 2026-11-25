; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-04-17-PrintfChar.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-04-17-PrintfChar.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-04-17-PrintfChar.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"'%c' '%c'\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [2 x i8] c"e\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @printArgsNoRet(i8 noundef signext %0, ptr noundef %1) #0 !dbg !23 {
  %3 = alloca i8, align 1
  %4 = alloca ptr, align 8
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %3, !28, !DIExpression(), !29)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !30, !DIExpression(), !31)
  %5 = load i8, ptr %3, align 1, !dbg !32
  %6 = sext i8 %5 to i32, !dbg !33
  %7 = load ptr, ptr %4, align 8, !dbg !34
  %8 = load i8, ptr %7, align 1, !dbg !35
  %9 = sext i8 %8 to i32, !dbg !36
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6, i32 noundef %9), !dbg !37
  ret void, !dbg !38
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @printArgsNoRet(i8 noundef signext 99, ptr noundef @.str.1), !dbg !41
  ret i32 0, !dbg !42
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-04-17-PrintfChar.c", directory: ".", checksumkind: CSK_MD5, checksum: "83c8c7e824ac5699d6925ec2b7d29c75")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 2)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "printArgsNoRet", scope: !2, file: !2, line: 6, type: !24, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{null, !4, !26}
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!27 = !{}
!28 = !DILocalVariable(name: "a3", arg: 1, scope: !23, file: !2, line: 6, type: !4)
!29 = !DILocation(line: 6, column: 26, scope: !23)
!30 = !DILocalVariable(name: "a5", arg: 2, scope: !23, file: !2, line: 6, type: !26)
!31 = !DILocation(line: 6, column: 36, scope: !23)
!32 = !DILocation(line: 7, column: 30, scope: !23)
!33 = !DILocation(line: 7, column: 25, scope: !23)
!34 = !DILocation(line: 7, column: 40, scope: !23)
!35 = !DILocation(line: 7, column: 39, scope: !23)
!36 = !DILocation(line: 7, column: 34, scope: !23)
!37 = !DILocation(line: 7, column: 3, scope: !23)
!38 = !DILocation(line: 8, column: 1, scope: !23)
!39 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 10, type: !40, scopeLine: 10, spFlags: DISPFlagDefinition, unit: !12)
!40 = !DISubroutineType(types: !13)
!41 = !DILocation(line: 11, column: 3, scope: !39)
!42 = !DILocation(line: 12, column: 3, scope: !39)
