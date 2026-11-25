; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.ia32_mcg_cap_t = type { i64 }

@.str = private unnamed_addr constant [11 x i8] c"ctl_p == 0\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [74 x i8] c"tests/e2e/src/test-suite/SingleSource/UnitTests/2010-05-24-BitfieldTest.c\00", align 1, !dbg !7
@__PRETTY_FUNCTION__.main = private unnamed_addr constant [23 x i8] c"int main(int, char **)\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !31 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca %union.ia32_mcg_cap_t, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !52
    #dbg_declare(ptr %4, !38, !DIExpression(), !53)
  store ptr %1, ptr %5, align 8, !tbaa !54
    #dbg_declare(ptr %5, !39, !DIExpression(), !58)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !59
    #dbg_declare(ptr %6, !40, !DIExpression(), !60)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !61
    #dbg_declare(ptr %7, !42, !DIExpression(), !62)
  store i64 2054, ptr %7, align 8, !dbg !63, !tbaa !64
  %8 = load i16, ptr %7, align 8, !dbg !65
  %9 = lshr i16 %8, 8, !dbg !65
  %10 = and i16 %9, 1, !dbg !66
  %11 = zext i16 %10 to i64, !dbg !67
  store i64 %11, ptr %6, align 8, !dbg !68, !tbaa !69
  %12 = load i64, ptr %6, align 8, !dbg !71, !tbaa !69
  %13 = icmp eq i64 %12, 0, !dbg !74
  br i1 %13, label %14, label %15, !dbg !75

14:                                               ; preds = %2
  br label %16, !dbg !76

15:                                               ; preds = %2
  call void @__assert_fail(ptr noundef @.str, ptr noundef @.str.1, i32 noundef 19, ptr noundef @__PRETTY_FUNCTION__.main) #4, !dbg !77
  unreachable, !dbg !77

16:                                               ; preds = %14
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !78
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !78
  ret i32 0, !dbg !79
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: cold noreturn nounwind
declare void @__assert_fail(ptr noundef, ptr noundef, i32 noundef, ptr noundef) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { cold noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }
attributes #4 = { cold noreturn nounwind }

!llvm.dbg.cu = !{!18}
!llvm.module.flags = !{!20, !21, !22, !23, !24}
!llvm.ident = !{!25}
!llvm.errno.tbaa = !{!26}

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
!18 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !19, splitDebugInlining: false, nameTableKind: None)
!19 = !{!0, !7, !12}
!20 = !{i32 7, !"Dwarf Version", i32 5}
!21 = !{i32 2, !"Debug Info Version", i32 3}
!22 = !{i32 8, !"PIC Level", i32 2}
!23 = !{i32 7, !"PIE Level", i32 2}
!24 = !{i32 7, !"uwtable", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"__libc_errno", !28, i64 0}
!28 = !{!"int", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C/C++ TBAA"}
!31 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 12, type: !32, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !18, retainedNodes: !37, keyInstructions: true)
!32 = !DISubroutineType(types: !33)
!33 = !{!34, !34, !35}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!37 = !{!38, !39, !40, !42}
!38 = !DILocalVariable(name: "argc", arg: 1, scope: !31, file: !2, line: 12, type: !34)
!39 = !DILocalVariable(name: "argv", arg: 2, scope: !31, file: !2, line: 12, type: !35)
!40 = !DILocalVariable(name: "ctl_p", scope: !31, file: !2, line: 13, type: !41)
!41 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!42 = !DILocalVariable(name: "ia32_mcg_cap", scope: !31, file: !2, line: 14, type: !43)
!43 = !DIDerivedType(tag: DW_TAG_typedef, name: "ia32_mcg_cap_t", file: !2, line: 10, baseType: !44)
!44 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !2, line: 4, size: 64, elements: !45)
!45 = !{!46, !51}
!46 = !DIDerivedType(tag: DW_TAG_member, name: "bits", scope: !44, file: !2, line: 8, baseType: !47, size: 64)
!47 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !44, file: !2, line: 5, size: 64, elements: !48)
!48 = !{!49, !50}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "count", scope: !47, file: !2, line: 6, baseType: !41, size: 8, flags: DIFlagBitField, extraData: i64 0)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "mcg_ctl_p", scope: !47, file: !2, line: 7, baseType: !41, size: 1, offset: 8, flags: DIFlagBitField, extraData: i64 0)
!51 = !DIDerivedType(tag: DW_TAG_member, name: "u64", scope: !44, file: !2, line: 9, baseType: !41, size: 64)
!52 = !{!28, !28, i64 0}
!53 = !DILocation(line: 12, column: 14, scope: !31)
!54 = !{!55, !55, i64 0}
!55 = !{!"p2 omnipotent char", !56, i64 0}
!56 = !{!"any p2 pointer", !57, i64 0}
!57 = !{!"any pointer", !29, i64 0}
!58 = !DILocation(line: 12, column: 26, scope: !31)
!59 = !DILocation(line: 13, column: 2, scope: !31)
!60 = !DILocation(line: 13, column: 21, scope: !31)
!61 = !DILocation(line: 14, column: 2, scope: !31)
!62 = !DILocation(line: 14, column: 19, scope: !31)
!63 = !DILocation(line: 16, column: 19, scope: !31, atomGroup: 1, atomRank: 1)
!64 = !{!29, !29, i64 0}
!65 = !DILocation(line: 18, column: 28, scope: !31)
!66 = !DILocation(line: 18, column: 28, scope: !31, atomGroup: 2, atomRank: 3)
!67 = !DILocation(line: 18, column: 28, scope: !31, atomGroup: 2, atomRank: 2)
!68 = !DILocation(line: 18, column: 8, scope: !31, atomGroup: 2, atomRank: 1)
!69 = !{!70, !70, i64 0}
!70 = !{!"long long", !29, i64 0}
!71 = !DILocation(line: 19, column: 9, scope: !72)
!72 = distinct !DILexicalBlock(scope: !73, file: !2, line: 19, column: 9)
!73 = distinct !DILexicalBlock(scope: !31, file: !2, line: 19, column: 2)
!74 = !DILocation(line: 19, column: 15, scope: !72, atomGroup: 3, atomRank: 2)
!75 = !DILocation(line: 19, column: 15, scope: !72, atomGroup: 3, atomRank: 1)
!76 = !DILocation(line: 19, column: 15, scope: !72)
!77 = !DILocation(line: 19, column: 2, scope: !72)
!78 = !DILocation(line: 22, column: 1, scope: !31)
!79 = !DILocation(line: 21, column: 2, scope: !31, atomGroup: 5, atomRank: 1)
