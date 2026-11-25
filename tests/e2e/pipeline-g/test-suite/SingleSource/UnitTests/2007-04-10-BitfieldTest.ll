; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.u = type { %struct.anon }
%struct.anon = type { i64 }

@.str = private unnamed_addr constant [12 x i8] c"p = 0x%02X\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca %union.u, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !51
    #dbg_declare(ptr %4, !27, !DIExpression(), !52)
  store ptr %1, ptr %5, align 8, !tbaa !53
    #dbg_declare(ptr %5, !28, !DIExpression(), !57)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !58
    #dbg_declare(ptr %6, !29, !DIExpression(), !59)
  store i64 82351535429844991, ptr %6, align 8, !dbg !60, !tbaa !61
  %7 = load i64, ptr %6, align 8, !dbg !62
  %8 = lshr i64 %7, 48, !dbg !62
  %9 = and i64 %8, 255, !dbg !62
  %10 = trunc i64 %9 to i32, !dbg !62
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !63
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !64
  ret i32 0, !dbg !65
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !66 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 28, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-10-BitfieldTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "f3fde0b7b63d8d93651eeba000c57803")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 24, type: !21, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!26 = !{!27, !28, !29}
!27 = !DILocalVariable(name: "argc", arg: 1, scope: !20, file: !2, line: 24, type: !23)
!28 = !DILocalVariable(name: "argv", arg: 2, scope: !20, file: !2, line: 24, type: !24)
!29 = !DILocalVariable(name: "uu", scope: !20, file: !2, line: 26, type: !30)
!30 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "u", file: !2, line: 4, size: 64, elements: !31)
!31 = !{!32, !49}
!32 = !DIDerivedType(tag: DW_TAG_member, name: "s", scope: !30, file: !2, line: 20, baseType: !33, size: 64)
!33 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !30, file: !2, line: 5, size: 64, elements: !34)
!34 = !{!35, !37, !38, !39, !40, !41, !42, !43, !44, !45, !46, !47, !48}
!35 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !33, file: !2, line: 6, baseType: !36, size: 8, flags: DIFlagBitField, extraData: i64 0)
!36 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !33, file: !2, line: 7, baseType: !36, size: 3, offset: 8, flags: DIFlagBitField, extraData: i64 0)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !33, file: !2, line: 8, baseType: !36, size: 3, offset: 11, flags: DIFlagBitField, extraData: i64 0)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !33, file: !2, line: 9, baseType: !36, size: 3, offset: 14, flags: DIFlagBitField, extraData: i64 0)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !33, file: !2, line: 10, baseType: !36, size: 3, offset: 17, flags: DIFlagBitField, extraData: i64 0)
!41 = !DIDerivedType(tag: DW_TAG_member, name: "f", scope: !33, file: !2, line: 11, baseType: !36, size: 3, offset: 20, flags: DIFlagBitField, extraData: i64 0)
!42 = !DIDerivedType(tag: DW_TAG_member, name: "g", scope: !33, file: !2, line: 12, baseType: !36, size: 3, offset: 23, flags: DIFlagBitField, extraData: i64 0)
!43 = !DIDerivedType(tag: DW_TAG_member, name: "h", scope: !33, file: !2, line: 13, baseType: !36, size: 3, offset: 26, flags: DIFlagBitField, extraData: i64 0)
!44 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !33, file: !2, line: 14, baseType: !36, size: 3, offset: 29, flags: DIFlagBitField, extraData: i64 0)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "n", scope: !33, file: !2, line: 16, baseType: !36, size: 8, offset: 32, flags: DIFlagBitField, extraData: i64 0)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "o", scope: !33, file: !2, line: 17, baseType: !36, size: 8, offset: 40, flags: DIFlagBitField, extraData: i64 0)
!47 = !DIDerivedType(tag: DW_TAG_member, name: "p", scope: !33, file: !2, line: 18, baseType: !36, size: 8, offset: 48, flags: DIFlagBitField, extraData: i64 0)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "q", scope: !33, file: !2, line: 19, baseType: !36, size: 8, offset: 56, flags: DIFlagBitField, extraData: i64 0)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "token", scope: !30, file: !2, line: 21, baseType: !50, size: 64)
!50 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!51 = !{!17, !17, i64 0}
!52 = !DILocation(line: 24, column: 14, scope: !20)
!53 = !{!54, !54, i64 0}
!54 = !{!"p2 omnipotent char", !55, i64 0}
!55 = !{!"any p2 pointer", !56, i64 0}
!56 = !{!"any pointer", !18, i64 0}
!57 = !DILocation(line: 24, column: 26, scope: !20)
!58 = !DILocation(line: 26, column: 9, scope: !20)
!59 = !DILocation(line: 26, column: 17, scope: !20)
!60 = !DILocation(line: 27, column: 18, scope: !20, atomGroup: 1, atomRank: 1)
!61 = !{!18, !18, i64 0}
!62 = !DILocation(line: 28, column: 37, scope: !20)
!63 = !DILocation(line: 28, column: 9, scope: !20)
!64 = !DILocation(line: 30, column: 1, scope: !20)
!65 = !DILocation(line: 29, column: 9, scope: !20, atomGroup: 3, atomRank: 1)
!66 = !DISubprogram(name: "printf", scope: !67, file: !67, line: 370, type: !68, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!67 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!68 = !DISubroutineType(types: !69)
!69 = !{!23, !70, null}
!70 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !71)
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !72, size: 64)
!72 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
