; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [11 x i8] c"string %s\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [2 x i8] c"s\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"abc\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local void @testVaCopyArg(ptr noundef %0, ...) #0 !dbg !26 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  %5 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !31, !DIExpression(), !32)
    #dbg_declare(ptr %3, !33, !DIExpression(), !48)
    #dbg_declare(ptr %4, !49, !DIExpression(), !50)
    #dbg_declare(ptr %5, !51, !DIExpression(), !52)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !53
  call void @llvm.va_start.p0(ptr %6), !dbg !53
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !54
  %8 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !54
  call void @llvm.va_copy.p0(ptr %7, ptr %8), !dbg !54
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !55
  %10 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 0, !dbg !55
  %11 = load i32, ptr %10, align 16, !dbg !55
  %12 = icmp ule i32 %11, 40, !dbg !55
  br i1 %12, label %13, label %18, !dbg !55

13:                                               ; preds = %1
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 3, !dbg !55
  %15 = load ptr, ptr %14, align 16, !dbg !55
  %16 = getelementptr i8, ptr %15, i32 %11, !dbg !55
  %17 = add i32 %11, 8, !dbg !55
  store i32 %17, ptr %10, align 16, !dbg !55
  br label %22, !dbg !55

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 2, !dbg !55
  %20 = load ptr, ptr %19, align 8, !dbg !55
  %21 = getelementptr i8, ptr %20, i32 8, !dbg !55
  store ptr %21, ptr %19, align 8, !dbg !55
  br label %22, !dbg !55

22:                                               ; preds = %18, %13
  %23 = phi ptr [ %16, %13 ], [ %20, %18 ], !dbg !55
  %24 = load ptr, ptr %23, align 8, !dbg !55
  store ptr %24, ptr %5, align 8, !dbg !56
  %25 = load ptr, ptr %5, align 8, !dbg !57
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %25), !dbg !58
  ret void, !dbg !59
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !60 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.1, ptr noundef @.str.2), !dbg !64
  ret i32 0, !dbg !65
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c", directory: ".", checksumkind: CSK_MD5, checksum: "6166d70c7b1d97d7253845dd7cbbd9d4")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 15, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 2)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 15, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 4)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "testVaCopyArg", scope: !2, file: !2, line: 4, type: !27, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{null, !29, null}
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!30 = !{}
!31 = !DILocalVariable(name: "fmt", arg: 1, scope: !26, file: !2, line: 4, type: !29)
!32 = !DILocation(line: 4, column: 26, scope: !26)
!33 = !DILocalVariable(name: "ap", scope: !26, file: !2, line: 5, type: !34)
!34 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !35, line: 12, baseType: !36)
!35 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!36 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !37)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !38, size: 192, elements: !46)
!38 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !39)
!39 = !{!40, !42, !43, !45}
!40 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !38, file: !2, line: 5, baseType: !41, size: 32)
!41 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!42 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !38, file: !2, line: 5, baseType: !41, size: 32, offset: 32)
!43 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !38, file: !2, line: 5, baseType: !44, size: 64, offset: 64)
!44 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !38, file: !2, line: 5, baseType: !44, size: 64, offset: 128)
!46 = !{!47}
!47 = !DISubrange(count: 1)
!48 = !DILocation(line: 5, column: 11, scope: !26)
!49 = !DILocalVariable(name: "aq", scope: !26, file: !2, line: 5, type: !34)
!50 = !DILocation(line: 5, column: 15, scope: !26)
!51 = !DILocalVariable(name: "s", scope: !26, file: !2, line: 6, type: !29)
!52 = !DILocation(line: 6, column: 9, scope: !26)
!53 = !DILocation(line: 7, column: 3, scope: !26)
!54 = !DILocation(line: 8, column: 3, scope: !26)
!55 = !DILocation(line: 10, column: 7, scope: !26)
!56 = !DILocation(line: 10, column: 5, scope: !26)
!57 = !DILocation(line: 11, column: 25, scope: !26)
!58 = !DILocation(line: 11, column: 3, scope: !26)
!59 = !DILocation(line: 12, column: 1, scope: !26)
!60 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 14, type: !61, scopeLine: 14, spFlags: DISPFlagDefinition, unit: !17)
!61 = !DISubroutineType(types: !62)
!62 = !{!63}
!63 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!64 = !DILocation(line: 15, column: 3, scope: !60)
!65 = !DILocation(line: 16, column: 3, scope: !60)
