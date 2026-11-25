; @source: tests/e2e/src/memory/local_array.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/local_array.c'
source_filename = "tests/e2e/src/memory/local_array.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !13 {
  %1 = alloca i32, align 4
  %2 = alloca [16 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #2, !dbg !27
    #dbg_declare(ptr %2, !18, !DIExpression(), !28)
  call void @llvm.lifetime.start.p0(ptr %3) #2, !dbg !29
    #dbg_declare(ptr %3, !22, !DIExpression(), !30)
  store i32 0, ptr %3, align 4, !dbg !31, !tbaa !32
  br label %6, !dbg !29

6:                                                ; preds = %17, %0
  %7 = load i32, ptr %3, align 4, !dbg !33, !tbaa !32
  %8 = icmp slt i32 %7, 16, !dbg !35
  br i1 %8, label %10, label %9, !dbg !36

9:                                                ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %3) #2, !dbg !37
  br label %20

10:                                               ; preds = %6
  %11 = load i32, ptr %3, align 4, !dbg !38, !tbaa !32
  %12 = load i32, ptr %3, align 4, !dbg !39, !tbaa !32
  %13 = mul nsw i32 %11, %12, !dbg !40
  %14 = load i32, ptr %3, align 4, !dbg !41, !tbaa !32
  %15 = sext i32 %14 to i64, !dbg !42
  %16 = getelementptr inbounds [16 x i32], ptr %2, i64 0, i64 %15, !dbg !42
  store i32 %13, ptr %16, align 4, !dbg !43, !tbaa !32
  br label %17, !dbg !44

17:                                               ; preds = %10
  %18 = load i32, ptr %3, align 4, !dbg !45, !tbaa !32
  %19 = add nsw i32 %18, 1, !dbg !46
  store i32 %19, ptr %3, align 4, !dbg !47, !tbaa !32
  br label %6, !dbg !37, !llvm.loop !48

20:                                               ; preds = %9
  call void @llvm.lifetime.start.p0(ptr %4) #2, !dbg !52
    #dbg_declare(ptr %4, !24, !DIExpression(), !53)
  store i32 0, ptr %4, align 4, !dbg !54, !tbaa !32
  call void @llvm.lifetime.start.p0(ptr %5) #2, !dbg !55
    #dbg_declare(ptr %5, !25, !DIExpression(), !56)
  store i32 15, ptr %5, align 4, !dbg !57, !tbaa !32
  br label %21, !dbg !55

21:                                               ; preds = %32, %20
  %22 = load i32, ptr %5, align 4, !dbg !58, !tbaa !32
  %23 = icmp sge i32 %22, 0, !dbg !60
  br i1 %23, label %25, label %24, !dbg !61

24:                                               ; preds = %21
  call void @llvm.lifetime.end.p0(ptr %5) #2, !dbg !62
  br label %35

25:                                               ; preds = %21
  %26 = load i32, ptr %5, align 4, !dbg !63, !tbaa !32
  %27 = sext i32 %26 to i64, !dbg !64
  %28 = getelementptr inbounds [16 x i32], ptr %2, i64 0, i64 %27, !dbg !64
  %29 = load i32, ptr %28, align 4, !dbg !64, !tbaa !32
  %30 = load i32, ptr %4, align 4, !dbg !65, !tbaa !32
  %31 = add nsw i32 %30, %29, !dbg !66
  store i32 %31, ptr %4, align 4, !dbg !67, !tbaa !32
  br label %32, !dbg !68

32:                                               ; preds = %25
  %33 = load i32, ptr %5, align 4, !dbg !69, !tbaa !32
  %34 = sub nsw i32 %33, 2, !dbg !70
  store i32 %34, ptr %5, align 4, !dbg !71, !tbaa !32
  br label %21, !dbg !62, !llvm.loop !72

35:                                               ; preds = %24
  %36 = load i32, ptr %4, align 4, !dbg !75, !tbaa !32
  %37 = srem i32 %36, 256, !dbg !76
  call void @llvm.lifetime.end.p0(ptr %4) #2, !dbg !77
  call void @llvm.lifetime.end.p0(ptr %2) #2, !dbg !77
  ret i32 %37, !dbg !78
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
!1 = !DIFile(filename: "tests/e2e/src/memory/local_array.c", directory: ".", checksumkind: CSK_MD5, checksum: "43bb24fbbdb82c6b6f5d923a7499209a")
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
!17 = !{!18, !22, !24, !25}
!18 = !DILocalVariable(name: "a", scope: !13, file: !1, line: 2, type: !19)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 512, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 16)
!22 = !DILocalVariable(name: "i", scope: !23, file: !1, line: 3, type: !16)
!23 = distinct !DILexicalBlock(scope: !13, file: !1, line: 3, column: 3)
!24 = !DILocalVariable(name: "s", scope: !13, file: !1, line: 4, type: !16)
!25 = !DILocalVariable(name: "i", scope: !26, file: !1, line: 5, type: !16)
!26 = distinct !DILexicalBlock(scope: !13, file: !1, line: 5, column: 3)
!27 = !DILocation(line: 2, column: 3, scope: !13)
!28 = !DILocation(line: 2, column: 7, scope: !13)
!29 = !DILocation(line: 3, column: 8, scope: !23)
!30 = !DILocation(line: 3, column: 12, scope: !23)
!31 = !DILocation(line: 3, column: 12, scope: !23, atomGroup: 1, atomRank: 1)
!32 = !{!10, !10, i64 0}
!33 = !DILocation(line: 3, column: 19, scope: !34)
!34 = distinct !DILexicalBlock(scope: !23, file: !1, line: 3, column: 3)
!35 = !DILocation(line: 3, column: 21, scope: !34, atomGroup: 2, atomRank: 1)
!36 = !DILocation(line: 3, column: 3, scope: !23, atomGroup: 3, atomRank: 1)
!37 = !DILocation(line: 3, column: 3, scope: !34)
!38 = !DILocation(line: 3, column: 39, scope: !34)
!39 = !DILocation(line: 3, column: 43, scope: !34)
!40 = !DILocation(line: 3, column: 41, scope: !34, atomGroup: 4, atomRank: 2)
!41 = !DILocation(line: 3, column: 34, scope: !34)
!42 = !DILocation(line: 3, column: 32, scope: !34)
!43 = !DILocation(line: 3, column: 37, scope: !34, atomGroup: 4, atomRank: 1)
!44 = !DILocation(line: 3, column: 32, scope: !34, atomGroup: 6, atomRank: 1)
!45 = !DILocation(line: 3, column: 28, scope: !34)
!46 = !DILocation(line: 3, column: 28, scope: !34, atomGroup: 5, atomRank: 2)
!47 = !DILocation(line: 3, column: 28, scope: !34, atomGroup: 5, atomRank: 1)
!48 = distinct !{!48, !49, !50, !51}
!49 = !DILocation(line: 3, column: 3, scope: !23)
!50 = !DILocation(line: 3, column: 43, scope: !23)
!51 = !{!"llvm.loop.mustprogress"}
!52 = !DILocation(line: 4, column: 3, scope: !13)
!53 = !DILocation(line: 4, column: 7, scope: !13)
!54 = !DILocation(line: 4, column: 7, scope: !13, atomGroup: 7, atomRank: 1)
!55 = !DILocation(line: 5, column: 8, scope: !26)
!56 = !DILocation(line: 5, column: 12, scope: !26)
!57 = !DILocation(line: 5, column: 12, scope: !26, atomGroup: 8, atomRank: 1)
!58 = !DILocation(line: 5, column: 20, scope: !59)
!59 = distinct !DILexicalBlock(scope: !26, file: !1, line: 5, column: 3)
!60 = !DILocation(line: 5, column: 22, scope: !59, atomGroup: 9, atomRank: 1)
!61 = !DILocation(line: 5, column: 3, scope: !26, atomGroup: 10, atomRank: 1)
!62 = !DILocation(line: 5, column: 3, scope: !59)
!63 = !DILocation(line: 5, column: 43, scope: !59)
!64 = !DILocation(line: 5, column: 41, scope: !59)
!65 = !DILocation(line: 5, column: 38, scope: !59)
!66 = !DILocation(line: 5, column: 38, scope: !59, atomGroup: 11, atomRank: 2)
!67 = !DILocation(line: 5, column: 38, scope: !59, atomGroup: 11, atomRank: 1)
!68 = !DILocation(line: 5, column: 36, scope: !59, atomGroup: 13, atomRank: 1)
!69 = !DILocation(line: 5, column: 30, scope: !59)
!70 = !DILocation(line: 5, column: 30, scope: !59, atomGroup: 12, atomRank: 2)
!71 = !DILocation(line: 5, column: 30, scope: !59, atomGroup: 12, atomRank: 1)
!72 = distinct !{!72, !73, !74, !51}
!73 = !DILocation(line: 5, column: 3, scope: !26)
!74 = !DILocation(line: 5, column: 44, scope: !26)
!75 = !DILocation(line: 6, column: 10, scope: !13)
!76 = !DILocation(line: 6, column: 12, scope: !13, atomGroup: 15, atomRank: 2)
!77 = !DILocation(line: 7, column: 1, scope: !13)
!78 = !DILocation(line: 6, column: 3, scope: !13, atomGroup: 15, atomRank: 1)
