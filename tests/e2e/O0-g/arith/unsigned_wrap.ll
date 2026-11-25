; @source: tests/e2e/src/arith/unsigned_wrap.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/unsigned_wrap.c'
source_filename = "tests/e2e/src/arith/unsigned_wrap.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%u %llu %u\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"%u\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i8, align 1
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !29)
  store i32 0, ptr %2, align 4, !dbg !29
  %7 = load i32, ptr %2, align 4, !dbg !30
  %8 = sub i32 %7, 1, !dbg !30
  store i32 %8, ptr %2, align 4, !dbg !30
    #dbg_declare(ptr %3, !31, !DIExpression(), !33)
  store i64 -1, ptr %3, align 8, !dbg !33
  %9 = load i64, ptr %3, align 8, !dbg !34
  %10 = add i64 %9, 2, !dbg !34
  store i64 %10, ptr %3, align 8, !dbg !34
    #dbg_declare(ptr %4, !35, !DIExpression(), !37)
  store i8 -6, ptr %4, align 1, !dbg !37
  %11 = load i8, ptr %4, align 1, !dbg !38
  %12 = zext i8 %11 to i32, !dbg !38
  %13 = add nsw i32 %12, 10, !dbg !38
  %14 = trunc i32 %13 to i8, !dbg !38
  store i8 %14, ptr %4, align 1, !dbg !38
  %15 = load i32, ptr %2, align 4, !dbg !39
  %16 = load i64, ptr %3, align 8, !dbg !40
  %17 = load i8, ptr %4, align 1, !dbg !41
  %18 = zext i8 %17 to i32, !dbg !41
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15, i64 noundef %16, i32 noundef %18), !dbg !42
    #dbg_declare(ptr %5, !43, !DIExpression(), !44)
  store i32 -2128831035, ptr %5, align 4, !dbg !44
    #dbg_declare(ptr %6, !45, !DIExpression(), !47)
  store i32 0, ptr %6, align 4, !dbg !47
  br label %20, !dbg !48

20:                                               ; preds = %28, %0
  %21 = load i32, ptr %6, align 4, !dbg !49
  %22 = icmp slt i32 %21, 100, !dbg !51
  br i1 %22, label %23, label %31, !dbg !52

23:                                               ; preds = %20
  %24 = load i32, ptr %5, align 4, !dbg !53
  %25 = load i32, ptr %6, align 4, !dbg !54
  %26 = xor i32 %24, %25, !dbg !55
  %27 = mul i32 %26, 16777619, !dbg !56
  store i32 %27, ptr %5, align 4, !dbg !57
  br label %28, !dbg !58

28:                                               ; preds = %23
  %29 = load i32, ptr %6, align 4, !dbg !59
  %30 = add nsw i32 %29, 1, !dbg !59
  store i32 %30, ptr %6, align 4, !dbg !59
  br label %20, !dbg !60, !llvm.loop !61

31:                                               ; preds = %20
  %32 = load i32, ptr %5, align 4, !dbg !64
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32), !dbg !65
  ret i32 0, !dbg !66
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/unsigned_wrap.c", directory: ".", checksumkind: CSK_MD5, checksum: "db3f9973e16fe8b0f2176a5bf9c89ef0")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 4)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !24, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{}
!28 = !DILocalVariable(name: "x", scope: !23, file: !2, line: 3, type: !14)
!29 = !DILocation(line: 3, column: 12, scope: !23)
!30 = !DILocation(line: 4, column: 5, scope: !23)
!31 = !DILocalVariable(name: "y", scope: !23, file: !2, line: 5, type: !32)
!32 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!33 = !DILocation(line: 5, column: 22, scope: !23)
!34 = !DILocation(line: 6, column: 5, scope: !23)
!35 = !DILocalVariable(name: "c", scope: !23, file: !2, line: 7, type: !36)
!36 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!37 = !DILocation(line: 7, column: 17, scope: !23)
!38 = !DILocation(line: 8, column: 5, scope: !23)
!39 = !DILocation(line: 9, column: 26, scope: !23)
!40 = !DILocation(line: 9, column: 29, scope: !23)
!41 = !DILocation(line: 9, column: 32, scope: !23)
!42 = !DILocation(line: 9, column: 3, scope: !23)
!43 = !DILocalVariable(name: "h", scope: !23, file: !2, line: 10, type: !14)
!44 = !DILocation(line: 10, column: 12, scope: !23)
!45 = !DILocalVariable(name: "i", scope: !46, file: !2, line: 11, type: !26)
!46 = distinct !DILexicalBlock(scope: !23, file: !2, line: 11, column: 3)
!47 = !DILocation(line: 11, column: 12, scope: !46)
!48 = !DILocation(line: 11, column: 8, scope: !46)
!49 = !DILocation(line: 11, column: 19, scope: !50)
!50 = distinct !DILexicalBlock(scope: !46, file: !2, line: 11, column: 3)
!51 = !DILocation(line: 11, column: 21, scope: !50)
!52 = !DILocation(line: 11, column: 3, scope: !46)
!53 = !DILocation(line: 11, column: 38, scope: !50)
!54 = !DILocation(line: 11, column: 52, scope: !50)
!55 = !DILocation(line: 11, column: 40, scope: !50)
!56 = !DILocation(line: 11, column: 55, scope: !50)
!57 = !DILocation(line: 11, column: 35, scope: !50)
!58 = !DILocation(line: 11, column: 33, scope: !50)
!59 = !DILocation(line: 11, column: 29, scope: !50)
!60 = !DILocation(line: 11, column: 3, scope: !50)
!61 = distinct !{!61, !52, !62, !63}
!62 = !DILocation(line: 11, column: 57, scope: !46)
!63 = !{!"llvm.loop.mustprogress"}
!64 = !DILocation(line: 12, column: 18, scope: !23)
!65 = !DILocation(line: 12, column: 3, scope: !23)
!66 = !DILocation(line: 13, column: 3, scope: !23)
