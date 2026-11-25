; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%u %u %u %u\0A\00", align 1, !dbg !0
@i = dso_local global i32 0, align 4, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(i32 noundef %0, i32 noundef %1) #0 !dbg !19 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !24, !DIExpression(), !25)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !26, !DIExpression(), !27)
  %5 = load i32, ptr %3, align 4, !dbg !28
  %6 = load i32, ptr %4, align 4, !dbg !29
  %7 = load i32, ptr %3, align 4, !dbg !30
  %8 = load i32, ptr %4, align 4, !dbg !31
  %9 = and i32 %8, 15, !dbg !32
  %10 = shl i32 8, %9, !dbg !33
  %11 = udiv i32 %7, %10, !dbg !34
  %12 = load i32, ptr %3, align 4, !dbg !35
  %13 = load i32, ptr %4, align 4, !dbg !36
  %14 = and i32 %13, 15, !dbg !37
  %15 = shl i32 8, %14, !dbg !38
  %16 = urem i32 %12, %15, !dbg !39
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5, i32 noundef %6, i32 noundef %11, i32 noundef %16), !dbg !40
  ret void, !dbg !41
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !42 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !45, !DIExpression(), !47)
  store i32 10, ptr @i, align 4, !dbg !48
  br label %3, !dbg !50

3:                                                ; preds = %12, %0
  %4 = load i32, ptr @i, align 4, !dbg !51
  %5 = icmp slt i32 %4, 139045193, !dbg !53
  br i1 %5, label %6, label %15, !dbg !54

6:                                                ; preds = %3
  %7 = load i32, ptr @i, align 4, !dbg !55
  %8 = load i32, ptr @i, align 4, !dbg !57
  %9 = xor i32 %8, 12345, !dbg !58
  call void @test(i32 noundef %7, i32 noundef %9), !dbg !59
  %10 = load i32, ptr @i, align 4, !dbg !60
  %11 = add nsw i32 %10, 1, !dbg !60
  store i32 %11, ptr @i, align 4, !dbg !60
  br label %12, !dbg !61

12:                                               ; preds = %6
  %13 = load i32, ptr @i, align 4, !dbg !62
  %14 = mul nsw i32 %13, -3, !dbg !62
  store i32 %14, ptr @i, align 4, !dbg !62
  br label %3, !dbg !63, !llvm.loop !64

15:                                               ; preds = %3
  ret i32 0, !dbg !67
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!12, !13, !14, !15, !16, !17}
!llvm.ident = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c", directory: ".", checksumkind: CSK_MD5, checksum: "b883065c228cd091126b0e9ee18ec3e9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "i", scope: !9, file: !2, line: 7, type: !11, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{i32 7, !"frame-pointer", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !20, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !23)
!20 = !DISubroutineType(types: !21)
!21 = !{null, !22, !22}
!22 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!23 = !{}
!24 = !DILocalVariable(name: "X", arg: 1, scope: !19, file: !2, line: 3, type: !22)
!25 = !DILocation(line: 3, column: 20, scope: !19)
!26 = !DILocalVariable(name: "Y", arg: 2, scope: !19, file: !2, line: 3, type: !22)
!27 = !DILocation(line: 3, column: 32, scope: !19)
!28 = !DILocation(line: 4, column: 27, scope: !19)
!29 = !DILocation(line: 4, column: 30, scope: !19)
!30 = !DILocation(line: 4, column: 33, scope: !19)
!31 = !DILocation(line: 4, column: 44, scope: !19)
!32 = !DILocation(line: 4, column: 45, scope: !19)
!33 = !DILocation(line: 4, column: 40, scope: !19)
!34 = !DILocation(line: 4, column: 35, scope: !19)
!35 = !DILocation(line: 4, column: 52, scope: !19)
!36 = !DILocation(line: 4, column: 63, scope: !19)
!37 = !DILocation(line: 4, column: 64, scope: !19)
!38 = !DILocation(line: 4, column: 59, scope: !19)
!39 = !DILocation(line: 4, column: 54, scope: !19)
!40 = !DILocation(line: 4, column: 3, scope: !19)
!41 = !DILocation(line: 5, column: 1, scope: !19)
!42 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !43, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !23)
!43 = !DISubroutineType(types: !44)
!44 = !{!11}
!45 = !DILocalVariable(name: "l", scope: !42, file: !2, line: 9, type: !46)
!46 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!47 = !DILocation(line: 9, column: 13, scope: !42)
!48 = !DILocation(line: 11, column: 8, scope: !49)
!49 = distinct !DILexicalBlock(scope: !42, file: !2, line: 11, column: 3)
!50 = !DILocation(line: 11, column: 7, scope: !49)
!51 = !DILocation(line: 11, column: 13, scope: !52)
!52 = distinct !DILexicalBlock(scope: !49, file: !2, line: 11, column: 3)
!53 = !DILocation(line: 11, column: 14, scope: !52)
!54 = !DILocation(line: 11, column: 3, scope: !49)
!55 = !DILocation(line: 12, column: 10, scope: !56)
!56 = distinct !DILexicalBlock(scope: !52, file: !2, line: 11, column: 33)
!57 = !DILocation(line: 12, column: 13, scope: !56)
!58 = !DILocation(line: 12, column: 14, scope: !56)
!59 = !DILocation(line: 12, column: 5, scope: !56)
!60 = !DILocation(line: 13, column: 6, scope: !56)
!61 = !DILocation(line: 14, column: 3, scope: !56)
!62 = !DILocation(line: 11, column: 27, scope: !52)
!63 = !DILocation(line: 11, column: 3, scope: !52)
!64 = distinct !{!64, !54, !65, !66}
!65 = !DILocation(line: 14, column: 3, scope: !49)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 16, column: 3, scope: !42)
