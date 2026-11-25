; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [26 x i8] c"%d, %f, %d, %lld, %d, %f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @testfunc(i16 noundef signext %0, float noundef %1, i8 noundef signext %2, i64 noundef %3, i32 noundef %4, double noundef %5) #0 !dbg !16 {
  %7 = alloca i16, align 2
  %8 = alloca float, align 4
  %9 = alloca i8, align 1
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca double, align 8
  store i16 %0, ptr %7, align 2
    #dbg_declare(ptr %7, !25, !DIExpression(), !26)
  store float %1, ptr %8, align 4
    #dbg_declare(ptr %8, !27, !DIExpression(), !28)
  store i8 %2, ptr %9, align 1
    #dbg_declare(ptr %9, !29, !DIExpression(), !30)
  store i64 %3, ptr %10, align 8
    #dbg_declare(ptr %10, !31, !DIExpression(), !32)
  store i32 %4, ptr %11, align 4
    #dbg_declare(ptr %11, !33, !DIExpression(), !34)
  store double %5, ptr %12, align 8
    #dbg_declare(ptr %12, !35, !DIExpression(), !36)
  %13 = load i16, ptr %7, align 2, !dbg !37
  %14 = sext i16 %13 to i32, !dbg !37
  %15 = load float, ptr %8, align 4, !dbg !38
  %16 = fpext float %15 to double, !dbg !38
  %17 = load i8, ptr %9, align 1, !dbg !39
  %18 = sext i8 %17 to i32, !dbg !39
  %19 = load i64, ptr %10, align 8, !dbg !40
  %20 = load i32, ptr %11, align 4, !dbg !41
  %21 = load double, ptr %12, align 8, !dbg !42
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14, double noundef %16, i32 noundef %18, i64 noundef %19, i32 noundef %20, double noundef %21), !dbg !43
  ret void, !dbg !44
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !45 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @testfunc(i16 noundef signext 12, float noundef 1.245000e+00, i8 noundef signext 120, i64 noundef 123456677890, i32 noundef -10, double noundef 4.500000e+15), !dbg !48
  ret i32 0, !dbg !49
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "a5e227c67e58f9955a5bdb0fa9ec4c67")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 208, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 26)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "testfunc", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19, !20, !4, !21, !22, !23}
!19 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!21 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!22 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!23 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!24 = !{}
!25 = !DILocalVariable(name: "s", arg: 1, scope: !16, file: !2, line: 3, type: !19)
!26 = !DILocation(line: 3, column: 21, scope: !16)
!27 = !DILocalVariable(name: "X", arg: 2, scope: !16, file: !2, line: 3, type: !20)
!28 = !DILocation(line: 3, column: 30, scope: !16)
!29 = !DILocalVariable(name: "C", arg: 3, scope: !16, file: !2, line: 3, type: !4)
!30 = !DILocation(line: 3, column: 38, scope: !16)
!31 = !DILocalVariable(name: "LL", arg: 4, scope: !16, file: !2, line: 3, type: !21)
!32 = !DILocation(line: 3, column: 51, scope: !16)
!33 = !DILocalVariable(name: "I", arg: 5, scope: !16, file: !2, line: 3, type: !22)
!34 = !DILocation(line: 3, column: 59, scope: !16)
!35 = !DILocalVariable(name: "D", arg: 6, scope: !16, file: !2, line: 3, type: !23)
!36 = !DILocation(line: 3, column: 69, scope: !16)
!37 = !DILocation(line: 4, column: 39, scope: !16)
!38 = !DILocation(line: 4, column: 42, scope: !16)
!39 = !DILocation(line: 4, column: 45, scope: !16)
!40 = !DILocation(line: 4, column: 48, scope: !16)
!41 = !DILocation(line: 4, column: 52, scope: !16)
!42 = !DILocation(line: 4, column: 55, scope: !16)
!43 = !DILocation(line: 4, column: 2, scope: !16)
!44 = !DILocation(line: 5, column: 1, scope: !16)
!45 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !46, scopeLine: 7, spFlags: DISPFlagDefinition, unit: !7)
!46 = !DISubroutineType(types: !47)
!47 = !{!22}
!48 = !DILocation(line: 8, column: 2, scope: !45)
!49 = !DILocation(line: 9, column: 9, scope: !45)
