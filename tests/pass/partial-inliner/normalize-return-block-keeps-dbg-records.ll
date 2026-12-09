; PartialInliner's normalizeReturnBlock splits the return block at getFirstNonPHIIt(): that iterator has the head
; bit, so the #dbg_value in front of the `ret` moves into the new return block (and, after the clone is inlined, into
; @main with the phi folded to 0). We split without the head bit and lost the record. Found by scripts/fuzz (gen c3,
; pipeline-g, -passes=partial-inliner; llvm-reduce'd).
; @opt: -passes=partial-inliner
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i64 @main() {
  %1 = call fastcc i64 @func_2()
  ret i64 %1
}

define fastcc i64 @func_2() {
  br i1 false, label %1, label %7

1:                                                ; preds = %0
  %2 = and i8 0, 0
  %3 = zext i8 0 to i64
  %4 = shl i64 0, 0
  br i1 false, label %6, label %5

5:                                                ; preds = %1
  br label %7

6:                                                ; preds = %1
  br label %7

7:                                                ; preds = %6, %5, %0
  %.0 = phi i16 [ 0, %0 ], [ 0, %5 ], [ 0, %6 ]
    #dbg_value(i16 %.0, !4, !DIExpression(), !12)
  ret i64 0
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, globals: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "prog.c", directory: ".", checksumkind: CSK_MD5, checksum: "740e80099ebd8bbe89da6d2c53da2a17")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "p2", arg: 3, scope: !5, file: !1, line: 88, type: !7)
!5 = distinct !DISubprogram(name: "func_2", scope: !1, file: !1, line: 88, type: !6, scopeLine: 88, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !2, keyInstructions: true)
!6 = !DISubroutineType(types: !2)
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !8, line: 25, baseType: !9)
!8 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!9 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !10, line: 39, baseType: !11)
!10 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!11 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!12 = !DILocation(line: 0, scope: !5)
