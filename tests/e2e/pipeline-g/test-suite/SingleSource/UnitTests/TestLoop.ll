; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @foo(i32 noundef %0, i32 noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !27
    #dbg_declare(ptr %3, !25, !DIExpression(), !28)
  store i32 %1, ptr %4, align 4, !tbaa !27
    #dbg_declare(ptr %4, !26, !DIExpression(), !29)
  %5 = load i32, ptr %4, align 4, !dbg !30, !tbaa !27
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5), !dbg !31
  %7 = load i32, ptr %4, align 4, !dbg !32, !tbaa !27
  ret i32 %7, !dbg !33
}

declare !dbg !34 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0) #0 !dbg !41 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca [4 x i32], align 16
  store i32 0, ptr %2, align 4
  store i32 %0, ptr %3, align 4, !tbaa !27
    #dbg_declare(ptr %3, !45, !DIExpression(), !49)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !50
    #dbg_declare(ptr %4, !46, !DIExpression(), !51)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !52
    #dbg_declare(ptr %5, !47, !DIExpression(), !53)
  store i32 3, ptr %4, align 4, !dbg !54, !tbaa !27
  br label %6, !dbg !56

6:                                                ; preds = %21, %1
  %7 = load i32, ptr %4, align 4, !dbg !57, !tbaa !27
  %8 = icmp sge i32 %7, 0, !dbg !59
  br i1 %8, label %9, label %24, !dbg !60

9:                                                ; preds = %6
  %10 = load i32, ptr %3, align 4, !dbg !61, !tbaa !27
  %11 = sub nsw i32 %10, 1, !dbg !62
  %12 = load i32, ptr %3, align 4, !dbg !63, !tbaa !27
  %13 = mul nsw i32 %12, 4, !dbg !64
  %14 = load i32, ptr %4, align 4, !dbg !65, !tbaa !27
  %15 = add nsw i32 %13, %14, !dbg !66
  %16 = add nsw i32 %15, 1, !dbg !67
  %17 = call i32 @foo(i32 noundef %11, i32 noundef %16), !dbg !68
  %18 = load i32, ptr %4, align 4, !dbg !69, !tbaa !27
  %19 = sext i32 %18 to i64, !dbg !70
  %20 = getelementptr inbounds [4 x i32], ptr %5, i64 0, i64 %19, !dbg !70
  store i32 %17, ptr %20, align 4, !dbg !71, !tbaa !27
  br label %21, !dbg !72

21:                                               ; preds = %9
  %22 = load i32, ptr %4, align 4, !dbg !73, !tbaa !27
  %23 = add nsw i32 %22, -1, !dbg !74
  store i32 %23, ptr %4, align 4, !dbg !75, !tbaa !27
  br label %6, !dbg !76, !llvm.loop !77

24:                                               ; preds = %6
  store i32 0, ptr %4, align 4, !dbg !81, !tbaa !27
  br label %25, !dbg !83

25:                                               ; preds = %34, %24
  %26 = load i32, ptr %4, align 4, !dbg !84, !tbaa !27
  %27 = icmp slt i32 %26, 4, !dbg !86
  br i1 %27, label %28, label %37, !dbg !87

28:                                               ; preds = %25
  %29 = load i32, ptr %4, align 4, !dbg !88, !tbaa !27
  %30 = sext i32 %29 to i64, !dbg !89
  %31 = getelementptr inbounds [4 x i32], ptr %5, i64 0, i64 %30, !dbg !89
  %32 = load i32, ptr %31, align 4, !dbg !89, !tbaa !27
  %33 = call i32 @foo(i32 noundef 0, i32 noundef %32), !dbg !90
  br label %34, !dbg !91

34:                                               ; preds = %28
  %35 = load i32, ptr %4, align 4, !dbg !92, !tbaa !27
  %36 = add nsw i32 %35, 1, !dbg !93
  store i32 %36, ptr %4, align 4, !dbg !94, !tbaa !27
  br label %25, !dbg !95, !llvm.loop !96

37:                                               ; preds = %25
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !99
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !99
  ret i32 0, !dbg !100
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/TestLoop.c", directory: ".", checksumkind: CSK_MD5, checksum: "728622df3f66de7a94dddc70e82cd265")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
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
!20 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23, !23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26}
!25 = !DILocalVariable(name: "i", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!26 = !DILocalVariable(name: "j", arg: 2, scope: !20, file: !2, line: 3, type: !23)
!27 = !{!17, !17, i64 0}
!28 = !DILocation(line: 3, column: 13, scope: !20)
!29 = !DILocation(line: 3, column: 20, scope: !20)
!30 = !DILocation(line: 4, column: 18, scope: !20)
!31 = !DILocation(line: 4, column: 3, scope: !20)
!32 = !DILocation(line: 5, column: 10, scope: !20, atomGroup: 1, atomRank: 2)
!33 = !DILocation(line: 5, column: 3, scope: !20, atomGroup: 1, atomRank: 1)
!34 = !DISubprogram(name: "printf", scope: !35, file: !35, line: 370, type: !36, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!35 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!36 = !DISubroutineType(types: !37)
!37 = !{!23, !38, null}
!38 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !39)
!39 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !40, size: 64)
!40 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!41 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !42, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !44, keyInstructions: true)
!42 = !DISubroutineType(types: !43)
!43 = !{!23, !23}
!44 = !{!45, !46, !47}
!45 = !DILocalVariable(name: "level", arg: 1, scope: !41, file: !2, line: 9, type: !23)
!46 = !DILocalVariable(name: "i", scope: !41, file: !2, line: 10, type: !23)
!47 = !DILocalVariable(name: "fval", scope: !41, file: !2, line: 11, type: !48)
!48 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 128, elements: !5)
!49 = !DILocation(line: 9, column: 14, scope: !41)
!50 = !DILocation(line: 10, column: 5, scope: !41)
!51 = !DILocation(line: 10, column: 9, scope: !41)
!52 = !DILocation(line: 11, column: 5, scope: !41)
!53 = !DILocation(line: 11, column: 9, scope: !41)
!54 = !DILocation(line: 14, column: 12, scope: !55, atomGroup: 1, atomRank: 1)
!55 = distinct !DILexicalBlock(scope: !41, file: !2, line: 14, column: 5)
!56 = !DILocation(line: 14, column: 10, scope: !55)
!57 = !DILocation(line: 14, column: 17, scope: !58)
!58 = distinct !DILexicalBlock(scope: !55, file: !2, line: 14, column: 5)
!59 = !DILocation(line: 14, column: 19, scope: !58, atomGroup: 2, atomRank: 1)
!60 = !DILocation(line: 14, column: 5, scope: !55, atomGroup: 3, atomRank: 1)
!61 = !DILocation(line: 15, column: 21, scope: !58)
!62 = !DILocation(line: 15, column: 27, scope: !58)
!63 = !DILocation(line: 15, column: 32, scope: !58)
!64 = !DILocation(line: 15, column: 37, scope: !58)
!65 = !DILocation(line: 15, column: 42, scope: !58)
!66 = !DILocation(line: 15, column: 40, scope: !58)
!67 = !DILocation(line: 15, column: 44, scope: !58)
!68 = !DILocation(line: 15, column: 17, scope: !58, atomGroup: 4, atomRank: 2)
!69 = !DILocation(line: 15, column: 12, scope: !58)
!70 = !DILocation(line: 15, column: 7, scope: !58)
!71 = !DILocation(line: 15, column: 15, scope: !58, atomGroup: 4, atomRank: 1)
!72 = !DILocation(line: 15, column: 7, scope: !58, atomGroup: 6, atomRank: 1)
!73 = !DILocation(line: 14, column: 26, scope: !58)
!74 = !DILocation(line: 14, column: 26, scope: !58, atomGroup: 5, atomRank: 2)
!75 = !DILocation(line: 14, column: 26, scope: !58, atomGroup: 5, atomRank: 1)
!76 = !DILocation(line: 14, column: 5, scope: !58)
!77 = distinct !{!77, !78, !79, !80}
!78 = !DILocation(line: 14, column: 5, scope: !55)
!79 = !DILocation(line: 15, column: 47, scope: !55)
!80 = !{!"llvm.loop.mustprogress"}
!81 = !DILocation(line: 17, column: 12, scope: !82, atomGroup: 7, atomRank: 1)
!82 = distinct !DILexicalBlock(scope: !41, file: !2, line: 17, column: 5)
!83 = !DILocation(line: 17, column: 10, scope: !82)
!84 = !DILocation(line: 17, column: 17, scope: !85)
!85 = distinct !DILexicalBlock(scope: !82, file: !2, line: 17, column: 5)
!86 = !DILocation(line: 17, column: 19, scope: !85, atomGroup: 8, atomRank: 1)
!87 = !DILocation(line: 17, column: 5, scope: !82, atomGroup: 9, atomRank: 1)
!88 = !DILocation(line: 18, column: 19, scope: !85)
!89 = !DILocation(line: 18, column: 14, scope: !85)
!90 = !DILocation(line: 18, column: 7, scope: !85)
!91 = !DILocation(line: 18, column: 7, scope: !85, atomGroup: 11, atomRank: 1)
!92 = !DILocation(line: 17, column: 24, scope: !85)
!93 = !DILocation(line: 17, column: 24, scope: !85, atomGroup: 10, atomRank: 2)
!94 = !DILocation(line: 17, column: 24, scope: !85, atomGroup: 10, atomRank: 1)
!95 = !DILocation(line: 17, column: 5, scope: !85)
!96 = distinct !{!96, !97, !98, !80}
!97 = !DILocation(line: 17, column: 5, scope: !82)
!98 = !DILocation(line: 18, column: 21, scope: !82)
!99 = !DILocation(line: 20, column: 1, scope: !41)
!100 = !DILocation(line: 19, column: 5, scope: !41, atomGroup: 13, atomRank: 1)
