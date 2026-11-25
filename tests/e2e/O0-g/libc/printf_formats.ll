; @source: tests/e2e/src/libc/printf_formats.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/libc/printf_formats.c'
source_filename = "tests/e2e/src/libc/printf_formats.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [48 x i8] c"[%5d] [%-5d] [%05d] [%+d] [%x] [%X] [%o] [%#x]\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [33 x i8] c"[%c] [%s] [%10s] [%-10s] [%.3s]\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"str\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [6 x i8] c"right\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [5 x i8] c"left\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [9 x i8] c"truncate\00", align 1, !dbg !27
@.str.6 = private unnamed_addr constant [28 x i8] c"[%f] [%.2f] [%e] [%g] [%g]\0A\00", align 1, !dbg !32
@.str.7 = private unnamed_addr constant [44 x i8] c"[%ld] [%lu] [%lld] [%hhd] [%hd] [%zu] [%%]\0A\00", align 1, !dbg !37
@.str.8 = private unnamed_addr constant [11 x i8] c"%d-%s-%.1f\00", align 1, !dbg !42
@.str.9 = private unnamed_addr constant [2 x i8] c"x\00", align 1, !dbg !47

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !63 {
  %1 = alloca i32, align 4
  %2 = alloca [64 x i8], align 16
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef 42, i32 noundef 42, i32 noundef 42, i32 noundef 42, i32 noundef 255, i32 noundef 255, i32 noundef 8, i32 noundef 255), !dbg !68
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef 122, ptr noundef @.str.2, ptr noundef @.str.3, ptr noundef @.str.4, ptr noundef @.str.5), !dbg !69
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, double noundef 3.141590e+00, double noundef 2.718280e+00, double noundef f0x40C81CD6C8B43958, double noundef 1.000000e-04, double noundef 1.000000e+20), !dbg !70
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i64 noundef -1, i64 noundef 1099511627776, i64 noundef -4611686018427387904, i32 noundef 44, i32 noundef 4464, i64 noundef 8), !dbg !71
    #dbg_declare(ptr %2, !72, !DIExpression(), !76)
    #dbg_declare(ptr %3, !77, !DIExpression(), !78)
  %8 = getelementptr inbounds [64 x i8], ptr %2, i64 0, i64 0, !dbg !79
  %9 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef %8, i64 noundef 64, ptr noundef @.str.8, i32 noundef 7, ptr noundef @.str.9, double noundef 2.500000e-01) #3, !dbg !80
  store i32 %9, ptr %3, align 4, !dbg !78
  %10 = getelementptr inbounds [64 x i8], ptr %2, i64 0, i64 0, !dbg !81
  %11 = call i32 @puts(ptr noundef %10), !dbg !82
  %12 = load i32, ptr %3, align 4, !dbg !83
  ret i32 %12, !dbg !84
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind
declare i32 @snprintf(ptr noundef, i64 noundef, ptr noundef, ...) #2

declare i32 @puts(ptr noundef) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!52}
!llvm.module.flags = !{!56, !57, !58, !59, !60, !61}
!llvm.ident = !{!62}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/libc/printf_formats.c", directory: ".", checksumkind: CSK_MD5, checksum: "107f9007b6494361d12f8c53c4b52a05")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 384, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 48)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 264, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 33)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 4)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 6)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 5)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 9)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !34, isLocal: true, isDefinition: true)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !35)
!35 = !{!36}
!36 = !DISubrange(count: 28)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !39, isLocal: true, isDefinition: true)
!39 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 352, elements: !40)
!40 = !{!41}
!41 = !DISubrange(count: 44)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !44, isLocal: true, isDefinition: true)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !45)
!45 = !{!46}
!46 = !DISubrange(count: 11)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !49, isLocal: true, isDefinition: true)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !50)
!50 = !{!51}
!51 = !DISubrange(count: 2)
!52 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !53, globals: !55, splitDebugInlining: false, nameTableKind: None)
!53 = !{!4, !54}
!54 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!55 = !{!0, !7, !12, !17, !22, !27, !32, !37, !42, !47}
!56 = !{i32 7, !"Dwarf Version", i32 5}
!57 = !{i32 2, !"Debug Info Version", i32 3}
!58 = !{i32 8, !"PIC Level", i32 2}
!59 = !{i32 7, !"PIE Level", i32 2}
!60 = !{i32 7, !"uwtable", i32 2}
!61 = !{i32 7, !"frame-pointer", i32 2}
!62 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!63 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !64, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !52, retainedNodes: !67)
!64 = !DISubroutineType(types: !65)
!65 = !{!66}
!66 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!67 = !{}
!68 = !DILocation(line: 3, column: 3, scope: !63)
!69 = !DILocation(line: 4, column: 3, scope: !63)
!70 = !DILocation(line: 5, column: 3, scope: !63)
!71 = !DILocation(line: 6, column: 3, scope: !63)
!72 = !DILocalVariable(name: "buf", scope: !63, file: !2, line: 7, type: !73)
!73 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 512, elements: !74)
!74 = !{!75}
!75 = !DISubrange(count: 64)
!76 = !DILocation(line: 7, column: 8, scope: !63)
!77 = !DILocalVariable(name: "n", scope: !63, file: !2, line: 8, type: !66)
!78 = !DILocation(line: 8, column: 7, scope: !63)
!79 = !DILocation(line: 8, column: 20, scope: !63)
!80 = !DILocation(line: 8, column: 11, scope: !63)
!81 = !DILocation(line: 9, column: 8, scope: !63)
!82 = !DILocation(line: 9, column: 3, scope: !63)
!83 = !DILocation(line: 10, column: 10, scope: !63)
!84 = !DILocation(line: 10, column: 3, scope: !63)
