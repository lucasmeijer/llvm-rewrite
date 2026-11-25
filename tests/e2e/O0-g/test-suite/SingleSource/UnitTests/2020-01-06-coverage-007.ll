; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@b = dso_local constant i32 -1, align 4, !dbg !0
@a = dso_local global i32 0, align 4, !dbg !20
@c = dso_local constant i32 0, align 4, !dbg !27
@d = dso_local global i16 0, align 2, !dbg !30
@.str = private unnamed_addr constant [8 x i8] c"a = %u\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"b = %u\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"c = %u\0A\00", align 1, !dbg !13
@.str.3 = private unnamed_addr constant [9 x i8] c"d = %hi\0A\00", align 1, !dbg !15

; Function Attrs: noinline nounwind uwtable
define dso_local void @e() #0 !dbg !43 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
    #dbg_declare(ptr %1, !47, !DIExpression(), !48)
    #dbg_declare(ptr %2, !49, !DIExpression(), !50)
  %3 = load i32, ptr @a, align 4, !dbg !51
  %4 = udiv i32 -1, %3, !dbg !52
  store i32 %4, ptr %1, align 4, !dbg !53
  %5 = load i32, ptr %1, align 4, !dbg !54
  store i32 %5, ptr %2, align 4, !dbg !55
  %6 = load i32, ptr %2, align 4, !dbg !56
  %7 = load i32, ptr @c, align 4, !dbg !57
  %8 = icmp ult i32 %6, %7, !dbg !58
  %9 = zext i1 %8 to i32, !dbg !58
  %10 = trunc i32 %9 to i16, !dbg !56
  store i16 %10, ptr @d, align 2, !dbg !59
  ret void, !dbg !60
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !61 {
  %1 = alloca i32, align 4
  %2 = alloca i16, align 2
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !65, !DIExpression(), !66)
    #dbg_declare(ptr %3, !67, !DIExpression(), !68)
  store i32 3, ptr %3, align 4, !dbg !69
  store i16 -32767, ptr %2, align 2, !dbg !70
  %4 = load i16, ptr %2, align 2, !dbg !71
  store i16 %4, ptr @d, align 2, !dbg !72
  %5 = load i32, ptr %3, align 4, !dbg !73
  store i32 %5, ptr @a, align 4, !dbg !74
  call void @e(), !dbg !75
  %6 = load i32, ptr @a, align 4, !dbg !76
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6), !dbg !77
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef -1), !dbg !78
  %9 = load i32, ptr @c, align 4, !dbg !79
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %9), !dbg !80
  %11 = load i16, ptr @d, align 2, !dbg !81
  %12 = sext i16 %11 to i32, !dbg !81
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %12), !dbg !82
  ret i32 0, !dbg !83
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!36, !37, !38, !39, !40, !41}
!llvm.ident = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !29, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c", directory: ".", checksumkind: CSK_MD5, checksum: "b0459d3b8e55ff212c827aed6c441fd5")
!4 = !{!0, !5, !11, !13, !15, !20, !27, !30}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 28, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 29, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 30, type: !7, isLocal: true, isDefinition: true)
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(scope: null, file: !3, line: 31, type: !17, isLocal: true, isDefinition: true)
!17 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !18)
!18 = !{!19}
!19 = !DISubrange(count: 9)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !22, isLocal: false, isDefinition: true)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !23, line: 26, baseType: !24)
!23 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !25, line: 42, baseType: !26)
!25 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!26 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 6, type: !29, isLocal: false, isDefinition: true)
!29 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !22)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 7, type: !32, isLocal: false, isDefinition: true)
!32 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !33, line: 25, baseType: !34)
!33 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!34 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !25, line: 39, baseType: !35)
!35 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{i32 7, !"frame-pointer", i32 2}
!42 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!43 = distinct !DISubprogram(name: "e", scope: !3, file: !3, line: 9, type: !44, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!44 = !DISubroutineType(types: !45)
!45 = !{null}
!46 = !{}
!47 = !DILocalVariable(name: "f", scope: !43, file: !3, line: 10, type: !22)
!48 = !DILocation(line: 10, column: 12, scope: !43)
!49 = !DILocalVariable(name: "g", scope: !43, file: !3, line: 11, type: !22)
!50 = !DILocation(line: 11, column: 12, scope: !43)
!51 = !DILocation(line: 12, column: 11, scope: !43)
!52 = !DILocation(line: 12, column: 9, scope: !43)
!53 = !DILocation(line: 12, column: 5, scope: !43)
!54 = !DILocation(line: 13, column: 7, scope: !43)
!55 = !DILocation(line: 13, column: 5, scope: !43)
!56 = !DILocation(line: 14, column: 7, scope: !43)
!57 = !DILocation(line: 14, column: 11, scope: !43)
!58 = !DILocation(line: 14, column: 9, scope: !43)
!59 = !DILocation(line: 14, column: 5, scope: !43)
!60 = !DILocation(line: 15, column: 1, scope: !43)
!61 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 17, type: !62, scopeLine: 17, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!62 = !DISubroutineType(types: !63)
!63 = !{!64}
!64 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!65 = !DILocalVariable(name: "val_2", scope: !61, file: !3, line: 18, type: !32)
!66 = !DILocation(line: 18, column: 11, scope: !61)
!67 = !DILocalVariable(name: "val_1", scope: !61, file: !3, line: 19, type: !22)
!68 = !DILocation(line: 19, column: 12, scope: !61)
!69 = !DILocation(line: 21, column: 9, scope: !61)
!70 = !DILocation(line: 22, column: 9, scope: !61)
!71 = !DILocation(line: 24, column: 7, scope: !61)
!72 = !DILocation(line: 24, column: 5, scope: !61)
!73 = !DILocation(line: 25, column: 7, scope: !61)
!74 = !DILocation(line: 25, column: 5, scope: !61)
!75 = !DILocation(line: 26, column: 3, scope: !61)
!76 = !DILocation(line: 28, column: 31, scope: !61)
!77 = !DILocation(line: 28, column: 3, scope: !61)
!78 = !DILocation(line: 29, column: 3, scope: !61)
!79 = !DILocation(line: 30, column: 31, scope: !61)
!80 = !DILocation(line: 30, column: 3, scope: !61)
!81 = !DILocation(line: 31, column: 31, scope: !61)
!82 = !DILocation(line: 31, column: 3, scope: !61)
!83 = !DILocation(line: 33, column: 3, scope: !61)
