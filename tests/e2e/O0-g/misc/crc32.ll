; @source: tests/e2e/src/misc/crc32.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/crc32.c'
source_filename = "tests/e2e/src/misc/crc32.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [44 x i8] c"The quick brown fox jumps over the lazy dog\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [6 x i8] c"%08x\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca [256 x i8], align 16
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !30, !DIExpression(), !33)
  store ptr @.str, ptr %2, align 8, !dbg !33
  %5 = load ptr, ptr %2, align 8, !dbg !34
  %6 = load ptr, ptr %2, align 8, !dbg !35
  %7 = call i64 @strlen(ptr noundef %6) #3, !dbg !36
  %8 = call i32 @crc32(ptr noundef %5, i64 noundef %7), !dbg !37
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %8), !dbg !38
    #dbg_declare(ptr %3, !39, !DIExpression(), !43)
    #dbg_declare(ptr %4, !44, !DIExpression(), !46)
  store i32 0, ptr %4, align 4, !dbg !46
  br label %10, !dbg !47

10:                                               ; preds = %21, %0
  %11 = load i32, ptr %4, align 4, !dbg !48
  %12 = icmp slt i32 %11, 256, !dbg !50
  br i1 %12, label %13, label %24, !dbg !51

13:                                               ; preds = %10
  %14 = load i32, ptr %4, align 4, !dbg !52
  %15 = mul nsw i32 %14, 37, !dbg !53
  %16 = add nsw i32 %15, 11, !dbg !54
  %17 = trunc i32 %16 to i8, !dbg !55
  %18 = load i32, ptr %4, align 4, !dbg !56
  %19 = sext i32 %18 to i64, !dbg !57
  %20 = getelementptr inbounds [256 x i8], ptr %3, i64 0, i64 %19, !dbg !57
  store i8 %17, ptr %20, align 1, !dbg !58
  br label %21, !dbg !57

21:                                               ; preds = %13
  %22 = load i32, ptr %4, align 4, !dbg !59
  %23 = add nsw i32 %22, 1, !dbg !59
  store i32 %23, ptr %4, align 4, !dbg !59
  br label %10, !dbg !60, !llvm.loop !61

24:                                               ; preds = %10
  %25 = getelementptr inbounds [256 x i8], ptr %3, i64 0, i64 0, !dbg !64
  %26 = call i32 @crc32(ptr noundef %25, i64 noundef 256), !dbg !65
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %26), !dbg !66
  ret i32 0, !dbg !67
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @crc32(ptr noundef %0, i64 noundef %1) #0 !dbg !68 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !75, !DIExpression(), !76)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !77, !DIExpression(), !78)
    #dbg_declare(ptr %5, !79, !DIExpression(), !80)
  store i32 -1, ptr %5, align 4, !dbg !80
    #dbg_declare(ptr %6, !81, !DIExpression(), !83)
  store i64 0, ptr %6, align 8, !dbg !83
  br label %8, !dbg !84

8:                                                ; preds = %35, %2
  %9 = load i64, ptr %6, align 8, !dbg !85
  %10 = load i64, ptr %4, align 8, !dbg !87
  %11 = icmp ult i64 %9, %10, !dbg !88
  br i1 %11, label %12, label %38, !dbg !89

12:                                               ; preds = %8
  %13 = load ptr, ptr %3, align 8, !dbg !90
  %14 = load i64, ptr %6, align 8, !dbg !92
  %15 = getelementptr inbounds nuw i8, ptr %13, i64 %14, !dbg !90
  %16 = load i8, ptr %15, align 1, !dbg !90
  %17 = zext i8 %16 to i32, !dbg !90
  %18 = load i32, ptr %5, align 4, !dbg !93
  %19 = xor i32 %18, %17, !dbg !93
  store i32 %19, ptr %5, align 4, !dbg !93
    #dbg_declare(ptr %7, !94, !DIExpression(), !96)
  store i32 0, ptr %7, align 4, !dbg !96
  br label %20, !dbg !97

20:                                               ; preds = %31, %12
  %21 = load i32, ptr %7, align 4, !dbg !98
  %22 = icmp slt i32 %21, 8, !dbg !100
  br i1 %22, label %23, label %34, !dbg !101

23:                                               ; preds = %20
  %24 = load i32, ptr %5, align 4, !dbg !102
  %25 = lshr i32 %24, 1, !dbg !103
  %26 = load i32, ptr %5, align 4, !dbg !104
  %27 = and i32 %26, 1, !dbg !105
  %28 = sub i32 0, %27, !dbg !106
  %29 = and i32 -306674912, %28, !dbg !107
  %30 = xor i32 %25, %29, !dbg !108
  store i32 %30, ptr %5, align 4, !dbg !109
  br label %31, !dbg !110

31:                                               ; preds = %23
  %32 = load i32, ptr %7, align 4, !dbg !111
  %33 = add nsw i32 %32, 1, !dbg !111
  store i32 %33, ptr %7, align 4, !dbg !111
  br label %20, !dbg !112, !llvm.loop !113

34:                                               ; preds = %20
  br label %35, !dbg !115

35:                                               ; preds = %34
  %36 = load i64, ptr %6, align 8, !dbg !116
  %37 = add i64 %36, 1, !dbg !116
  store i64 %37, ptr %6, align 8, !dbg !116
  br label %8, !dbg !117, !llvm.loop !118

38:                                               ; preds = %8
  %39 = load i32, ptr %5, align 4, !dbg !120
  %40 = xor i32 %39, -1, !dbg !121
  ret i32 %40, !dbg !122
}

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!18, !19, !20, !21, !22, !23}
!llvm.ident = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/crc32.c", directory: ".", checksumkind: CSK_MD5, checksum: "139296ab448fe3704d2ec00dae5ded1e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 352, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 44)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 6)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !17, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14, !16}
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !15, size: 64)
!15 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !16)
!16 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!17 = !{!0, !7}
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{i32 7, !"frame-pointer", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !26, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !29)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{}
!30 = !DILocalVariable(name: "s", scope: !25, file: !2, line: 12, type: !31)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!33 = !DILocation(line: 12, column: 15, scope: !25)
!34 = !DILocation(line: 13, column: 49, scope: !25)
!35 = !DILocation(line: 13, column: 59, scope: !25)
!36 = !DILocation(line: 13, column: 52, scope: !25)
!37 = !DILocation(line: 13, column: 20, scope: !25)
!38 = !DILocation(line: 13, column: 3, scope: !25)
!39 = !DILocalVariable(name: "buf", scope: !25, file: !2, line: 14, type: !40)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 2048, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 256)
!43 = !DILocation(line: 14, column: 17, scope: !25)
!44 = !DILocalVariable(name: "i", scope: !45, file: !2, line: 15, type: !28)
!45 = distinct !DILexicalBlock(scope: !25, file: !2, line: 15, column: 3)
!46 = !DILocation(line: 15, column: 12, scope: !45)
!47 = !DILocation(line: 15, column: 8, scope: !45)
!48 = !DILocation(line: 15, column: 19, scope: !49)
!49 = distinct !DILexicalBlock(scope: !45, file: !2, line: 15, column: 3)
!50 = !DILocation(line: 15, column: 21, scope: !49)
!51 = !DILocation(line: 15, column: 3, scope: !45)
!52 = !DILocation(line: 15, column: 58, scope: !49)
!53 = !DILocation(line: 15, column: 60, scope: !49)
!54 = !DILocation(line: 15, column: 65, scope: !49)
!55 = !DILocation(line: 15, column: 42, scope: !49)
!56 = !DILocation(line: 15, column: 37, scope: !49)
!57 = !DILocation(line: 15, column: 33, scope: !49)
!58 = !DILocation(line: 15, column: 40, scope: !49)
!59 = !DILocation(line: 15, column: 29, scope: !49)
!60 = !DILocation(line: 15, column: 3, scope: !49)
!61 = distinct !{!61, !51, !62, !63}
!62 = !DILocation(line: 15, column: 69, scope: !45)
!63 = !{!"llvm.loop.mustprogress"}
!64 = !DILocation(line: 16, column: 26, scope: !25)
!65 = !DILocation(line: 16, column: 20, scope: !25)
!66 = !DILocation(line: 16, column: 3, scope: !25)
!67 = !DILocation(line: 17, column: 3, scope: !25)
!68 = distinct !DISubprogram(name: "crc32", scope: !2, file: !2, line: 3, type: !69, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !29)
!69 = !DISubroutineType(types: !70)
!70 = !{!71, !14, !72}
!71 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!72 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !73, line: 18, baseType: !74)
!73 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!74 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!75 = !DILocalVariable(name: "p", arg: 1, scope: !68, file: !2, line: 3, type: !14)
!76 = !DILocation(line: 3, column: 44, scope: !68)
!77 = !DILocalVariable(name: "n", arg: 2, scope: !68, file: !2, line: 3, type: !72)
!78 = !DILocation(line: 3, column: 54, scope: !68)
!79 = !DILocalVariable(name: "c", scope: !68, file: !2, line: 4, type: !71)
!80 = !DILocation(line: 4, column: 12, scope: !68)
!81 = !DILocalVariable(name: "i", scope: !82, file: !2, line: 5, type: !72)
!82 = distinct !DILexicalBlock(scope: !68, file: !2, line: 5, column: 3)
!83 = !DILocation(line: 5, column: 15, scope: !82)
!84 = !DILocation(line: 5, column: 8, scope: !82)
!85 = !DILocation(line: 5, column: 22, scope: !86)
!86 = distinct !DILexicalBlock(scope: !82, file: !2, line: 5, column: 3)
!87 = !DILocation(line: 5, column: 26, scope: !86)
!88 = !DILocation(line: 5, column: 24, scope: !86)
!89 = !DILocation(line: 5, column: 3, scope: !82)
!90 = !DILocation(line: 6, column: 10, scope: !91)
!91 = distinct !DILexicalBlock(scope: !86, file: !2, line: 5, column: 34)
!92 = !DILocation(line: 6, column: 12, scope: !91)
!93 = !DILocation(line: 6, column: 7, scope: !91)
!94 = !DILocalVariable(name: "k", scope: !95, file: !2, line: 7, type: !28)
!95 = distinct !DILexicalBlock(scope: !91, file: !2, line: 7, column: 5)
!96 = !DILocation(line: 7, column: 14, scope: !95)
!97 = !DILocation(line: 7, column: 10, scope: !95)
!98 = !DILocation(line: 7, column: 21, scope: !99)
!99 = distinct !DILexicalBlock(scope: !95, file: !2, line: 7, column: 5)
!100 = !DILocation(line: 7, column: 23, scope: !99)
!101 = !DILocation(line: 7, column: 5, scope: !95)
!102 = !DILocation(line: 7, column: 38, scope: !99)
!103 = !DILocation(line: 7, column: 40, scope: !99)
!104 = !DILocation(line: 7, column: 70, scope: !99)
!105 = !DILocation(line: 7, column: 72, scope: !99)
!106 = !DILocation(line: 7, column: 67, scope: !99)
!107 = !DILocation(line: 7, column: 61, scope: !99)
!108 = !DILocation(line: 7, column: 46, scope: !99)
!109 = !DILocation(line: 7, column: 35, scope: !99)
!110 = !DILocation(line: 7, column: 33, scope: !99)
!111 = !DILocation(line: 7, column: 29, scope: !99)
!112 = !DILocation(line: 7, column: 5, scope: !99)
!113 = distinct !{!113, !101, !114, !63}
!114 = !DILocation(line: 7, column: 77, scope: !95)
!115 = !DILocation(line: 8, column: 3, scope: !91)
!116 = !DILocation(line: 5, column: 30, scope: !86)
!117 = !DILocation(line: 5, column: 3, scope: !86)
!118 = distinct !{!118, !89, !119, !63}
!119 = !DILocation(line: 8, column: 3, scope: !82)
!120 = !DILocation(line: 9, column: 11, scope: !68)
!121 = !DILocation(line: 9, column: 10, scope: !68)
!122 = !DILocation(line: 9, column: 3, scope: !68)
