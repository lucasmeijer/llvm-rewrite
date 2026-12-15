; @source: tests/e2e/src/intrinsics/funnel_shifts.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/funnel_shifts.c'
source_filename = "tests/e2e/src/intrinsics/funnel_shifts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [44 x i8] c"%02x %02x %04x %04x %08x %016llx %02x %04x\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !23)
  store i32 0, ptr %2, align 4, !dbg !23
  br label %3, !dbg !24

3:                                                ; preds = %33, %0
  %4 = load i32, ptr %2, align 4, !dbg !25
  %5 = icmp slt i32 %4, 70, !dbg !27
  br i1 %5, label %6, label %36, !dbg !28

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !29
  %8 = trunc i32 %7 to i8, !dbg !29
  %9 = call zeroext i8 @f8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %8), !dbg !30
  %10 = zext i8 %9 to i32, !dbg !30
  %11 = load i32, ptr %2, align 4, !dbg !31
  %12 = trunc i32 %11 to i8, !dbg !31
  %13 = call zeroext i8 @r8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %12), !dbg !32
  %14 = zext i8 %13 to i32, !dbg !32
  %15 = load i32, ptr %2, align 4, !dbg !33
  %16 = trunc i32 %15 to i16, !dbg !33
  %17 = call zeroext i16 @f16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %16), !dbg !34
  %18 = zext i16 %17 to i32, !dbg !34
  %19 = load i32, ptr %2, align 4, !dbg !35
  %20 = trunc i32 %19 to i16, !dbg !35
  %21 = call zeroext i16 @r16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %20), !dbg !36
  %22 = zext i16 %21 to i32, !dbg !36
  %23 = load i32, ptr %2, align 4, !dbg !37
  %24 = call i32 @f32(i32 noundef 305419896, i32 noundef -1698898192, i32 noundef %23), !dbg !38
  %25 = load i32, ptr %2, align 4, !dbg !39
  %26 = sext i32 %25 to i64, !dbg !39
  %27 = call i64 @r64(i64 noundef 81985529216486895, i64 noundef -81985529216486896, i64 noundef %26), !dbg !40
  %28 = call zeroext i8 @f8(i8 noundef zeroext -127, i8 noundef zeroext 126, i8 noundef zeroext 3), !dbg !41
  %29 = zext i8 %28 to i32, !dbg !41
  %30 = call zeroext i16 @r16(i16 noundef zeroext -32767, i16 noundef zeroext 32766, i16 noundef zeroext 5), !dbg !42
  %31 = zext i16 %30 to i32, !dbg !42
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10, i32 noundef %14, i32 noundef %18, i32 noundef %22, i32 noundef %24, i64 noundef %27, i32 noundef %29, i32 noundef %31), !dbg !43
  br label %33, !dbg !43

33:                                               ; preds = %6
  %34 = load i32, ptr %2, align 4, !dbg !44
  %35 = add nsw i32 %34, 3, !dbg !44
  store i32 %35, ptr %2, align 4, !dbg !44
  br label %3, !dbg !45, !llvm.loop !46

36:                                               ; preds = %3
  ret i32 0, !dbg !49
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal zeroext i8 @f8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 !dbg !50 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1
    #dbg_declare(ptr %4, !54, !DIExpression(), !55)
  store i8 %1, ptr %5, align 1
    #dbg_declare(ptr %5, !56, !DIExpression(), !57)
  store i8 %2, ptr %6, align 1
    #dbg_declare(ptr %6, !58, !DIExpression(), !59)
  %7 = load i8, ptr %4, align 1, !dbg !60
  %8 = load i8, ptr %5, align 1, !dbg !61
  %9 = load i8, ptr %6, align 1, !dbg !62
  %10 = call i8 @llvm.fshl.i8(i8 %7, i8 %8, i8 %9), !dbg !63
  ret i8 %10, !dbg !64
}

; Function Attrs: noinline nounwind uwtable
define internal zeroext i8 @r8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 !dbg !65 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1
    #dbg_declare(ptr %4, !66, !DIExpression(), !67)
  store i8 %1, ptr %5, align 1
    #dbg_declare(ptr %5, !68, !DIExpression(), !69)
  store i8 %2, ptr %6, align 1
    #dbg_declare(ptr %6, !70, !DIExpression(), !71)
  %7 = load i8, ptr %4, align 1, !dbg !72
  %8 = load i8, ptr %5, align 1, !dbg !73
  %9 = load i8, ptr %6, align 1, !dbg !74
  %10 = call i8 @llvm.fshr.i8(i8 %7, i8 %8, i8 %9), !dbg !75
  ret i8 %10, !dbg !76
}

; Function Attrs: noinline nounwind uwtable
define internal zeroext i16 @f16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 !dbg !77 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2
    #dbg_declare(ptr %4, !81, !DIExpression(), !82)
  store i16 %1, ptr %5, align 2
    #dbg_declare(ptr %5, !83, !DIExpression(), !84)
  store i16 %2, ptr %6, align 2
    #dbg_declare(ptr %6, !85, !DIExpression(), !86)
  %7 = load i16, ptr %4, align 2, !dbg !87
  %8 = load i16, ptr %5, align 2, !dbg !88
  %9 = load i16, ptr %6, align 2, !dbg !89
  %10 = call i16 @llvm.fshl.i16(i16 %7, i16 %8, i16 %9), !dbg !90
  ret i16 %10, !dbg !91
}

; Function Attrs: noinline nounwind uwtable
define internal zeroext i16 @r16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 !dbg !92 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2
    #dbg_declare(ptr %4, !93, !DIExpression(), !94)
  store i16 %1, ptr %5, align 2
    #dbg_declare(ptr %5, !95, !DIExpression(), !96)
  store i16 %2, ptr %6, align 2
    #dbg_declare(ptr %6, !97, !DIExpression(), !98)
  %7 = load i16, ptr %4, align 2, !dbg !99
  %8 = load i16, ptr %5, align 2, !dbg !100
  %9 = load i16, ptr %6, align 2, !dbg !101
  %10 = call i16 @llvm.fshr.i16(i16 %7, i16 %8, i16 %9), !dbg !102
  ret i16 %10, !dbg !103
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f32(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !104 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !108, !DIExpression(), !109)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !110, !DIExpression(), !111)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !112, !DIExpression(), !113)
  %7 = load i32, ptr %4, align 4, !dbg !114
  %8 = load i32, ptr %5, align 4, !dbg !115
  %9 = load i32, ptr %6, align 4, !dbg !116
  %10 = call i32 @llvm.fshl.i32(i32 %7, i32 %8, i32 %9), !dbg !117
  ret i32 %10, !dbg !118
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @r64(i64 noundef %0, i64 noundef %1, i64 noundef %2) #0 !dbg !119 {
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  store i64 %0, ptr %4, align 8
    #dbg_declare(ptr %4, !123, !DIExpression(), !124)
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %5, !125, !DIExpression(), !126)
  store i64 %2, ptr %6, align 8
    #dbg_declare(ptr %6, !127, !DIExpression(), !128)
  %7 = load i64, ptr %4, align 8, !dbg !129
  %8 = load i64, ptr %5, align 8, !dbg !130
  %9 = load i64, ptr %6, align 8, !dbg !131
  %10 = call i64 @llvm.fshr.i64(i64 %7, i64 %8, i64 %9), !dbg !132
  ret i64 %10, !dbg !133
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshl.i8(i8, i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshr.i8(i8, i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshl.i16(i16, i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshr.i16(i16, i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/funnel_shifts.c", directory: ".", checksumkind: CSK_MD5, checksum: "a5336881f93645d813866da3942323ad")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 352, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 44)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !17, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "i", scope: !22, file: !2, line: 10, type: !19)
!22 = distinct !DILexicalBlock(scope: !16, file: !2, line: 10, column: 3)
!23 = !DILocation(line: 10, column: 12, scope: !22)
!24 = !DILocation(line: 10, column: 8, scope: !22)
!25 = !DILocation(line: 10, column: 19, scope: !26)
!26 = distinct !DILexicalBlock(scope: !22, file: !2, line: 10, column: 3)
!27 = !DILocation(line: 10, column: 21, scope: !26)
!28 = !DILocation(line: 10, column: 3, scope: !22)
!29 = !DILocation(line: 11, column: 75, scope: !26)
!30 = !DILocation(line: 11, column: 60, scope: !26)
!31 = !DILocation(line: 11, column: 94, scope: !26)
!32 = !DILocation(line: 11, column: 79, scope: !26)
!33 = !DILocation(line: 11, column: 118, scope: !26)
!34 = !DILocation(line: 11, column: 98, scope: !26)
!35 = !DILocation(line: 11, column: 142, scope: !26)
!36 = !DILocation(line: 11, column: 122, scope: !26)
!37 = !DILocation(line: 12, column: 40, scope: !26)
!38 = !DILocation(line: 12, column: 12, scope: !26)
!39 = !DILocation(line: 12, column: 94, scope: !26)
!40 = !DILocation(line: 12, column: 44, scope: !26)
!41 = !DILocation(line: 12, column: 98, scope: !26)
!42 = !DILocation(line: 12, column: 117, scope: !26)
!43 = !DILocation(line: 11, column: 5, scope: !26)
!44 = !DILocation(line: 10, column: 29, scope: !26)
!45 = !DILocation(line: 10, column: 3, scope: !26)
!46 = distinct !{!46, !28, !47, !48}
!47 = !DILocation(line: 12, column: 139, scope: !22)
!48 = !{!"llvm.loop.mustprogress"}
!49 = !DILocation(line: 13, column: 3, scope: !16)
!50 = distinct !DISubprogram(name: "f8", scope: !2, file: !2, line: 3, type: !51, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!51 = !DISubroutineType(types: !52)
!52 = !{!53, !53, !53, !53}
!53 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!54 = !DILocalVariable(name: "a", arg: 1, scope: !50, file: !2, line: 3, type: !53)
!55 = !DILocation(line: 3, column: 39, scope: !50)
!56 = !DILocalVariable(name: "b", arg: 2, scope: !50, file: !2, line: 3, type: !53)
!57 = !DILocation(line: 3, column: 56, scope: !50)
!58 = !DILocalVariable(name: "c", arg: 3, scope: !50, file: !2, line: 3, type: !53)
!59 = !DILocation(line: 3, column: 73, scope: !50)
!60 = !DILocation(line: 3, column: 112, scope: !50)
!61 = !DILocation(line: 3, column: 115, scope: !50)
!62 = !DILocation(line: 3, column: 118, scope: !50)
!63 = !DILocation(line: 3, column: 85, scope: !50)
!64 = !DILocation(line: 3, column: 78, scope: !50)
!65 = distinct !DISubprogram(name: "r8", scope: !2, file: !2, line: 4, type: !51, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!66 = !DILocalVariable(name: "a", arg: 1, scope: !65, file: !2, line: 4, type: !53)
!67 = !DILocation(line: 4, column: 39, scope: !65)
!68 = !DILocalVariable(name: "b", arg: 2, scope: !65, file: !2, line: 4, type: !53)
!69 = !DILocation(line: 4, column: 56, scope: !65)
!70 = !DILocalVariable(name: "c", arg: 3, scope: !65, file: !2, line: 4, type: !53)
!71 = !DILocation(line: 4, column: 73, scope: !65)
!72 = !DILocation(line: 4, column: 112, scope: !65)
!73 = !DILocation(line: 4, column: 115, scope: !65)
!74 = !DILocation(line: 4, column: 118, scope: !65)
!75 = !DILocation(line: 4, column: 85, scope: !65)
!76 = !DILocation(line: 4, column: 78, scope: !65)
!77 = distinct !DISubprogram(name: "f16", scope: !2, file: !2, line: 5, type: !78, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!78 = !DISubroutineType(types: !79)
!79 = !{!80, !80, !80, !80}
!80 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!81 = !DILocalVariable(name: "a", arg: 1, scope: !77, file: !2, line: 5, type: !80)
!82 = !DILocation(line: 5, column: 42, scope: !77)
!83 = !DILocalVariable(name: "b", arg: 2, scope: !77, file: !2, line: 5, type: !80)
!84 = !DILocation(line: 5, column: 60, scope: !77)
!85 = !DILocalVariable(name: "c", arg: 3, scope: !77, file: !2, line: 5, type: !80)
!86 = !DILocation(line: 5, column: 78, scope: !77)
!87 = !DILocation(line: 5, column: 117, scope: !77)
!88 = !DILocation(line: 5, column: 120, scope: !77)
!89 = !DILocation(line: 5, column: 123, scope: !77)
!90 = !DILocation(line: 5, column: 90, scope: !77)
!91 = !DILocation(line: 5, column: 83, scope: !77)
!92 = distinct !DISubprogram(name: "r16", scope: !2, file: !2, line: 6, type: !78, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!93 = !DILocalVariable(name: "a", arg: 1, scope: !92, file: !2, line: 6, type: !80)
!94 = !DILocation(line: 6, column: 42, scope: !92)
!95 = !DILocalVariable(name: "b", arg: 2, scope: !92, file: !2, line: 6, type: !80)
!96 = !DILocation(line: 6, column: 60, scope: !92)
!97 = !DILocalVariable(name: "c", arg: 3, scope: !92, file: !2, line: 6, type: !80)
!98 = !DILocation(line: 6, column: 78, scope: !92)
!99 = !DILocation(line: 6, column: 117, scope: !92)
!100 = !DILocation(line: 6, column: 120, scope: !92)
!101 = !DILocation(line: 6, column: 123, scope: !92)
!102 = !DILocation(line: 6, column: 90, scope: !92)
!103 = !DILocation(line: 6, column: 83, scope: !92)
!104 = distinct !DISubprogram(name: "f32", scope: !2, file: !2, line: 7, type: !105, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!105 = !DISubroutineType(types: !106)
!106 = !{!107, !107, !107, !107}
!107 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!108 = !DILocalVariable(name: "a", arg: 1, scope: !104, file: !2, line: 7, type: !107)
!109 = !DILocation(line: 7, column: 30, scope: !104)
!110 = !DILocalVariable(name: "b", arg: 2, scope: !104, file: !2, line: 7, type: !107)
!111 = !DILocation(line: 7, column: 42, scope: !104)
!112 = !DILocalVariable(name: "c", arg: 3, scope: !104, file: !2, line: 7, type: !107)
!113 = !DILocation(line: 7, column: 54, scope: !104)
!114 = !DILocation(line: 7, column: 93, scope: !104)
!115 = !DILocation(line: 7, column: 96, scope: !104)
!116 = !DILocation(line: 7, column: 99, scope: !104)
!117 = !DILocation(line: 7, column: 66, scope: !104)
!118 = !DILocation(line: 7, column: 59, scope: !104)
!119 = distinct !DISubprogram(name: "r64", scope: !2, file: !2, line: 8, type: !120, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!120 = !DISubroutineType(types: !121)
!121 = !{!122, !122, !122, !122}
!122 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!123 = !DILocalVariable(name: "a", arg: 1, scope: !119, file: !2, line: 8, type: !122)
!124 = !DILocation(line: 8, column: 50, scope: !119)
!125 = !DILocalVariable(name: "b", arg: 2, scope: !119, file: !2, line: 8, type: !122)
!126 = !DILocation(line: 8, column: 72, scope: !119)
!127 = !DILocalVariable(name: "c", arg: 3, scope: !119, file: !2, line: 8, type: !122)
!128 = !DILocation(line: 8, column: 94, scope: !119)
!129 = !DILocation(line: 8, column: 133, scope: !119)
!130 = !DILocation(line: 8, column: 136, scope: !119)
!131 = !DILocation(line: 8, column: 139, scope: !119)
!132 = !DILocation(line: 8, column: 106, scope: !119)
!133 = !DILocation(line: 8, column: 99, scope: !119)
