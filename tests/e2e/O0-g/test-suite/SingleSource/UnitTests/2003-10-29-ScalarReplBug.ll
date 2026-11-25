; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.data = type { [80 x i8], i32, i32 }

@.str = private unnamed_addr constant [4 x i8] c"%u\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.data, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  %3 = getelementptr inbounds nuw %struct.data, ptr %2, i32 0, i32 2, !dbg !35
  store i32 0, ptr %3, align 4, !dbg !36
  call void @iter(ptr noundef @callback, ptr noundef %2), !dbg !37
  ret i32 0, !dbg !38
}

; Function Attrs: noinline nounwind uwtable
define internal void @iter(ptr noundef %0, ptr noundef %1) #0 !dbg !39 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !46, !DIExpression(), !47)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !48, !DIExpression(), !49)
  %5 = load ptr, ptr %3, align 8, !dbg !50
  %6 = load ptr, ptr %4, align 8, !dbg !51
  %7 = call i32 %5(ptr noundef %6), !dbg !50
  ret void, !dbg !52
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @callback(ptr noundef %0) #0 !dbg !53 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !54, !DIExpression(), !55)
    #dbg_declare(ptr %3, !56, !DIExpression(), !57)
  %4 = load ptr, ptr %2, align 8, !dbg !58
  store ptr %4, ptr %3, align 8, !dbg !57
  %5 = load ptr, ptr %3, align 8, !dbg !59
  %6 = getelementptr inbounds nuw %struct.data, ptr %5, i32 0, i32 2, !dbg !60
  %7 = load i32, ptr %6, align 4, !dbg !60
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !61
  %9 = load ptr, ptr %3, align 8, !dbg !62
  %10 = getelementptr inbounds nuw %struct.data, ptr %9, i32 0, i32 2, !dbg !63
  %11 = load i32, ptr %10, align 4, !dbg !63
  %12 = icmp eq i32 %11, 0, !dbg !64
  %13 = zext i1 %12 to i32, !dbg !64
  ret i32 %13, !dbg !65
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!22, !23, !24, !25, !26, !27}
!llvm.ident = !{!28}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c", directory: ".", checksumkind: CSK_MD5, checksum: "ae75ff03ff1a2518323fc60cbdd060c9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !21, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "data", file: !2, line: 7, baseType: !11)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 3, size: 704, elements: !12)
!12 = !{!13, !17, !19}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "name", scope: !11, file: !2, line: 4, baseType: !14, size: 640)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 640, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 80)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !11, file: !2, line: 5, baseType: !18, size: 32, offset: 640)
!18 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "uval", scope: !11, file: !2, line: 6, baseType: !20, size: 32, offset: 672)
!20 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!21 = !{!0}
!22 = !{i32 7, !"Dwarf Version", i32 5}
!23 = !{i32 2, !"Debug Info Version", i32 3}
!24 = !{i32 8, !"PIC Level", i32 2}
!25 = !{i32 7, !"PIE Level", i32 2}
!26 = !{i32 7, !"uwtable", i32 2}
!27 = !{i32 7, !"frame-pointer", i32 2}
!28 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!29 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 25, type: !30, scopeLine: 26, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !32)
!30 = !DISubroutineType(types: !31)
!31 = !{!18}
!32 = !{}
!33 = !DILocalVariable(name: "d", scope: !29, file: !2, line: 27, type: !10)
!34 = !DILocation(line: 27, column: 8, scope: !29)
!35 = !DILocation(line: 29, column: 5, scope: !29)
!36 = !DILocation(line: 29, column: 10, scope: !29)
!37 = !DILocation(line: 30, column: 3, scope: !29)
!38 = !DILocation(line: 31, column: 3, scope: !29)
!39 = distinct !DISubprogram(name: "iter", scope: !2, file: !2, line: 20, type: !40, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !32)
!40 = !DISubroutineType(types: !41)
!41 = !{null, !42, !45}
!42 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !43, size: 64)
!43 = !DISubroutineType(types: !44)
!44 = !{!18, !45}
!45 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!46 = !DILocalVariable(name: "cb", arg: 1, scope: !39, file: !2, line: 20, type: !42)
!47 = !DILocation(line: 20, column: 24, scope: !39)
!48 = !DILocalVariable(name: "d", arg: 2, scope: !39, file: !2, line: 20, type: !45)
!49 = !DILocation(line: 20, column: 42, scope: !39)
!50 = !DILocation(line: 22, column: 3, scope: !39)
!51 = !DILocation(line: 22, column: 6, scope: !39)
!52 = !DILocation(line: 23, column: 1, scope: !39)
!53 = distinct !DISubprogram(name: "callback", scope: !2, file: !2, line: 12, type: !43, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !32)
!54 = !DILocalVariable(name: "d", arg: 1, scope: !53, file: !2, line: 12, type: !45)
!55 = !DILocation(line: 12, column: 27, scope: !53)
!56 = !DILocalVariable(name: "iter_data", scope: !53, file: !2, line: 14, type: !9)
!57 = !DILocation(line: 14, column: 9, scope: !53)
!58 = !DILocation(line: 14, column: 29, scope: !53)
!59 = !DILocation(line: 16, column: 18, scope: !53)
!60 = !DILocation(line: 16, column: 29, scope: !53)
!61 = !DILocation(line: 16, column: 3, scope: !53)
!62 = !DILocation(line: 17, column: 10, scope: !53)
!63 = !DILocation(line: 17, column: 21, scope: !53)
!64 = !DILocation(line: 17, column: 26, scope: !53)
!65 = !DILocation(line: 17, column: 3, scope: !53)
