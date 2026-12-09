; CodeGenPrepare's address-mode matcher promotes the zext of %v speculatively (TypePromotionTransaction): its
; UsesReplacer points the #dbg_value at the promoted value, the transaction is rolled back, and the removed
; instructions are deleted at the end of the iteration (`I->deleteValue()`), whose ValueAsMetadata::handleDeletion
; turns any record still referring to them into poison. jai kept a reference to the unlinked instruction and crashed
; in placeDbgValues (15 llvm-test-suite programs compiled with -g, llc -O2).
; @opt: -passes='require<profile-summary>,function(codegenprepare)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i32 @kernel(i32 %x, ptr %p, ptr %t) !dbg !5 {
entry:
  br label %loop

loop:
  %v = and i32 %x, 255
    #dbg_value(i32 %v, !4, !DIExpression(), !9)
  indirectbr ptr %t, [label %loop, label %store, label %load]

store:
  %0 = zext i32 %v to i64
  %1 = getelementptr i8, ptr %p, i64 %0
  store i32 0, ptr %1, align 4
  ret i32 0

load:
  %2 = zext i32 %v to i64
  %3 = getelementptr i8, ptr %p, i64 %2
  %4 = load i32, ptr %3, align 4
  ret i32 %4
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug)
!1 = !DIFile(filename: "dbgpromo.c", directory: "/tmp")
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "s1", scope: !5, file: !1, line: 65, type: !8)
!5 = distinct !DISubprogram(name: "kernel", scope: !1, file: !1, line: 60, type: !7, scopeLine: 61, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0)
!7 = !DISubroutineType(types: !{})
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !DILocation(line: 0, scope: !5)
