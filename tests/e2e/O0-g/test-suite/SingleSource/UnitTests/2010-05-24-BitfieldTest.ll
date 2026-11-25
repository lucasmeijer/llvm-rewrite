; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.ia32_mcg_cap_t = type { i64 }

@.str = private unnamed_addr constant [11 x i8] c"ctl_p == 0\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [74 x i8] c"tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c\00", align 1, !dbg !7
@__PRETTY_FUNCTION__.main = private unnamed_addr constant [23 x i8] c"int main(int, char **)\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !27 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca %union.ia32_mcg_cap_t, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !34, !DIExpression(), !35)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !36, !DIExpression(), !37)
    #dbg_declare(ptr %6, !38, !DIExpression(), !40)
    #dbg_declare(ptr %7, !41, !DIExpression(), !51)
  store i64 2054, ptr %7, align 8, !dbg !52
  %8 = load i16, ptr %7, align 8, !dbg !53
  %9 = lshr i16 %8, 8, !dbg !53
  %10 = and i16 %9, 1, !dbg !53
  %11 = zext i16 %10 to i64, !dbg !53
  store i64 %11, ptr %6, align 8, !dbg !54
  %12 = load i64, ptr %6, align 8, !dbg !55
  %13 = icmp eq i64 %12, 0, !dbg !58
  br i1 %13, label %14, label %15, !dbg !58

14:                                               ; preds = %2
  br label %16, !dbg !58

15:                                               ; preds = %2
  call void @__assert_fail(ptr noundef @.str, ptr noundef @.str.1, i32 noundef 19, ptr noundef @__PRETTY_FUNCTION__.main) #2, !dbg !59
  unreachable, !dbg !59

16:                                               ; preds = %14
  ret i32 0, !dbg !60
}

; Function Attrs: cold noreturn nounwind
declare void @__assert_fail(ptr noundef, ptr noundef, i32 noundef, ptr noundef) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { cold noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { cold noreturn nounwind }

!llvm.dbg.cu = !{!18}
!llvm.module.flags = !{!20, !21, !22, !23, !24, !25}
!llvm.ident = !{!26}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "fbccfaabf91625f5c7de6a27637958c7")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 592, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 74)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 184, elements: !16)
!15 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!16 = !{!17}
!17 = !DISubrange(count: 23)
!18 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !19, splitDebugInlining: false, nameTableKind: None)
!19 = !{!0, !7, !12}
!20 = !{i32 7, !"Dwarf Version", i32 5}
!21 = !{i32 2, !"Debug Info Version", i32 3}
!22 = !{i32 8, !"PIC Level", i32 2}
!23 = !{i32 7, !"PIE Level", i32 2}
!24 = !{i32 7, !"uwtable", i32 2}
!25 = !{i32 7, !"frame-pointer", i32 2}
!26 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 12, type: !28, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !18, retainedNodes: !33)
!28 = !DISubroutineType(types: !29)
!29 = !{!30, !30, !31}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!33 = !{}
!34 = !DILocalVariable(name: "argc", arg: 1, scope: !27, file: !2, line: 12, type: !30)
!35 = !DILocation(line: 12, column: 14, scope: !27)
!36 = !DILocalVariable(name: "argv", arg: 2, scope: !27, file: !2, line: 12, type: !31)
!37 = !DILocation(line: 12, column: 26, scope: !27)
!38 = !DILocalVariable(name: "ctl_p", scope: !27, file: !2, line: 13, type: !39)
!39 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!40 = !DILocation(line: 13, column: 21, scope: !27)
!41 = !DILocalVariable(name: "ia32_mcg_cap", scope: !27, file: !2, line: 14, type: !42)
!42 = !DIDerivedType(tag: DW_TAG_typedef, name: "ia32_mcg_cap_t", file: !2, line: 10, baseType: !43)
!43 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !2, line: 4, size: 64, elements: !44)
!44 = !{!45, !50}
!45 = !DIDerivedType(tag: DW_TAG_member, name: "bits", scope: !43, file: !2, line: 8, baseType: !46, size: 64)
!46 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !43, file: !2, line: 5, size: 64, elements: !47)
!47 = !{!48, !49}
!48 = !DIDerivedType(tag: DW_TAG_member, name: "count", scope: !46, file: !2, line: 6, baseType: !39, size: 8, flags: DIFlagBitField, extraData: i64 0)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "mcg_ctl_p", scope: !46, file: !2, line: 7, baseType: !39, size: 1, offset: 8, flags: DIFlagBitField, extraData: i64 0)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "u64", scope: !43, file: !2, line: 9, baseType: !39, size: 64)
!51 = !DILocation(line: 14, column: 19, scope: !27)
!52 = !DILocation(line: 16, column: 19, scope: !27)
!53 = !DILocation(line: 18, column: 28, scope: !27)
!54 = !DILocation(line: 18, column: 8, scope: !27)
!55 = !DILocation(line: 19, column: 9, scope: !56)
!56 = distinct !DILexicalBlock(scope: !57, file: !2, line: 19, column: 9)
!57 = distinct !DILexicalBlock(scope: !27, file: !2, line: 19, column: 2)
!58 = !DILocation(line: 19, column: 15, scope: !56)
!59 = !DILocation(line: 19, column: 2, scope: !56)
!60 = !DILocation(line: 21, column: 2, scope: !27)
