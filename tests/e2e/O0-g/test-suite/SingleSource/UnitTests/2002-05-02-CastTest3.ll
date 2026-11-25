; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"s1   = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"us2  = %u\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !27, !DIExpression(), !28)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !29, !DIExpression(), !30)
    #dbg_declare(ptr %6, !31, !DIExpression(), !33)
  %8 = load i32, ptr %4, align 4, !dbg !34
  %9 = icmp sge i32 %8, 3, !dbg !35
  br i1 %9, label %10, label %12, !dbg !36

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4, !dbg !37
  br label %13, !dbg !36

12:                                               ; preds = %2
  br label %13, !dbg !36

13:                                               ; preds = %12, %10
  %14 = phi i32 [ %11, %10 ], [ -769, %12 ], !dbg !36
  %15 = trunc i32 %14 to i16, !dbg !36
  store i16 %15, ptr %6, align 2, !dbg !33
    #dbg_declare(ptr %7, !38, !DIExpression(), !39)
  %16 = load i16, ptr %6, align 2, !dbg !40
  store i16 %16, ptr %7, align 2, !dbg !39
  %17 = load i16, ptr %6, align 2, !dbg !41
  %18 = sext i16 %17 to i32, !dbg !41
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18), !dbg !42
  %20 = load i16, ptr %7, align 2, !dbg !43
  %21 = zext i16 %20 to i32, !dbg !43
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21), !dbg !44
  ret i32 0, !dbg !45
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!13, !14, !15, !16, !17, !18}
!llvm.ident = !{!19}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c", directory: ".", checksumkind: CSK_MD5, checksum: "5ef8987b61bbfa409ed17c1e689d597f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11}
!11 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!12 = !{!0, !7}
!13 = !{i32 7, !"Dwarf Version", i32 5}
!14 = !{i32 2, !"Debug Info Version", i32 3}
!15 = !{i32 8, !"PIC Level", i32 2}
!16 = !{i32 7, !"PIE Level", i32 2}
!17 = !{i32 7, !"uwtable", i32 2}
!18 = !{i32 7, !"frame-pointer", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !26)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!26 = !{}
!27 = !DILocalVariable(name: "argc", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!28 = !DILocation(line: 3, column: 14, scope: !20)
!29 = !DILocalVariable(name: "argv", arg: 2, scope: !20, file: !2, line: 3, type: !24)
!30 = !DILocation(line: 3, column: 27, scope: !20)
!31 = !DILocalVariable(name: "s1", scope: !20, file: !2, line: 4, type: !32)
!32 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!33 = !DILocation(line: 4, column: 9, scope: !20)
!34 = !DILocation(line: 4, column: 15, scope: !20)
!35 = !DILocation(line: 4, column: 20, scope: !20)
!36 = !DILocation(line: 4, column: 14, scope: !20)
!37 = !DILocation(line: 4, column: 27, scope: !20)
!38 = !DILocalVariable(name: "us2", scope: !20, file: !2, line: 6, type: !11)
!39 = !DILocation(line: 6, column: 18, scope: !20)
!40 = !DILocation(line: 6, column: 41, scope: !20)
!41 = !DILocation(line: 8, column: 27, scope: !20)
!42 = !DILocation(line: 8, column: 3, scope: !20)
!43 = !DILocation(line: 9, column: 27, scope: !20)
!44 = !DILocation(line: 9, column: 3, scope: !20)
!45 = !DILocation(line: 10, column: 3, scope: !20)
