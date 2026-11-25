; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { i64 }

@.str = private unnamed_addr constant [11 x i8] c"u.l == 128\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [8 x i8] c"u.l < 0\00", align 1, !dbg !7
@stderr = external global ptr, align 8
@.str.2 = private unnamed_addr constant [35 x i8] c"assertion failed in line %u: '%s'\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test(i32 noundef %0) #0 !dbg !26 {
  %2 = alloca i32, align 4
  %3 = alloca %union.anon, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !38, !DIExpression(), !39)
    #dbg_declare(ptr %3, !40, !DIExpression(), !41)
  store i64 0, ptr %3, align 8, !dbg !42
  %4 = getelementptr inbounds [8 x i8], ptr %3, i64 0, i64 0, !dbg !43
  store i8 -128, ptr %4, align 8, !dbg !44
  %5 = load i64, ptr %3, align 8, !dbg !45
  %6 = icmp eq i64 %5, 128, !dbg !46
  br i1 %6, label %7, label %8, !dbg !47

7:                                                ; preds = %1
  br label %10, !dbg !47

8:                                                ; preds = %1
  %9 = call i32 @assert_fail(ptr noundef @.str, i32 noundef 22), !dbg !47
  br label %10, !dbg !47

10:                                               ; preds = %8, %7
  %11 = phi i32 [ 1, %7 ], [ %9, %8 ], !dbg !47
  %12 = load i32, ptr %2, align 4, !dbg !48
  %13 = and i32 %12, %11, !dbg !48
  store i32 %13, ptr %2, align 4, !dbg !48
  store i64 0, ptr %3, align 8, !dbg !49
  %14 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 0, i64 7, !dbg !50
  store i8 -128, ptr %14, align 1, !dbg !51
  %15 = load i64, ptr %3, align 8, !dbg !52
  %16 = icmp slt i64 %15, 0, !dbg !53
  br i1 %16, label %17, label %18, !dbg !54

17:                                               ; preds = %10
  br label %20, !dbg !54

18:                                               ; preds = %10
  %19 = call i32 @assert_fail(ptr noundef @.str.1, i32 noundef 24), !dbg !54
  br label %20, !dbg !54

20:                                               ; preds = %18, %17
  %21 = phi i32 [ 1, %17 ], [ %19, %18 ], !dbg !54
  %22 = load i32, ptr %2, align 4, !dbg !55
  %23 = and i32 %22, %21, !dbg !55
  store i32 %23, ptr %2, align 4, !dbg !55
  %24 = load i32, ptr %2, align 4, !dbg !56
  ret i32 %24, !dbg !57
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @assert_fail(ptr noundef %0, i32 noundef %1) #0 !dbg !58 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !65, !DIExpression(), !66)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !67, !DIExpression(), !68)
  %5 = load ptr, ptr @stderr, align 8, !dbg !69
  %6 = load i32, ptr %4, align 4, !dbg !70
  %7 = load ptr, ptr %3, align 8, !dbg !71
  %8 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef @.str.2, i32 noundef %6, ptr noundef %7) #2, !dbg !72
  ret i32 0, !dbg !73
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !74 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @test(i32 noundef 1), !dbg !77
  %3 = icmp ne i32 %2, 1, !dbg !78
  %4 = zext i1 %3 to i32, !dbg !78
  ret i32 %4, !dbg !79
}

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c", directory: ".", checksumkind: CSK_MD5, checksum: "f4ec53bff0b2913d6b8e5095fddd5b87")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 8)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 35)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 10, type: !27, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{!29, !29}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{!31}
!31 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !26, file: !2, line: 20, size: 64, elements: !32)
!32 = !{!33, !35}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "l", scope: !31, file: !2, line: 20, baseType: !34, size: 64)
!34 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !31, file: !2, line: 20, baseType: !36, size: 64)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !37, size: 64, elements: !10)
!37 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!38 = !DILocalVariable(name: "r", arg: 1, scope: !26, file: !2, line: 10, type: !29)
!39 = !DILocation(line: 10, column: 14, scope: !26)
!40 = !DILocalVariable(name: "u", scope: !26, file: !2, line: 20, type: !31)
!41 = !DILocation(line: 20, column: 54, scope: !26)
!42 = !DILocation(line: 21, column: 9, scope: !26)
!43 = !DILocation(line: 21, column: 14, scope: !26)
!44 = !DILocation(line: 21, column: 21, scope: !26)
!45 = !DILocation(line: 22, column: 19, scope: !26)
!46 = !DILocation(line: 22, column: 21, scope: !26)
!47 = !DILocation(line: 22, column: 10, scope: !26)
!48 = !DILocation(line: 22, column: 7, scope: !26)
!49 = !DILocation(line: 23, column: 9, scope: !26)
!50 = !DILocation(line: 23, column: 14, scope: !26)
!51 = !DILocation(line: 23, column: 34, scope: !26)
!52 = !DILocation(line: 24, column: 19, scope: !26)
!53 = !DILocation(line: 24, column: 21, scope: !26)
!54 = !DILocation(line: 24, column: 10, scope: !26)
!55 = !DILocation(line: 24, column: 7, scope: !26)
!56 = !DILocation(line: 25, column: 12, scope: !26)
!57 = !DILocation(line: 25, column: 5, scope: !26)
!58 = distinct !DISubprogram(name: "assert_fail", scope: !2, file: !2, line: 3, type: !59, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !17, retainedNodes: !64)
!59 = !DISubroutineType(types: !60)
!60 = !{!29, !61, !63}
!61 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!62 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!63 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!64 = !{}
!65 = !DILocalVariable(name: "s", arg: 1, scope: !58, file: !2, line: 3, type: !61)
!66 = !DILocation(line: 3, column: 36, scope: !58)
!67 = !DILocalVariable(name: "l", arg: 2, scope: !58, file: !2, line: 3, type: !63)
!68 = !DILocation(line: 3, column: 48, scope: !58)
!69 = !DILocation(line: 5, column: 13, scope: !58)
!70 = !DILocation(line: 5, column: 60, scope: !58)
!71 = !DILocation(line: 5, column: 63, scope: !58)
!72 = !DILocation(line: 5, column: 5, scope: !58)
!73 = !DILocation(line: 6, column: 5, scope: !58)
!74 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 28, type: !75, scopeLine: 28, spFlags: DISPFlagDefinition, unit: !17)
!75 = !DISubroutineType(types: !76)
!76 = !{!29}
!77 = !DILocation(line: 29, column: 12, scope: !74)
!78 = !DILocation(line: 29, column: 20, scope: !74)
!79 = !DILocation(line: 29, column: 5, scope: !74)
