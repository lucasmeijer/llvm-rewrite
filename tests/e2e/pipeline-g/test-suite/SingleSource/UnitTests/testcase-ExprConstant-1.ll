; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca [66 x i32], align 16
  %3 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !35
    #dbg_declare(ptr %2, !25, !DIExpression(), !36)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !37
    #dbg_declare(ptr %3, !33, !DIExpression(), !38)
  %4 = getelementptr inbounds [66 x i32], ptr %2, i64 0, i64 2, !dbg !39
  store i32 5, ptr %4, align 8, !dbg !40, !tbaa !41
  %5 = getelementptr inbounds [66 x i32], ptr %2, i64 0, i64 5, !dbg !42
  store ptr %5, ptr %3, align 8, !dbg !43, !tbaa !44
  %6 = getelementptr inbounds [66 x i32], ptr %2, i64 0, i64 2, !dbg !47
  %7 = load i32, ptr %6, align 8, !dbg !47, !tbaa !41
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !48
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !49
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !49
  ret i32 1, !dbg !50
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !53 i32 @printf(ptr noundef, ...) #2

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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 15, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-ExprConstant-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "663daa95d26fed479059e5e1048718e1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 3)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !21, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !33}
!25 = !DILocalVariable(name: "x", scope: !20, file: !2, line: 10, type: !26)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, size: 2112, elements: !31)
!27 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !28, line: 26, baseType: !29)
!28 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!29 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !30, line: 41, baseType: !23)
!30 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!31 = !{!32}
!32 = !DISubrange(count: 66)
!33 = !DILocalVariable(name: "p", scope: !20, file: !2, line: 11, type: !34)
!34 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!35 = !DILocation(line: 10, column: 3, scope: !20)
!36 = !DILocation(line: 10, column: 11, scope: !20)
!37 = !DILocation(line: 11, column: 3, scope: !20)
!38 = !DILocation(line: 11, column: 12, scope: !20)
!39 = !DILocation(line: 13, column: 3, scope: !20)
!40 = !DILocation(line: 13, column: 8, scope: !20, atomGroup: 1, atomRank: 1)
!41 = !{!17, !17, i64 0}
!42 = !DILocation(line: 14, column: 8, scope: !20, atomGroup: 2, atomRank: 2)
!43 = !DILocation(line: 14, column: 5, scope: !20, atomGroup: 2, atomRank: 1)
!44 = !{!45, !45, i64 0}
!45 = !{!"p1 int", !46, i64 0}
!46 = !{!"any pointer", !18, i64 0}
!47 = !DILocation(line: 15, column: 22, scope: !20)
!48 = !DILocation(line: 15, column: 3, scope: !20)
!49 = !DILocation(line: 20, column: 1, scope: !20)
!50 = !DILocation(line: 17, column: 5, scope: !51, atomGroup: 4, atomRank: 1)
!51 = distinct !DILexicalBlock(scope: !52, file: !2, line: 16, column: 28)
!52 = distinct !DILexicalBlock(scope: !20, file: !2, line: 16, column: 7)
!53 = !DISubprogram(name: "printf", scope: !54, file: !54, line: 370, type: !55, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!54 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!55 = !DISubroutineType(types: !56)
!56 = !{!23, !57, null}
!57 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !58)
!58 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !59, size: 64)
!59 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
