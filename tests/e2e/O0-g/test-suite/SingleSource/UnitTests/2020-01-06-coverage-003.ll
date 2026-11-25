; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-003.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-003.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-003.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@a = dso_local global i8 0, align 1, !dbg !0
@x = dso_local global i32 0, align 4, !dbg !22
@.str = private unnamed_addr constant [10 x i8] c"a = %hhi\0A\00", align 1, !dbg !11
@.str.1 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local void @b() #0 !dbg !38 {
  %1 = load i8, ptr @a, align 1, !dbg !41
  %2 = sext i8 %1 to i64, !dbg !41
  %3 = icmp ugt i64 4073709551607, %2, !dbg !42
  br i1 %3, label %8, label %4, !dbg !43

4:                                                ; preds = %0
  %5 = load i8, ptr @a, align 1, !dbg !44
  %6 = sext i8 %5 to i32, !dbg !44
  %7 = icmp ne i32 %6, 0, !dbg !45
  br label %8, !dbg !43

8:                                                ; preds = %4, %0
  %9 = phi i1 [ true, %0 ], [ %7, %4 ]
  %10 = zext i1 %9 to i32, !dbg !43
  store i32 %10, ptr @x, align 4, !dbg !46
  ret void, !dbg !47
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !48 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i8, align 1
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !52, !DIExpression(), !53)
    #dbg_declare(ptr %3, !54, !DIExpression(), !55)
  store i8 -7, ptr %3, align 1, !dbg !56
  store i32 1695154176, ptr %2, align 4, !dbg !57
  %4 = load i32, ptr %2, align 4, !dbg !58
  store i32 %4, ptr @x, align 4, !dbg !59
  %5 = load i8, ptr %3, align 1, !dbg !60
  store i8 %5, ptr @a, align 1, !dbg !61
  call void @b(), !dbg !62
  %6 = load i8, ptr @a, align 1, !dbg !63
  %7 = sext i8 %6 to i32, !dbg !63
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !64
  %9 = load i32, ptr @x, align 4, !dbg !65
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %9), !dbg !66
  ret i32 0, !dbg !67
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!31, !32, !33, !34, !35, !36}
!llvm.ident = !{!37}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !28, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !10, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-003.c", directory: ".", checksumkind: CSK_MD5, checksum: "93ef3107ef0998ea7a74d588840494f0")
!4 = !{!5}
!5 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !6, line: 27, baseType: !7)
!6 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !8, line: 45, baseType: !9)
!8 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!9 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!10 = !{!11, !17, !0, !22}
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 21, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 80, elements: !15)
!14 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!15 = !{!16}
!16 = !DISubrange(count: 10)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 64, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 8)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 6, type: !24, isLocal: false, isDefinition: true)
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !25, line: 26, baseType: !26)
!25 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!26 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !8, line: 41, baseType: !27)
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !25, line: 24, baseType: !29)
!29 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !8, line: 37, baseType: !30)
!30 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!31 = !{i32 7, !"Dwarf Version", i32 5}
!32 = !{i32 2, !"Debug Info Version", i32 3}
!33 = !{i32 8, !"PIC Level", i32 2}
!34 = !{i32 7, !"PIE Level", i32 2}
!35 = !{i32 7, !"uwtable", i32 2}
!36 = !{i32 7, !"frame-pointer", i32 2}
!37 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!38 = distinct !DISubprogram(name: "b", scope: !3, file: !3, line: 8, type: !39, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !2)
!39 = !DISubroutineType(types: !40)
!40 = !{null}
!41 = !DILocation(line: 8, column: 42, scope: !38)
!42 = !DILocation(line: 8, column: 40, scope: !38)
!43 = !DILocation(line: 8, column: 44, scope: !38)
!44 = !DILocation(line: 8, column: 47, scope: !38)
!45 = !DILocation(line: 8, column: 49, scope: !38)
!46 = !DILocation(line: 8, column: 14, scope: !38)
!47 = !DILocation(line: 8, column: 55, scope: !38)
!48 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 10, type: !49, scopeLine: 10, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !51)
!49 = !DISubroutineType(types: !50)
!50 = !{!27}
!51 = !{}
!52 = !DILocalVariable(name: "val_2", scope: !48, file: !3, line: 11, type: !24)
!53 = !DILocation(line: 11, column: 11, scope: !48)
!54 = !DILocalVariable(name: "val_1", scope: !48, file: !3, line: 12, type: !28)
!55 = !DILocation(line: 12, column: 10, scope: !48)
!56 = !DILocation(line: 14, column: 9, scope: !48)
!57 = !DILocation(line: 15, column: 9, scope: !48)
!58 = !DILocation(line: 17, column: 7, scope: !48)
!59 = !DILocation(line: 17, column: 5, scope: !48)
!60 = !DILocation(line: 18, column: 7, scope: !48)
!61 = !DILocation(line: 18, column: 5, scope: !48)
!62 = !DILocation(line: 19, column: 3, scope: !48)
!63 = !DILocation(line: 21, column: 30, scope: !48)
!64 = !DILocation(line: 21, column: 3, scope: !48)
!65 = !DILocation(line: 22, column: 31, scope: !48)
!66 = !DILocation(line: 22, column: 3, scope: !48)
!67 = !DILocation(line: 24, column: 3, scope: !48)
