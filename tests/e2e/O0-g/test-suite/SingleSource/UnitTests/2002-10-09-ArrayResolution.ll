; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@Array = dso_local global [32 x i32] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !5
@Foo = dso_local global i32 0, align 4, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !24 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !30)
  store i32 0, ptr %2, align 4, !dbg !31
  br label %3, !dbg !33

3:                                                ; preds = %10, %0
  %4 = load i32, ptr %2, align 4, !dbg !34
  %5 = icmp ne i32 %4, 32, !dbg !36
  br i1 %5, label %6, label %13, !dbg !37

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !38
  %8 = zext i32 %7 to i64, !dbg !39
  %9 = getelementptr inbounds nuw [32 x i32], ptr @Array, i64 0, i64 %8, !dbg !39
  store i32 5, ptr %9, align 4, !dbg !40
  br label %10, !dbg !39

10:                                               ; preds = %6
  %11 = load i32, ptr %2, align 4, !dbg !41
  %12 = add i32 %11, 1, !dbg !41
  store i32 %12, ptr %2, align 4, !dbg !41
  br label %3, !dbg !42, !llvm.loop !43

13:                                               ; preds = %3
  %14 = load i32, ptr @Foo, align 4, !dbg !46
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !47
  ret i32 0, !dbg !48
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Array", scope: !2, file: !3, line: 5, type: !14, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c", directory: ".", checksumkind: CSK_MD5, checksum: "0e9e7cdc3bc9ebc92275f19658ee3bde")
!4 = !{!5, !0, !11}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 13, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 32, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 4)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "Foo", scope: !2, file: !3, line: 6, type: !13, isLocal: false, isDefinition: true)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 1024, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 32)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 8, type: !25, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !27)
!25 = !DISubroutineType(types: !26)
!26 = !{!13}
!27 = !{}
!28 = !DILocalVariable(name: "i", scope: !24, file: !3, line: 9, type: !29)
!29 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!30 = !DILocation(line: 9, column: 12, scope: !24)
!31 = !DILocation(line: 10, column: 10, scope: !32)
!32 = distinct !DILexicalBlock(scope: !24, file: !3, line: 10, column: 3)
!33 = !DILocation(line: 10, column: 8, scope: !32)
!34 = !DILocation(line: 10, column: 15, scope: !35)
!35 = distinct !DILexicalBlock(scope: !32, file: !3, line: 10, column: 3)
!36 = !DILocation(line: 10, column: 17, scope: !35)
!37 = !DILocation(line: 10, column: 3, scope: !32)
!38 = !DILocation(line: 11, column: 11, scope: !35)
!39 = !DILocation(line: 11, column: 5, scope: !35)
!40 = !DILocation(line: 11, column: 14, scope: !35)
!41 = !DILocation(line: 10, column: 25, scope: !35)
!42 = !DILocation(line: 10, column: 3, scope: !35)
!43 = distinct !{!43, !37, !44, !45}
!44 = !DILocation(line: 11, column: 16, scope: !32)
!45 = !{!"llvm.loop.mustprogress"}
!46 = !DILocation(line: 13, column: 18, scope: !24)
!47 = !DILocation(line: 13, column: 3, scope: !24)
!48 = !DILocation(line: 14, column: 3, scope: !24)
