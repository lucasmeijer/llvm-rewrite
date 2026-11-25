; @source: tests/e2e/src/float/conversions.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/conversions.c'
source_filename = "tests/e2e/src/float/conversions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%lld %lld %.3f %.3f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [9 x i8] c"%u %llu\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [21 x i8] c"%.1f %.1f %.1f %.1f\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [16 x i8] c"%.1f %.1f %.1f\0A\00", align 1, !dbg !14

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !38 {
  %1 = alloca i32, align 4
  %2 = alloca [7 x double], align 16
  %3 = alloca i32, align 4
  %4 = alloca double, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i8, align 1
  %9 = alloca i8, align 1
  %10 = alloca i16, align 2
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !60
    #dbg_declare(ptr %2, !43, !DIExpression(), !61)
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 56, i1 false), !dbg !62
  %11 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 1, !dbg !61
  store double -5.000000e-01, ptr %11, align 8, !dbg !62
  %12 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 2, !dbg !61
  store double 1.500000e+00, ptr %12, align 16, !dbg !62
  %13 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 3, !dbg !61
  store double -2.750000e+00, ptr %13, align 8, !dbg !62
  %14 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 4, !dbg !61
  store double f0x40FE240C9FBE76C9, ptr %14, align 16, !dbg !62
  %15 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 5, !dbg !61
  store double f0x41EFFFFFFFE00000, ptr %15, align 8, !dbg !62
  %16 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 6, !dbg !61
  store double f0xC1E0000000000000, ptr %16, align 16, !dbg !62
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !63
    #dbg_declare(ptr %3, !47, !DIExpression(), !64)
  store i32 0, ptr %3, align 4, !dbg !65, !tbaa !66
  br label %17, !dbg !63

17:                                               ; preds = %46, %0
  %18 = load i32, ptr %3, align 4, !dbg !67, !tbaa !66
  %19 = icmp slt i32 %18, 7, !dbg !68
  br i1 %19, label %21, label %20, !dbg !69

20:                                               ; preds = %17
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !70
  br label %49

21:                                               ; preds = %17
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !71
    #dbg_declare(ptr %4, !49, !DIExpression(), !72)
  %22 = load i32, ptr %3, align 4, !dbg !73, !tbaa !66
  %23 = sext i32 %22 to i64, !dbg !74
  %24 = getelementptr inbounds [7 x double], ptr %2, i64 0, i64 %23, !dbg !74
  %25 = load double, ptr %24, align 8, !dbg !75, !tbaa !76
  store double %25, ptr %4, align 8, !dbg !78, !tbaa !76
  %26 = load double, ptr %4, align 8, !dbg !79, !tbaa !76
  %27 = fptosi double %26 to i64, !dbg !80
  %28 = load double, ptr %4, align 8, !dbg !81, !tbaa !76
  %29 = fptosi double %28 to i64, !dbg !82
  %30 = load double, ptr %4, align 8, !dbg !83, !tbaa !76
  %31 = fptrunc double %30 to float, !dbg !84
  %32 = fpext float %31 to double, !dbg !84
  %33 = load double, ptr %4, align 8, !dbg !85, !tbaa !76
  %34 = fptrunc double %33 to float, !dbg !86
  %35 = fpext float %34 to double, !dbg !87
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %27, i64 noundef %29, double noundef %32, double noundef %35), !dbg !88
  %37 = load double, ptr %4, align 8, !dbg !89, !tbaa !76
  %38 = fcmp oge double %37, 0.000000e+00, !dbg !91
  br i1 %38, label %39, label %45, !dbg !92

39:                                               ; preds = %21
  %40 = load double, ptr %4, align 8, !dbg !93, !tbaa !76
  %41 = fptoui double %40 to i32, !dbg !94
  %42 = load double, ptr %4, align 8, !dbg !95, !tbaa !76
  %43 = fptoui double %42 to i64, !dbg !96
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %41, i64 noundef %43), !dbg !97
  br label %45, !dbg !97

45:                                               ; preds = %39, %21
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !98
  br label %46, !dbg !99

46:                                               ; preds = %45
  %47 = load i32, ptr %3, align 4, !dbg !100, !tbaa !66
  %48 = add nsw i32 %47, 1, !dbg !101
  store i32 %48, ptr %3, align 4, !dbg !102, !tbaa !66
  br label %17, !dbg !70, !llvm.loop !103

49:                                               ; preds = %20
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !107
    #dbg_declare(ptr %5, !52, !DIExpression(), !108)
  store i64 -1, ptr %5, align 8, !dbg !109, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !112
    #dbg_declare(ptr %6, !53, !DIExpression(), !113)
  store i64 -9007199254740993, ptr %6, align 8, !dbg !114, !tbaa !110
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !115
    #dbg_declare(ptr %7, !54, !DIExpression(), !116)
  store i32 -1, ptr %7, align 4, !dbg !117, !tbaa !66
  %50 = load i64, ptr %5, align 8, !dbg !118, !tbaa !110
  %51 = uitofp i64 %50 to double, !dbg !119
  %52 = load i64, ptr %6, align 8, !dbg !120, !tbaa !110
  %53 = sitofp i64 %52 to double, !dbg !121
  %54 = load i32, ptr %7, align 4, !dbg !122, !tbaa !66
  %55 = uitofp i32 %54 to double, !dbg !123
  %56 = load i64, ptr %5, align 8, !dbg !124, !tbaa !110
  %57 = uitofp i64 %56 to float, !dbg !125
  %58 = fpext float %57 to double, !dbg !125
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %51, double noundef %53, double noundef %55, double noundef %58), !dbg !126
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !127
    #dbg_declare(ptr %8, !55, !DIExpression(), !128)
  store i8 -7, ptr %8, align 1, !dbg !129, !tbaa !130
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !131
    #dbg_declare(ptr %9, !56, !DIExpression(), !132)
  store i8 -6, ptr %9, align 1, !dbg !133, !tbaa !130
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !134
    #dbg_declare(ptr %10, !58, !DIExpression(), !135)
  store i16 -1234, ptr %10, align 2, !dbg !136, !tbaa !137
  %60 = load i8, ptr %8, align 1, !dbg !139, !tbaa !130
  %61 = sitofp i8 %60 to double, !dbg !140
  %62 = load i8, ptr %9, align 1, !dbg !141, !tbaa !130
  %63 = uitofp i8 %62 to float, !dbg !142
  %64 = fpext float %63 to double, !dbg !142
  %65 = load i16, ptr %10, align 2, !dbg !143, !tbaa !137
  %66 = sitofp i16 %65 to double, !dbg !144
  %67 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %61, double noundef %64, double noundef %66), !dbg !145
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !146
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !146
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !146
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !146
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !146
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !146
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !146
  ret i32 0, !dbg !147
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

declare !dbg !148 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!19}
!llvm.module.flags = !{!27, !28, !29, !30, !31}
!llvm.ident = !{!32}
!llvm.errno.tbaa = !{!33}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/conversions.c", directory: ".", checksumkind: CSK_MD5, checksum: "5f36a573fa6db7300d44adc030f65bea")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 21)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 9)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 16)
!19 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !20, globals: !26, splitDebugInlining: false, nameTableKind: None)
!20 = !{!21, !22, !23, !24, !25}
!21 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!22 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!23 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!24 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!25 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!26 = !{!0, !7, !12, !14}
!27 = !{i32 7, !"Dwarf Version", i32 5}
!28 = !{i32 2, !"Debug Info Version", i32 3}
!29 = !{i32 8, !"PIC Level", i32 2}
!30 = !{i32 7, !"PIE Level", i32 2}
!31 = !{i32 7, !"uwtable", i32 2}
!32 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!33 = !{!34, !35, i64 0}
!34 = !{!"__libc_errno", !35, i64 0}
!35 = !{!"int", !36, i64 0}
!36 = !{!"omnipotent char", !37, i64 0}
!37 = !{!"Simple C/C++ TBAA"}
!38 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !39, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !19, retainedNodes: !42, keyInstructions: true)
!39 = !DISubroutineType(types: !40)
!40 = !{!41}
!41 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!42 = !{!43, !47, !49, !52, !53, !54, !55, !56, !58}
!43 = !DILocalVariable(name: "ds", scope: !38, file: !2, line: 3, type: !44)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 448, elements: !45)
!45 = !{!46}
!46 = !DISubrange(count: 7)
!47 = !DILocalVariable(name: "i", scope: !48, file: !2, line: 4, type: !41)
!48 = distinct !DILexicalBlock(scope: !38, file: !2, line: 4, column: 3)
!49 = !DILocalVariable(name: "d", scope: !50, file: !2, line: 5, type: !23)
!50 = distinct !DILexicalBlock(scope: !51, file: !2, line: 4, column: 31)
!51 = distinct !DILexicalBlock(scope: !48, file: !2, line: 4, column: 3)
!52 = !DILocalVariable(name: "big", scope: !38, file: !2, line: 9, type: !25)
!53 = !DILocalVariable(name: "neg", scope: !38, file: !2, line: 10, type: !21)
!54 = !DILocalVariable(name: "u", scope: !38, file: !2, line: 11, type: !24)
!55 = !DILocalVariable(name: "c", scope: !38, file: !2, line: 13, type: !4)
!56 = !DILocalVariable(name: "uc", scope: !38, file: !2, line: 13, type: !57)
!57 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!58 = !DILocalVariable(name: "s", scope: !38, file: !2, line: 13, type: !59)
!59 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!60 = !DILocation(line: 3, column: 3, scope: !38)
!61 = !DILocation(line: 3, column: 10, scope: !38)
!62 = !DILocation(line: 3, column: 10, scope: !38, atomGroup: 1, atomRank: 1)
!63 = !DILocation(line: 4, column: 8, scope: !48)
!64 = !DILocation(line: 4, column: 12, scope: !48)
!65 = !DILocation(line: 4, column: 12, scope: !48, atomGroup: 2, atomRank: 1)
!66 = !{!35, !35, i64 0}
!67 = !DILocation(line: 4, column: 19, scope: !51)
!68 = !DILocation(line: 4, column: 21, scope: !51, atomGroup: 3, atomRank: 1)
!69 = !DILocation(line: 4, column: 3, scope: !48, atomGroup: 4, atomRank: 1)
!70 = !DILocation(line: 4, column: 3, scope: !51)
!71 = !DILocation(line: 5, column: 5, scope: !50)
!72 = !DILocation(line: 5, column: 12, scope: !50)
!73 = !DILocation(line: 5, column: 19, scope: !50)
!74 = !DILocation(line: 5, column: 16, scope: !50)
!75 = !DILocation(line: 5, column: 16, scope: !50, atomGroup: 5, atomRank: 2)
!76 = !{!77, !77, i64 0}
!77 = !{!"double", !36, i64 0}
!78 = !DILocation(line: 5, column: 12, scope: !50, atomGroup: 5, atomRank: 1)
!79 = !DILocation(line: 6, column: 48, scope: !50)
!80 = !DILocation(line: 6, column: 37, scope: !50)
!81 = !DILocation(line: 6, column: 62, scope: !50)
!82 = !DILocation(line: 6, column: 51, scope: !50)
!83 = !DILocation(line: 6, column: 72, scope: !50)
!84 = !DILocation(line: 6, column: 65, scope: !50)
!85 = !DILocation(line: 6, column: 90, scope: !50)
!86 = !DILocation(line: 6, column: 83, scope: !50)
!87 = !DILocation(line: 6, column: 75, scope: !50)
!88 = !DILocation(line: 6, column: 5, scope: !50)
!89 = !DILocation(line: 7, column: 9, scope: !90)
!90 = distinct !DILexicalBlock(scope: !50, file: !2, line: 7, column: 9)
!91 = !DILocation(line: 7, column: 11, scope: !90, atomGroup: 6, atomRank: 2)
!92 = !DILocation(line: 7, column: 11, scope: !90, atomGroup: 6, atomRank: 1)
!93 = !DILocation(line: 7, column: 47, scope: !90)
!94 = !DILocation(line: 7, column: 37, scope: !90)
!95 = !DILocation(line: 7, column: 70, scope: !90)
!96 = !DILocation(line: 7, column: 50, scope: !90)
!97 = !DILocation(line: 7, column: 17, scope: !90)
!98 = !DILocation(line: 8, column: 3, scope: !51)
!99 = !DILocation(line: 8, column: 3, scope: !50, atomGroup: 8, atomRank: 1)
!100 = !DILocation(line: 4, column: 27, scope: !51)
!101 = !DILocation(line: 4, column: 27, scope: !51, atomGroup: 7, atomRank: 2)
!102 = !DILocation(line: 4, column: 27, scope: !51, atomGroup: 7, atomRank: 1)
!103 = distinct !{!103, !104, !105, !106}
!104 = !DILocation(line: 4, column: 3, scope: !48)
!105 = !DILocation(line: 8, column: 3, scope: !48)
!106 = !{!"llvm.loop.mustprogress"}
!107 = !DILocation(line: 9, column: 3, scope: !38)
!108 = !DILocation(line: 9, column: 22, scope: !38)
!109 = !DILocation(line: 9, column: 22, scope: !38, atomGroup: 9, atomRank: 1)
!110 = !{!111, !111, i64 0}
!111 = !{!"long long", !36, i64 0}
!112 = !DILocation(line: 10, column: 3, scope: !38)
!113 = !DILocation(line: 10, column: 13, scope: !38)
!114 = !DILocation(line: 10, column: 13, scope: !38, atomGroup: 10, atomRank: 1)
!115 = !DILocation(line: 11, column: 3, scope: !38)
!116 = !DILocation(line: 11, column: 12, scope: !38)
!117 = !DILocation(line: 11, column: 12, scope: !38, atomGroup: 11, atomRank: 1)
!118 = !DILocation(line: 12, column: 43, scope: !38)
!119 = !DILocation(line: 12, column: 35, scope: !38)
!120 = !DILocation(line: 12, column: 56, scope: !38)
!121 = !DILocation(line: 12, column: 48, scope: !38)
!122 = !DILocation(line: 12, column: 69, scope: !38)
!123 = !DILocation(line: 12, column: 61, scope: !38)
!124 = !DILocation(line: 12, column: 79, scope: !38)
!125 = !DILocation(line: 12, column: 72, scope: !38)
!126 = !DILocation(line: 12, column: 3, scope: !38)
!127 = !DILocation(line: 13, column: 3, scope: !38)
!128 = !DILocation(line: 13, column: 8, scope: !38)
!129 = !DILocation(line: 13, column: 8, scope: !38, atomGroup: 12, atomRank: 1)
!130 = !{!36, !36, i64 0}
!131 = !DILocation(line: 13, column: 16, scope: !38)
!132 = !DILocation(line: 13, column: 30, scope: !38)
!133 = !DILocation(line: 13, column: 30, scope: !38, atomGroup: 13, atomRank: 1)
!134 = !DILocation(line: 13, column: 40, scope: !38)
!135 = !DILocation(line: 13, column: 46, scope: !38)
!136 = !DILocation(line: 13, column: 46, scope: !38, atomGroup: 14, atomRank: 1)
!137 = !{!138, !138, i64 0}
!138 = !{!"short", !36, i64 0}
!139 = !DILocation(line: 14, column: 38, scope: !38)
!140 = !DILocation(line: 14, column: 30, scope: !38)
!141 = !DILocation(line: 14, column: 48, scope: !38)
!142 = !DILocation(line: 14, column: 41, scope: !38)
!143 = !DILocation(line: 14, column: 60, scope: !38)
!144 = !DILocation(line: 14, column: 52, scope: !38)
!145 = !DILocation(line: 14, column: 3, scope: !38)
!146 = !DILocation(line: 16, column: 1, scope: !38)
!147 = !DILocation(line: 15, column: 3, scope: !38, atomGroup: 16, atomRank: 1)
!148 = !DISubprogram(name: "printf", scope: !149, file: !149, line: 370, type: !150, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!149 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!150 = !DISubroutineType(types: !151)
!151 = !{!41, !152, null}
!152 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !153)
!153 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !154, size: 64)
!154 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
