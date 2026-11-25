; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@bork = dso_local global [4 x [3 x i32]] [[3 x i32] [i32 1, i32 2, i32 3], [3 x i32] [i32 4, i32 5, i32 6], [3 x i32] [i32 7, i32 8, i32 9], [3 x i32] [i32 10, i32 11, i32 12]], align 16, !dbg !0
@bork2 = dso_local global [2 x [3 x [4 x i32]]] [[3 x [4 x i32]] [[4 x i32] [i32 1, i32 2, i32 3, i32 4], [4 x i32] [i32 5, i32 6, i32 7, i32 8], [4 x i32] [i32 9, i32 10, i32 11, i32 12]], [3 x [4 x i32]] [[4 x i32] [i32 13, i32 14, i32 15, i32 16], [4 x i32] [i32 17, i32 18, i32 19, i32 20], [4 x i32] [i32 21, i32 22, i32 23, i32 24]]], align 16, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local void @function(i16 noundef signext %0, ptr noundef %1) #0 !dbg !26 {
  %3 = alloca i16, align 2
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !39
    #dbg_declare(ptr %3, !35, !DIExpression(), !41)
  store ptr %1, ptr %4, align 8, !tbaa !42
    #dbg_declare(ptr %4, !36, !DIExpression(), !45)
  %7 = load i16, ptr %3, align 2, !dbg !46, !tbaa !39
  %8 = zext i16 %7 to i64
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !47
    #dbg_declare(ptr %5, !37, !DIExpression(), !48)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !47
    #dbg_declare(ptr %6, !38, !DIExpression(), !49)
  store i32 0, ptr %5, align 4, !dbg !50, !tbaa !52
  br label %9, !dbg !53

9:                                                ; preds = %42, %2
  %10 = load i32, ptr %5, align 4, !dbg !54, !tbaa !52
  %11 = icmp slt i32 %10, 4, !dbg !56
  br i1 %11, label %12, label %45, !dbg !57

12:                                               ; preds = %9
  store i32 0, ptr %6, align 4, !dbg !58, !tbaa !52
  br label %13, !dbg !60

13:                                               ; preds = %38, %12
  %14 = load i32, ptr %6, align 4, !dbg !61, !tbaa !52
  %15 = load i16, ptr %3, align 2, !dbg !63, !tbaa !39
  %16 = sext i16 %15 to i32, !dbg !63
  %17 = icmp slt i32 %14, %16, !dbg !64
  br i1 %17, label %18, label %41, !dbg !65

18:                                               ; preds = %13
  %19 = load i32, ptr %5, align 4, !dbg !66, !tbaa !52
  %20 = sext i32 %19 to i64, !dbg !68
  %21 = getelementptr inbounds [4 x [3 x i32]], ptr @bork, i64 0, i64 %20, !dbg !68
  %22 = load i32, ptr %6, align 4, !dbg !69, !tbaa !52
  %23 = sext i32 %22 to i64, !dbg !68
  %24 = getelementptr inbounds [3 x i32], ptr %21, i64 0, i64 %23, !dbg !68
  %25 = load i32, ptr %24, align 4, !dbg !68, !tbaa !52
  %26 = load ptr, ptr %4, align 8, !dbg !70, !tbaa !42
  %27 = load i32, ptr %5, align 4, !dbg !71, !tbaa !52
  %28 = sext i32 %27 to i64, !dbg !70
  %29 = mul nsw i64 %28, %8, !dbg !70
  %30 = getelementptr inbounds i32, ptr %26, i64 %29, !dbg !70
  %31 = load i32, ptr %6, align 4, !dbg !72, !tbaa !52
  %32 = sext i32 %31 to i64, !dbg !70
  %33 = getelementptr inbounds i32, ptr %30, i64 %32, !dbg !70
  %34 = load i32, ptr %33, align 4, !dbg !70, !tbaa !52
  %35 = icmp ne i32 %25, %34, !dbg !73
  br i1 %35, label %36, label %37, !dbg !74

36:                                               ; preds = %18
  call void @abort() #4, !dbg !75
  unreachable, !dbg !75

37:                                               ; preds = %18
  br label %38, !dbg !76

38:                                               ; preds = %37
  %39 = load i32, ptr %6, align 4, !dbg !77, !tbaa !52
  %40 = add nsw i32 %39, 1, !dbg !78
  store i32 %40, ptr %6, align 4, !dbg !79, !tbaa !52
  br label %13, !dbg !80, !llvm.loop !81

41:                                               ; preds = %13
  br label %42, !dbg !85

42:                                               ; preds = %41
  %43 = load i32, ptr %5, align 4, !dbg !86, !tbaa !52
  %44 = add nsw i32 %43, 1, !dbg !87
  store i32 %44, ptr %5, align 4, !dbg !88, !tbaa !52
  br label %9, !dbg !89, !llvm.loop !90

45:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !93
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !93
  ret void, !dbg !94
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: noreturn nounwind
declare void @abort() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @test() #0 !dbg !95 {
  call void @function(i16 noundef signext 3, ptr noundef @bork), !dbg !98
  ret void, !dbg !99
}

; Function Attrs: nounwind uwtable
define dso_local void @function2(i16 noundef signext %0, i16 noundef signext %1, ptr noundef %2) #0 !dbg !100 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i16 %0, ptr %4, align 2, !tbaa !39
    #dbg_declare(ptr %4, !107, !DIExpression(), !113)
  store i16 %1, ptr %5, align 2, !tbaa !39
    #dbg_declare(ptr %5, !108, !DIExpression(), !114)
  store ptr %2, ptr %6, align 8, !tbaa !42
    #dbg_declare(ptr %6, !109, !DIExpression(), !115)
  %10 = load i16, ptr %4, align 2, !dbg !116, !tbaa !39
  %11 = zext i16 %10 to i64
  %12 = load i16, ptr %5, align 2, !dbg !117, !tbaa !39
  %13 = zext i16 %12 to i64
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !118
    #dbg_declare(ptr %7, !110, !DIExpression(), !119)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !118
    #dbg_declare(ptr %8, !111, !DIExpression(), !120)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !118
    #dbg_declare(ptr %9, !112, !DIExpression(), !121)
  store i32 0, ptr %7, align 4, !dbg !122, !tbaa !52
  br label %14, !dbg !124

14:                                               ; preds = %65, %3
  %15 = load i32, ptr %7, align 4, !dbg !125, !tbaa !52
  %16 = icmp slt i32 %15, 2, !dbg !127
  br i1 %16, label %17, label %68, !dbg !128

17:                                               ; preds = %14
  store i32 0, ptr %8, align 4, !dbg !129, !tbaa !52
  br label %18, !dbg !131

18:                                               ; preds = %61, %17
  %19 = load i32, ptr %8, align 4, !dbg !132, !tbaa !52
  %20 = load i16, ptr %4, align 2, !dbg !134, !tbaa !39
  %21 = sext i16 %20 to i32, !dbg !134
  %22 = icmp slt i32 %19, %21, !dbg !135
  br i1 %22, label %23, label %64, !dbg !136

23:                                               ; preds = %18
  store i32 0, ptr %9, align 4, !dbg !137, !tbaa !52
  br label %24, !dbg !139

24:                                               ; preds = %57, %23
  %25 = load i32, ptr %9, align 4, !dbg !140, !tbaa !52
  %26 = load i16, ptr %5, align 2, !dbg !142, !tbaa !39
  %27 = sext i16 %26 to i32, !dbg !142
  %28 = icmp slt i32 %25, %27, !dbg !143
  br i1 %28, label %29, label %60, !dbg !144

29:                                               ; preds = %24
  %30 = load i32, ptr %7, align 4, !dbg !145, !tbaa !52
  %31 = sext i32 %30 to i64, !dbg !147
  %32 = getelementptr inbounds [2 x [3 x [4 x i32]]], ptr @bork2, i64 0, i64 %31, !dbg !147
  %33 = load i32, ptr %8, align 4, !dbg !148, !tbaa !52
  %34 = sext i32 %33 to i64, !dbg !147
  %35 = getelementptr inbounds [3 x [4 x i32]], ptr %32, i64 0, i64 %34, !dbg !147
  %36 = load i32, ptr %9, align 4, !dbg !149, !tbaa !52
  %37 = sext i32 %36 to i64, !dbg !147
  %38 = getelementptr inbounds [4 x i32], ptr %35, i64 0, i64 %37, !dbg !147
  %39 = load i32, ptr %38, align 4, !dbg !147, !tbaa !52
  %40 = load ptr, ptr %6, align 8, !dbg !150, !tbaa !42
  %41 = load i32, ptr %7, align 4, !dbg !151, !tbaa !52
  %42 = sext i32 %41 to i64, !dbg !150
  %43 = mul nuw i64 %11, %13, !dbg !150
  %44 = mul nsw i64 %42, %43, !dbg !150
  %45 = getelementptr inbounds i32, ptr %40, i64 %44, !dbg !150
  %46 = load i32, ptr %8, align 4, !dbg !152, !tbaa !52
  %47 = sext i32 %46 to i64, !dbg !150
  %48 = mul nsw i64 %47, %13, !dbg !150
  %49 = getelementptr inbounds i32, ptr %45, i64 %48, !dbg !150
  %50 = load i32, ptr %9, align 4, !dbg !153, !tbaa !52
  %51 = sext i32 %50 to i64, !dbg !150
  %52 = getelementptr inbounds i32, ptr %49, i64 %51, !dbg !150
  %53 = load i32, ptr %52, align 4, !dbg !150, !tbaa !52
  %54 = icmp ne i32 %39, %53, !dbg !154
  br i1 %54, label %55, label %56, !dbg !155

55:                                               ; preds = %29
  call void @abort() #4, !dbg !156
  unreachable, !dbg !156

56:                                               ; preds = %29
  br label %57, !dbg !157

57:                                               ; preds = %56
  %58 = load i32, ptr %9, align 4, !dbg !158, !tbaa !52
  %59 = add nsw i32 %58, 1, !dbg !159
  store i32 %59, ptr %9, align 4, !dbg !160, !tbaa !52
  br label %24, !dbg !161, !llvm.loop !162

60:                                               ; preds = %24
  br label %61, !dbg !165

61:                                               ; preds = %60
  %62 = load i32, ptr %8, align 4, !dbg !166, !tbaa !52
  %63 = add nsw i32 %62, 1, !dbg !167
  store i32 %63, ptr %8, align 4, !dbg !168, !tbaa !52
  br label %18, !dbg !169, !llvm.loop !170

64:                                               ; preds = %18
  br label %65, !dbg !173

65:                                               ; preds = %64
  %66 = load i32, ptr %7, align 4, !dbg !174, !tbaa !52
  %67 = add nsw i32 %66, 1, !dbg !175
  store i32 %67, ptr %7, align 4, !dbg !176, !tbaa !52
  br label %14, !dbg !177, !llvm.loop !178

68:                                               ; preds = %14
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !181
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !181
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !181
  ret void, !dbg !182
}

; Function Attrs: nounwind uwtable
define dso_local void @test2() #0 !dbg !183 {
  call void @function2(i16 noundef signext 3, i16 noundef signext 4, ptr noundef @bork2), !dbg !184
  ret void, !dbg !185
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !186 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(), !dbg !189
  call void @test2(), !dbg !190
  ret i32 0, !dbg !191
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }
attributes #4 = { noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "bork", scope: !2, file: !3, line: 4, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/vla.c", directory: ".", checksumkind: CSK_MD5, checksum: "f37adb0be6b70f32261e08a8183cdd9c")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "bork2", scope: !2, file: !3, line: 18, type: !7, isLocal: false, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 768, elements: !9)
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !{!10, !11, !12}
!10 = !DISubrange(count: 2)
!11 = !DISubrange(count: 3)
!12 = !DISubrange(count: 4)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 384, elements: !14)
!14 = !{!12, !11}
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = !{!22, !23, i64 0}
!22 = !{!"__libc_errno", !23, i64 0}
!23 = !{!"int", !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C/C++ TBAA"}
!26 = distinct !DISubprogram(name: "function", scope: !3, file: !3, line: 5, type: !27, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !34, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{null, !29, !30}
!29 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, elements: !32)
!32 = !{!33}
!33 = !DISubrange(count: -1)
!34 = !{!35, !36, !37, !38}
!35 = !DILocalVariable(name: "width", arg: 1, scope: !26, file: !3, line: 5, type: !29)
!36 = !DILocalVariable(name: "data", arg: 2, scope: !26, file: !3, line: 5, type: !30)
!37 = !DILocalVariable(name: "i", scope: !26, file: !3, line: 6, type: !8)
!38 = !DILocalVariable(name: "j", scope: !26, file: !3, line: 6, type: !8)
!39 = !{!40, !40, i64 0}
!40 = !{!"short", !24, i64 0}
!41 = !DILocation(line: 5, column: 21, scope: !26)
!42 = !{!43, !43, i64 0}
!43 = !{!"p1 int", !44, i64 0}
!44 = !{!"any pointer", !24, i64 0}
!45 = !DILocation(line: 5, column: 32, scope: !26)
!46 = !DILocation(line: 5, column: 39, scope: !26)
!47 = !DILocation(line: 6, column: 3, scope: !26)
!48 = !DILocation(line: 6, column: 7, scope: !26)
!49 = !DILocation(line: 6, column: 9, scope: !26)
!50 = !DILocation(line: 7, column: 10, scope: !51, atomGroup: 1, atomRank: 1)
!51 = distinct !DILexicalBlock(scope: !26, file: !3, line: 7, column: 3)
!52 = !{!23, !23, i64 0}
!53 = !DILocation(line: 7, column: 8, scope: !51)
!54 = !DILocation(line: 7, column: 15, scope: !55)
!55 = distinct !DILexicalBlock(scope: !51, file: !3, line: 7, column: 3)
!56 = !DILocation(line: 7, column: 17, scope: !55, atomGroup: 2, atomRank: 1)
!57 = !DILocation(line: 7, column: 3, scope: !51, atomGroup: 3, atomRank: 1)
!58 = !DILocation(line: 8, column: 12, scope: !59, atomGroup: 4, atomRank: 1)
!59 = distinct !DILexicalBlock(scope: !55, file: !3, line: 8, column: 5)
!60 = !DILocation(line: 8, column: 10, scope: !59)
!61 = !DILocation(line: 8, column: 17, scope: !62)
!62 = distinct !DILexicalBlock(scope: !59, file: !3, line: 8, column: 5)
!63 = !DILocation(line: 8, column: 21, scope: !62)
!64 = !DILocation(line: 8, column: 19, scope: !62, atomGroup: 5, atomRank: 1)
!65 = !DILocation(line: 8, column: 5, scope: !59, atomGroup: 6, atomRank: 1)
!66 = !DILocation(line: 9, column: 16, scope: !67)
!67 = distinct !DILexicalBlock(scope: !62, file: !3, line: 9, column: 11)
!68 = !DILocation(line: 9, column: 11, scope: !67)
!69 = !DILocation(line: 9, column: 19, scope: !67)
!70 = !DILocation(line: 9, column: 25, scope: !67)
!71 = !DILocation(line: 9, column: 30, scope: !67)
!72 = !DILocation(line: 9, column: 33, scope: !67)
!73 = !DILocation(line: 9, column: 22, scope: !67, atomGroup: 7, atomRank: 2)
!74 = !DILocation(line: 9, column: 22, scope: !67, atomGroup: 7, atomRank: 1)
!75 = !DILocation(line: 10, column: 2, scope: !67)
!76 = !DILocation(line: 9, column: 34, scope: !67, atomGroup: 9, atomRank: 1)
!77 = !DILocation(line: 8, column: 29, scope: !62)
!78 = !DILocation(line: 8, column: 29, scope: !62, atomGroup: 8, atomRank: 2)
!79 = !DILocation(line: 8, column: 29, scope: !62, atomGroup: 8, atomRank: 1)
!80 = !DILocation(line: 8, column: 5, scope: !62)
!81 = distinct !{!81, !82, !83, !84}
!82 = !DILocation(line: 8, column: 5, scope: !59)
!83 = !DILocation(line: 10, column: 8, scope: !59)
!84 = !{!"llvm.loop.mustprogress"}
!85 = !DILocation(line: 10, column: 8, scope: !59, atomGroup: 11, atomRank: 1)
!86 = !DILocation(line: 7, column: 23, scope: !55)
!87 = !DILocation(line: 7, column: 23, scope: !55, atomGroup: 10, atomRank: 2)
!88 = !DILocation(line: 7, column: 23, scope: !55, atomGroup: 10, atomRank: 1)
!89 = !DILocation(line: 7, column: 3, scope: !55)
!90 = distinct !{!90, !91, !92, !84}
!91 = !DILocation(line: 7, column: 3, scope: !51)
!92 = !DILocation(line: 10, column: 8, scope: !51)
!93 = !DILocation(line: 11, column: 1, scope: !26)
!94 = !DILocation(line: 11, column: 1, scope: !26, atomGroup: 12, atomRank: 1)
!95 = distinct !DISubprogram(name: "test", scope: !3, file: !3, line: 14, type: !96, scopeLine: 14, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!96 = !DISubroutineType(types: !97)
!97 = !{null}
!98 = !DILocation(line: 15, column: 6, scope: !95)
!99 = !DILocation(line: 16, column: 1, scope: !95, atomGroup: 1, atomRank: 1)
!100 = distinct !DISubprogram(name: "function2", scope: !3, file: !3, line: 19, type: !101, scopeLine: 19, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !106, keyInstructions: true)
!101 = !DISubroutineType(types: !102)
!102 = !{null, !29, !29, !103}
!103 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !104, size: 64)
!104 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, elements: !105)
!105 = !{!33, !33}
!106 = !{!107, !108, !109, !110, !111, !112}
!107 = !DILocalVariable(name: "width", arg: 1, scope: !100, file: !3, line: 19, type: !29)
!108 = !DILocalVariable(name: "width2", arg: 2, scope: !100, file: !3, line: 19, type: !29)
!109 = !DILocalVariable(name: "data", arg: 3, scope: !100, file: !3, line: 19, type: !103)
!110 = !DILocalVariable(name: "i", scope: !100, file: !3, line: 20, type: !8)
!111 = !DILocalVariable(name: "j", scope: !100, file: !3, line: 20, type: !8)
!112 = !DILocalVariable(name: "k", scope: !100, file: !3, line: 20, type: !8)
!113 = !DILocation(line: 19, column: 22, scope: !100)
!114 = !DILocation(line: 19, column: 35, scope: !100)
!115 = !DILocation(line: 19, column: 47, scope: !100)
!116 = !DILocation(line: 19, column: 54, scope: !100)
!117 = !DILocation(line: 19, column: 61, scope: !100)
!118 = !DILocation(line: 20, column: 3, scope: !100)
!119 = !DILocation(line: 20, column: 7, scope: !100)
!120 = !DILocation(line: 20, column: 9, scope: !100)
!121 = !DILocation(line: 20, column: 11, scope: !100)
!122 = !DILocation(line: 21, column: 10, scope: !123, atomGroup: 1, atomRank: 1)
!123 = distinct !DILexicalBlock(scope: !100, file: !3, line: 21, column: 3)
!124 = !DILocation(line: 21, column: 8, scope: !123)
!125 = !DILocation(line: 21, column: 15, scope: !126)
!126 = distinct !DILexicalBlock(scope: !123, file: !3, line: 21, column: 3)
!127 = !DILocation(line: 21, column: 17, scope: !126, atomGroup: 2, atomRank: 1)
!128 = !DILocation(line: 21, column: 3, scope: !123, atomGroup: 3, atomRank: 1)
!129 = !DILocation(line: 22, column: 12, scope: !130, atomGroup: 4, atomRank: 1)
!130 = distinct !DILexicalBlock(scope: !126, file: !3, line: 22, column: 5)
!131 = !DILocation(line: 22, column: 10, scope: !130)
!132 = !DILocation(line: 22, column: 17, scope: !133)
!133 = distinct !DILexicalBlock(scope: !130, file: !3, line: 22, column: 5)
!134 = !DILocation(line: 22, column: 21, scope: !133)
!135 = !DILocation(line: 22, column: 19, scope: !133, atomGroup: 5, atomRank: 1)
!136 = !DILocation(line: 22, column: 5, scope: !130, atomGroup: 6, atomRank: 1)
!137 = !DILocation(line: 23, column: 14, scope: !138, atomGroup: 7, atomRank: 1)
!138 = distinct !DILexicalBlock(scope: !133, file: !3, line: 23, column: 7)
!139 = !DILocation(line: 23, column: 12, scope: !138)
!140 = !DILocation(line: 23, column: 19, scope: !141)
!141 = distinct !DILexicalBlock(scope: !138, file: !3, line: 23, column: 7)
!142 = !DILocation(line: 23, column: 23, scope: !141)
!143 = !DILocation(line: 23, column: 21, scope: !141, atomGroup: 8, atomRank: 1)
!144 = !DILocation(line: 23, column: 7, scope: !138, atomGroup: 9, atomRank: 1)
!145 = !DILocation(line: 24, column: 19, scope: !146)
!146 = distinct !DILexicalBlock(scope: !141, file: !3, line: 24, column: 13)
!147 = !DILocation(line: 24, column: 13, scope: !146)
!148 = !DILocation(line: 24, column: 22, scope: !146)
!149 = !DILocation(line: 24, column: 25, scope: !146)
!150 = !DILocation(line: 24, column: 31, scope: !146)
!151 = !DILocation(line: 24, column: 36, scope: !146)
!152 = !DILocation(line: 24, column: 39, scope: !146)
!153 = !DILocation(line: 24, column: 42, scope: !146)
!154 = !DILocation(line: 24, column: 28, scope: !146, atomGroup: 10, atomRank: 2)
!155 = !DILocation(line: 24, column: 28, scope: !146, atomGroup: 10, atomRank: 1)
!156 = !DILocation(line: 25, column: 11, scope: !146)
!157 = !DILocation(line: 24, column: 43, scope: !146, atomGroup: 12, atomRank: 1)
!158 = !DILocation(line: 23, column: 32, scope: !141)
!159 = !DILocation(line: 23, column: 32, scope: !141, atomGroup: 11, atomRank: 2)
!160 = !DILocation(line: 23, column: 32, scope: !141, atomGroup: 11, atomRank: 1)
!161 = !DILocation(line: 23, column: 7, scope: !141)
!162 = distinct !{!162, !163, !164, !84}
!163 = !DILocation(line: 23, column: 7, scope: !138)
!164 = !DILocation(line: 25, column: 17, scope: !138)
!165 = !DILocation(line: 25, column: 17, scope: !138, atomGroup: 14, atomRank: 1)
!166 = !DILocation(line: 22, column: 29, scope: !133)
!167 = !DILocation(line: 22, column: 29, scope: !133, atomGroup: 13, atomRank: 2)
!168 = !DILocation(line: 22, column: 29, scope: !133, atomGroup: 13, atomRank: 1)
!169 = !DILocation(line: 22, column: 5, scope: !133)
!170 = distinct !{!170, !171, !172, !84}
!171 = !DILocation(line: 22, column: 5, scope: !130)
!172 = !DILocation(line: 25, column: 17, scope: !130)
!173 = !DILocation(line: 25, column: 17, scope: !130, atomGroup: 16, atomRank: 1)
!174 = !DILocation(line: 21, column: 23, scope: !126)
!175 = !DILocation(line: 21, column: 23, scope: !126, atomGroup: 15, atomRank: 2)
!176 = !DILocation(line: 21, column: 23, scope: !126, atomGroup: 15, atomRank: 1)
!177 = !DILocation(line: 21, column: 3, scope: !126)
!178 = distinct !{!178, !179, !180, !84}
!179 = !DILocation(line: 21, column: 3, scope: !123)
!180 = !DILocation(line: 25, column: 17, scope: !123)
!181 = !DILocation(line: 26, column: 1, scope: !100)
!182 = !DILocation(line: 26, column: 1, scope: !100, atomGroup: 17, atomRank: 1)
!183 = distinct !DISubprogram(name: "test2", scope: !3, file: !3, line: 29, type: !96, scopeLine: 29, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!184 = !DILocation(line: 30, column: 6, scope: !183)
!185 = !DILocation(line: 31, column: 1, scope: !183, atomGroup: 1, atomRank: 1)
!186 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 32, type: !187, scopeLine: 32, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!187 = !DISubroutineType(types: !188)
!188 = !{!8}
!189 = !DILocation(line: 33, column: 3, scope: !186)
!190 = !DILocation(line: 34, column: 3, scope: !186)
!191 = !DILocation(line: 35, column: 3, scope: !186, atomGroup: 1, atomRank: 1)
