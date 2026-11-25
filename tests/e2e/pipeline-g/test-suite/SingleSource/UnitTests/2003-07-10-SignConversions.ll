; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [39 x i8] c"%d %d --> unsigned: us = %d, us2 = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [39 x i8] c"%d %d -->   signed:  s = %d,  s2 = %d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [39 x i8] c"%d %d --> unsigned: uc = %d, uc2 = %d\0A\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [39 x i8] c"%d %d -->   signed: sc = %d, sc2 = %d\0A\00", align 1, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local zeroext i8 @getUC() #0 !dbg !31 {
  ret i8 -128, !dbg !34
}

; Function Attrs: nounwind uwtable
define dso_local signext i8 @getSC() #0 !dbg !35 {
  ret i8 -128, !dbg !38
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  %2 = alloca i8, align 1
  %3 = alloca i8, align 1
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  %8 = alloca i8, align 1
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i8, align 1
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !54
    #dbg_declare(ptr %2, !44, !DIExpression(), !55)
  %12 = call signext i8 @getSC(), !dbg !56
  store i8 %12, ptr %2, align 1, !dbg !57, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !59
    #dbg_declare(ptr %3, !45, !DIExpression(), !60)
  %13 = call zeroext i8 @getUC(), !dbg !61
  store i8 %13, ptr %3, align 1, !dbg !62, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !63
    #dbg_declare(ptr %4, !46, !DIExpression(), !64)
  %14 = load i8, ptr %2, align 1, !dbg !65, !tbaa !58
  %15 = sext i8 %14 to i16, !dbg !66
  store i16 %15, ptr %4, align 2, !dbg !67, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !70
    #dbg_declare(ptr %5, !47, !DIExpression(), !71)
  %16 = load i8, ptr %3, align 1, !dbg !72, !tbaa !58
  %17 = zext i8 %16 to i16, !dbg !73
  store i16 %17, ptr %5, align 2, !dbg !74, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !75
    #dbg_declare(ptr %6, !48, !DIExpression(), !76)
  %18 = load i8, ptr %2, align 1, !dbg !77, !tbaa !58
  %19 = sext i8 %18 to i16, !dbg !78
  store i16 %19, ptr %6, align 2, !dbg !79, !tbaa !68
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !80
    #dbg_declare(ptr %7, !49, !DIExpression(), !81)
  %20 = load i8, ptr %3, align 1, !dbg !82, !tbaa !58
  %21 = zext i8 %20 to i16, !dbg !83
  store i16 %21, ptr %7, align 2, !dbg !84, !tbaa !68
  %22 = load i8, ptr %2, align 1, !dbg !85, !tbaa !58
  %23 = sext i8 %22 to i32, !dbg !85
  %24 = load i8, ptr %3, align 1, !dbg !86, !tbaa !58
  %25 = zext i8 %24 to i32, !dbg !86
  %26 = load i16, ptr %4, align 2, !dbg !87, !tbaa !68
  %27 = zext i16 %26 to i32, !dbg !87
  %28 = load i16, ptr %5, align 2, !dbg !88, !tbaa !68
  %29 = zext i16 %28 to i32, !dbg !88
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, i32 noundef %25, i32 noundef %27, i32 noundef %29), !dbg !89
  %31 = load i8, ptr %2, align 1, !dbg !90, !tbaa !58
  %32 = sext i8 %31 to i32, !dbg !90
  %33 = load i8, ptr %3, align 1, !dbg !91, !tbaa !58
  %34 = zext i8 %33 to i32, !dbg !91
  %35 = load i16, ptr %6, align 2, !dbg !92, !tbaa !68
  %36 = sext i16 %35 to i32, !dbg !92
  %37 = load i16, ptr %7, align 2, !dbg !93, !tbaa !68
  %38 = sext i16 %37 to i32, !dbg !93
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, i32 noundef %34, i32 noundef %36, i32 noundef %38), !dbg !94
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !95
    #dbg_declare(ptr %8, !50, !DIExpression(), !96)
  %40 = load i8, ptr %2, align 1, !dbg !97, !tbaa !58
  store i8 %40, ptr %8, align 1, !dbg !98, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !99
    #dbg_declare(ptr %9, !51, !DIExpression(), !100)
  %41 = load i8, ptr %3, align 1, !dbg !101, !tbaa !58
  store i8 %41, ptr %9, align 1, !dbg !102, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !103
    #dbg_declare(ptr %10, !52, !DIExpression(), !104)
  %42 = load i8, ptr %2, align 1, !dbg !105, !tbaa !58
  store i8 %42, ptr %10, align 1, !dbg !106, !tbaa !58
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !107
    #dbg_declare(ptr %11, !53, !DIExpression(), !108)
  %43 = load i8, ptr %3, align 1, !dbg !109, !tbaa !58
  store i8 %43, ptr %11, align 1, !dbg !110, !tbaa !58
  %44 = load i8, ptr %2, align 1, !dbg !111, !tbaa !58
  %45 = sext i8 %44 to i32, !dbg !111
  %46 = load i8, ptr %3, align 1, !dbg !112, !tbaa !58
  %47 = zext i8 %46 to i32, !dbg !112
  %48 = load i8, ptr %8, align 1, !dbg !113, !tbaa !58
  %49 = zext i8 %48 to i32, !dbg !113
  %50 = load i8, ptr %9, align 1, !dbg !114, !tbaa !58
  %51 = zext i8 %50 to i32, !dbg !114
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %45, i32 noundef %47, i32 noundef %49, i32 noundef %51), !dbg !115
  %53 = load i8, ptr %2, align 1, !dbg !116, !tbaa !58
  %54 = sext i8 %53 to i32, !dbg !116
  %55 = load i8, ptr %3, align 1, !dbg !117, !tbaa !58
  %56 = zext i8 %55 to i32, !dbg !117
  %57 = load i8, ptr %10, align 1, !dbg !118, !tbaa !58
  %58 = sext i8 %57 to i32, !dbg !118
  %59 = load i8, ptr %11, align 1, !dbg !119, !tbaa !58
  %60 = sext i8 %59 to i32, !dbg !119
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %54, i32 noundef %56, i32 noundef %58, i32 noundef %60), !dbg !120
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !121
  ret i32 0, !dbg !122
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !123 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!20, !21, !22, !23, !24}
!llvm.ident = !{!25}
!llvm.errno.tbaa = !{!26}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 21, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c", directory: ".", checksumkind: CSK_MD5, checksum: "17894b4de57a9c6b942ba041485f520f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 312, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 39)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !3, isLocal: true, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !2, line: 30, type: !3, isLocal: true, isDefinition: true)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !14, globals: !19, splitDebugInlining: false, nameTableKind: None)
!14 = !{!15, !16, !17, !18}
!15 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!16 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!18 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!19 = !{!0, !7, !9, !11}
!20 = !{i32 7, !"Dwarf Version", i32 5}
!21 = !{i32 2, !"Debug Info Version", i32 3}
!22 = !{i32 8, !"PIC Level", i32 2}
!23 = !{i32 7, !"PIE Level", i32 2}
!24 = !{i32 7, !"uwtable", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"__libc_errno", !28, i64 0}
!28 = !{!"int", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C/C++ TBAA"}
!31 = distinct !DISubprogram(name: "getUC", scope: !2, file: !2, line: 7, type: !32, scopeLine: 7, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, keyInstructions: true)
!32 = !DISubroutineType(types: !33)
!33 = !{!17}
!34 = !DILocation(line: 7, column: 25, scope: !31, atomGroup: 1, atomRank: 1)
!35 = distinct !DISubprogram(name: "getSC", scope: !2, file: !2, line: 9, type: !36, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, keyInstructions: true)
!36 = !DISubroutineType(types: !37)
!37 = !{!18}
!38 = !DILocation(line: 9, column: 25, scope: !35, atomGroup: 1, atomRank: 1)
!39 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !40, scopeLine: 12, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !43, keyInstructions: true)
!40 = !DISubroutineType(types: !41)
!41 = !{!42}
!42 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!43 = !{!44, !45, !46, !47, !48, !49, !50, !51, !52, !53}
!44 = !DILocalVariable(name: "SC80", scope: !39, file: !2, line: 13, type: !18)
!45 = !DILocalVariable(name: "UC80", scope: !39, file: !2, line: 14, type: !17)
!46 = !DILocalVariable(name: "us", scope: !39, file: !2, line: 17, type: !15)
!47 = !DILocalVariable(name: "us2", scope: !39, file: !2, line: 18, type: !15)
!48 = !DILocalVariable(name: "s", scope: !39, file: !2, line: 19, type: !16)
!49 = !DILocalVariable(name: "s2", scope: !39, file: !2, line: 20, type: !16)
!50 = !DILocalVariable(name: "uc", scope: !39, file: !2, line: 25, type: !17)
!51 = !DILocalVariable(name: "uc2", scope: !39, file: !2, line: 26, type: !17)
!52 = !DILocalVariable(name: "sc", scope: !39, file: !2, line: 27, type: !18)
!53 = !DILocalVariable(name: "sc2", scope: !39, file: !2, line: 28, type: !18)
!54 = !DILocation(line: 13, column: 3, scope: !39)
!55 = !DILocation(line: 13, column: 18, scope: !39)
!56 = !DILocation(line: 13, column: 25, scope: !39, atomGroup: 1, atomRank: 2)
!57 = !DILocation(line: 13, column: 18, scope: !39, atomGroup: 1, atomRank: 1)
!58 = !{!29, !29, i64 0}
!59 = !DILocation(line: 14, column: 3, scope: !39)
!60 = !DILocation(line: 14, column: 18, scope: !39)
!61 = !DILocation(line: 14, column: 25, scope: !39, atomGroup: 2, atomRank: 2)
!62 = !DILocation(line: 14, column: 18, scope: !39, atomGroup: 2, atomRank: 1)
!63 = !DILocation(line: 17, column: 3, scope: !39)
!64 = !DILocation(line: 17, column: 18, scope: !39)
!65 = !DILocation(line: 17, column: 41, scope: !39, atomGroup: 3, atomRank: 3)
!66 = !DILocation(line: 17, column: 24, scope: !39, atomGroup: 3, atomRank: 2)
!67 = !DILocation(line: 17, column: 18, scope: !39, atomGroup: 3, atomRank: 1)
!68 = !{!69, !69, i64 0}
!69 = !{!"short", !29, i64 0}
!70 = !DILocation(line: 18, column: 3, scope: !39)
!71 = !DILocation(line: 18, column: 18, scope: !39)
!72 = !DILocation(line: 18, column: 41, scope: !39, atomGroup: 4, atomRank: 3)
!73 = !DILocation(line: 18, column: 24, scope: !39, atomGroup: 4, atomRank: 2)
!74 = !DILocation(line: 18, column: 18, scope: !39, atomGroup: 4, atomRank: 1)
!75 = !DILocation(line: 19, column: 12, scope: !39)
!76 = !DILocation(line: 19, column: 19, scope: !39)
!77 = !DILocation(line: 19, column: 41, scope: !39, atomGroup: 5, atomRank: 3)
!78 = !DILocation(line: 19, column: 24, scope: !39, atomGroup: 5, atomRank: 2)
!79 = !DILocation(line: 19, column: 19, scope: !39, atomGroup: 5, atomRank: 1)
!80 = !DILocation(line: 20, column: 12, scope: !39)
!81 = !DILocation(line: 20, column: 19, scope: !39)
!82 = !DILocation(line: 20, column: 41, scope: !39, atomGroup: 6, atomRank: 3)
!83 = !DILocation(line: 20, column: 24, scope: !39, atomGroup: 6, atomRank: 2)
!84 = !DILocation(line: 20, column: 19, scope: !39, atomGroup: 6, atomRank: 1)
!85 = !DILocation(line: 21, column: 53, scope: !39)
!86 = !DILocation(line: 21, column: 59, scope: !39)
!87 = !DILocation(line: 21, column: 65, scope: !39)
!88 = !DILocation(line: 21, column: 69, scope: !39)
!89 = !DILocation(line: 21, column: 3, scope: !39)
!90 = !DILocation(line: 22, column: 53, scope: !39)
!91 = !DILocation(line: 22, column: 59, scope: !39)
!92 = !DILocation(line: 22, column: 66, scope: !39)
!93 = !DILocation(line: 22, column: 70, scope: !39)
!94 = !DILocation(line: 22, column: 3, scope: !39)
!95 = !DILocation(line: 25, column: 3, scope: !39)
!96 = !DILocation(line: 25, column: 18, scope: !39)
!97 = !DILocation(line: 25, column: 41, scope: !39, atomGroup: 7, atomRank: 2)
!98 = !DILocation(line: 25, column: 18, scope: !39, atomGroup: 7, atomRank: 1)
!99 = !DILocation(line: 26, column: 3, scope: !39)
!100 = !DILocation(line: 26, column: 18, scope: !39)
!101 = !DILocation(line: 26, column: 41, scope: !39, atomGroup: 8, atomRank: 2)
!102 = !DILocation(line: 26, column: 18, scope: !39, atomGroup: 8, atomRank: 1)
!103 = !DILocation(line: 27, column: 3, scope: !39)
!104 = !DILocation(line: 27, column: 18, scope: !39)
!105 = !DILocation(line: 27, column: 41, scope: !39, atomGroup: 9, atomRank: 2)
!106 = !DILocation(line: 27, column: 18, scope: !39, atomGroup: 9, atomRank: 1)
!107 = !DILocation(line: 28, column: 3, scope: !39)
!108 = !DILocation(line: 28, column: 18, scope: !39)
!109 = !DILocation(line: 28, column: 41, scope: !39, atomGroup: 10, atomRank: 2)
!110 = !DILocation(line: 28, column: 18, scope: !39, atomGroup: 10, atomRank: 1)
!111 = !DILocation(line: 29, column: 53, scope: !39)
!112 = !DILocation(line: 29, column: 59, scope: !39)
!113 = !DILocation(line: 29, column: 65, scope: !39)
!114 = !DILocation(line: 29, column: 69, scope: !39)
!115 = !DILocation(line: 29, column: 3, scope: !39)
!116 = !DILocation(line: 30, column: 53, scope: !39)
!117 = !DILocation(line: 30, column: 59, scope: !39)
!118 = !DILocation(line: 30, column: 65, scope: !39)
!119 = !DILocation(line: 30, column: 69, scope: !39)
!120 = !DILocation(line: 30, column: 3, scope: !39)
!121 = !DILocation(line: 32, column: 1, scope: !39)
!122 = !DILocation(line: 31, column: 3, scope: !39, atomGroup: 12, atomRank: 1)
!123 = !DISubprogram(name: "printf", scope: !124, file: !124, line: 370, type: !125, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!124 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!125 = !DISubroutineType(types: !126)
!126 = !{!42, !127, null}
!127 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !128)
!128 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !129, size: 64)
!129 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
