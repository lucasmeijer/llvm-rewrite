; @source: tests/e2e/src/control/switch_sparse.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/switch_sparse.c'
source_filename = "tests/e2e/src/control/switch_sparse.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.xs = private unnamed_addr constant [9 x i32] [i32 -1000, i32 3, i32 4, i32 77, i32 1024, i32 65536, i32 2000000000, i32 0, i32 -1], align 16
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca [9 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !25)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.xs, i64 36, i1 false), !dbg !25
    #dbg_declare(ptr %3, !26, !DIExpression(), !27)
  store i32 0, ptr %3, align 4, !dbg !27
    #dbg_declare(ptr %4, !28, !DIExpression(), !30)
  store i32 0, ptr %4, align 4, !dbg !30
  br label %5, !dbg !31

5:                                                ; preds = %23, %0
  %6 = load i32, ptr %4, align 4, !dbg !32
  %7 = icmp slt i32 %6, 9, !dbg !34
  br i1 %7, label %8, label %26, !dbg !35

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !36
  %10 = sext i32 %9 to i64, !dbg !38
  %11 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 %10, !dbg !38
  %12 = load i32, ptr %11, align 4, !dbg !38
  %13 = call i32 @f(i32 noundef %12), !dbg !39
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %13), !dbg !40
  %15 = load i32, ptr %3, align 4, !dbg !41
  %16 = mul nsw i32 %15, 7, !dbg !42
  %17 = load i32, ptr %4, align 4, !dbg !43
  %18 = sext i32 %17 to i64, !dbg !44
  %19 = getelementptr inbounds [9 x i32], ptr %2, i64 0, i64 %18, !dbg !44
  %20 = load i32, ptr %19, align 4, !dbg !44
  %21 = call i32 @f(i32 noundef %20), !dbg !45
  %22 = add nsw i32 %16, %21, !dbg !46
  store i32 %22, ptr %3, align 4, !dbg !47
  br label %23, !dbg !48

23:                                               ; preds = %8
  %24 = load i32, ptr %4, align 4, !dbg !49
  %25 = add nsw i32 %24, 1, !dbg !49
  store i32 %25, ptr %4, align 4, !dbg !49
  br label %5, !dbg !50, !llvm.loop !51

26:                                               ; preds = %5
  %27 = load i32, ptr %3, align 4, !dbg !54
  %28 = and i32 %27, 255, !dbg !55
  ret i32 %28, !dbg !56
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @f(i32 noundef %0) #0 !dbg !57 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !60, !DIExpression(), !61)
  %4 = load i32, ptr %3, align 4, !dbg !62
  switch i32 %4, label %11 [
    i32 -1000, label %5
    i32 3, label %6
    i32 77, label %7
    i32 1024, label %8
    i32 65536, label %9
    i32 2000000000, label %10
  ], !dbg !63

5:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !64
  br label %12, !dbg !64

6:                                                ; preds = %1
  store i32 2, ptr %2, align 4, !dbg !66
  br label %12, !dbg !66

7:                                                ; preds = %1
  store i32 3, ptr %2, align 4, !dbg !67
  br label %12, !dbg !67

8:                                                ; preds = %1
  store i32 4, ptr %2, align 4, !dbg !68
  br label %12, !dbg !68

9:                                                ; preds = %1
  store i32 5, ptr %2, align 4, !dbg !69
  br label %12, !dbg !69

10:                                               ; preds = %1
  store i32 6, ptr %2, align 4, !dbg !70
  br label %12, !dbg !70

11:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !71
  br label %12, !dbg !71

12:                                               ; preds = %11, %10, %9, %8, %7, %6, %5
  %13 = load i32, ptr %2, align 4, !dbg !72
  ret i32 %13, !dbg !72
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/control/switch_sparse.c", directory: ".", checksumkind: CSK_MD5, checksum: "20e583a73013a043063f9640a4e3b02f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !17, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "xs", scope: !16, file: !2, line: 14, type: !22)
!22 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, size: 288, elements: !23)
!23 = !{!24}
!24 = !DISubrange(count: 9)
!25 = !DILocation(line: 14, column: 7, scope: !16)
!26 = !DILocalVariable(name: "s", scope: !16, file: !2, line: 15, type: !19)
!27 = !DILocation(line: 15, column: 7, scope: !16)
!28 = !DILocalVariable(name: "i", scope: !29, file: !2, line: 16, type: !19)
!29 = distinct !DILexicalBlock(scope: !16, file: !2, line: 16, column: 3)
!30 = !DILocation(line: 16, column: 12, scope: !29)
!31 = !DILocation(line: 16, column: 8, scope: !29)
!32 = !DILocation(line: 16, column: 19, scope: !33)
!33 = distinct !DILexicalBlock(scope: !29, file: !2, line: 16, column: 3)
!34 = !DILocation(line: 16, column: 21, scope: !33)
!35 = !DILocation(line: 16, column: 3, scope: !29)
!36 = !DILocation(line: 16, column: 53, scope: !37)
!37 = distinct !DILexicalBlock(scope: !33, file: !2, line: 16, column: 31)
!38 = !DILocation(line: 16, column: 50, scope: !37)
!39 = !DILocation(line: 16, column: 48, scope: !37)
!40 = !DILocation(line: 16, column: 33, scope: !37)
!41 = !DILocation(line: 16, column: 63, scope: !37)
!42 = !DILocation(line: 16, column: 65, scope: !37)
!43 = !DILocation(line: 16, column: 76, scope: !37)
!44 = !DILocation(line: 16, column: 73, scope: !37)
!45 = !DILocation(line: 16, column: 71, scope: !37)
!46 = !DILocation(line: 16, column: 69, scope: !37)
!47 = !DILocation(line: 16, column: 61, scope: !37)
!48 = !DILocation(line: 16, column: 81, scope: !37)
!49 = !DILocation(line: 16, column: 27, scope: !33)
!50 = !DILocation(line: 16, column: 3, scope: !33)
!51 = distinct !{!51, !35, !52, !53}
!52 = !DILocation(line: 16, column: 81, scope: !29)
!53 = !{!"llvm.loop.mustprogress"}
!54 = !DILocation(line: 17, column: 10, scope: !16)
!55 = !DILocation(line: 17, column: 12, scope: !16)
!56 = !DILocation(line: 17, column: 3, scope: !16)
!57 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !58, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!58 = !DISubroutineType(types: !59)
!59 = !{!19, !19}
!60 = !DILocalVariable(name: "x", arg: 1, scope: !57, file: !2, line: 2, type: !19)
!61 = !DILocation(line: 2, column: 18, scope: !57)
!62 = !DILocation(line: 3, column: 11, scope: !57)
!63 = !DILocation(line: 3, column: 3, scope: !57)
!64 = !DILocation(line: 4, column: 15, scope: !65)
!65 = distinct !DILexicalBlock(scope: !57, file: !2, line: 3, column: 14)
!66 = !DILocation(line: 5, column: 11, scope: !65)
!67 = !DILocation(line: 6, column: 12, scope: !65)
!68 = !DILocation(line: 7, column: 14, scope: !65)
!69 = !DILocation(line: 8, column: 15, scope: !65)
!70 = !DILocation(line: 9, column: 20, scope: !65)
!71 = !DILocation(line: 10, column: 12, scope: !65)
!72 = !DILocation(line: 12, column: 1, scope: !57)
