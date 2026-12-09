; @opt: -passes=inline
; The inliner deletes the dead linkonce_odr callee; ~GlobalValue removes its dead constant users first, so the
; ptrtoint constant expression only a #dbg_value refers to is destroyed and the record gets poison (jai printed
; a dangling ptrtoint (ptr <badref>)). From llvm-test-suite SingleSource/Regression/C++/pointer_method -g.
target triple = "x86_64-unknown-linux-gnu"

define i32 @main() {
    #dbg_value(i64 ptrtoint (ptr @_ZN1B1iEv to i64), !4, !DIExpression(DW_OP_LLVM_fragment, 0, 64), !11)
  call void @_ZN1B1iEv()
  ret i32 0
}

define linkonce_odr void @_ZN1B1iEv() {
  ret void
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus_14, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "pointer_method.cpp", directory: ".", checksumkind: CSK_MD5, checksum: "0410b3a20f7be7d4acd4ed1a79413c1f")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "Fn", arg: 2, scope: !5, file: !1, line: 13, type: !8)
!5 = distinct !DISubprogram(name: "foo", linkageName: "_Z3fooiM1BFvvE", scope: !1, file: !1, line: 13, type: !6, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !2, keyInstructions: true)
!6 = distinct !DISubroutineType(types: !7)
!7 = !{null}
!8 = !DIDerivedType(tag: DW_TAG_ptr_to_member_type, baseType: !9, size: 128, extraData: !10)
!9 = !DISubroutineType(types: !7)
!10 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "B", file: !1, line: 3, size: 32, flags: DIFlagTypePassByValue, elements: !2, identifier: "_ZTS1B")
!11 = !DILocation(line: 0, scope: !5)
