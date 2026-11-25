; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
    #dbg_declare(ptr %3, !23, !DIExpression(), !24)
  store i32 0, ptr %3, align 4, !dbg !24
  store i32 0, ptr %2, align 4, !dbg !25
  br label %4, !dbg !27

4:                                                ; preds = %12, %0
  %5 = load i32, ptr %2, align 4, !dbg !28
  %6 = icmp slt i32 %5, 10000, !dbg !30
  br i1 %6, label %7, label %15, !dbg !31

7:                                                ; preds = %4
  %8 = load i32, ptr %2, align 4, !dbg !32
  %9 = call i32 @Callee(i32 noundef %8), !dbg !33
  %10 = load i32, ptr %3, align 4, !dbg !34
  %11 = add nsw i32 %10, %9, !dbg !34
  store i32 %11, ptr %3, align 4, !dbg !34
  br label %12, !dbg !35

12:                                               ; preds = %7
  %13 = load i32, ptr %2, align 4, !dbg !36
  %14 = add nsw i32 %13, 1, !dbg !36
  store i32 %14, ptr %2, align 4, !dbg !36
  br label %4, !dbg !37, !llvm.loop !38

15:                                               ; preds = %4
  %16 = load i32, ptr %3, align 4, !dbg !41
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %16), !dbg !42
  ret i32 0, !dbg !43
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @Callee(i32 noundef %0) #0 !dbg !44 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !47, !DIExpression(), !48)
  %5 = load i32, ptr %3, align 4, !dbg !49
  %6 = icmp ne i32 %5, 0, !dbg !51
  br i1 %6, label %7, label %16, !dbg !51

7:                                                ; preds = %1
    #dbg_declare(ptr %4, !52, !DIExpression(), !55)
  %8 = alloca i8, i64 1000, align 16, !dbg !56
  store ptr %8, ptr %4, align 8, !dbg !55
  %9 = load ptr, ptr %4, align 8, !dbg !57
  %10 = load i32, ptr %3, align 4, !dbg !58
  %11 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef %9, ptr noundef @.str, i32 noundef %10) #3, !dbg !59
  %12 = load ptr, ptr %4, align 8, !dbg !60
  %13 = getelementptr inbounds i8, ptr %12, i64 0, !dbg !60
  %14 = load i8, ptr %13, align 1, !dbg !60
  %15 = sext i8 %14 to i32, !dbg !60
  store i32 %15, ptr %2, align 4, !dbg !61
  br label %17, !dbg !61

16:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !62
  br label %17, !dbg !62

17:                                               ; preds = %16, %7
  %18 = load i32, ptr %2, align 4, !dbg !63
  ret i32 %18, !dbg !63
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind
declare i32 @sprintf(ptr noundef, ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c", directory: ".", checksumkind: CSK_MD5, checksum: "6938b5c6cbbcba249ac63b1c2ac5ad05")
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
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 20, type: !17, scopeLine: 20, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "i", scope: !16, file: !2, line: 21, type: !19)
!22 = !DILocation(line: 21, column: 7, scope: !16)
!23 = !DILocalVariable(name: "j", scope: !16, file: !2, line: 21, type: !19)
!24 = !DILocation(line: 21, column: 10, scope: !16)
!25 = !DILocation(line: 22, column: 10, scope: !26)
!26 = distinct !DILexicalBlock(scope: !16, file: !2, line: 22, column: 3)
!27 = !DILocation(line: 22, column: 8, scope: !26)
!28 = !DILocation(line: 22, column: 15, scope: !29)
!29 = distinct !DILexicalBlock(scope: !26, file: !2, line: 22, column: 3)
!30 = !DILocation(line: 22, column: 17, scope: !29)
!31 = !DILocation(line: 22, column: 3, scope: !26)
!32 = !DILocation(line: 23, column: 17, scope: !29)
!33 = !DILocation(line: 23, column: 10, scope: !29)
!34 = !DILocation(line: 23, column: 7, scope: !29)
!35 = !DILocation(line: 23, column: 5, scope: !29)
!36 = !DILocation(line: 22, column: 26, scope: !29)
!37 = !DILocation(line: 22, column: 3, scope: !29)
!38 = distinct !{!38, !31, !39, !40}
!39 = !DILocation(line: 23, column: 18, scope: !26)
!40 = !{!"llvm.loop.mustprogress"}
!41 = !DILocation(line: 24, column: 18, scope: !16)
!42 = !DILocation(line: 24, column: 3, scope: !16)
!43 = !DILocation(line: 25, column: 3, scope: !16)
!44 = distinct !DISubprogram(name: "Callee", scope: !2, file: !2, line: 11, type: !45, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!45 = !DISubroutineType(types: !46)
!46 = !{!19, !19}
!47 = !DILocalVariable(name: "i", arg: 1, scope: !44, file: !2, line: 11, type: !19)
!48 = !DILocation(line: 11, column: 23, scope: !44)
!49 = !DILocation(line: 12, column: 7, scope: !50)
!50 = distinct !DILexicalBlock(scope: !44, file: !2, line: 12, column: 7)
!51 = !DILocation(line: 12, column: 9, scope: !50)
!52 = !DILocalVariable(name: "X", scope: !53, file: !2, line: 13, type: !54)
!53 = distinct !DILexicalBlock(scope: !50, file: !2, line: 12, column: 15)
!54 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!55 = !DILocation(line: 13, column: 11, scope: !53)
!56 = !DILocation(line: 13, column: 15, scope: !53)
!57 = !DILocation(line: 14, column: 13, scope: !53)
!58 = !DILocation(line: 14, column: 24, scope: !53)
!59 = !DILocation(line: 14, column: 5, scope: !53)
!60 = !DILocation(line: 15, column: 12, scope: !53)
!61 = !DILocation(line: 15, column: 5, scope: !53)
!62 = !DILocation(line: 17, column: 3, scope: !44)
!63 = !DILocation(line: 18, column: 1, scope: !44)
