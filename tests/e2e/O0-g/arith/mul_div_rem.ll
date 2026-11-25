; @source: tests/e2e/src/arith/mul_div_rem.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/mul_div_rem.c'
source_filename = "tests/e2e/src/arith/mul_div_rem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.xs = private unnamed_addr constant [6 x i32] [i32 17, i32 -17, i32 1000003, i32 -5, i32 0, i32 2147483647], align 16
@__const.main.ds = private unnamed_addr constant [6 x i32] [i32 3, i32 -3, i32 7, i32 1, i32 -1, i32 100], align 16
@.str = private unnamed_addr constant [19 x i8] c"%d %d: %lld %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [10 x i8] c"%u %u %u\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca [6 x i32], align 16
  %3 = alloca [6 x i32], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !32)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.xs, i64 24, i1 false), !dbg !32
    #dbg_declare(ptr %3, !33, !DIExpression(), !34)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %3, ptr align 16 @__const.main.ds, i64 24, i1 false), !dbg !34
    #dbg_declare(ptr %4, !35, !DIExpression(), !37)
  store i32 0, ptr %4, align 4, !dbg !37
  br label %9, !dbg !38

9:                                                ; preds = %51, %0
  %10 = load i32, ptr %4, align 4, !dbg !39
  %11 = icmp slt i32 %10, 6, !dbg !41
  br i1 %11, label %12, label %54, !dbg !42

12:                                               ; preds = %9
    #dbg_declare(ptr %5, !43, !DIExpression(), !45)
  store i32 0, ptr %5, align 4, !dbg !45
  br label %13, !dbg !46

13:                                               ; preds = %47, %12
  %14 = load i32, ptr %5, align 4, !dbg !47
  %15 = icmp slt i32 %14, 6, !dbg !49
  br i1 %15, label %16, label %50, !dbg !50

16:                                               ; preds = %13
    #dbg_declare(ptr %6, !51, !DIExpression(), !53)
  %17 = load i32, ptr %4, align 4, !dbg !54
  %18 = sext i32 %17 to i64, !dbg !55
  %19 = getelementptr inbounds [6 x i32], ptr %2, i64 0, i64 %18, !dbg !55
  %20 = load i32, ptr %19, align 4, !dbg !55
  store i32 %20, ptr %6, align 4, !dbg !53
    #dbg_declare(ptr %7, !56, !DIExpression(), !57)
  %21 = load i32, ptr %5, align 4, !dbg !58
  %22 = sext i32 %21 to i64, !dbg !59
  %23 = getelementptr inbounds [6 x i32], ptr %3, i64 0, i64 %22, !dbg !59
  %24 = load i32, ptr %23, align 4, !dbg !59
  store i32 %24, ptr %7, align 4, !dbg !57
  %25 = load i32, ptr %6, align 4, !dbg !60
  %26 = icmp eq i32 %25, -2147483648, !dbg !62
  br i1 %26, label %27, label %31, !dbg !63

27:                                               ; preds = %16
  %28 = load i32, ptr %7, align 4, !dbg !64
  %29 = icmp eq i32 %28, -1, !dbg !65
  br i1 %29, label %30, label %31, !dbg !63

30:                                               ; preds = %27
  br label %47, !dbg !66

31:                                               ; preds = %27, %16
  %32 = load i32, ptr %6, align 4, !dbg !67
  %33 = load i32, ptr %7, align 4, !dbg !68
  %34 = load i32, ptr %6, align 4, !dbg !69
  %35 = sext i32 %34 to i64, !dbg !70
  %36 = load i32, ptr %7, align 4, !dbg !71
  %37 = sext i32 %36 to i64, !dbg !71
  %38 = mul nsw i64 %35, %37, !dbg !72
  %39 = sdiv i64 %38, 3, !dbg !73
  %40 = load i32, ptr %6, align 4, !dbg !74
  %41 = load i32, ptr %7, align 4, !dbg !75
  %42 = sdiv i32 %40, %41, !dbg !76
  %43 = load i32, ptr %6, align 4, !dbg !77
  %44 = load i32, ptr %7, align 4, !dbg !78
  %45 = srem i32 %43, %44, !dbg !79
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %32, i32 noundef %33, i64 noundef %39, i32 noundef %42, i32 noundef %45), !dbg !80
  br label %47, !dbg !81

47:                                               ; preds = %31, %30
  %48 = load i32, ptr %5, align 4, !dbg !82
  %49 = add nsw i32 %48, 1, !dbg !82
  store i32 %49, ptr %5, align 4, !dbg !82
  br label %13, !dbg !83, !llvm.loop !84

50:                                               ; preds = %13
  br label %51, !dbg !85

51:                                               ; preds = %50
  %52 = load i32, ptr %4, align 4, !dbg !87
  %53 = add nsw i32 %52, 1, !dbg !87
  store i32 %53, ptr %4, align 4, !dbg !87
  br label %9, !dbg !88, !llvm.loop !89

54:                                               ; preds = %9
    #dbg_declare(ptr %8, !91, !DIExpression(), !93)
  store i32 -294967296, ptr %8, align 4, !dbg !93
  %55 = load i32, ptr %8, align 4, !dbg !94
  %56 = udiv i32 %55, 7, !dbg !95
  %57 = load i32, ptr %8, align 4, !dbg !96
  %58 = urem i32 %57, 7, !dbg !97
  %59 = load i32, ptr %8, align 4, !dbg !98
  %60 = mul i32 %59, 3, !dbg !99
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %56, i32 noundef %58, i32 noundef %60), !dbg !100
  ret i32 0, !dbg !101
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/mul_div_rem.c", directory: ".", checksumkind: CSK_MD5, checksum: "7af286fc96053ed63e0655b9a5e770f1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 10)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !24, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{}
!28 = !DILocalVariable(name: "xs", scope: !23, file: !2, line: 3, type: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 192, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 6)
!32 = !DILocation(line: 3, column: 7, scope: !23)
!33 = !DILocalVariable(name: "ds", scope: !23, file: !2, line: 4, type: !29)
!34 = !DILocation(line: 4, column: 7, scope: !23)
!35 = !DILocalVariable(name: "i", scope: !36, file: !2, line: 5, type: !26)
!36 = distinct !DILexicalBlock(scope: !23, file: !2, line: 5, column: 3)
!37 = !DILocation(line: 5, column: 12, scope: !36)
!38 = !DILocation(line: 5, column: 8, scope: !36)
!39 = !DILocation(line: 5, column: 19, scope: !40)
!40 = distinct !DILexicalBlock(scope: !36, file: !2, line: 5, column: 3)
!41 = !DILocation(line: 5, column: 21, scope: !40)
!42 = !DILocation(line: 5, column: 3, scope: !36)
!43 = !DILocalVariable(name: "j", scope: !44, file: !2, line: 6, type: !26)
!44 = distinct !DILexicalBlock(scope: !40, file: !2, line: 6, column: 5)
!45 = !DILocation(line: 6, column: 14, scope: !44)
!46 = !DILocation(line: 6, column: 10, scope: !44)
!47 = !DILocation(line: 6, column: 21, scope: !48)
!48 = distinct !DILexicalBlock(scope: !44, file: !2, line: 6, column: 5)
!49 = !DILocation(line: 6, column: 23, scope: !48)
!50 = !DILocation(line: 6, column: 5, scope: !44)
!51 = !DILocalVariable(name: "x", scope: !52, file: !2, line: 7, type: !26)
!52 = distinct !DILexicalBlock(scope: !48, file: !2, line: 6, column: 33)
!53 = !DILocation(line: 7, column: 11, scope: !52)
!54 = !DILocation(line: 7, column: 18, scope: !52)
!55 = !DILocation(line: 7, column: 15, scope: !52)
!56 = !DILocalVariable(name: "d", scope: !52, file: !2, line: 7, type: !26)
!57 = !DILocation(line: 7, column: 22, scope: !52)
!58 = !DILocation(line: 7, column: 29, scope: !52)
!59 = !DILocation(line: 7, column: 26, scope: !52)
!60 = !DILocation(line: 8, column: 11, scope: !61)
!61 = distinct !DILexicalBlock(scope: !52, file: !2, line: 8, column: 11)
!62 = !DILocation(line: 8, column: 13, scope: !61)
!63 = !DILocation(line: 8, column: 32, scope: !61)
!64 = !DILocation(line: 8, column: 35, scope: !61)
!65 = !DILocation(line: 8, column: 37, scope: !61)
!66 = !DILocation(line: 8, column: 44, scope: !61)
!67 = !DILocation(line: 9, column: 37, scope: !52)
!68 = !DILocation(line: 9, column: 40, scope: !52)
!69 = !DILocation(line: 9, column: 54, scope: !52)
!70 = !DILocation(line: 9, column: 43, scope: !52)
!71 = !DILocation(line: 9, column: 58, scope: !52)
!72 = !DILocation(line: 9, column: 56, scope: !52)
!73 = !DILocation(line: 9, column: 60, scope: !52)
!74 = !DILocation(line: 9, column: 65, scope: !52)
!75 = !DILocation(line: 9, column: 69, scope: !52)
!76 = !DILocation(line: 9, column: 67, scope: !52)
!77 = !DILocation(line: 9, column: 72, scope: !52)
!78 = !DILocation(line: 9, column: 76, scope: !52)
!79 = !DILocation(line: 9, column: 74, scope: !52)
!80 = !DILocation(line: 9, column: 7, scope: !52)
!81 = !DILocation(line: 10, column: 5, scope: !52)
!82 = !DILocation(line: 6, column: 29, scope: !48)
!83 = !DILocation(line: 6, column: 5, scope: !48)
!84 = distinct !{!84, !50, !85, !86}
!85 = !DILocation(line: 10, column: 5, scope: !44)
!86 = !{!"llvm.loop.mustprogress"}
!87 = !DILocation(line: 5, column: 27, scope: !40)
!88 = !DILocation(line: 5, column: 3, scope: !40)
!89 = distinct !{!89, !42, !90, !86}
!90 = !DILocation(line: 10, column: 5, scope: !36)
!91 = !DILocalVariable(name: "u", scope: !23, file: !2, line: 11, type: !92)
!92 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!93 = !DILocation(line: 11, column: 12, scope: !23)
!94 = !DILocation(line: 12, column: 24, scope: !23)
!95 = !DILocation(line: 12, column: 26, scope: !23)
!96 = !DILocation(line: 12, column: 32, scope: !23)
!97 = !DILocation(line: 12, column: 34, scope: !23)
!98 = !DILocation(line: 12, column: 40, scope: !23)
!99 = !DILocation(line: 12, column: 42, scope: !23)
!100 = !DILocation(line: 12, column: 3, scope: !23)
!101 = !DILocation(line: 13, column: 3, scope: !23)
