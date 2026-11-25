; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@Large = dso_local global i64 1407374883553280, align 8, !dbg !0
@.str = private unnamed_addr constant [8 x i8] c"Works.\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [10 x i8] c"Doesn't.\0A\00", align 1, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !24 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !32, !DIExpression(), !33)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !34, !DIExpression(), !35)
  %6 = load i64, ptr @Large, align 8, !dbg !36
  %7 = ashr i64 %6, 48, !dbg !38
  %8 = and i64 %7, 7, !dbg !39
  %9 = icmp eq i64 %8, 5, !dbg !40
  br i1 %9, label %10, label %12, !dbg !40

10:                                               ; preds = %2
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !41
  br label %14, !dbg !43

12:                                               ; preds = %2
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !44
  br label %14

14:                                               ; preds = %12, %10
  ret i32 0, !dbg !46
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Large", scope: !2, file: !3, line: 3, type: !16, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-12-07-Compare64BitConstant.c", directory: ".", checksumkind: CSK_MD5, checksum: "41db61f0e77dba8bebb52c752dbbf913")
!4 = !{!0, !5, !11}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 8, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 10, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 10)
!16 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 5, type: !25, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !31)
!25 = !DISubroutineType(types: !26)
!26 = !{!27, !27, !28}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !29, size: 64)
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!30 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!31 = !{}
!32 = !DILocalVariable(name: "argc", arg: 1, scope: !24, file: !3, line: 5, type: !27)
!33 = !DILocation(line: 5, column: 14, scope: !24)
!34 = !DILocalVariable(name: "argv", arg: 2, scope: !24, file: !3, line: 5, type: !28)
!35 = !DILocation(line: 5, column: 32, scope: !24)
!36 = !DILocation(line: 7, column: 9, scope: !37)
!37 = distinct !DILexicalBlock(scope: !24, file: !3, line: 7, column: 7)
!38 = !DILocation(line: 7, column: 15, scope: !37)
!39 = !DILocation(line: 7, column: 22, scope: !37)
!40 = !DILocation(line: 7, column: 29, scope: !37)
!41 = !DILocation(line: 8, column: 5, scope: !42)
!42 = distinct !DILexicalBlock(scope: !37, file: !3, line: 7, column: 37)
!43 = !DILocation(line: 9, column: 3, scope: !42)
!44 = !DILocation(line: 10, column: 5, scope: !45)
!45 = distinct !DILexicalBlock(scope: !37, file: !3, line: 9, column: 10)
!46 = !DILocation(line: 12, column: 3, scope: !24)
