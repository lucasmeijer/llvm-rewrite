; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"x = %d (0x%x)\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [23 x i8] c"test_1(x) = %d (0x%x)\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [23 x i8] c"test_2(x) = %d (0x%x)\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test_1(i32 noundef %0) #0 !dbg !27 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !33
    #dbg_declare(ptr %2, !32, !DIExpression(), !34)
  %3 = load i32, ptr %2, align 4, !dbg !35, !tbaa !33
  %4 = icmp sle i32 %3, -2147483648, !dbg !37
  br i1 %4, label %5, label %6, !dbg !38

5:                                                ; preds = %1
  store i32 -2147483647, ptr %2, align 4, !dbg !39, !tbaa !33
  br label %6, !dbg !40

6:                                                ; preds = %5, %1
  %7 = load i32, ptr %2, align 4, !dbg !41, !tbaa !33
  ret i32 %7, !dbg !42
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test_2(i32 noundef %0) #0 !dbg !43 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !33
    #dbg_declare(ptr %2, !45, !DIExpression(), !46)
  %3 = load i32, ptr %2, align 4, !dbg !47, !tbaa !33
  %4 = icmp sge i32 -2147483648, %3, !dbg !49
  br i1 %4, label %5, label %6, !dbg !50

5:                                                ; preds = %1
  store i32 -2147483647, ptr %2, align 4, !dbg !51, !tbaa !33
  br label %6, !dbg !52

6:                                                ; preds = %5, %1
  %7 = load i32, ptr %2, align 4, !dbg !53, !tbaa !33
  ret i32 %7, !dbg !54
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #1 !dbg !55 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !62
    #dbg_declare(ptr %2, !59, !DIExpression(), !63)
  store i32 37, ptr %2, align 4, !dbg !64, !tbaa !33
  %5 = load i32, ptr %2, align 4, !dbg !65, !tbaa !33
  %6 = load i32, ptr %2, align 4, !dbg !66, !tbaa !33
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5, i32 noundef %6), !dbg !67
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !68
    #dbg_declare(ptr %3, !60, !DIExpression(), !69)
  %8 = load i32, ptr %2, align 4, !dbg !70, !tbaa !33
  %9 = call i32 @test_1(i32 noundef %8), !dbg !71
  store i32 %9, ptr %3, align 4, !dbg !72, !tbaa !33
  %10 = load i32, ptr %3, align 4, !dbg !73, !tbaa !33
  %11 = load i32, ptr %3, align 4, !dbg !74, !tbaa !33
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %10, i32 noundef %11), !dbg !75
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !76
    #dbg_declare(ptr %4, !61, !DIExpression(), !77)
  %13 = load i32, ptr %2, align 4, !dbg !78, !tbaa !33
  %14 = call i32 @test_2(i32 noundef %13), !dbg !79
  store i32 %14, ptr %4, align 4, !dbg !80, !tbaa !33
  %15 = load i32, ptr %4, align 4, !dbg !81, !tbaa !33
  %16 = load i32, ptr %4, align 4, !dbg !82, !tbaa !33
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %15, i32 noundef %16), !dbg !83
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !84
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !84
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !84
  ret i32 0, !dbg !85
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

declare !dbg !86 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/compare.c", directory: ".", checksumkind: CSK_MD5, checksum: "360bfc2b957be3ab193521df5977a4bc")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 28, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 23)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 31, type: !9, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !15, splitDebugInlining: false, nameTableKind: None)
!15 = !{!0, !7, !12}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "test_1", scope: !2, file: !2, line: 7, type: !28, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30, !30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32}
!32 = !DILocalVariable(name: "ly", arg: 1, scope: !27, file: !2, line: 7, type: !30)
!33 = !{!24, !24, i64 0}
!34 = !DILocation(line: 7, column: 16, scope: !27)
!35 = !DILocation(line: 8, column: 7, scope: !36)
!36 = distinct !DILexicalBlock(scope: !27, file: !2, line: 8, column: 7)
!37 = !DILocation(line: 8, column: 10, scope: !36, atomGroup: 1, atomRank: 2)
!38 = !DILocation(line: 8, column: 10, scope: !36, atomGroup: 1, atomRank: 1)
!39 = !DILocation(line: 9, column: 8, scope: !36, atomGroup: 2, atomRank: 1)
!40 = !DILocation(line: 9, column: 5, scope: !36)
!41 = !DILocation(line: 11, column: 10, scope: !27, atomGroup: 3, atomRank: 2)
!42 = !DILocation(line: 11, column: 3, scope: !27, atomGroup: 3, atomRank: 1)
!43 = distinct !DISubprogram(name: "test_2", scope: !2, file: !2, line: 15, type: !28, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !44, keyInstructions: true)
!44 = !{!45}
!45 = !DILocalVariable(name: "ly", arg: 1, scope: !43, file: !2, line: 15, type: !30)
!46 = !DILocation(line: 15, column: 16, scope: !43)
!47 = !DILocation(line: 16, column: 20, scope: !48)
!48 = distinct !DILexicalBlock(scope: !43, file: !2, line: 16, column: 7)
!49 = !DILocation(line: 16, column: 17, scope: !48, atomGroup: 1, atomRank: 2)
!50 = !DILocation(line: 16, column: 17, scope: !48, atomGroup: 1, atomRank: 1)
!51 = !DILocation(line: 17, column: 8, scope: !48, atomGroup: 2, atomRank: 1)
!52 = !DILocation(line: 17, column: 5, scope: !48)
!53 = !DILocation(line: 19, column: 10, scope: !43, atomGroup: 3, atomRank: 2)
!54 = !DILocation(line: 19, column: 3, scope: !43, atomGroup: 3, atomRank: 1)
!55 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 22, type: !56, scopeLine: 22, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !58, keyInstructions: true)
!56 = !DISubroutineType(types: !57)
!57 = !{!30}
!58 = !{!59, !60, !61}
!59 = !DILocalVariable(name: "x", scope: !55, file: !2, line: 23, type: !30)
!60 = !DILocalVariable(name: "r1", scope: !55, file: !2, line: 27, type: !30)
!61 = !DILocalVariable(name: "r2", scope: !55, file: !2, line: 30, type: !30)
!62 = !DILocation(line: 23, column: 3, scope: !55)
!63 = !DILocation(line: 23, column: 7, scope: !55)
!64 = !DILocation(line: 23, column: 7, scope: !55, atomGroup: 1, atomRank: 1)
!65 = !DILocation(line: 25, column: 30, scope: !55)
!66 = !DILocation(line: 25, column: 33, scope: !55)
!67 = !DILocation(line: 25, column: 3, scope: !55)
!68 = !DILocation(line: 27, column: 3, scope: !55)
!69 = !DILocation(line: 27, column: 7, scope: !55)
!70 = !DILocation(line: 27, column: 19, scope: !55)
!71 = !DILocation(line: 27, column: 12, scope: !55, atomGroup: 2, atomRank: 2)
!72 = !DILocation(line: 27, column: 7, scope: !55, atomGroup: 2, atomRank: 1)
!73 = !DILocation(line: 28, column: 38, scope: !55)
!74 = !DILocation(line: 28, column: 42, scope: !55)
!75 = !DILocation(line: 28, column: 3, scope: !55)
!76 = !DILocation(line: 30, column: 3, scope: !55)
!77 = !DILocation(line: 30, column: 7, scope: !55)
!78 = !DILocation(line: 30, column: 19, scope: !55)
!79 = !DILocation(line: 30, column: 12, scope: !55, atomGroup: 3, atomRank: 2)
!80 = !DILocation(line: 30, column: 7, scope: !55, atomGroup: 3, atomRank: 1)
!81 = !DILocation(line: 31, column: 38, scope: !55)
!82 = !DILocation(line: 31, column: 42, scope: !55)
!83 = !DILocation(line: 31, column: 3, scope: !55)
!84 = !DILocation(line: 34, column: 1, scope: !55)
!85 = !DILocation(line: 33, column: 3, scope: !55, atomGroup: 5, atomRank: 1)
!86 = !DISubprogram(name: "printf", scope: !87, file: !87, line: 370, type: !88, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!87 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!88 = !DISubroutineType(types: !89)
!89 = !{!30, !90, null}
!90 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !91)
!91 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !92, size: 64)
!92 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
