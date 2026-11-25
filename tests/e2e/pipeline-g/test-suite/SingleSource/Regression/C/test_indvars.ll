; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/test_indvars.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/test_indvars.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/test_indvars.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [18 x i8] c"Checksum = %.0lf\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca [100 x [200 x i32]], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !34
    #dbg_declare(ptr %2, !25, !DIExpression(), !35)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !34
    #dbg_declare(ptr %3, !30, !DIExpression(), !36)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !34
    #dbg_declare(ptr %4, !31, !DIExpression(), !37)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !38
    #dbg_declare(ptr %5, !32, !DIExpression(), !39)
  store double 0.000000e+00, ptr %5, align 8, !dbg !40, !tbaa !41
  store i32 0, ptr %3, align 4, !dbg !43, !tbaa !45
  br label %6, !dbg !46

6:                                                ; preds = %24, %0
  %7 = load i32, ptr %3, align 4, !dbg !47, !tbaa !45
  %8 = icmp slt i32 %7, 100, !dbg !49
  br i1 %8, label %9, label %27, !dbg !50

9:                                                ; preds = %6
  store i32 0, ptr %4, align 4, !dbg !51, !tbaa !45
  br label %10, !dbg !53

10:                                               ; preds = %20, %9
  %11 = load i32, ptr %4, align 4, !dbg !54, !tbaa !45
  %12 = icmp slt i32 %11, 200, !dbg !56
  br i1 %12, label %13, label %23, !dbg !57

13:                                               ; preds = %10
  %14 = load i32, ptr %3, align 4, !dbg !58, !tbaa !45
  %15 = sext i32 %14 to i64, !dbg !59
  %16 = getelementptr inbounds [100 x [200 x i32]], ptr %2, i64 0, i64 %15, !dbg !59
  %17 = load i32, ptr %4, align 4, !dbg !60, !tbaa !45
  %18 = sext i32 %17 to i64, !dbg !59
  %19 = getelementptr inbounds [200 x i32], ptr %16, i64 0, i64 %18, !dbg !59
  store i32 0, ptr %19, align 4, !dbg !61, !tbaa !45
  br label %20, !dbg !62

20:                                               ; preds = %13
  %21 = load i32, ptr %4, align 4, !dbg !63, !tbaa !45
  %22 = add nsw i32 %21, 1, !dbg !64
  store i32 %22, ptr %4, align 4, !dbg !65, !tbaa !45
  br label %10, !dbg !66, !llvm.loop !67

23:                                               ; preds = %10
  br label %24, !dbg !71

24:                                               ; preds = %23
  %25 = load i32, ptr %3, align 4, !dbg !72, !tbaa !45
  %26 = add nsw i32 %25, 2, !dbg !73
  store i32 %26, ptr %3, align 4, !dbg !74, !tbaa !45
  br label %6, !dbg !75, !llvm.loop !76

27:                                               ; preds = %6
  %28 = getelementptr inbounds [100 x [200 x i32]], ptr %2, i64 0, i64 0, !dbg !79
  %29 = getelementptr inbounds [200 x i32], ptr %28, i64 0, i64 0, !dbg !79
  %30 = getelementptr inbounds [100 x [200 x i32]], ptr %2, i64 0, i64 0, !dbg !80
  call void @test_indvars(ptr noundef %29, ptr noundef %30), !dbg !81
  store i32 0, ptr %3, align 4, !dbg !82, !tbaa !45
  br label %31, !dbg !84

31:                                               ; preds = %53, %27
  %32 = load i32, ptr %3, align 4, !dbg !85, !tbaa !45
  %33 = icmp slt i32 %32, 100, !dbg !87
  br i1 %33, label %34, label %56, !dbg !88

34:                                               ; preds = %31
  store i32 0, ptr %4, align 4, !dbg !89, !tbaa !45
  br label %35, !dbg !91

35:                                               ; preds = %49, %34
  %36 = load i32, ptr %4, align 4, !dbg !92, !tbaa !45
  %37 = icmp slt i32 %36, 200, !dbg !94
  br i1 %37, label %38, label %52, !dbg !95

38:                                               ; preds = %35
  %39 = load i32, ptr %3, align 4, !dbg !96, !tbaa !45
  %40 = sext i32 %39 to i64, !dbg !97
  %41 = getelementptr inbounds [100 x [200 x i32]], ptr %2, i64 0, i64 %40, !dbg !97
  %42 = load i32, ptr %4, align 4, !dbg !98, !tbaa !45
  %43 = sext i32 %42 to i64, !dbg !97
  %44 = getelementptr inbounds [200 x i32], ptr %41, i64 0, i64 %43, !dbg !97
  %45 = load i32, ptr %44, align 4, !dbg !97, !tbaa !45
  %46 = sitofp i32 %45 to double, !dbg !97
  %47 = load double, ptr %5, align 8, !dbg !99, !tbaa !41
  %48 = fadd double %47, %46, !dbg !100
  store double %48, ptr %5, align 8, !dbg !101, !tbaa !41
  br label %49, !dbg !102

49:                                               ; preds = %38
  %50 = load i32, ptr %4, align 4, !dbg !103, !tbaa !45
  %51 = add nsw i32 %50, 1, !dbg !104
  store i32 %51, ptr %4, align 4, !dbg !105, !tbaa !45
  br label %35, !dbg !106, !llvm.loop !107

52:                                               ; preds = %35
  br label %53, !dbg !110

53:                                               ; preds = %52
  %54 = load i32, ptr %3, align 4, !dbg !111, !tbaa !45
  %55 = add nsw i32 %54, 2, !dbg !112
  store i32 %55, ptr %3, align 4, !dbg !113, !tbaa !45
  br label %31, !dbg !114, !llvm.loop !115

56:                                               ; preds = %31
  %57 = load double, ptr %5, align 8, !dbg !118, !tbaa !41
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %57), !dbg !119
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !120
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !120
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !120
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !120
  ret i32 0, !dbg !121
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @test_indvars(ptr noundef %0, ptr noundef %1) #0 !dbg !122 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !135
    #dbg_declare(ptr %3, !130, !DIExpression(), !138)
  store ptr %1, ptr %4, align 8, !tbaa !135
    #dbg_declare(ptr %4, !131, !DIExpression(), !139)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !140
    #dbg_declare(ptr %5, !132, !DIExpression(), !141)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !140
    #dbg_declare(ptr %6, !134, !DIExpression(), !142)
  %7 = load ptr, ptr %4, align 8, !dbg !143, !tbaa !135
  %8 = getelementptr inbounds [200 x i32], ptr %7, i64 3, !dbg !143
  %9 = getelementptr inbounds [200 x i32], ptr %8, i64 0, i64 6, !dbg !143
  store i32 12345, ptr %9, align 4, !dbg !144, !tbaa !45
  %10 = load ptr, ptr %3, align 8, !dbg !145, !tbaa !135
  %11 = getelementptr inbounds i32, ptr %10, i64 1, !dbg !145
  store i32 12345, ptr %11, align 4, !dbg !146, !tbaa !45
  store i32 0, ptr %5, align 4, !dbg !147, !tbaa !45
  br label %12, !dbg !149

12:                                               ; preds = %21, %2
  %13 = load i32, ptr %5, align 4, !dbg !150, !tbaa !45
  %14 = icmp ult i32 %13, 100, !dbg !152
  br i1 %14, label %15, label %24, !dbg !153

15:                                               ; preds = %12
  %16 = load i32, ptr %5, align 4, !dbg !154, !tbaa !45
  %17 = load ptr, ptr %3, align 8, !dbg !155, !tbaa !135
  %18 = load i32, ptr %5, align 4, !dbg !156, !tbaa !45
  %19 = zext i32 %18 to i64, !dbg !155
  %20 = getelementptr inbounds nuw i32, ptr %17, i64 %19, !dbg !155
  store i32 %16, ptr %20, align 4, !dbg !157, !tbaa !45
  br label %21, !dbg !158

21:                                               ; preds = %15
  %22 = load i32, ptr %5, align 4, !dbg !159, !tbaa !45
  %23 = add i32 %22, 2, !dbg !160
  store i32 %23, ptr %5, align 4, !dbg !161, !tbaa !45
  br label %12, !dbg !162, !llvm.loop !163

24:                                               ; preds = %12
  store i32 3, ptr %5, align 4, !dbg !166, !tbaa !45
  br label %25, !dbg !168

25:                                               ; preds = %35, %24
  %26 = load i32, ptr %5, align 4, !dbg !169, !tbaa !45
  %27 = icmp ult i32 %26, 103, !dbg !171
  br i1 %27, label %28, label %38, !dbg !172

28:                                               ; preds = %25
  %29 = load i32, ptr %5, align 4, !dbg !173, !tbaa !45
  %30 = add i32 %29, 4, !dbg !174
  %31 = load ptr, ptr %3, align 8, !dbg !175, !tbaa !135
  %32 = load i32, ptr %5, align 4, !dbg !176, !tbaa !45
  %33 = zext i32 %32 to i64, !dbg !175
  %34 = getelementptr inbounds nuw i32, ptr %31, i64 %33, !dbg !175
  store i32 %30, ptr %34, align 4, !dbg !177, !tbaa !45
  br label %35, !dbg !178

35:                                               ; preds = %28
  %36 = load i32, ptr %5, align 4, !dbg !179, !tbaa !45
  %37 = add i32 %36, 1, !dbg !180
  store i32 %37, ptr %5, align 4, !dbg !181, !tbaa !45
  br label %25, !dbg !182, !llvm.loop !183

38:                                               ; preds = %25
  store i32 13, ptr %5, align 4, !dbg !186, !tbaa !45
  br label %39, !dbg !188

39:                                               ; preds = %67, %38
  %40 = load i32, ptr %5, align 4, !dbg !189, !tbaa !45
  %41 = icmp ult i32 %40, 100, !dbg !191
  br i1 %41, label %42, label %70, !dbg !192

42:                                               ; preds = %39
  store i32 0, ptr %6, align 4, !dbg !193, !tbaa !45
  br label %43, !dbg !195

43:                                               ; preds = %63, %42
  %44 = load i32, ptr %6, align 4, !dbg !196, !tbaa !45
  %45 = icmp ult i32 %44, 100, !dbg !198
  br i1 %45, label %46, label %66, !dbg !199

46:                                               ; preds = %43
  %47 = load ptr, ptr %4, align 8, !dbg !200, !tbaa !135
  %48 = load i32, ptr %5, align 4, !dbg !201, !tbaa !45
  %49 = zext i32 %48 to i64, !dbg !200
  %50 = getelementptr inbounds nuw [200 x i32], ptr %47, i64 %49, !dbg !200
  %51 = load i32, ptr %5, align 4, !dbg !202, !tbaa !45
  %52 = zext i32 %51 to i64, !dbg !200
  %53 = getelementptr inbounds nuw [200 x i32], ptr %50, i64 0, i64 %52, !dbg !200
  %54 = load i32, ptr %53, align 4, !dbg !203, !tbaa !45
  %55 = load ptr, ptr %4, align 8, !dbg !204, !tbaa !135
  %56 = load i32, ptr %5, align 4, !dbg !205, !tbaa !45
  %57 = zext i32 %56 to i64, !dbg !204
  %58 = getelementptr inbounds nuw [200 x i32], ptr %55, i64 %57, !dbg !204
  %59 = load i32, ptr %6, align 4, !dbg !206, !tbaa !45
  %60 = udiv i32 %59, 3, !dbg !207
  %61 = zext i32 %60 to i64, !dbg !204
  %62 = getelementptr inbounds nuw [200 x i32], ptr %58, i64 0, i64 %61, !dbg !204
  store i32 %54, ptr %62, align 4, !dbg !208, !tbaa !45
  br label %63, !dbg !209

63:                                               ; preds = %46
  %64 = load i32, ptr %6, align 4, !dbg !210, !tbaa !45
  %65 = add i32 %64, 3, !dbg !211
  store i32 %65, ptr %6, align 4, !dbg !212, !tbaa !45
  br label %43, !dbg !213, !llvm.loop !214

66:                                               ; preds = %43
  br label %67, !dbg !217

67:                                               ; preds = %66
  %68 = load i32, ptr %5, align 4, !dbg !218, !tbaa !45
  %69 = add i32 %68, 1, !dbg !219
  store i32 %69, ptr %5, align 4, !dbg !220, !tbaa !45
  br label %39, !dbg !221, !llvm.loop !222

70:                                               ; preds = %39
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !225
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !225
  ret void, !dbg !226
}

declare !dbg !227 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 33, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/test_indvars.c", directory: ".", checksumkind: CSK_MD5, checksum: "4f6335af0c469633846928987be14ec5")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 18)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 20, type: !21, scopeLine: 20, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !30, !31, !32}
!25 = !DILocalVariable(name: "Array", scope: !20, file: !2, line: 21, type: !26)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 640000, elements: !27)
!27 = !{!28, !29}
!28 = !DISubrange(count: 100)
!29 = !DISubrange(count: 200)
!30 = !DILocalVariable(name: "i", scope: !20, file: !2, line: 21, type: !23)
!31 = !DILocalVariable(name: "j", scope: !20, file: !2, line: 21, type: !23)
!32 = !DILocalVariable(name: "sum", scope: !20, file: !2, line: 22, type: !33)
!33 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!34 = !DILocation(line: 21, column: 3, scope: !20)
!35 = !DILocation(line: 21, column: 7, scope: !20)
!36 = !DILocation(line: 21, column: 24, scope: !20)
!37 = !DILocation(line: 21, column: 27, scope: !20)
!38 = !DILocation(line: 22, column: 3, scope: !20)
!39 = !DILocation(line: 22, column: 10, scope: !20)
!40 = !DILocation(line: 22, column: 10, scope: !20, atomGroup: 1, atomRank: 1)
!41 = !{!42, !42, i64 0}
!42 = !{!"double", !18, i64 0}
!43 = !DILocation(line: 24, column: 9, scope: !44, atomGroup: 2, atomRank: 1)
!44 = distinct !DILexicalBlock(scope: !20, file: !2, line: 24, column: 3)
!45 = !{!17, !17, i64 0}
!46 = !DILocation(line: 24, column: 8, scope: !44)
!47 = !DILocation(line: 24, column: 13, scope: !48)
!48 = distinct !DILexicalBlock(scope: !44, file: !2, line: 24, column: 3)
!49 = !DILocation(line: 24, column: 15, scope: !48, atomGroup: 3, atomRank: 1)
!50 = !DILocation(line: 24, column: 3, scope: !44, atomGroup: 4, atomRank: 1)
!51 = !DILocation(line: 25, column: 11, scope: !52, atomGroup: 5, atomRank: 1)
!52 = distinct !DILexicalBlock(scope: !48, file: !2, line: 25, column: 5)
!53 = !DILocation(line: 25, column: 10, scope: !52)
!54 = !DILocation(line: 25, column: 15, scope: !55)
!55 = distinct !DILexicalBlock(scope: !52, file: !2, line: 25, column: 5)
!56 = !DILocation(line: 25, column: 17, scope: !55, atomGroup: 6, atomRank: 1)
!57 = !DILocation(line: 25, column: 5, scope: !52, atomGroup: 7, atomRank: 1)
!58 = !DILocation(line: 26, column: 13, scope: !55)
!59 = !DILocation(line: 26, column: 7, scope: !55)
!60 = !DILocation(line: 26, column: 16, scope: !55)
!61 = !DILocation(line: 26, column: 19, scope: !55, atomGroup: 8, atomRank: 1)
!62 = !DILocation(line: 26, column: 7, scope: !55, atomGroup: 10, atomRank: 1)
!63 = !DILocation(line: 25, column: 25, scope: !55)
!64 = !DILocation(line: 25, column: 25, scope: !55, atomGroup: 9, atomRank: 2)
!65 = !DILocation(line: 25, column: 25, scope: !55, atomGroup: 9, atomRank: 1)
!66 = !DILocation(line: 25, column: 5, scope: !55)
!67 = distinct !{!67, !68, !69, !70}
!68 = !DILocation(line: 25, column: 5, scope: !52)
!69 = !DILocation(line: 26, column: 21, scope: !52)
!70 = !{!"llvm.loop.mustprogress"}
!71 = !DILocation(line: 26, column: 21, scope: !52, atomGroup: 12, atomRank: 1)
!72 = !DILocation(line: 24, column: 23, scope: !48)
!73 = !DILocation(line: 24, column: 23, scope: !48, atomGroup: 11, atomRank: 2)
!74 = !DILocation(line: 24, column: 23, scope: !48, atomGroup: 11, atomRank: 1)
!75 = !DILocation(line: 24, column: 3, scope: !48)
!76 = distinct !{!76, !77, !78, !70}
!77 = !DILocation(line: 24, column: 3, scope: !44)
!78 = !DILocation(line: 26, column: 21, scope: !44)
!79 = !DILocation(line: 27, column: 16, scope: !20)
!80 = !DILocation(line: 27, column: 26, scope: !20)
!81 = !DILocation(line: 27, column: 3, scope: !20)
!82 = !DILocation(line: 29, column: 9, scope: !83, atomGroup: 13, atomRank: 1)
!83 = distinct !DILexicalBlock(scope: !20, file: !2, line: 29, column: 3)
!84 = !DILocation(line: 29, column: 8, scope: !83)
!85 = !DILocation(line: 29, column: 13, scope: !86)
!86 = distinct !DILexicalBlock(scope: !83, file: !2, line: 29, column: 3)
!87 = !DILocation(line: 29, column: 15, scope: !86, atomGroup: 14, atomRank: 1)
!88 = !DILocation(line: 29, column: 3, scope: !83, atomGroup: 15, atomRank: 1)
!89 = !DILocation(line: 30, column: 11, scope: !90, atomGroup: 16, atomRank: 1)
!90 = distinct !DILexicalBlock(scope: !86, file: !2, line: 30, column: 5)
!91 = !DILocation(line: 30, column: 10, scope: !90)
!92 = !DILocation(line: 30, column: 15, scope: !93)
!93 = distinct !DILexicalBlock(scope: !90, file: !2, line: 30, column: 5)
!94 = !DILocation(line: 30, column: 17, scope: !93, atomGroup: 17, atomRank: 1)
!95 = !DILocation(line: 30, column: 5, scope: !90, atomGroup: 18, atomRank: 1)
!96 = !DILocation(line: 31, column: 20, scope: !93)
!97 = !DILocation(line: 31, column: 14, scope: !93)
!98 = !DILocation(line: 31, column: 23, scope: !93)
!99 = !DILocation(line: 31, column: 11, scope: !93)
!100 = !DILocation(line: 31, column: 11, scope: !93, atomGroup: 19, atomRank: 2)
!101 = !DILocation(line: 31, column: 11, scope: !93, atomGroup: 19, atomRank: 1)
!102 = !DILocation(line: 31, column: 7, scope: !93, atomGroup: 21, atomRank: 1)
!103 = !DILocation(line: 30, column: 25, scope: !93)
!104 = !DILocation(line: 30, column: 25, scope: !93, atomGroup: 20, atomRank: 2)
!105 = !DILocation(line: 30, column: 25, scope: !93, atomGroup: 20, atomRank: 1)
!106 = !DILocation(line: 30, column: 5, scope: !93)
!107 = distinct !{!107, !108, !109, !70}
!108 = !DILocation(line: 30, column: 5, scope: !90)
!109 = !DILocation(line: 31, column: 24, scope: !90)
!110 = !DILocation(line: 31, column: 24, scope: !90, atomGroup: 23, atomRank: 1)
!111 = !DILocation(line: 29, column: 23, scope: !86)
!112 = !DILocation(line: 29, column: 23, scope: !86, atomGroup: 22, atomRank: 2)
!113 = !DILocation(line: 29, column: 23, scope: !86, atomGroup: 22, atomRank: 1)
!114 = !DILocation(line: 29, column: 3, scope: !86)
!115 = distinct !{!115, !116, !117, !70}
!116 = !DILocation(line: 29, column: 3, scope: !83)
!117 = !DILocation(line: 31, column: 24, scope: !83)
!118 = !DILocation(line: 33, column: 32, scope: !20)
!119 = !DILocation(line: 33, column: 3, scope: !20)
!120 = !DILocation(line: 36, column: 1, scope: !20)
!121 = !DILocation(line: 35, column: 3, scope: !20, atomGroup: 25, atomRank: 1)
!122 = distinct !DISubprogram(name: "test_indvars", scope: !2, file: !2, line: 4, type: !123, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !129, keyInstructions: true)
!123 = !DISubroutineType(types: !124)
!124 = !{null, !125, !126}
!125 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!126 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !127, size: 64)
!127 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 6400, elements: !128)
!128 = !{!29}
!129 = !{!130, !131, !132, !134}
!130 = !DILocalVariable(name: "Array1", arg: 1, scope: !122, file: !2, line: 4, type: !125)
!131 = !DILocalVariable(name: "Array2", arg: 2, scope: !122, file: !2, line: 4, type: !126)
!132 = !DILocalVariable(name: "i", scope: !122, file: !2, line: 5, type: !133)
!133 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!134 = !DILocalVariable(name: "j", scope: !122, file: !2, line: 5, type: !133)
!135 = !{!136, !136, i64 0}
!136 = !{!"p1 int", !137, i64 0}
!137 = !{!"any pointer", !18, i64 0}
!138 = !DILocation(line: 4, column: 31, scope: !122)
!139 = !DILocation(line: 4, column: 43, scope: !122)
!140 = !DILocation(line: 5, column: 3, scope: !122)
!141 = !DILocation(line: 5, column: 12, scope: !122)
!142 = !DILocation(line: 5, column: 15, scope: !122)
!143 = !DILocation(line: 6, column: 15, scope: !122)
!144 = !DILocation(line: 6, column: 28, scope: !122, atomGroup: 2, atomRank: 1)
!145 = !DILocation(line: 6, column: 3, scope: !122)
!146 = !DILocation(line: 6, column: 13, scope: !122, atomGroup: 1, atomRank: 1)
!147 = !DILocation(line: 8, column: 10, scope: !148, atomGroup: 3, atomRank: 1)
!148 = distinct !DILexicalBlock(scope: !122, file: !2, line: 8, column: 3)
!149 = !DILocation(line: 8, column: 8, scope: !148)
!150 = !DILocation(line: 8, column: 15, scope: !151)
!151 = distinct !DILexicalBlock(scope: !148, file: !2, line: 8, column: 3)
!152 = !DILocation(line: 8, column: 17, scope: !151, atomGroup: 4, atomRank: 1)
!153 = !DILocation(line: 8, column: 3, scope: !148, atomGroup: 5, atomRank: 1)
!154 = !DILocation(line: 9, column: 17, scope: !151, atomGroup: 6, atomRank: 2)
!155 = !DILocation(line: 9, column: 5, scope: !151)
!156 = !DILocation(line: 9, column: 12, scope: !151)
!157 = !DILocation(line: 9, column: 15, scope: !151, atomGroup: 6, atomRank: 1)
!158 = !DILocation(line: 9, column: 5, scope: !151, atomGroup: 8, atomRank: 1)
!159 = !DILocation(line: 8, column: 25, scope: !151)
!160 = !DILocation(line: 8, column: 25, scope: !151, atomGroup: 7, atomRank: 2)
!161 = !DILocation(line: 8, column: 25, scope: !151, atomGroup: 7, atomRank: 1)
!162 = !DILocation(line: 8, column: 3, scope: !151)
!163 = distinct !{!163, !164, !165, !70}
!164 = !DILocation(line: 8, column: 3, scope: !148)
!165 = !DILocation(line: 9, column: 17, scope: !148)
!166 = !DILocation(line: 11, column: 10, scope: !167, atomGroup: 9, atomRank: 1)
!167 = distinct !DILexicalBlock(scope: !122, file: !2, line: 11, column: 3)
!168 = !DILocation(line: 11, column: 8, scope: !167)
!169 = !DILocation(line: 11, column: 15, scope: !170)
!170 = distinct !DILexicalBlock(scope: !167, file: !2, line: 11, column: 3)
!171 = !DILocation(line: 11, column: 17, scope: !170, atomGroup: 10, atomRank: 1)
!172 = !DILocation(line: 11, column: 3, scope: !167, atomGroup: 11, atomRank: 1)
!173 = !DILocation(line: 12, column: 17, scope: !170)
!174 = !DILocation(line: 12, column: 18, scope: !170, atomGroup: 12, atomRank: 2)
!175 = !DILocation(line: 12, column: 5, scope: !170)
!176 = !DILocation(line: 12, column: 12, scope: !170)
!177 = !DILocation(line: 12, column: 15, scope: !170, atomGroup: 12, atomRank: 1)
!178 = !DILocation(line: 12, column: 5, scope: !170, atomGroup: 14, atomRank: 1)
!179 = !DILocation(line: 11, column: 25, scope: !170)
!180 = !DILocation(line: 11, column: 25, scope: !170, atomGroup: 13, atomRank: 2)
!181 = !DILocation(line: 11, column: 25, scope: !170, atomGroup: 13, atomRank: 1)
!182 = !DILocation(line: 11, column: 3, scope: !170)
!183 = distinct !{!183, !184, !185, !70}
!184 = !DILocation(line: 11, column: 3, scope: !167)
!185 = !DILocation(line: 12, column: 19, scope: !167)
!186 = !DILocation(line: 14, column: 10, scope: !187, atomGroup: 15, atomRank: 1)
!187 = distinct !DILexicalBlock(scope: !122, file: !2, line: 14, column: 3)
!188 = !DILocation(line: 14, column: 8, scope: !187)
!189 = !DILocation(line: 14, column: 16, scope: !190)
!190 = distinct !DILexicalBlock(scope: !187, file: !2, line: 14, column: 3)
!191 = !DILocation(line: 14, column: 18, scope: !190, atomGroup: 16, atomRank: 1)
!192 = !DILocation(line: 14, column: 3, scope: !187, atomGroup: 17, atomRank: 1)
!193 = !DILocation(line: 15, column: 12, scope: !194, atomGroup: 18, atomRank: 1)
!194 = distinct !DILexicalBlock(scope: !190, file: !2, line: 15, column: 5)
!195 = !DILocation(line: 15, column: 10, scope: !194)
!196 = !DILocation(line: 15, column: 17, scope: !197)
!197 = distinct !DILexicalBlock(scope: !194, file: !2, line: 15, column: 5)
!198 = !DILocation(line: 15, column: 19, scope: !197, atomGroup: 19, atomRank: 1)
!199 = !DILocation(line: 15, column: 5, scope: !194, atomGroup: 20, atomRank: 1)
!200 = !DILocation(line: 16, column: 24, scope: !197)
!201 = !DILocation(line: 16, column: 31, scope: !197)
!202 = !DILocation(line: 16, column: 34, scope: !197)
!203 = !DILocation(line: 16, column: 24, scope: !197, atomGroup: 21, atomRank: 2)
!204 = !DILocation(line: 16, column: 7, scope: !197)
!205 = !DILocation(line: 16, column: 14, scope: !197)
!206 = !DILocation(line: 16, column: 17, scope: !197)
!207 = !DILocation(line: 16, column: 18, scope: !197)
!208 = !DILocation(line: 16, column: 22, scope: !197, atomGroup: 21, atomRank: 1)
!209 = !DILocation(line: 16, column: 7, scope: !197, atomGroup: 23, atomRank: 1)
!210 = !DILocation(line: 15, column: 27, scope: !197)
!211 = !DILocation(line: 15, column: 27, scope: !197, atomGroup: 22, atomRank: 2)
!212 = !DILocation(line: 15, column: 27, scope: !197, atomGroup: 22, atomRank: 1)
!213 = !DILocation(line: 15, column: 5, scope: !197)
!214 = distinct !{!214, !215, !216, !70}
!215 = !DILocation(line: 15, column: 5, scope: !194)
!216 = !DILocation(line: 16, column: 35, scope: !194)
!217 = !DILocation(line: 16, column: 35, scope: !194, atomGroup: 25, atomRank: 1)
!218 = !DILocation(line: 14, column: 26, scope: !190)
!219 = !DILocation(line: 14, column: 26, scope: !190, atomGroup: 24, atomRank: 2)
!220 = !DILocation(line: 14, column: 26, scope: !190, atomGroup: 24, atomRank: 1)
!221 = !DILocation(line: 14, column: 3, scope: !190)
!222 = distinct !{!222, !223, !224, !70}
!223 = !DILocation(line: 14, column: 3, scope: !187)
!224 = !DILocation(line: 16, column: 35, scope: !187)
!225 = !DILocation(line: 17, column: 1, scope: !122)
!226 = !DILocation(line: 17, column: 1, scope: !122, atomGroup: 26, atomRank: 1)
!227 = !DISubprogram(name: "printf", scope: !228, file: !228, line: 370, type: !229, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!228 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!229 = !DISubroutineType(types: !230)
!230 = !{!23, !231, null}
!231 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !232)
!232 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !233, size: 64)
!233 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
