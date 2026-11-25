; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !22 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !28
    #dbg_declare(ptr %2, !27, !DIExpression(), !29)
  store i32 0, ptr %2, align 4, !dbg !30, !tbaa !32
  br label %3, !dbg !33

3:                                                ; preds = %12, %0
  %4 = load i32, ptr %2, align 4, !dbg !34, !tbaa !32
  %5 = icmp ne i32 %4, 258, !dbg !36
  br i1 %5, label %6, label %15, !dbg !37

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !38, !tbaa !32
  %8 = trunc i32 %7 to i8, !dbg !40
  %9 = sext i8 %8 to i32, !dbg !41
  %10 = sdiv i32 %9, 2, !dbg !42
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !43
  br label %12, !dbg !44

12:                                               ; preds = %6
  %13 = load i32, ptr %2, align 4, !dbg !45, !tbaa !32
  %14 = add nsw i32 %13, 1, !dbg !46
  store i32 %14, ptr %2, align 4, !dbg !47, !tbaa !32
  br label %3, !dbg !48, !llvm.loop !49

15:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !53
  ret i32 0, !dbg !54
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !55 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15}
!llvm.ident = !{!16}
!llvm.errno.tbaa = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-13-SDivTwo.c", directory: ".", checksumkind: CSK_MD5, checksum: "d47e0758cd971db721799ea05dbd6432")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!17 = !{!18, !19, i64 0}
!18 = !{!"__libc_errno", !19, i64 0}
!19 = !{!"int", !20, i64 0}
!20 = !{!"omnipotent char", !21, i64 0}
!21 = !{!"Simple C/C++ TBAA"}
!22 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !23, scopeLine: 3, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!23 = !DISubroutineType(types: !24)
!24 = !{!25}
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !{!27}
!27 = !DILocalVariable(name: "i", scope: !22, file: !2, line: 4, type: !25)
!28 = !DILocation(line: 4, column: 3, scope: !22)
!29 = !DILocation(line: 4, column: 7, scope: !22)
!30 = !DILocation(line: 5, column: 10, scope: !31, atomGroup: 1, atomRank: 1)
!31 = distinct !DILexicalBlock(scope: !22, file: !2, line: 5, column: 3)
!32 = !{!19, !19, i64 0}
!33 = !DILocation(line: 5, column: 8, scope: !31)
!34 = !DILocation(line: 5, column: 15, scope: !35)
!35 = distinct !DILexicalBlock(scope: !31, file: !2, line: 5, column: 3)
!36 = !DILocation(line: 5, column: 17, scope: !35, atomGroup: 2, atomRank: 1)
!37 = !DILocation(line: 5, column: 3, scope: !31, atomGroup: 3, atomRank: 1)
!38 = !DILocation(line: 6, column: 34, scope: !39)
!39 = distinct !DILexicalBlock(scope: !35, file: !2, line: 5, column: 30)
!40 = !DILocation(line: 6, column: 21, scope: !39)
!41 = !DILocation(line: 6, column: 20, scope: !39)
!42 = !DILocation(line: 6, column: 37, scope: !39)
!43 = !DILocation(line: 6, column: 5, scope: !39)
!44 = !DILocation(line: 7, column: 3, scope: !39, atomGroup: 5, atomRank: 1)
!45 = !DILocation(line: 5, column: 25, scope: !35)
!46 = !DILocation(line: 5, column: 25, scope: !35, atomGroup: 4, atomRank: 2)
!47 = !DILocation(line: 5, column: 25, scope: !35, atomGroup: 4, atomRank: 1)
!48 = !DILocation(line: 5, column: 3, scope: !35)
!49 = distinct !{!49, !50, !51, !52}
!50 = !DILocation(line: 5, column: 3, scope: !31)
!51 = !DILocation(line: 7, column: 3, scope: !31)
!52 = !{!"llvm.loop.mustprogress"}
!53 = !DILocation(line: 9, column: 1, scope: !22)
!54 = !DILocation(line: 8, column: 3, scope: !22, atomGroup: 7, atomRank: 1)
!55 = !DISubprogram(name: "printf", scope: !56, file: !56, line: 370, type: !57, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!56 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!57 = !DISubroutineType(types: !58)
!58 = !{!25, !59, null}
!59 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !60)
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !61, size: 64)
!61 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
