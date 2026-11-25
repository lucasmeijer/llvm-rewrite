; @source: tests/e2e/src/control/while_loop.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/control/while_loop.c'
source_filename = "tests/e2e/src/control/while_loop.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !13 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #2, !dbg !20
    #dbg_declare(ptr %2, !18, !DIExpression(), !21)
  store i32 27, ptr %2, align 4, !dbg !22, !tbaa !23
  call void @llvm.lifetime.start.p0(ptr %3) #2, !dbg !20
    #dbg_declare(ptr %3, !19, !DIExpression(), !24)
  store i32 0, ptr %3, align 4, !dbg !25, !tbaa !23
  br label %4, !dbg !26

4:                                                ; preds = %18, %0
  %5 = load i32, ptr %2, align 4, !dbg !27, !tbaa !23
  %6 = icmp ne i32 %5, 1, !dbg !28
  br i1 %6, label %7, label %22, !dbg !29

7:                                                ; preds = %4
  %8 = load i32, ptr %2, align 4, !dbg !30, !tbaa !23
  %9 = srem i32 %8, 2, !dbg !32
  %10 = icmp ne i32 %9, 0, !dbg !33
  br i1 %10, label %11, label %15, !dbg !34

11:                                               ; preds = %7
  %12 = load i32, ptr %2, align 4, !dbg !35, !tbaa !23
  %13 = mul nsw i32 3, %12, !dbg !36
  %14 = add nsw i32 %13, 1, !dbg !37
  br label %18, !dbg !38

15:                                               ; preds = %7
  %16 = load i32, ptr %2, align 4, !dbg !39, !tbaa !23
  %17 = sdiv i32 %16, 2, !dbg !40
  br label %18, !dbg !38

18:                                               ; preds = %15, %11
  %19 = phi i32 [ %14, %11 ], [ %17, %15 ], !dbg !41
  store i32 %19, ptr %2, align 4, !dbg !42, !tbaa !23
  %20 = load i32, ptr %3, align 4, !dbg !43, !tbaa !23
  %21 = add nsw i32 %20, 1, !dbg !44
  store i32 %21, ptr %3, align 4, !dbg !45, !tbaa !23
  br label %4, !dbg !26, !llvm.loop !46

22:                                               ; preds = %4
  %23 = load i32, ptr %3, align 4, !dbg !49, !tbaa !23
  call void @llvm.lifetime.end.p0(ptr %3) #2, !dbg !50
  call void @llvm.lifetime.end.p0(ptr %2) #2, !dbg !50
  ret i32 %23, !dbg !51
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/control/while_loop.c", directory: ".", checksumkind: CSK_MD5, checksum: "faefa3e952723c351b7b51fe997b8945")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 1, type: !14, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18, !19}
!18 = !DILocalVariable(name: "n", scope: !13, file: !1, line: 2, type: !16)
!19 = !DILocalVariable(name: "steps", scope: !13, file: !1, line: 2, type: !16)
!20 = !DILocation(line: 2, column: 3, scope: !13)
!21 = !DILocation(line: 2, column: 7, scope: !13)
!22 = !DILocation(line: 2, column: 7, scope: !13, atomGroup: 1, atomRank: 1)
!23 = !{!10, !10, i64 0}
!24 = !DILocation(line: 2, column: 15, scope: !13)
!25 = !DILocation(line: 2, column: 15, scope: !13, atomGroup: 2, atomRank: 1)
!26 = !DILocation(line: 3, column: 3, scope: !13)
!27 = !DILocation(line: 3, column: 10, scope: !13)
!28 = !DILocation(line: 3, column: 12, scope: !13, atomGroup: 3, atomRank: 1)
!29 = !DILocation(line: 3, column: 3, scope: !13, atomGroup: 4, atomRank: 1)
!30 = !DILocation(line: 4, column: 10, scope: !31)
!31 = distinct !DILexicalBlock(scope: !13, file: !1, line: 3, column: 18)
!32 = !DILocation(line: 4, column: 12, scope: !31)
!33 = !DILocation(line: 4, column: 12, scope: !31, atomGroup: 6, atomRank: 2)
!34 = !DILocation(line: 4, column: 9, scope: !31, atomGroup: 6, atomRank: 1)
!35 = !DILocation(line: 4, column: 23, scope: !31)
!36 = !DILocation(line: 4, column: 21, scope: !31)
!37 = !DILocation(line: 4, column: 25, scope: !31)
!38 = !DILocation(line: 4, column: 9, scope: !31)
!39 = !DILocation(line: 4, column: 31, scope: !31)
!40 = !DILocation(line: 4, column: 33, scope: !31)
!41 = !DILocation(line: 4, column: 9, scope: !31, atomGroup: 5, atomRank: 2)
!42 = !DILocation(line: 4, column: 7, scope: !31, atomGroup: 5, atomRank: 1)
!43 = !DILocation(line: 5, column: 10, scope: !31)
!44 = !DILocation(line: 5, column: 10, scope: !31, atomGroup: 7, atomRank: 2)
!45 = !DILocation(line: 5, column: 10, scope: !31, atomGroup: 7, atomRank: 1)
!46 = distinct !{!46, !26, !47, !48}
!47 = !DILocation(line: 6, column: 3, scope: !13)
!48 = !{!"llvm.loop.mustprogress"}
!49 = !DILocation(line: 7, column: 10, scope: !13, atomGroup: 9, atomRank: 2)
!50 = !DILocation(line: 8, column: 1, scope: !13)
!51 = !DILocation(line: 7, column: 3, scope: !13, atomGroup: 9, atomRank: 1)
