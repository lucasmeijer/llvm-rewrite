; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !27
    #dbg_declare(ptr %2, !25, !DIExpression(), !28)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !27
    #dbg_declare(ptr %3, !26, !DIExpression(), !29)
  store i32 0, ptr %3, align 4, !dbg !30, !tbaa !31
  store i32 0, ptr %2, align 4, !dbg !32, !tbaa !31
  br label %4, !dbg !34

4:                                                ; preds = %12, %0
  %5 = load i32, ptr %2, align 4, !dbg !35, !tbaa !31
  %6 = icmp slt i32 %5, 10000, !dbg !37
  br i1 %6, label %7, label %15, !dbg !38

7:                                                ; preds = %4
  %8 = load i32, ptr %2, align 4, !dbg !39, !tbaa !31
  %9 = call i32 @Callee(i32 noundef %8), !dbg !40
  %10 = load i32, ptr %3, align 4, !dbg !41, !tbaa !31
  %11 = add nsw i32 %10, %9, !dbg !42
  store i32 %11, ptr %3, align 4, !dbg !43, !tbaa !31
  br label %12, !dbg !44

12:                                               ; preds = %7
  %13 = load i32, ptr %2, align 4, !dbg !45, !tbaa !31
  %14 = add nsw i32 %13, 1, !dbg !46
  store i32 %14, ptr %2, align 4, !dbg !47, !tbaa !31
  br label %4, !dbg !48, !llvm.loop !49

15:                                               ; preds = %4
  %16 = load i32, ptr %3, align 4, !dbg !53, !tbaa !31
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %16), !dbg !54
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !55
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !55
  ret i32 0, !dbg !56
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @Callee(i32 noundef %0) #0 !dbg !57 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  store i32 %0, ptr %3, align 4, !tbaa !31
    #dbg_declare(ptr %3, !61, !DIExpression(), !66)
  %5 = load i32, ptr %3, align 4, !dbg !67, !tbaa !31
  %6 = icmp ne i32 %5, 0, !dbg !68
  br i1 %6, label %7, label %16, !dbg !69

7:                                                ; preds = %1
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !70
    #dbg_declare(ptr %4, !62, !DIExpression(), !71)
  %8 = alloca i8, i64 1000, align 16, !dbg !72
  store ptr %8, ptr %4, align 8, !dbg !73, !tbaa !74
  %9 = load ptr, ptr %4, align 8, !dbg !77, !tbaa !74
  %10 = load i32, ptr %3, align 4, !dbg !78, !tbaa !31
  %11 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef %9, ptr noundef @.str, i32 noundef %10) #4, !dbg !79
  %12 = load ptr, ptr %4, align 8, !dbg !80, !tbaa !74
  %13 = getelementptr inbounds i8, ptr %12, i64 0, !dbg !80
  %14 = load i8, ptr %13, align 1, !dbg !81, !tbaa !82
  %15 = sext i8 %14 to i32, !dbg !83
  store i32 %15, ptr %2, align 4, !dbg !84
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !85
  br label %17

16:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !86
  br label %17, !dbg !86

17:                                               ; preds = %16, %7
  %18 = load i32, ptr %2, align 4, !dbg !87
  ret i32 %18, !dbg !88
}

declare !dbg !89 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !96 i32 @sprintf(ptr noundef, ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-08-12-InlinerAndAllocas.c", directory: ".", checksumkind: CSK_MD5, checksum: "6938b5c6cbbcba249ac63b1c2ac5ad05")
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 20, type: !21, scopeLine: 20, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26}
!25 = !DILocalVariable(name: "i", scope: !20, file: !2, line: 21, type: !23)
!26 = !DILocalVariable(name: "j", scope: !20, file: !2, line: 21, type: !23)
!27 = !DILocation(line: 21, column: 3, scope: !20)
!28 = !DILocation(line: 21, column: 7, scope: !20)
!29 = !DILocation(line: 21, column: 10, scope: !20)
!30 = !DILocation(line: 21, column: 10, scope: !20, atomGroup: 1, atomRank: 1)
!31 = !{!17, !17, i64 0}
!32 = !DILocation(line: 22, column: 10, scope: !33, atomGroup: 2, atomRank: 1)
!33 = distinct !DILexicalBlock(scope: !20, file: !2, line: 22, column: 3)
!34 = !DILocation(line: 22, column: 8, scope: !33)
!35 = !DILocation(line: 22, column: 15, scope: !36)
!36 = distinct !DILexicalBlock(scope: !33, file: !2, line: 22, column: 3)
!37 = !DILocation(line: 22, column: 17, scope: !36, atomGroup: 3, atomRank: 1)
!38 = !DILocation(line: 22, column: 3, scope: !33, atomGroup: 4, atomRank: 1)
!39 = !DILocation(line: 23, column: 17, scope: !36)
!40 = !DILocation(line: 23, column: 10, scope: !36)
!41 = !DILocation(line: 23, column: 7, scope: !36)
!42 = !DILocation(line: 23, column: 7, scope: !36, atomGroup: 5, atomRank: 2)
!43 = !DILocation(line: 23, column: 7, scope: !36, atomGroup: 5, atomRank: 1)
!44 = !DILocation(line: 23, column: 5, scope: !36, atomGroup: 7, atomRank: 1)
!45 = !DILocation(line: 22, column: 26, scope: !36)
!46 = !DILocation(line: 22, column: 26, scope: !36, atomGroup: 6, atomRank: 2)
!47 = !DILocation(line: 22, column: 26, scope: !36, atomGroup: 6, atomRank: 1)
!48 = !DILocation(line: 22, column: 3, scope: !36)
!49 = distinct !{!49, !50, !51, !52}
!50 = !DILocation(line: 22, column: 3, scope: !33)
!51 = !DILocation(line: 23, column: 18, scope: !33)
!52 = !{!"llvm.loop.mustprogress"}
!53 = !DILocation(line: 24, column: 18, scope: !20)
!54 = !DILocation(line: 24, column: 3, scope: !20)
!55 = !DILocation(line: 26, column: 1, scope: !20)
!56 = !DILocation(line: 25, column: 3, scope: !20, atomGroup: 9, atomRank: 1)
!57 = distinct !DISubprogram(name: "Callee", scope: !2, file: !2, line: 11, type: !58, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !60, keyInstructions: true)
!58 = !DISubroutineType(types: !59)
!59 = !{!23, !23}
!60 = !{!61, !62}
!61 = !DILocalVariable(name: "i", arg: 1, scope: !57, file: !2, line: 11, type: !23)
!62 = !DILocalVariable(name: "X", scope: !63, file: !2, line: 13, type: !65)
!63 = distinct !DILexicalBlock(scope: !64, file: !2, line: 12, column: 15)
!64 = distinct !DILexicalBlock(scope: !57, file: !2, line: 12, column: 7)
!65 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!66 = !DILocation(line: 11, column: 23, scope: !57)
!67 = !DILocation(line: 12, column: 7, scope: !64)
!68 = !DILocation(line: 12, column: 9, scope: !64, atomGroup: 1, atomRank: 2)
!69 = !DILocation(line: 12, column: 9, scope: !64, atomGroup: 1, atomRank: 1)
!70 = !DILocation(line: 13, column: 5, scope: !63)
!71 = !DILocation(line: 13, column: 11, scope: !63)
!72 = !DILocation(line: 13, column: 15, scope: !63, atomGroup: 2, atomRank: 2)
!73 = !DILocation(line: 13, column: 11, scope: !63, atomGroup: 2, atomRank: 1)
!74 = !{!75, !75, i64 0}
!75 = !{!"p1 omnipotent char", !76, i64 0}
!76 = !{!"any pointer", !18, i64 0}
!77 = !DILocation(line: 14, column: 13, scope: !63)
!78 = !DILocation(line: 14, column: 24, scope: !63)
!79 = !DILocation(line: 14, column: 5, scope: !63)
!80 = !DILocation(line: 15, column: 12, scope: !63)
!81 = !DILocation(line: 15, column: 12, scope: !63, atomGroup: 3, atomRank: 3)
!82 = !{!18, !18, i64 0}
!83 = !DILocation(line: 15, column: 12, scope: !63, atomGroup: 3, atomRank: 2)
!84 = !DILocation(line: 15, column: 5, scope: !63, atomGroup: 3, atomRank: 1)
!85 = !DILocation(line: 16, column: 3, scope: !64)
!86 = !DILocation(line: 17, column: 3, scope: !57, atomGroup: 4, atomRank: 1)
!87 = !DILocation(line: 18, column: 1, scope: !57, atomGroup: 5, atomRank: 2)
!88 = !DILocation(line: 18, column: 1, scope: !57, atomGroup: 5, atomRank: 1)
!89 = !DISubprogram(name: "printf", scope: !90, file: !90, line: 370, type: !91, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!90 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!91 = !DISubroutineType(types: !92)
!92 = !{!23, !93, null}
!93 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !94)
!94 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !95, size: 64)
!95 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!96 = !DISubprogram(name: "sprintf", scope: !90, file: !90, line: 372, type: !97, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!97 = !DISubroutineType(types: !98)
!98 = !{!23, !99, !93, null}
!99 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !65)
