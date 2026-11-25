; @source: tests/e2e/src/arith/compare.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/compare.c'
source_filename = "tests/e2e/src/arith/compare.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.vals = private unnamed_addr constant [6 x i32] [i32 -3, i32 -1, i32 0, i32 1, i32 2, i32 2147483647], align 16
@.str = private unnamed_addr constant [23 x i8] c"%d%d%d%d%d%d %d%d%d%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !18 {
  %1 = alloca i32, align 4
  %2 = alloca [6 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !23, !DIExpression(), !27)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.vals, i64 24, i1 false), !dbg !27
    #dbg_declare(ptr %3, !28, !DIExpression(), !30)
  store i32 0, ptr %3, align 4, !dbg !30
  br label %9, !dbg !31

9:                                                ; preds = %72, %0
  %10 = load i32, ptr %3, align 4, !dbg !32
  %11 = icmp slt i32 %10, 6, !dbg !34
  br i1 %11, label %12, label %75, !dbg !35

12:                                               ; preds = %9
    #dbg_declare(ptr %4, !36, !DIExpression(), !38)
  store i32 0, ptr %4, align 4, !dbg !38
  br label %13, !dbg !39

13:                                               ; preds = %68, %12
  %14 = load i32, ptr %4, align 4, !dbg !40
  %15 = icmp slt i32 %14, 6, !dbg !42
  br i1 %15, label %16, label %71, !dbg !43

16:                                               ; preds = %13
    #dbg_declare(ptr %5, !44, !DIExpression(), !46)
  %17 = load i32, ptr %3, align 4, !dbg !47
  %18 = sext i32 %17 to i64, !dbg !48
  %19 = getelementptr inbounds [6 x i32], ptr %2, i64 0, i64 %18, !dbg !48
  %20 = load i32, ptr %19, align 4, !dbg !48
  store i32 %20, ptr %5, align 4, !dbg !46
    #dbg_declare(ptr %6, !49, !DIExpression(), !50)
  %21 = load i32, ptr %4, align 4, !dbg !51
  %22 = sext i32 %21 to i64, !dbg !52
  %23 = getelementptr inbounds [6 x i32], ptr %2, i64 0, i64 %22, !dbg !52
  %24 = load i32, ptr %23, align 4, !dbg !52
  store i32 %24, ptr %6, align 4, !dbg !50
    #dbg_declare(ptr %7, !53, !DIExpression(), !54)
  %25 = load i32, ptr %5, align 4, !dbg !55
  store i32 %25, ptr %7, align 4, !dbg !54
    #dbg_declare(ptr %8, !56, !DIExpression(), !57)
  %26 = load i32, ptr %6, align 4, !dbg !58
  store i32 %26, ptr %8, align 4, !dbg !57
  %27 = load i32, ptr %5, align 4, !dbg !59
  %28 = load i32, ptr %6, align 4, !dbg !60
  %29 = icmp slt i32 %27, %28, !dbg !61
  %30 = zext i1 %29 to i32, !dbg !61
  %31 = load i32, ptr %5, align 4, !dbg !62
  %32 = load i32, ptr %6, align 4, !dbg !63
  %33 = icmp sle i32 %31, %32, !dbg !64
  %34 = zext i1 %33 to i32, !dbg !64
  %35 = load i32, ptr %5, align 4, !dbg !65
  %36 = load i32, ptr %6, align 4, !dbg !66
  %37 = icmp sgt i32 %35, %36, !dbg !67
  %38 = zext i1 %37 to i32, !dbg !67
  %39 = load i32, ptr %5, align 4, !dbg !68
  %40 = load i32, ptr %6, align 4, !dbg !69
  %41 = icmp sge i32 %39, %40, !dbg !70
  %42 = zext i1 %41 to i32, !dbg !70
  %43 = load i32, ptr %5, align 4, !dbg !71
  %44 = load i32, ptr %6, align 4, !dbg !72
  %45 = icmp eq i32 %43, %44, !dbg !73
  %46 = zext i1 %45 to i32, !dbg !73
  %47 = load i32, ptr %5, align 4, !dbg !74
  %48 = load i32, ptr %6, align 4, !dbg !75
  %49 = icmp ne i32 %47, %48, !dbg !76
  %50 = zext i1 %49 to i32, !dbg !76
  %51 = load i32, ptr %7, align 4, !dbg !77
  %52 = load i32, ptr %8, align 4, !dbg !78
  %53 = icmp ult i32 %51, %52, !dbg !79
  %54 = zext i1 %53 to i32, !dbg !79
  %55 = load i32, ptr %7, align 4, !dbg !80
  %56 = load i32, ptr %8, align 4, !dbg !81
  %57 = icmp ule i32 %55, %56, !dbg !82
  %58 = zext i1 %57 to i32, !dbg !82
  %59 = load i32, ptr %7, align 4, !dbg !83
  %60 = load i32, ptr %8, align 4, !dbg !84
  %61 = icmp ugt i32 %59, %60, !dbg !85
  %62 = zext i1 %61 to i32, !dbg !85
  %63 = load i32, ptr %7, align 4, !dbg !86
  %64 = load i32, ptr %8, align 4, !dbg !87
  %65 = icmp uge i32 %63, %64, !dbg !88
  %66 = zext i1 %65 to i32, !dbg !88
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %30, i32 noundef %34, i32 noundef %38, i32 noundef %42, i32 noundef %46, i32 noundef %50, i32 noundef %54, i32 noundef %58, i32 noundef %62, i32 noundef %66), !dbg !89
  br label %68, !dbg !90

68:                                               ; preds = %16
  %69 = load i32, ptr %4, align 4, !dbg !91
  %70 = add nsw i32 %69, 1, !dbg !91
  store i32 %70, ptr %4, align 4, !dbg !91
  br label %13, !dbg !92, !llvm.loop !93

71:                                               ; preds = %13
  br label %72, !dbg !94

72:                                               ; preds = %71
  %73 = load i32, ptr %3, align 4, !dbg !96
  %74 = add nsw i32 %73, 1, !dbg !96
  store i32 %74, ptr %3, align 4, !dbg !96
  br label %9, !dbg !97, !llvm.loop !98

75:                                               ; preds = %9
  ret i32 0, !dbg !100
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15, !16}
!llvm.ident = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/compare.c", directory: ".", checksumkind: CSK_MD5, checksum: "12a500d9cbae4edb53a0583cdf500bef")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 23)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{i32 7, !"frame-pointer", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !19, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!19 = !DISubroutineType(types: !20)
!20 = !{!21}
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "vals", scope: !18, file: !2, line: 3, type: !24)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 192, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 6)
!27 = !DILocation(line: 3, column: 7, scope: !18)
!28 = !DILocalVariable(name: "i", scope: !29, file: !2, line: 4, type: !21)
!29 = distinct !DILexicalBlock(scope: !18, file: !2, line: 4, column: 3)
!30 = !DILocation(line: 4, column: 12, scope: !29)
!31 = !DILocation(line: 4, column: 8, scope: !29)
!32 = !DILocation(line: 4, column: 19, scope: !33)
!33 = distinct !DILexicalBlock(scope: !29, file: !2, line: 4, column: 3)
!34 = !DILocation(line: 4, column: 21, scope: !33)
!35 = !DILocation(line: 4, column: 3, scope: !29)
!36 = !DILocalVariable(name: "j", scope: !37, file: !2, line: 5, type: !21)
!37 = distinct !DILexicalBlock(scope: !33, file: !2, line: 5, column: 5)
!38 = !DILocation(line: 5, column: 14, scope: !37)
!39 = !DILocation(line: 5, column: 10, scope: !37)
!40 = !DILocation(line: 5, column: 21, scope: !41)
!41 = distinct !DILexicalBlock(scope: !37, file: !2, line: 5, column: 5)
!42 = !DILocation(line: 5, column: 23, scope: !41)
!43 = !DILocation(line: 5, column: 5, scope: !37)
!44 = !DILocalVariable(name: "a", scope: !45, file: !2, line: 6, type: !21)
!45 = distinct !DILexicalBlock(scope: !41, file: !2, line: 5, column: 33)
!46 = !DILocation(line: 6, column: 11, scope: !45)
!47 = !DILocation(line: 6, column: 20, scope: !45)
!48 = !DILocation(line: 6, column: 15, scope: !45)
!49 = !DILocalVariable(name: "b", scope: !45, file: !2, line: 6, type: !21)
!50 = !DILocation(line: 6, column: 24, scope: !45)
!51 = !DILocation(line: 6, column: 33, scope: !45)
!52 = !DILocation(line: 6, column: 28, scope: !45)
!53 = !DILocalVariable(name: "ua", scope: !45, file: !2, line: 7, type: !9)
!54 = !DILocation(line: 7, column: 16, scope: !45)
!55 = !DILocation(line: 7, column: 31, scope: !45)
!56 = !DILocalVariable(name: "ub", scope: !45, file: !2, line: 7, type: !9)
!57 = !DILocation(line: 7, column: 34, scope: !45)
!58 = !DILocation(line: 7, column: 49, scope: !45)
!59 = !DILocation(line: 8, column: 41, scope: !45)
!60 = !DILocation(line: 8, column: 45, scope: !45)
!61 = !DILocation(line: 8, column: 43, scope: !45)
!62 = !DILocation(line: 8, column: 48, scope: !45)
!63 = !DILocation(line: 8, column: 53, scope: !45)
!64 = !DILocation(line: 8, column: 50, scope: !45)
!65 = !DILocation(line: 8, column: 56, scope: !45)
!66 = !DILocation(line: 8, column: 60, scope: !45)
!67 = !DILocation(line: 8, column: 58, scope: !45)
!68 = !DILocation(line: 8, column: 63, scope: !45)
!69 = !DILocation(line: 8, column: 68, scope: !45)
!70 = !DILocation(line: 8, column: 65, scope: !45)
!71 = !DILocation(line: 8, column: 71, scope: !45)
!72 = !DILocation(line: 8, column: 76, scope: !45)
!73 = !DILocation(line: 8, column: 73, scope: !45)
!74 = !DILocation(line: 8, column: 79, scope: !45)
!75 = !DILocation(line: 8, column: 84, scope: !45)
!76 = !DILocation(line: 8, column: 81, scope: !45)
!77 = !DILocation(line: 9, column: 14, scope: !45)
!78 = !DILocation(line: 9, column: 19, scope: !45)
!79 = !DILocation(line: 9, column: 17, scope: !45)
!80 = !DILocation(line: 9, column: 23, scope: !45)
!81 = !DILocation(line: 9, column: 29, scope: !45)
!82 = !DILocation(line: 9, column: 26, scope: !45)
!83 = !DILocation(line: 9, column: 33, scope: !45)
!84 = !DILocation(line: 9, column: 38, scope: !45)
!85 = !DILocation(line: 9, column: 36, scope: !45)
!86 = !DILocation(line: 9, column: 42, scope: !45)
!87 = !DILocation(line: 9, column: 48, scope: !45)
!88 = !DILocation(line: 9, column: 45, scope: !45)
!89 = !DILocation(line: 8, column: 7, scope: !45)
!90 = !DILocation(line: 10, column: 5, scope: !45)
!91 = !DILocation(line: 5, column: 29, scope: !41)
!92 = !DILocation(line: 5, column: 5, scope: !41)
!93 = distinct !{!93, !43, !94, !95}
!94 = !DILocation(line: 10, column: 5, scope: !37)
!95 = !{!"llvm.loop.mustprogress"}
!96 = !DILocation(line: 4, column: 27, scope: !33)
!97 = !DILocation(line: 4, column: 3, scope: !33)
!98 = distinct !{!98, !35, !99, !95}
!99 = !DILocation(line: 10, column: 5, scope: !29)
!100 = !DILocation(line: 11, column: 3, scope: !18)
