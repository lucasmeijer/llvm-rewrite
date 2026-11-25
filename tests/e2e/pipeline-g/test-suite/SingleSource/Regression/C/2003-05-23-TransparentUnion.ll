; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.UNION = type { ptr }

@.str = private unnamed_addr constant [3 x i8] c"ok\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @try(ptr %0) #0 !dbg !20 {
  %2 = alloca %union.UNION, align 8
  %3 = getelementptr inbounds nuw %union.UNION, ptr %2, i32 0, i32 0
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  ret i32 1, !dbg !35
}

; Function Attrs: nounwind uwtable
define dso_local i32 @test() #0 !dbg !36 {
  %1 = alloca i32, align 4
  %2 = alloca float, align 4
  %3 = alloca %union.UNION, align 8
  %4 = alloca %union.UNION, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !42
    #dbg_declare(ptr %1, !40, !DIExpression(), !43)
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !44
    #dbg_declare(ptr %2, !41, !DIExpression(), !45)
  store ptr %1, ptr %3, align 8, !dbg !46, !tbaa !47
  %5 = getelementptr inbounds nuw %union.UNION, ptr %3, i32 0, i32 0, !dbg !48
  %6 = load ptr, ptr %5, align 8, !dbg !48
  %7 = call i32 @try(ptr %6), !dbg !48
  store ptr %2, ptr %4, align 8, !dbg !49, !tbaa !47
  %8 = getelementptr inbounds nuw %union.UNION, ptr %4, i32 0, i32 0, !dbg !50
  %9 = load ptr, ptr %8, align 8, !dbg !50
  %10 = call i32 @try(ptr %9), !dbg !50
  %11 = or i32 %7, %10, !dbg !51
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !52
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !52
  ret i32 %11, !dbg !53
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !54 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @test(), !dbg !55
  %3 = icmp ne i32 %2, 0, !dbg !57
  br i1 %3, label %4, label %6, !dbg !58

4:                                                ; preds = %0
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !59
  br label %6, !dbg !59

6:                                                ; preds = %4, %0
  ret i32 0, !dbg !60
}

declare !dbg !61 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c", directory: ".", checksumkind: CSK_MD5, checksum: "c81c8c7a8a9f0af539200fbdda2d0c63")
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
!20 = distinct !DISubprogram(name: "try", scope: !2, file: !2, line: 8, type: !21, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !32, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "UNION", file: !2, line: 6, baseType: !25)
!25 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !2, line: 3, size: 64, elements: !26)
!26 = !{!27, !30}
!27 = !DIDerivedType(tag: DW_TAG_member, name: "__fptr", scope: !25, file: !2, line: 4, baseType: !28, size: 64)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !29, size: 64)
!29 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "__iptr", scope: !25, file: !2, line: 5, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!32 = !{!33}
!33 = !DILocalVariable(name: "U", arg: 1, scope: !20, file: !2, line: 8, type: !24)
!34 = !DILocation(line: 8, column: 15, scope: !20)
!35 = !DILocation(line: 9, column: 3, scope: !20, atomGroup: 1, atomRank: 1)
!36 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 11, type: !37, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !39, keyInstructions: true)
!37 = !DISubroutineType(types: !38)
!38 = !{!23}
!39 = !{!40, !41}
!40 = !DILocalVariable(name: "I", scope: !36, file: !2, line: 12, type: !23)
!41 = !DILocalVariable(name: "F", scope: !36, file: !2, line: 13, type: !29)
!42 = !DILocation(line: 12, column: 3, scope: !36)
!43 = !DILocation(line: 12, column: 7, scope: !36)
!44 = !DILocation(line: 13, column: 3, scope: !36)
!45 = !DILocation(line: 13, column: 9, scope: !36)
!46 = !DILocation(line: 14, column: 14, scope: !36, atomGroup: 1, atomRank: 1)
!47 = !{!18, !18, i64 0}
!48 = !DILocation(line: 14, column: 10, scope: !36)
!49 = !DILocation(line: 14, column: 24, scope: !36, atomGroup: 1, atomRank: 1)
!50 = !DILocation(line: 14, column: 20, scope: !36)
!51 = !DILocation(line: 14, column: 18, scope: !36, atomGroup: 2, atomRank: 2)
!52 = !DILocation(line: 15, column: 1, scope: !36)
!53 = !DILocation(line: 14, column: 3, scope: !36, atomGroup: 2, atomRank: 1)
!54 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !37, scopeLine: 17, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!55 = !DILocation(line: 18, column: 7, scope: !56)
!56 = distinct !DILexicalBlock(scope: !54, file: !2, line: 18, column: 7)
!57 = !DILocation(line: 18, column: 7, scope: !56, atomGroup: 1, atomRank: 2)
!58 = !DILocation(line: 18, column: 7, scope: !56, atomGroup: 1, atomRank: 1)
!59 = !DILocation(line: 18, column: 15, scope: !56)
!60 = !DILocation(line: 19, column: 3, scope: !54, atomGroup: 2, atomRank: 1)
!61 = !DISubprogram(name: "printf", scope: !62, file: !62, line: 370, type: !63, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!62 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!63 = !DISubroutineType(types: !64)
!64 = !{!23, !65, null}
!65 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !66)
!66 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !67, size: 64)
!67 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
