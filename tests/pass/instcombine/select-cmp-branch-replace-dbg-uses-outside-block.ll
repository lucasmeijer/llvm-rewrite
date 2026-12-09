; @opt: -passes='instcombine<max-iterations=1;no-verify-fixpoint>'
; replacedSelectWithOperand (icmp eq of a select feeding a branch) uses Value::replaceUsesOutsideBlock, which also
; redirects #dbg_value records outside the select's block to the operand (jai left them on the select, which
; then died: poison). Reduced from llvm-test-suite Misc-C++/bigfib -g under default<O2>.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i64 @_ZNKSt7__cxx1115basic_stringbufIcSt11char_traitsIcESaIcEE3strEv(ptr %0, i1 %.not.i.not) {
_ZNKSt7__cxx1115basic_stringbufIcSt11char_traitsIcESaIcEE12_M_high_markEv.exit:
  %spec.select.i = select i1 %.not.i.not, ptr null, ptr %0
  %.not = icmp eq ptr %spec.select.i, null
  br i1 %.not, label %3, label %1

1:                                                ; preds = %_ZNKSt7__cxx1115basic_stringbufIcSt11char_traitsIcESaIcEE12_M_high_markEv.exit
    #dbg_value(ptr %spec.select.i, !4, !DIExpression(), !18)
  %2 = ptrtoint ptr %spec.select.i to i64
  ret i64 %2

3:                                                ; preds = %_ZNKSt7__cxx1115basic_stringbufIcSt11char_traitsIcESaIcEE12_M_high_markEv.exit
  ret i64 0
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus_14, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, enums: !2, retainedTypes: !2, globals: !2, imports: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "bigfib.cpp", directory: ".", checksumkind: CSK_MD5, checksum: "29152ca2bcf8e8549be07ca0547cd517")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "__last", arg: 3, scope: !5, file: !6, line: 1880, type: !15)
!5 = distinct !DISubprogram(name: "assign<char *, void>", linkageName: "_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE6assignIPcvEERS4_T_S8_", scope: !7, file: !6, line: 1880, type: !11, scopeLine: 1881, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, templateParams: !2, declaration: !12, retainedNodes: !2, keyInstructions: true)
!6 = !DIFile(filename: "/usr/lib/gcc/x86_64-linux-gnu/15/../../../../include/c++/15/bits/basic_string.h", directory: "", checksumkind: CSK_MD5, checksum: "54a9a30a0b501f9ec6d735b7d829c2c3")
!7 = distinct !DICompositeType(tag: DW_TAG_class_type, name: "basic_string<char, std::char_traits<char>, std::allocator<char> >", scope: !9, file: !8, line: 1008, size: 256, flags: DIFlagTypePassByReference | DIFlagNonTrivial, elements: !2, templateParams: !2, identifier: "_ZTSNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE")
!8 = !DIFile(filename: "/usr/lib/gcc/x86_64-linux-gnu/15/../../../../include/c++/15/bits/basic_string.tcc", directory: "", checksumkind: CSK_MD5, checksum: "ae1074cab6b583707efdb40bf0099caf")
!9 = !DINamespace(name: "__cxx11", scope: !10, exportSymbols: true)
!10 = !DINamespace(name: "std", scope: null)
!11 = distinct !DISubroutineType(types: !2)
!12 = !DISubprogram(name: "assign<char *, void>", linkageName: "_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE6assignIPcvEERS4_T_S8_", scope: !7, file: !6, line: 1880, type: !11, scopeLine: 1880, flags: DIFlagPublic | DIFlagPrototyped, spFlags: DISPFlagOptimized, templateParams: !13)
!13 = !{!14, !17}
!14 = !DITemplateTypeParameter(name: "_InputIterator", type: !15)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !16, size: 64)
!16 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!17 = !DITemplateTypeParameter(type: null)
!18 = !DILocation(line: 0, scope: !5, inlinedAt: !19)
!19 = distinct !DILocation(line: 256, column: 10, scope: !20)
!20 = distinct !DILexicalBlock(scope: !22, file: !21, line: 255, column: 17)
!21 = !DIFile(filename: "/usr/lib/gcc/x86_64-linux-gnu/15/../../../../include/c++/15/sstream", directory: "", checksumkind: CSK_MD5, checksum: "885b7d229d8dcf3ad5bb087b5a5a1fb4")
!22 = distinct !DISubprogram(name: "str", linkageName: "_ZNKSt7__cxx1115basic_stringbufIcSt11char_traitsIcESaIcEE3strEv", scope: !23, file: !21, line: 252, type: !25, scopeLine: 253, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, declaration: !26, retainedNodes: !2, keyInstructions: true)
!23 = !DICompositeType(tag: DW_TAG_class_type, name: "basic_stringbuf<char, std::char_traits<char>, std::allocator<char> >", scope: !9, file: !24, line: 295, size: 832, flags: DIFlagFwdDecl | DIFlagNonTrivial)
!24 = !DIFile(filename: "/usr/lib/gcc/x86_64-linux-gnu/15/../../../../include/c++/15/bits/sstream.tcc", directory: "", checksumkind: CSK_MD5, checksum: "de3723b929f14af1731389010c14893b")
!25 = distinct !DISubroutineType(types: !2)
!26 = !DISubprogram(name: "str", linkageName: "_ZNKSt7__cxx1115basic_stringbufIcSt11char_traitsIcESaIcEE3strEv", scope: !23, file: !21, line: 252, type: !25, scopeLine: 252, flags: DIFlagPublic | DIFlagPrototyped, spFlags: DISPFlagOptimized)
