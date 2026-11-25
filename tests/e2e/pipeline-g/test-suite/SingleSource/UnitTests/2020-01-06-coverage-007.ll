; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@b = dso_local constant i32 -1, align 4, !dbg !0
@a = dso_local global i32 0, align 4, !dbg !20
@c = dso_local constant i32 0, align 4, !dbg !27
@d = dso_local global i16 0, align 2, !dbg !30
@.str = private unnamed_addr constant [8 x i8] c"a = %u\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"b = %u\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"c = %u\0A\00", align 1, !dbg !13
@.str.3 = private unnamed_addr constant [9 x i8] c"d = %hi\0A\00", align 1, !dbg !15

; Function Attrs: nounwind uwtable
define dso_local void @e() #0 !dbg !47 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !53
    #dbg_declare(ptr %1, !51, !DIExpression(), !54)
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !55
    #dbg_declare(ptr %2, !52, !DIExpression(), !56)
  %3 = load i32, ptr @a, align 4, !dbg !57, !tbaa !58
  %4 = udiv i32 -1, %3, !dbg !59
  store i32 %4, ptr %1, align 4, !dbg !60, !tbaa !58
  %5 = load i32, ptr %1, align 4, !dbg !61, !tbaa !58
  store i32 %5, ptr %2, align 4, !dbg !62, !tbaa !58
  %6 = load i32, ptr %2, align 4, !dbg !63, !tbaa !58
  %7 = load i32, ptr @c, align 4, !dbg !64, !tbaa !58
  %8 = icmp ult i32 %6, %7, !dbg !65
  %9 = zext i1 %8 to i32, !dbg !66
  %10 = trunc i32 %9 to i16, !dbg !67
  store i16 %10, ptr @d, align 2, !dbg !68, !tbaa !69
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !71
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !71
  ret void, !dbg !72
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !73 {
  %1 = alloca i32, align 4
  %2 = alloca i16, align 2
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !80
    #dbg_declare(ptr %2, !78, !DIExpression(), !81)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !82
    #dbg_declare(ptr %3, !79, !DIExpression(), !83)
  store i32 3, ptr %3, align 4, !dbg !84, !tbaa !58
  store i16 -32767, ptr %2, align 2, !dbg !85, !tbaa !69
  %4 = load i16, ptr %2, align 2, !dbg !86, !tbaa !69
  store i16 %4, ptr @d, align 2, !dbg !87, !tbaa !69
  %5 = load i32, ptr %3, align 4, !dbg !88, !tbaa !58
  store i32 %5, ptr @a, align 4, !dbg !89, !tbaa !58
  call void @e(), !dbg !90
  %6 = load i32, ptr @a, align 4, !dbg !91, !tbaa !58
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6), !dbg !92
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef -1), !dbg !93
  %9 = load i32, ptr @c, align 4, !dbg !94, !tbaa !58
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %9), !dbg !95
  %11 = load i16, ptr @d, align 2, !dbg !96, !tbaa !69
  %12 = sext i16 %11 to i32, !dbg !96
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %12), !dbg !97
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !98
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !98
  ret i32 0, !dbg !99
}

declare !dbg !100 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!36, !37, !38, !39, !40}
!llvm.ident = !{!41}
!llvm.errno.tbaa = !{!42}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !29, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-007.c", directory: ".", checksumkind: CSK_MD5, checksum: "b0459d3b8e55ff212c827aed6c441fd5")
!4 = !{!0, !5, !11, !13, !15, !20, !27, !30}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 28, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 29, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 30, type: !7, isLocal: true, isDefinition: true)
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(scope: null, file: !3, line: 31, type: !17, isLocal: true, isDefinition: true)
!17 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !18)
!18 = !{!19}
!19 = !DISubrange(count: 9)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !22, isLocal: false, isDefinition: true)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !23, line: 26, baseType: !24)
!23 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !25, line: 42, baseType: !26)
!25 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!26 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 6, type: !29, isLocal: false, isDefinition: true)
!29 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !22)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 7, type: !32, isLocal: false, isDefinition: true)
!32 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !33, line: 25, baseType: !34)
!33 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!34 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !25, line: 39, baseType: !35)
!35 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!36 = !{i32 7, !"Dwarf Version", i32 5}
!37 = !{i32 2, !"Debug Info Version", i32 3}
!38 = !{i32 8, !"PIC Level", i32 2}
!39 = !{i32 7, !"PIE Level", i32 2}
!40 = !{i32 7, !"uwtable", i32 2}
!41 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!42 = !{!43, !44, i64 0}
!43 = !{!"__libc_errno", !44, i64 0}
!44 = !{!"int", !45, i64 0}
!45 = !{!"omnipotent char", !46, i64 0}
!46 = !{!"Simple C/C++ TBAA"}
!47 = distinct !DISubprogram(name: "e", scope: !3, file: !3, line: 9, type: !48, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !50, keyInstructions: true)
!48 = !DISubroutineType(types: !49)
!49 = !{null}
!50 = !{!51, !52}
!51 = !DILocalVariable(name: "f", scope: !47, file: !3, line: 10, type: !22)
!52 = !DILocalVariable(name: "g", scope: !47, file: !3, line: 11, type: !22)
!53 = !DILocation(line: 10, column: 3, scope: !47)
!54 = !DILocation(line: 10, column: 12, scope: !47)
!55 = !DILocation(line: 11, column: 3, scope: !47)
!56 = !DILocation(line: 11, column: 12, scope: !47)
!57 = !DILocation(line: 12, column: 11, scope: !47)
!58 = !{!44, !44, i64 0}
!59 = !DILocation(line: 12, column: 9, scope: !47, atomGroup: 1, atomRank: 2)
!60 = !DILocation(line: 12, column: 5, scope: !47, atomGroup: 1, atomRank: 1)
!61 = !DILocation(line: 13, column: 7, scope: !47, atomGroup: 2, atomRank: 2)
!62 = !DILocation(line: 13, column: 5, scope: !47, atomGroup: 2, atomRank: 1)
!63 = !DILocation(line: 14, column: 7, scope: !47)
!64 = !DILocation(line: 14, column: 11, scope: !47)
!65 = !DILocation(line: 14, column: 9, scope: !47, atomGroup: 3, atomRank: 4)
!66 = !DILocation(line: 14, column: 9, scope: !47, atomGroup: 3, atomRank: 3)
!67 = !DILocation(line: 14, column: 7, scope: !47, atomGroup: 3, atomRank: 2)
!68 = !DILocation(line: 14, column: 5, scope: !47, atomGroup: 3, atomRank: 1)
!69 = !{!70, !70, i64 0}
!70 = !{!"short", !45, i64 0}
!71 = !DILocation(line: 15, column: 1, scope: !47)
!72 = !DILocation(line: 15, column: 1, scope: !47, atomGroup: 4, atomRank: 1)
!73 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 17, type: !74, scopeLine: 17, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !77, keyInstructions: true)
!74 = !DISubroutineType(types: !75)
!75 = !{!76}
!76 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!77 = !{!78, !79}
!78 = !DILocalVariable(name: "val_2", scope: !73, file: !3, line: 18, type: !32)
!79 = !DILocalVariable(name: "val_1", scope: !73, file: !3, line: 19, type: !22)
!80 = !DILocation(line: 18, column: 3, scope: !73)
!81 = !DILocation(line: 18, column: 11, scope: !73)
!82 = !DILocation(line: 19, column: 3, scope: !73)
!83 = !DILocation(line: 19, column: 12, scope: !73)
!84 = !DILocation(line: 21, column: 9, scope: !73, atomGroup: 1, atomRank: 1)
!85 = !DILocation(line: 22, column: 9, scope: !73, atomGroup: 2, atomRank: 1)
!86 = !DILocation(line: 24, column: 7, scope: !73, atomGroup: 3, atomRank: 2)
!87 = !DILocation(line: 24, column: 5, scope: !73, atomGroup: 3, atomRank: 1)
!88 = !DILocation(line: 25, column: 7, scope: !73, atomGroup: 4, atomRank: 2)
!89 = !DILocation(line: 25, column: 5, scope: !73, atomGroup: 4, atomRank: 1)
!90 = !DILocation(line: 26, column: 3, scope: !73)
!91 = !DILocation(line: 28, column: 31, scope: !73)
!92 = !DILocation(line: 28, column: 3, scope: !73)
!93 = !DILocation(line: 29, column: 3, scope: !73)
!94 = !DILocation(line: 30, column: 31, scope: !73)
!95 = !DILocation(line: 30, column: 3, scope: !73)
!96 = !DILocation(line: 31, column: 31, scope: !73)
!97 = !DILocation(line: 31, column: 3, scope: !73)
!98 = !DILocation(line: 34, column: 1, scope: !73)
!99 = !DILocation(line: 33, column: 3, scope: !73, atomGroup: 6, atomRank: 1)
!100 = !DISubprogram(name: "printf", scope: !101, file: !101, line: 370, type: !102, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!101 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!102 = !DISubroutineType(types: !103)
!103 = !{!76, !104, null}
!104 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !105)
!105 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !106, size: 64)
!106 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
