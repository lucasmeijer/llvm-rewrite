; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@b = dso_local global i8 7, align 1, !dbg !0
@c = internal global ptr @a, align 8, !dbg !33
@p = dso_local global ptr null, align 8, !dbg !24
@a = dso_local global ptr null, align 8, !dbg !16
@x = dso_local global i32 0, align 4, !dbg !31
@.str = private unnamed_addr constant [10 x i8] c"b = %hhu\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local void @d() #0 !dbg !43 {
  %1 = alloca ptr, align 8
  %2 = load ptr, ptr @c, align 8, !dbg !47
  %3 = load ptr, ptr %2, align 8, !dbg !48
  %4 = load i32, ptr %3, align 4, !dbg !49
  %5 = and i32 %4, 8, !dbg !49
  store i32 %5, ptr %3, align 4, !dbg !49
    #dbg_declare(ptr %1, !50, !DIExpression(), !51)
  store ptr @b, ptr %1, align 8, !dbg !51
  %6 = load ptr, ptr %1, align 8, !dbg !52
  store ptr %6, ptr @p, align 8, !dbg !53
  %7 = load ptr, ptr %1, align 8, !dbg !54
  %8 = load i8, ptr %7, align 1, !dbg !55
  %9 = zext i8 %8 to i32, !dbg !55
  %10 = and i32 %9, 1, !dbg !55
  %11 = trunc i32 %10 to i8, !dbg !55
  store i8 %11, ptr %7, align 1, !dbg !55
  %12 = zext i8 %11 to i32, !dbg !56
  %13 = icmp ne i32 %12, 0, !dbg !56
  br i1 %13, label %14, label %20, !dbg !57

14:                                               ; preds = %0
  %15 = load ptr, ptr @a, align 8, !dbg !58
  %16 = load i32, ptr %15, align 4, !dbg !59
  %17 = icmp ne i32 %16, 0, !dbg !59
  br i1 %17, label %18, label %20, !dbg !60

18:                                               ; preds = %14
  %19 = load ptr, ptr %1, align 8, !dbg !61
  store i8 0, ptr %19, align 1, !dbg !62
  br label %20

20:                                               ; preds = %18, %14, %0
  %21 = phi i1 [ false, %14 ], [ false, %0 ], [ false, %18 ], !dbg !63
  %22 = zext i1 %21 to i32, !dbg !60
  store i32 %22, ptr @x, align 4, !dbg !64
  ret void, !dbg !65
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !66 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !69, !DIExpression(), !70)
    #dbg_declare(ptr %3, !71, !DIExpression(), !75)
    #dbg_declare(ptr %4, !76, !DIExpression(), !77)
    #dbg_declare(ptr %5, !78, !DIExpression(), !79)
    #dbg_declare(ptr %6, !80, !DIExpression(), !81)
  store i32 1149798655, ptr %5, align 4, !dbg !82
  store i8 -125, ptr %3, align 1, !dbg !83
  store i32 -67108864, ptr %2, align 4, !dbg !84
  %7 = load i32, ptr %5, align 4, !dbg !85
  store i32 %7, ptr %6, align 4, !dbg !86
  %8 = load i8, ptr %3, align 1, !dbg !87
  store i8 %8, ptr %4, align 1, !dbg !88
  %9 = load i32, ptr %2, align 4, !dbg !89
  store i32 %9, ptr @x, align 4, !dbg !90
  store ptr %4, ptr @p, align 8, !dbg !91
  store ptr %6, ptr @a, align 8, !dbg !92
  call void @d(), !dbg !93
  %10 = load i8, ptr @b, align 1, !dbg !94
  %11 = zext i8 %10 to i32, !dbg !94
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %11), !dbg !95
  %13 = load i32, ptr @x, align 4, !dbg !96
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %13), !dbg !97
  ret i32 0, !dbg !98
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!36, !37, !38, !39, !40, !41}
!llvm.ident = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !27, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-001.c", directory: ".", checksumkind: CSK_MD5, checksum: "099342ddc08cb7350ae836a80280518f")
!4 = !{!0, !5, !11, !16, !24, !31, !33}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 10)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 37, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 8)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !18, isLocal: false, isDefinition: true)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!19 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !20, line: 26, baseType: !21)
!20 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !22, line: 41, baseType: !23)
!22 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 8, type: !26, isLocal: false, isDefinition: true)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint8_t", file: !28, line: 24, baseType: !29)
!28 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!29 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint8_t", file: !22, line: 38, baseType: !30)
!30 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 9, type: !19, isLocal: false, isDefinition: true)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 7, type: !35, isLocal: true, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{i32 7, !"frame-pointer", i32 2}
!42 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!43 = distinct !DISubprogram(name: "d", scope: !3, file: !3, line: 11, type: !44, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!44 = !DISubroutineType(types: !45)
!45 = !{null}
!46 = !{}
!47 = !DILocation(line: 12, column: 5, scope: !43)
!48 = !DILocation(line: 12, column: 4, scope: !43)
!49 = !DILocation(line: 12, column: 7, scope: !43)
!50 = !DILocalVariable(name: "e", scope: !43, file: !3, line: 13, type: !26)
!51 = !DILocation(line: 13, column: 12, scope: !43)
!52 = !DILocation(line: 14, column: 7, scope: !43)
!53 = !DILocation(line: 14, column: 5, scope: !43)
!54 = !DILocation(line: 15, column: 9, scope: !43)
!55 = !DILocation(line: 15, column: 11, scope: !43)
!56 = !DILocation(line: 15, column: 7, scope: !43)
!57 = !DILocation(line: 15, column: 17, scope: !43)
!58 = !DILocation(line: 15, column: 21, scope: !43)
!59 = !DILocation(line: 15, column: 20, scope: !43)
!60 = !DILocation(line: 15, column: 23, scope: !43)
!61 = !DILocation(line: 15, column: 28, scope: !43)
!62 = !DILocation(line: 15, column: 30, scope: !43)
!63 = !DILocation(line: 0, scope: !43)
!64 = !DILocation(line: 15, column: 5, scope: !43)
!65 = !DILocation(line: 16, column: 1, scope: !43)
!66 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 18, type: !67, scopeLine: 18, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!67 = !DISubroutineType(types: !68)
!68 = !{!23}
!69 = !DILocalVariable(name: "val_3", scope: !66, file: !3, line: 19, type: !19)
!70 = !DILocation(line: 19, column: 11, scope: !66)
!71 = !DILocalVariable(name: "val_2", scope: !66, file: !3, line: 20, type: !72)
!72 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !20, line: 24, baseType: !73)
!73 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !22, line: 37, baseType: !74)
!74 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!75 = !DILocation(line: 20, column: 10, scope: !66)
!76 = !DILocalVariable(name: "temp_2", scope: !66, file: !3, line: 21, type: !27)
!77 = !DILocation(line: 21, column: 11, scope: !66)
!78 = !DILocalVariable(name: "val_1", scope: !66, file: !3, line: 22, type: !19)
!79 = !DILocation(line: 22, column: 11, scope: !66)
!80 = !DILocalVariable(name: "temp_1", scope: !66, file: !3, line: 23, type: !19)
!81 = !DILocation(line: 23, column: 11, scope: !66)
!82 = !DILocation(line: 25, column: 9, scope: !66)
!83 = !DILocation(line: 26, column: 9, scope: !66)
!84 = !DILocation(line: 27, column: 9, scope: !66)
!85 = !DILocation(line: 28, column: 12, scope: !66)
!86 = !DILocation(line: 28, column: 10, scope: !66)
!87 = !DILocation(line: 29, column: 12, scope: !66)
!88 = !DILocation(line: 29, column: 10, scope: !66)
!89 = !DILocation(line: 31, column: 7, scope: !66)
!90 = !DILocation(line: 31, column: 5, scope: !66)
!91 = !DILocation(line: 32, column: 5, scope: !66)
!92 = !DILocation(line: 33, column: 5, scope: !66)
!93 = !DILocation(line: 34, column: 3, scope: !66)
!94 = !DILocation(line: 36, column: 30, scope: !66)
!95 = !DILocation(line: 36, column: 3, scope: !66)
!96 = !DILocation(line: 37, column: 31, scope: !66)
!97 = !DILocation(line: 37, column: 3, scope: !66)
!98 = !DILocation(line: 39, column: 3, scope: !66)
