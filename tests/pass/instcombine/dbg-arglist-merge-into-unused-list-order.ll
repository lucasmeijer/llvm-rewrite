; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
; DIArgLists live in the LLVMContext until merged into an equal one, also when no record uses them any more: a
; list whose operand changes is RAUW'd to such an existing list, which keeps its older tracking position, and that
; decides findDbgUsers' order (and so the order of the two records rewriteDebugUsers moves after the zext at the
; end). Reduced from llvm-test-suite gcc-c-torture/execute/20000113-1 -g under default<O2>.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i32 @foobar(i32 %0, i8 %1) {
  %3 = trunc i32 %0 to i8
  %4 = and i8 %1, 1
  %5 = and i8 %1, 1
  %6 = shl i8 %5, 1
  %7 = or i8 %4, %6
  %8 = and i8 %3, 1
  %9 = shl i8 %8, 3
  %10 = or i8 %7, %9
    #dbg_value(i8 %10, !3, !DIExpression(DW_OP_LLVM_fragment, 0, 8), !8)
  br label %11

11:                                               ; preds = %2
  %12 = lshr i8 %10, 3
  %13 = zext i8 %12 to i32
  ret i32 %13
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "20000113-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "042cc52f7ba5a964d150ddde77cef579")
!2 = !{i32 2, !"Debug Info Version", i32 3}
!3 = !DILocalVariable(name: "b", scope: !4, file: !1, line: 10, type: !7)
!4 = distinct !DISubprogram(name: "foobar", scope: !1, file: !1, line: 7, type: !5, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !6, keyInstructions: true)
!5 = !DISubroutineType(types: !6)
!6 = !{}
!7 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "x", file: !1, line: 1, size: 32, elements: !6)
!8 = !DILocation(line: 0, scope: !4)
