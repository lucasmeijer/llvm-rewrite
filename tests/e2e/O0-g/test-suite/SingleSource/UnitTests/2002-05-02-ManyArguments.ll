; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [20 x i8] c"%d, %d, %f, %f, %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [24 x i8] c"%d, %ld, %ld, %d, %lld\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @printfn(i32 noundef %0, i16 noundef signext %1, double noundef %2, float noundef %3, i8 noundef signext %4, i8 noundef signext %5, ptr noundef %6, ptr noundef %7, i32 noundef %8, i64 noundef %9) #0 !dbg !24 {
  %11 = alloca i32, align 4
  %12 = alloca i16, align 2
  %13 = alloca double, align 8
  %14 = alloca float, align 4
  %15 = alloca i8, align 1
  %16 = alloca i8, align 1
  %17 = alloca ptr, align 8
  %18 = alloca ptr, align 8
  %19 = alloca i32, align 4
  %20 = alloca i64, align 8
  store i32 %0, ptr %11, align 4
    #dbg_declare(ptr %11, !35, !DIExpression(), !36)
  store i16 %1, ptr %12, align 2
    #dbg_declare(ptr %12, !37, !DIExpression(), !38)
  store double %2, ptr %13, align 8
    #dbg_declare(ptr %13, !39, !DIExpression(), !40)
  store float %3, ptr %14, align 4
    #dbg_declare(ptr %14, !41, !DIExpression(), !42)
  store i8 %4, ptr %15, align 1
    #dbg_declare(ptr %15, !43, !DIExpression(), !44)
  store i8 %5, ptr %16, align 1
    #dbg_declare(ptr %16, !45, !DIExpression(), !46)
  store ptr %6, ptr %17, align 8
    #dbg_declare(ptr %17, !47, !DIExpression(), !48)
  store ptr %7, ptr %18, align 8
    #dbg_declare(ptr %18, !49, !DIExpression(), !50)
  store i32 %8, ptr %19, align 4
    #dbg_declare(ptr %19, !51, !DIExpression(), !52)
  store i64 %9, ptr %20, align 8
    #dbg_declare(ptr %20, !53, !DIExpression(), !54)
  %21 = load i32, ptr %11, align 4, !dbg !55
  %22 = load i16, ptr %12, align 2, !dbg !56
  %23 = sext i16 %22 to i32, !dbg !56
  %24 = load double, ptr %13, align 8, !dbg !57
  %25 = load float, ptr %14, align 4, !dbg !58
  %26 = fpext float %25 to double, !dbg !58
  %27 = load i8, ptr %15, align 1, !dbg !59
  %28 = sext i8 %27 to i32, !dbg !59
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %23, double noundef %24, double noundef %26, i32 noundef %28), !dbg !60
  %30 = load i8, ptr %16, align 1, !dbg !61
  %31 = sext i8 %30 to i32, !dbg !61
  %32 = load ptr, ptr %17, align 8, !dbg !62
  %33 = ptrtoint ptr %32 to i64, !dbg !63
  %34 = load ptr, ptr %18, align 8, !dbg !64
  %35 = ptrtoint ptr %34 to i64, !dbg !65
  %36 = load i32, ptr %19, align 4, !dbg !66
  %37 = load i64, ptr %20, align 8, !dbg !67
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %31, i64 noundef %33, i64 noundef %35, i32 noundef %36, i64 noundef %37), !dbg !68
  ret void, !dbg !69
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !70 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @printfn(i32 noundef 12, i16 noundef signext 2, double noundef 1.232340e+02, float noundef f0x4499E3F1, i8 noundef signext -12, i8 noundef signext 23, ptr noundef inttoptr (i64 123456 to ptr), ptr noundef null, i32 noundef 1234567, i64 noundef 123124124124), !dbg !73
  ret i32 0, !dbg !74
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c", directory: ".", checksumkind: CSK_MD5, checksum: "1080bccdecaee39017f7b780b1e07370")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 20)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 192, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 24)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !16, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14, !15}
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!16 = !{!0, !7}
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "printfn", scope: !2, file: !2, line: 4, type: !25, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !34)
!25 = !DISubroutineType(types: !26)
!26 = !{null, !27, !28, !29, !30, !31, !4, !15, !32, !27, !33}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!29 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!30 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!31 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !29, size: 64)
!33 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!34 = !{}
!35 = !DILocalVariable(name: "a", arg: 1, scope: !24, file: !2, line: 4, type: !27)
!36 = !DILocation(line: 4, column: 18, scope: !24)
!37 = !DILocalVariable(name: "b", arg: 2, scope: !24, file: !2, line: 4, type: !28)
!38 = !DILocation(line: 4, column: 27, scope: !24)
!39 = !DILocalVariable(name: "C", arg: 3, scope: !24, file: !2, line: 4, type: !29)
!40 = !DILocation(line: 4, column: 37, scope: !24)
!41 = !DILocalVariable(name: "D", arg: 4, scope: !24, file: !2, line: 4, type: !30)
!42 = !DILocation(line: 4, column: 46, scope: !24)
!43 = !DILocalVariable(name: "E", arg: 5, scope: !24, file: !2, line: 4, type: !31)
!44 = !DILocation(line: 4, column: 61, scope: !24)
!45 = !DILocalVariable(name: "F", arg: 6, scope: !24, file: !2, line: 4, type: !4)
!46 = !DILocation(line: 4, column: 69, scope: !24)
!47 = !DILocalVariable(name: "G", arg: 7, scope: !24, file: !2, line: 4, type: !15)
!48 = !DILocation(line: 4, column: 78, scope: !24)
!49 = !DILocalVariable(name: "H", arg: 8, scope: !24, file: !2, line: 4, type: !32)
!50 = !DILocation(line: 4, column: 89, scope: !24)
!51 = !DILocalVariable(name: "I", arg: 9, scope: !24, file: !2, line: 4, type: !27)
!52 = !DILocation(line: 4, column: 96, scope: !24)
!53 = !DILocalVariable(name: "J", arg: 10, scope: !24, file: !2, line: 4, type: !33)
!54 = !DILocation(line: 4, column: 109, scope: !24)
!55 = !DILocation(line: 5, column: 33, scope: !24)
!56 = !DILocation(line: 5, column: 36, scope: !24)
!57 = !DILocation(line: 5, column: 39, scope: !24)
!58 = !DILocation(line: 5, column: 42, scope: !24)
!59 = !DILocation(line: 5, column: 45, scope: !24)
!60 = !DILocation(line: 5, column: 2, scope: !24)
!61 = !DILocation(line: 6, column: 37, scope: !24)
!62 = !DILocation(line: 6, column: 47, scope: !24)
!63 = !DILocation(line: 6, column: 40, scope: !24)
!64 = !DILocation(line: 6, column: 57, scope: !24)
!65 = !DILocation(line: 6, column: 50, scope: !24)
!66 = !DILocation(line: 6, column: 60, scope: !24)
!67 = !DILocation(line: 6, column: 63, scope: !24)
!68 = !DILocation(line: 6, column: 2, scope: !24)
!69 = !DILocation(line: 7, column: 1, scope: !24)
!70 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !71, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !12)
!71 = !DISubroutineType(types: !72)
!72 = !{!27}
!73 = !DILocation(line: 10, column: 2, scope: !70)
!74 = !DILocation(line: 11, column: 2, scope: !70)
