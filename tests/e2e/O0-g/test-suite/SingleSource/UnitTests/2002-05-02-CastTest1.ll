; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [14 x i8] c"bs0  = %d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !23, !DIExpression(), !24)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !25, !DIExpression(), !26)
    #dbg_declare(ptr %6, !27, !DIExpression(), !29)
  store i8 -1, ptr %6, align 1, !dbg !29
    #dbg_declare(ptr %7, !30, !DIExpression(), !32)
  store i8 -1, ptr %7, align 1, !dbg !32
  %8 = load i8, ptr %6, align 1, !dbg !33
  %9 = sext i8 %8 to i32, !dbg !33
  %10 = load i8, ptr %7, align 1, !dbg !34
  %11 = zext i8 %10 to i32, !dbg !34
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9, i32 noundef %11), !dbg !35
  ret i32 0, !dbg !36
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c", directory: ".", checksumkind: CSK_MD5, checksum: "ed91439d2dfe19051d970266f71e6535")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 4, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!22 = !{}
!23 = !DILocalVariable(name: "argc", arg: 1, scope: !16, file: !2, line: 4, type: !19)
!24 = !DILocation(line: 4, column: 10, scope: !16)
!25 = !DILocalVariable(name: "argv", arg: 2, scope: !16, file: !2, line: 4, type: !20)
!26 = !DILocation(line: 4, column: 23, scope: !16)
!27 = !DILocalVariable(name: "c0", scope: !16, file: !2, line: 6, type: !28)
!28 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!29 = !DILocation(line: 6, column: 15, scope: !16)
!30 = !DILocalVariable(name: "c1", scope: !16, file: !2, line: 7, type: !31)
!31 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!32 = !DILocation(line: 7, column: 17, scope: !16)
!33 = !DILocation(line: 8, column: 28, scope: !16)
!34 = !DILocation(line: 8, column: 32, scope: !16)
!35 = !DILocation(line: 8, column: 3, scope: !16)
!36 = !DILocation(line: 9, column: 3, scope: !16)
