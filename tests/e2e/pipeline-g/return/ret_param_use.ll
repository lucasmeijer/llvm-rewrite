; @source: tests/e2e/src/return/ret_param_use.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/return/ret_param_use.c'
source_filename = "tests/e2e/src/return/ret_param_use.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !13 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !23
    #dbg_declare(ptr %4, !21, !DIExpression(), !24)
  store ptr %1, ptr %5, align 8, !tbaa !25
    #dbg_declare(ptr %5, !22, !DIExpression(), !29)
  %6 = load ptr, ptr %5, align 8, !dbg !30, !tbaa !25
  %7 = load i32, ptr %4, align 4, !dbg !31, !tbaa !23
  %8 = add nsw i32 %7, 10, !dbg !32
  ret i32 %8, !dbg !33
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/return/ret_param_use.c", directory: ".", checksumkind: CSK_MD5, checksum: "16687802a0579e1d68cde59f457b662e")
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
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 1, type: !14, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !20, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16, !17}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!19 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!20 = !{!21, !22}
!21 = !DILocalVariable(name: "argc", arg: 1, scope: !13, file: !1, line: 1, type: !16)
!22 = !DILocalVariable(name: "argv", arg: 2, scope: !13, file: !1, line: 1, type: !17)
!23 = !{!10, !10, i64 0}
!24 = !DILocation(line: 1, column: 14, scope: !13)
!25 = !{!26, !26, i64 0}
!26 = !{!"p2 omnipotent char", !27, i64 0}
!27 = !{!"any p2 pointer", !28, i64 0}
!28 = !{!"any pointer", !11, i64 0}
!29 = !DILocation(line: 1, column: 27, scope: !13)
!30 = !DILocation(line: 2, column: 9, scope: !13)
!31 = !DILocation(line: 3, column: 10, scope: !13)
!32 = !DILocation(line: 3, column: 15, scope: !13, atomGroup: 1, atomRank: 2)
!33 = !DILocation(line: 3, column: 3, scope: !13, atomGroup: 1, atomRank: 1)
