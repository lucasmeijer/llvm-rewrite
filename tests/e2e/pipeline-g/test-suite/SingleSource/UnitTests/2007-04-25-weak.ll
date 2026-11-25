; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !13 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !22
    #dbg_declare(ptr %2, !18, !DIExpression(), !23)
  store ptr @test_weak, ptr %2, align 8, !dbg !24, !tbaa !25
  %4 = load ptr, ptr %2, align 8, !dbg !27, !tbaa !25
  %5 = icmp ne ptr %4, null, !dbg !29
  br i1 %5, label %6, label %9, !dbg !30

6:                                                ; preds = %0
  %7 = load ptr, ptr %2, align 8, !dbg !31, !tbaa !25
  %8 = call i32 (...) %7(), !dbg !31
  store i32 1, ptr %1, align 4, !dbg !33
  store i32 1, ptr %3, align 4
  br label %10, !dbg !33

9:                                                ; preds = %0
  store i32 0, ptr %1, align 4, !dbg !34
  store i32 1, ptr %3, align 4
  br label %10, !dbg !34

10:                                               ; preds = %9, %6
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !35
  %11 = load i32, ptr %1, align 4, !dbg !36
  ret i32 %11, !dbg !37
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare extern_weak i32 @test_weak(...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c", directory: ".", checksumkind: CSK_MD5, checksum: "89dec2f86cd1e0447adc876fa6894e9e")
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
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 8, type: !14, scopeLine: 8, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18}
!18 = !DILocalVariable(name: "t", scope: !13, file: !1, line: 9, type: !19)
!19 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !20, size: 64)
!20 = !DISubroutineType(types: !21)
!21 = !{!16, null}
!22 = !DILocation(line: 9, column: 3, scope: !13)
!23 = !DILocation(line: 9, column: 9, scope: !13)
!24 = !DILocation(line: 9, column: 9, scope: !13, atomGroup: 1, atomRank: 1)
!25 = !{!26, !26, i64 0}
!26 = !{!"any pointer", !11, i64 0}
!27 = !DILocation(line: 10, column: 7, scope: !28)
!28 = distinct !DILexicalBlock(scope: !13, file: !1, line: 10, column: 7)
!29 = !DILocation(line: 10, column: 7, scope: !28, atomGroup: 2, atomRank: 2)
!30 = !DILocation(line: 10, column: 7, scope: !28, atomGroup: 2, atomRank: 1)
!31 = !DILocation(line: 11, column: 5, scope: !32)
!32 = distinct !DILexicalBlock(scope: !28, file: !1, line: 10, column: 10)
!33 = !DILocation(line: 12, column: 5, scope: !32, atomGroup: 3, atomRank: 1)
!34 = !DILocation(line: 14, column: 3, scope: !13, atomGroup: 4, atomRank: 1)
!35 = !DILocation(line: 15, column: 1, scope: !13)
!36 = !DILocation(line: 15, column: 1, scope: !13, atomGroup: 5, atomRank: 2)
!37 = !DILocation(line: 15, column: 1, scope: !13, atomGroup: 5, atomRank: 1)
