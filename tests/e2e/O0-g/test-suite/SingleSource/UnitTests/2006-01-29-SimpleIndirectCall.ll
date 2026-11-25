; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"Hello, world!\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"Goodbye, world!\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @hello() #0 !dbg !21 {
  %1 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !24
  ret void, !dbg !25
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @goodbye() #0 !dbg !26 {
  %1 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !27
  ret void, !dbg !28
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !29 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !36, !DIExpression(), !37)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !38, !DIExpression(), !39)
    #dbg_declare(ptr %6, !40, !DIExpression(), !44)
  %7 = load i32, ptr %4, align 4, !dbg !45
  %8 = icmp sgt i32 %7, 1, !dbg !46
  %9 = zext i1 %8 to i64, !dbg !47
  %10 = select i1 %8, ptr @hello, ptr @goodbye, !dbg !47
  store ptr %10, ptr %6, align 8, !dbg !44
  %11 = load ptr, ptr %6, align 8, !dbg !48
  call void (...) %11(), !dbg !48
  ret i32 0, !dbg !49
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c", directory: ".", checksumkind: CSK_MD5, checksum: "6a9dc5398a652b3544865914461a9515")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "hello", scope: !2, file: !2, line: 5, type: !22, scopeLine: 5, spFlags: DISPFlagDefinition, unit: !12)
!22 = !DISubroutineType(types: !23)
!23 = !{null}
!24 = !DILocation(line: 6, column: 3, scope: !21)
!25 = !DILocation(line: 7, column: 1, scope: !21)
!26 = distinct !DISubprogram(name: "goodbye", scope: !2, file: !2, line: 9, type: !22, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !12)
!27 = !DILocation(line: 10, column: 3, scope: !26)
!28 = !DILocation(line: 11, column: 1, scope: !26)
!29 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !30, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !35)
!30 = !DISubroutineType(types: !31)
!31 = !{!32, !32, !33}
!32 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !34, size: 64)
!34 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!35 = !{}
!36 = !DILocalVariable(name: "argc", arg: 1, scope: !29, file: !2, line: 13, type: !32)
!37 = !DILocation(line: 13, column: 14, scope: !29)
!38 = !DILocalVariable(name: "argv", arg: 2, scope: !29, file: !2, line: 13, type: !33)
!39 = !DILocation(line: 13, column: 27, scope: !29)
!40 = !DILocalVariable(name: "f", scope: !29, file: !2, line: 14, type: !41)
!41 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !42, size: 64)
!42 = !DISubroutineType(types: !43)
!43 = !{null, null}
!44 = !DILocation(line: 14, column: 10, scope: !29)
!45 = !DILocation(line: 14, column: 18, scope: !29)
!46 = !DILocation(line: 14, column: 23, scope: !29)
!47 = !DILocation(line: 14, column: 17, scope: !29)
!48 = !DILocation(line: 15, column: 3, scope: !29)
!49 = !DILocation(line: 16, column: 3, scope: !29)
