; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"s1   = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"us2  = %u\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(i16 noundef signext %0) #0 !dbg !20 {
  %2 = alloca i16, align 2
  %3 = alloca i16, align 2
  store i16 %0, ptr %2, align 2
    #dbg_declare(ptr %2, !25, !DIExpression(), !26)
    #dbg_declare(ptr %3, !27, !DIExpression(), !28)
  %4 = load i16, ptr %2, align 2, !dbg !29
  store i16 %4, ptr %3, align 2, !dbg !28
  %5 = load i16, ptr %2, align 2, !dbg !30
  %6 = sext i16 %5 to i32, !dbg !30
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6), !dbg !31
  %8 = load i16, ptr %3, align 2, !dbg !32
  %9 = zext i16 %8 to i32, !dbg !32
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %9), !dbg !33
  ret void, !dbg !34
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(i16 noundef signext -769), !dbg !39
  ret i32 0, !dbg !40
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!13, !14, !15, !16, !17, !18}
!llvm.ident = !{!19}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c", directory: ".", checksumkind: CSK_MD5, checksum: "9c97f21153f3d1474dec9935e327cc4e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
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
!20 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !24)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23}
!23 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!24 = !{}
!25 = !DILocalVariable(name: "s1", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!26 = !DILocation(line: 3, column: 17, scope: !20)
!27 = !DILocalVariable(name: "us2", scope: !20, file: !2, line: 4, type: !11)
!28 = !DILocation(line: 4, column: 18, scope: !20)
!29 = !DILocation(line: 4, column: 41, scope: !20)
!30 = !DILocation(line: 6, column: 27, scope: !20)
!31 = !DILocation(line: 6, column: 3, scope: !20)
!32 = !DILocation(line: 7, column: 27, scope: !20)
!33 = !DILocation(line: 7, column: 3, scope: !20)
!34 = !DILocation(line: 8, column: 1, scope: !20)
!35 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 10, type: !36, scopeLine: 10, spFlags: DISPFlagDefinition, unit: !9)
!36 = !DISubroutineType(types: !37)
!37 = !{!38}
!38 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!39 = !DILocation(line: 11, column: 3, scope: !35)
!40 = !DILocation(line: 12, column: 3, scope: !35)
