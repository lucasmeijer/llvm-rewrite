; hoistCommonCodeFromSuccessors hoists the two identical loads; replacing the second by the first turns both
; #dbg_value(!DIArgList(i64 0, i8 %load)) records into the same DIArgList (LLVM re-uniques a DIArgList whose argument
; is RAUW'd), so hoistLockstepIdenticalDbgVariableRecords finds them identical and hoists both before the branch.
; Found by scripts/fuzz (gen c with -g, -O2; reduced to this SimplifyCFG run).
; @opt: -passes='simplifycfg<hoist-common-insts>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define fastcc i8 @func_2(i1 %0) {
  br i1 %0, label %2, label %4

common.ret:                                       ; preds = %4, %2
  %common.ret.op = phi i8 [ 0, %2 ], [ 0, %4 ]
  ret i8 %common.ret.op

2:                                                ; preds = %1
  %3 = load i8, ptr null, align 1
    #dbg_value(!DIArgList(i64 0, i8 %3), !4, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 8, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_minus, DW_OP_stack_value), !12)
  br label %common.ret

4:                                                ; preds = %1
  %5 = load i8, ptr null, align 1
    #dbg_value(!DIArgList(i64 0, i8 %5), !4, !DIExpression(DW_OP_LLVM_arg, 0, DW_OP_LLVM_arg, 1, DW_OP_LLVM_convert, 8, DW_ATE_unsigned, DW_OP_LLVM_convert, 64, DW_ATE_unsigned, DW_OP_minus, DW_OP_stack_value), !20)
  %6 = zext i8 %5 to i64
  br label %common.ret
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, globals: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "prog.c", directory: ".", checksumkind: CSK_MD5, checksum: "256bc3dc3e21a050a2b091e13699436b")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "l11", scope: !5, file: !1, line: 109, type: !7)
!5 = distinct !DISubprogram(name: "func_1", scope: !1, file: !1, line: 108, type: !6, scopeLine: 108, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !2, keyInstructions: true)
!6 = distinct !DISubroutineType(types: !2)
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !8, line: 27, baseType: !9)
!8 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!9 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !10, line: 45, baseType: !11)
!10 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!11 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!12 = !DILocation(line: 0, scope: !5, inlinedAt: !13)
!13 = distinct !DILocation(line: 156, column: 31, scope: !14)
!14 = distinct !DILexicalBlock(scope: !15, file: !1, line: 155, column: 61)
!15 = distinct !DILexicalBlock(scope: !16, file: !1, line: 155, column: 13)
!16 = distinct !DILexicalBlock(scope: !17, file: !1, line: 154, column: 148)
!17 = distinct !DILexicalBlock(scope: !18, file: !1, line: 154, column: 9)
!18 = distinct !DISubprogram(name: "func_2", scope: !1, file: !1, line: 153, type: !19, scopeLine: 153, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !2, keyInstructions: true)
!19 = !DISubroutineType(types: !2)
!20 = !DILocation(line: 0, scope: !5, inlinedAt: !21)
!21 = distinct !DILocation(line: 159, column: 25, scope: !22)
!22 = distinct !DILexicalBlock(scope: !17, file: !1, line: 158, column: 12)
