; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"%.9f\0A\00", align 1, !dbg !0
@gen_random.last = internal global i64 42, align 8, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !24 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !31, !DIExpression(), !32)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !33, !DIExpression(), !34)
    #dbg_declare(ptr %6, !35, !DIExpression(), !36)
  %7 = load i32, ptr %4, align 4, !dbg !37
  %8 = icmp eq i32 %7, 2, !dbg !38
  br i1 %8, label %9, label %14, !dbg !39

9:                                                ; preds = %2
  %10 = load ptr, ptr %5, align 8, !dbg !40
  %11 = getelementptr inbounds ptr, ptr %10, i64 1, !dbg !40
  %12 = load ptr, ptr %11, align 8, !dbg !40
  %13 = call i32 @atoi(ptr noundef %12) #3, !dbg !41
  br label %15, !dbg !39

14:                                               ; preds = %2
  br label %15, !dbg !39

15:                                               ; preds = %14, %9
  %16 = phi i32 [ %13, %9 ], [ 400000000, %14 ], !dbg !39
  %17 = sub nsw i32 %16, 1, !dbg !42
  store i32 %17, ptr %6, align 4, !dbg !36
  br label %18, !dbg !43

18:                                               ; preds = %22, %15
  %19 = load i32, ptr %6, align 4, !dbg !44
  %20 = add nsw i32 %19, -1, !dbg !44
  store i32 %20, ptr %6, align 4, !dbg !44
  %21 = icmp ne i32 %19, 0, !dbg !43
  br i1 %21, label %22, label %24, !dbg !43

22:                                               ; preds = %18
  %23 = call double @gen_random(double noundef 1.000000e+02), !dbg !45
  br label %18, !dbg !43, !llvm.loop !47

24:                                               ; preds = %18
  %25 = call double @gen_random(double noundef 1.000000e+02), !dbg !50
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %25), !dbg !51
  ret i32 0, !dbg !52
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

; Function Attrs: noinline nounwind uwtable
define internal double @gen_random(double noundef %0) #0 !dbg !9 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !53, !DIExpression(), !54)
  %3 = load i64, ptr @gen_random.last, align 8, !dbg !55
  %4 = mul nsw i64 %3, 3877, !dbg !56
  %5 = add nsw i64 %4, 29573, !dbg !57
  %6 = srem i64 %5, 139968, !dbg !58
  store i64 %6, ptr @gen_random.last, align 8, !dbg !59
  %7 = load double, ptr %2, align 8, !dbg !60
  %8 = load i64, ptr @gen_random.last, align 8, !dbg !61
  %9 = sitofp i64 %8 to double, !dbg !61
  %10 = fmul double %7, %9, !dbg !62
  %11 = fdiv double %10, 1.399680e+05, !dbg !63
  ret double %11, !dbg !64
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 34, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c", directory: ".", checksumkind: CSK_MD5, checksum: "edd1ab6a0ccc1163b0397a7c87ef504d")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "last", scope: !9, file: !2, line: 17, type: !16, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "gen_random", scope: !2, file: !2, line: 16, type: !10, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !13, retainedNodes: !15)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !12}
!12 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
!14 = !{!0}
!15 = !{!7}
!16 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 23, type: !25, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !30)
!25 = !DISubroutineType(types: !26)
!26 = !{!27, !27, !28}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !29, size: 64)
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!30 = !{}
!31 = !DILocalVariable(name: "argc", arg: 1, scope: !24, file: !2, line: 23, type: !27)
!32 = !DILocation(line: 23, column: 14, scope: !24)
!33 = !DILocalVariable(name: "argv", arg: 2, scope: !24, file: !2, line: 23, type: !28)
!34 = !DILocation(line: 23, column: 26, scope: !24)
!35 = !DILocalVariable(name: "N", scope: !24, file: !2, line: 29, type: !27)
!36 = !DILocation(line: 29, column: 7, scope: !24)
!37 = !DILocation(line: 29, column: 13, scope: !24)
!38 = !DILocation(line: 29, column: 18, scope: !24)
!39 = !DILocation(line: 29, column: 12, scope: !24)
!40 = !DILocation(line: 29, column: 31, scope: !24)
!41 = !DILocation(line: 29, column: 26, scope: !24)
!42 = !DILocation(line: 29, column: 50, scope: !24)
!43 = !DILocation(line: 31, column: 3, scope: !24)
!44 = !DILocation(line: 31, column: 11, scope: !24)
!45 = !DILocation(line: 32, column: 5, scope: !46)
!46 = distinct !DILexicalBlock(scope: !24, file: !2, line: 31, column: 15)
!47 = distinct !{!47, !43, !48, !49}
!48 = !DILocation(line: 33, column: 3, scope: !24)
!49 = !{!"llvm.loop.mustprogress"}
!50 = !DILocation(line: 34, column: 20, scope: !24)
!51 = !DILocation(line: 34, column: 3, scope: !24)
!52 = !DILocation(line: 35, column: 3, scope: !24)
!53 = !DILocalVariable(name: "max", arg: 1, scope: !9, file: !2, line: 16, type: !12)
!54 = !DILocation(line: 16, column: 33, scope: !9)
!55 = !DILocation(line: 19, column: 11, scope: !9)
!56 = !DILocation(line: 19, column: 16, scope: !9)
!57 = !DILocation(line: 19, column: 21, scope: !9)
!58 = !DILocation(line: 19, column: 27, scope: !9)
!59 = !DILocation(line: 19, column: 8, scope: !9)
!60 = !DILocation(line: 20, column: 11, scope: !9)
!61 = !DILocation(line: 20, column: 17, scope: !9)
!62 = !DILocation(line: 20, column: 15, scope: !9)
!63 = !DILocation(line: 20, column: 22, scope: !9)
!64 = !DILocation(line: 20, column: 3, scope: !9)
