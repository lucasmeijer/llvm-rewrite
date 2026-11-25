; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.UNION = type { ptr }

@.str = private unnamed_addr constant [3 x i8] c"ok\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @try(ptr %0) #0 !dbg !16 {
  %2 = alloca %union.UNION, align 8
  %3 = getelementptr inbounds nuw %union.UNION, ptr %2, i32 0, i32 0
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %2, !29, !DIExpression(), !30)
  ret i32 1, !dbg !31
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @test() #0 !dbg !32 {
  %1 = alloca i32, align 4
  %2 = alloca float, align 4
  %3 = alloca %union.UNION, align 8
  %4 = alloca %union.UNION, align 8
    #dbg_declare(ptr %1, !35, !DIExpression(), !36)
    #dbg_declare(ptr %2, !37, !DIExpression(), !38)
  store ptr %1, ptr %3, align 8, !dbg !39
  %5 = getelementptr inbounds nuw %union.UNION, ptr %3, i32 0, i32 0, !dbg !40
  %6 = load ptr, ptr %5, align 8, !dbg !40
  %7 = call i32 @try(ptr %6), !dbg !40
  store ptr %2, ptr %4, align 8, !dbg !41
  %8 = getelementptr inbounds nuw %union.UNION, ptr %4, i32 0, i32 0, !dbg !42
  %9 = load ptr, ptr %8, align 8, !dbg !42
  %10 = call i32 @try(ptr %9), !dbg !42
  %11 = or i32 %7, %10, !dbg !43
  ret i32 %11, !dbg !44
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !45 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @test(), !dbg !46
  %3 = icmp ne i32 %2, 0, !dbg !46
  br i1 %3, label %4, label %6, !dbg !46

4:                                                ; preds = %0
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !48
  br label %6, !dbg !48

6:                                                ; preds = %4, %0
  ret i32 0, !dbg !49
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-23-TransparentUnion.c", directory: ".", checksumkind: CSK_MD5, checksum: "c81c8c7a8a9f0af539200fbdda2d0c63")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 3)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "try", scope: !2, file: !2, line: 8, type: !17, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !28)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "UNION", file: !2, line: 6, baseType: !21)
!21 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !2, line: 3, size: 64, elements: !22)
!22 = !{!23, !26}
!23 = !DIDerivedType(tag: DW_TAG_member, name: "__fptr", scope: !21, file: !2, line: 4, baseType: !24, size: 64)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "__iptr", scope: !21, file: !2, line: 5, baseType: !27, size: 64)
!27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!28 = !{}
!29 = !DILocalVariable(name: "U", arg: 1, scope: !16, file: !2, line: 8, type: !20)
!30 = !DILocation(line: 8, column: 15, scope: !16)
!31 = !DILocation(line: 9, column: 3, scope: !16)
!32 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 11, type: !33, scopeLine: 11, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !28)
!33 = !DISubroutineType(types: !34)
!34 = !{!19}
!35 = !DILocalVariable(name: "I", scope: !32, file: !2, line: 12, type: !19)
!36 = !DILocation(line: 12, column: 7, scope: !32)
!37 = !DILocalVariable(name: "F", scope: !32, file: !2, line: 13, type: !25)
!38 = !DILocation(line: 13, column: 9, scope: !32)
!39 = !DILocation(line: 14, column: 14, scope: !32)
!40 = !DILocation(line: 14, column: 10, scope: !32)
!41 = !DILocation(line: 14, column: 24, scope: !32)
!42 = !DILocation(line: 14, column: 20, scope: !32)
!43 = !DILocation(line: 14, column: 18, scope: !32)
!44 = !DILocation(line: 14, column: 3, scope: !32)
!45 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !33, scopeLine: 17, spFlags: DISPFlagDefinition, unit: !7)
!46 = !DILocation(line: 18, column: 7, scope: !47)
!47 = distinct !DILexicalBlock(scope: !45, file: !2, line: 18, column: 7)
!48 = !DILocation(line: 18, column: 15, scope: !47)
!49 = !DILocation(line: 19, column: 3, scope: !45)
