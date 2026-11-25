; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [3 x i8] c"C\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [3 x i8] c"A\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [3 x i8] c"B\0A\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [3 x i8] c"D\0A\00", align 1, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !26 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !33
    #dbg_declare(ptr %2, !31, !DIExpression(), !34)
  store i32 0, ptr %2, align 4, !dbg !35, !tbaa !37
  br label %3, !dbg !38

3:                                                ; preds = %9, %0
  %4 = load i32, ptr %2, align 4, !dbg !39, !tbaa !37
  %5 = icmp ult i32 %4, 10, !dbg !41
  br i1 %5, label %6, label %12, !dbg !42

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !43, !tbaa !37
  %8 = call i32 @func(i32 noundef %7), !dbg !44
  br label %9, !dbg !45

9:                                                ; preds = %6
  %10 = load i32, ptr %2, align 4, !dbg !46, !tbaa !37
  %11 = add i32 %10, 1, !dbg !47
  store i32 %11, ptr %2, align 4, !dbg !48, !tbaa !37
  br label %3, !dbg !49, !llvm.loop !50

12:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !54
  ret i32 0, !dbg !55
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @func(i32 noundef %0) #0 !dbg !56 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !37
    #dbg_declare(ptr %2, !60, !DIExpression(), !62)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !63
    #dbg_declare(ptr %3, !61, !DIExpression(), !64)
  store i32 4, ptr %3, align 4, !dbg !65, !tbaa !37
  %4 = load i32, ptr %2, align 4, !dbg !66, !tbaa !37
  switch i32 %4, label %12 [
    i32 8, label %5
    i32 0, label %7
    i32 3, label %7
    i32 2, label %7
    i32 1, label %9
    i32 7, label %9
    i32 9, label %10
  ], !dbg !67

5:                                                ; preds = %1
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !68
  store i32 6, ptr %3, align 4, !dbg !70, !tbaa !37
  br label %7, !dbg !71

7:                                                ; preds = %1, %1, %1, %5
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !72
  br label %14, !dbg !73

9:                                                ; preds = %1, %1
  store i32 7, ptr %3, align 4, !dbg !74, !tbaa !37
  br label %10, !dbg !75

10:                                               ; preds = %1, %9
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !76
  br label %14, !dbg !77

12:                                               ; preds = %1
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !78
  store i32 1, ptr %3, align 4, !dbg !79, !tbaa !37
  br label %14, !dbg !80

14:                                               ; preds = %12, %10, %7
  %15 = load i32, ptr %3, align 4, !dbg !81, !tbaa !37
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !82
  ret i32 %15, !dbg !83
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !84 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-04-22-Switch.c", directory: ".", checksumkind: CSK_MD5, checksum: "fca961b76dce28c456cb9ffdc957234c")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 3)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
!14 = !{!0, !7, !9, !11}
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
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 20, type: !27, scopeLine: 20, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !30, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{!29}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{!31}
!31 = !DILocalVariable(name: "i", scope: !26, file: !2, line: 21, type: !32)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DILocation(line: 21, column: 3, scope: !26)
!34 = !DILocation(line: 21, column: 12, scope: !26)
!35 = !DILocation(line: 22, column: 10, scope: !36, atomGroup: 1, atomRank: 1)
!36 = distinct !DILexicalBlock(scope: !26, file: !2, line: 22, column: 3)
!37 = !{!23, !23, i64 0}
!38 = !DILocation(line: 22, column: 8, scope: !36)
!39 = !DILocation(line: 22, column: 15, scope: !40)
!40 = distinct !DILexicalBlock(scope: !36, file: !2, line: 22, column: 3)
!41 = !DILocation(line: 22, column: 17, scope: !40, atomGroup: 2, atomRank: 1)
!42 = !DILocation(line: 22, column: 3, scope: !36, atomGroup: 3, atomRank: 1)
!43 = !DILocation(line: 23, column: 10, scope: !40)
!44 = !DILocation(line: 23, column: 5, scope: !40)
!45 = !DILocation(line: 23, column: 5, scope: !40, atomGroup: 5, atomRank: 1)
!46 = !DILocation(line: 22, column: 23, scope: !40)
!47 = !DILocation(line: 22, column: 23, scope: !40, atomGroup: 4, atomRank: 2)
!48 = !DILocation(line: 22, column: 23, scope: !40, atomGroup: 4, atomRank: 1)
!49 = !DILocation(line: 22, column: 3, scope: !40)
!50 = distinct !{!50, !51, !52, !53}
!51 = !DILocation(line: 22, column: 3, scope: !36)
!52 = !DILocation(line: 23, column: 11, scope: !36)
!53 = !{!"llvm.loop.mustprogress"}
!54 = !DILocation(line: 25, column: 1, scope: !26)
!55 = !DILocation(line: 24, column: 3, scope: !26, atomGroup: 7, atomRank: 1)
!56 = distinct !DISubprogram(name: "func", scope: !2, file: !2, line: 4, type: !57, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !59, keyInstructions: true)
!57 = !DISubroutineType(types: !58)
!58 = !{!29, !32}
!59 = !{!60, !61}
!60 = !DILocalVariable(name: "i", arg: 1, scope: !56, file: !2, line: 4, type: !32)
!61 = !DILocalVariable(name: "X", scope: !56, file: !2, line: 5, type: !29)
!62 = !DILocation(line: 4, column: 26, scope: !56)
!63 = !DILocation(line: 5, column: 3, scope: !56)
!64 = !DILocation(line: 5, column: 7, scope: !56)
!65 = !DILocation(line: 5, column: 7, scope: !56, atomGroup: 1, atomRank: 1)
!66 = !DILocation(line: 6, column: 11, scope: !56, atomGroup: 2, atomRank: 2)
!67 = !DILocation(line: 6, column: 3, scope: !56, atomGroup: 2, atomRank: 1)
!68 = !DILocation(line: 7, column: 11, scope: !69)
!69 = distinct !DILexicalBlock(scope: !56, file: !2, line: 6, column: 14)
!70 = !DILocation(line: 7, column: 49, scope: !69, atomGroup: 3, atomRank: 1)
!71 = !DILocation(line: 7, column: 47, scope: !69)
!72 = !DILocation(line: 10, column: 11, scope: !69)
!73 = !DILocation(line: 10, column: 26, scope: !69, atomGroup: 4, atomRank: 1)
!74 = !DILocation(line: 12, column: 13, scope: !69, atomGroup: 5, atomRank: 1)
!75 = !DILocation(line: 12, column: 11, scope: !69)
!76 = !DILocation(line: 13, column: 11, scope: !69)
!77 = !DILocation(line: 13, column: 26, scope: !69, atomGroup: 6, atomRank: 1)
!78 = !DILocation(line: 14, column: 12, scope: !69)
!79 = !DILocation(line: 14, column: 29, scope: !69, atomGroup: 7, atomRank: 1)
!80 = !DILocation(line: 15, column: 3, scope: !69)
!81 = !DILocation(line: 16, column: 10, scope: !56, atomGroup: 9, atomRank: 2)
!82 = !DILocation(line: 17, column: 1, scope: !56)
!83 = !DILocation(line: 16, column: 3, scope: !56, atomGroup: 9, atomRank: 1)
!84 = !DISubprogram(name: "printf", scope: !85, file: !85, line: 370, type: !86, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!85 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!86 = !DISubroutineType(types: !87)
!87 = !{!29, !88, null}
!88 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !89)
!89 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !90, size: 64)
!90 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
