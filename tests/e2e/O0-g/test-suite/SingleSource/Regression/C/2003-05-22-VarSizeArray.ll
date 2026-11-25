; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test(i32 noundef %0) #0 !dbg !16 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
  %5 = load i32, ptr %2, align 4, !dbg !23
  %6 = zext i32 %5 to i64, !dbg !24
  %7 = call ptr @llvm.stacksave.p0(), !dbg !24
  store ptr %7, ptr %3, align 8, !dbg !24
  %8 = alloca i32, i64 %6, align 16, !dbg !24
  store i64 %6, ptr %4, align 8, !dbg !24
    #dbg_declare(ptr %4, !25, !DIExpression(), !27)
    #dbg_declare(ptr %8, !28, !DIExpression(), !32)
  %9 = getelementptr inbounds i32, ptr %8, i64 2, !dbg !33
  store i32 0, ptr %9, align 8, !dbg !34
  %10 = getelementptr inbounds i32, ptr %8, i64 2, !dbg !35
  %11 = load i32, ptr %10, align 8, !dbg !35
  %12 = load ptr, ptr %3, align 8, !dbg !36
  call void @llvm.stackrestore.p0(ptr %12), !dbg !36
  ret i32 %11, !dbg !36
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !37 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @test(i32 noundef 4), !dbg !40
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2), !dbg !41
  ret i32 0, !dbg !42
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c", directory: ".", checksumkind: CSK_MD5, checksum: "490fa5b2eaef4866a65dbee0ce062f15")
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
!16 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "Num", arg: 1, scope: !16, file: !2, line: 3, type: !19)
!22 = !DILocation(line: 3, column: 14, scope: !16)
!23 = !DILocation(line: 4, column: 11, scope: !16)
!24 = !DILocation(line: 4, column: 3, scope: !16)
!25 = !DILocalVariable(name: "__vla_expr0", scope: !16, type: !26, flags: DIFlagArtificial)
!26 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!27 = !DILocation(line: 0, scope: !16)
!28 = !DILocalVariable(name: "Arr", scope: !16, file: !2, line: 4, type: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: !25)
!32 = !DILocation(line: 4, column: 7, scope: !16)
!33 = !DILocation(line: 5, column: 3, scope: !16)
!34 = !DILocation(line: 5, column: 10, scope: !16)
!35 = !DILocation(line: 6, column: 10, scope: !16)
!36 = !DILocation(line: 7, column: 1, scope: !16)
!37 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !38, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !7)
!38 = !DISubroutineType(types: !39)
!39 = !{!19}
!40 = !DILocation(line: 10, column: 18, scope: !37)
!41 = !DILocation(line: 10, column: 3, scope: !37)
!42 = !DILocation(line: 11, column: 3, scope: !37)
