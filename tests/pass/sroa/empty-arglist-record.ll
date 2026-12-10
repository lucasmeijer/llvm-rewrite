; A #dbg_value whose location is an empty DIArgList has no location operands: DbgVariableRecord::isKillLocation is
; true unless the expression is complex. SROA's debug-info migration asks it for every record of the split alloca.
; @opt: -passes=sroa

define i32 @f(i32 %a, i32 %b) !dbg !5 {
entry:
  %x = alloca i32, align 4
    #dbg_declare(ptr %x, !9, !DIExpression(), !15)
  store i32 %a, ptr %x, align 4
    #dbg_value(!DIArgList(), !9, !DIExpression(), !15)
    #dbg_value(!DIArgList(), !9, !DIExpression(DW_OP_constu, 4, DW_OP_stack_value), !15)
  %v = load i32, ptr %x, align 4
  %s = add i32 %v, %b
  ret i32 %s
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3, !4}
!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug)
!1 = !DIFile(filename: "t.c", directory: "/")
!3 = !{i32 7, !"Dwarf Version", i32 5}
!4 = !{i32 2, !"Debug Info Version", i32 3}
!5 = distinct !DISubprogram(name: "f", scope: !1, file: !1, line: 1, type: !6, scopeLine: 1, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0)
!6 = !DISubroutineType(types: !7)
!7 = !{null}
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !DILocalVariable(name: "x", scope: !5, file: !1, line: 2, type: !8)
!15 = !DILocation(line: 2, column: 1, scope: !5)
