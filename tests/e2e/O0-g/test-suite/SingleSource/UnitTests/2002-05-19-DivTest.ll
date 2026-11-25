; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @testL(i64 noundef %0) #0 !dbg !23 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !27, !DIExpression(), !28)
  %3 = load i64, ptr %2, align 8, !dbg !29
  %4 = sdiv i64 %3, 16, !dbg !30
  %5 = trunc i64 %4 to i32, !dbg !31
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5), !dbg !32
  %7 = load i64, ptr %2, align 8, !dbg !33
  %8 = sdiv i64 %7, 70368744177664, !dbg !34
  %9 = trunc i64 %8 to i32, !dbg !35
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9), !dbg !36
  ret void, !dbg !37
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(i32 noundef %0) #0 !dbg !38 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !41, !DIExpression(), !42)
  %3 = load i32, ptr %2, align 4, !dbg !43
  %4 = sdiv i32 %3, 1, !dbg !44
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !45
  %6 = load i32, ptr %2, align 4, !dbg !46
  %7 = sdiv i32 %6, 16, !dbg !47
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !48
  %9 = load i32, ptr %2, align 4, !dbg !49
  %10 = sdiv i32 %9, 262144, !dbg !50
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !51
  %12 = load i32, ptr %2, align 4, !dbg !52
  %13 = sdiv i32 %12, 1073741824, !dbg !53
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %13), !dbg !54
  ret void, !dbg !55
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !56 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !59, !DIExpression(), !60)
  store i32 -1048576, ptr %2, align 4, !dbg !60
    #dbg_declare(ptr %3, !61, !DIExpression(), !62)
  store i64 -9007199254740992, ptr %3, align 8, !dbg !62
  %4 = load i32, ptr %2, align 4, !dbg !63
  %5 = add nsw i32 %4, 32, !dbg !64
  call void @test(i32 noundef %5), !dbg !65
  %6 = load i32, ptr %2, align 4, !dbg !66
  %7 = add nsw i32 %6, 33, !dbg !67
  call void @test(i32 noundef %7), !dbg !68
  %8 = load i64, ptr %3, align 8, !dbg !69
  %9 = add nsw i64 %8, 64, !dbg !70
  call void @testL(i64 noundef %9), !dbg !71
  %10 = load i64, ptr %3, align 8, !dbg !72
  %11 = add nsw i64 %10, 65, !dbg !73
  call void @testL(i64 noundef %11), !dbg !74
  ret i32 0, !dbg !75
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "147c93ba4ab9f254789c083da67959a0")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !15, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !11, line: 27, baseType: !12)
!11 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !13, line: 44, baseType: !14)
!13 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !{!0}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "testL", scope: !2, file: !2, line: 9, type: !24, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !26)
!24 = !DISubroutineType(types: !25)
!25 = !{null, !10}
!26 = !{}
!27 = !DILocalVariable(name: "Arg", arg: 1, scope: !23, file: !2, line: 9, type: !10)
!28 = !DILocation(line: 9, column: 20, scope: !23)
!29 = !DILocation(line: 10, column: 25, scope: !23)
!30 = !DILocation(line: 10, column: 29, scope: !23)
!31 = !DILocation(line: 10, column: 18, scope: !23)
!32 = !DILocation(line: 10, column: 3, scope: !23)
!33 = !DILocation(line: 11, column: 25, scope: !23)
!34 = !DILocation(line: 11, column: 29, scope: !23)
!35 = !DILocation(line: 11, column: 18, scope: !23)
!36 = !DILocation(line: 11, column: 3, scope: !23)
!37 = !DILocation(line: 12, column: 1, scope: !23)
!38 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 14, type: !39, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !26)
!39 = !DISubroutineType(types: !40)
!40 = !{null, !9}
!41 = !DILocalVariable(name: "Arg", arg: 1, scope: !38, file: !2, line: 14, type: !9)
!42 = !DILocation(line: 14, column: 15, scope: !38)
!43 = !DILocation(line: 15, column: 18, scope: !38)
!44 = !DILocation(line: 15, column: 22, scope: !38)
!45 = !DILocation(line: 15, column: 3, scope: !38)
!46 = !DILocation(line: 16, column: 18, scope: !38)
!47 = !DILocation(line: 16, column: 22, scope: !38)
!48 = !DILocation(line: 16, column: 3, scope: !38)
!49 = !DILocation(line: 17, column: 18, scope: !38)
!50 = !DILocation(line: 17, column: 22, scope: !38)
!51 = !DILocation(line: 17, column: 3, scope: !38)
!52 = !DILocation(line: 18, column: 18, scope: !38)
!53 = !DILocation(line: 18, column: 22, scope: !38)
!54 = !DILocation(line: 18, column: 3, scope: !38)
!55 = !DILocation(line: 19, column: 1, scope: !38)
!56 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 21, type: !57, scopeLine: 21, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !26)
!57 = !DISubroutineType(types: !58)
!58 = !{!9}
!59 = !DILocalVariable(name: "B20", scope: !56, file: !2, line: 22, type: !9)
!60 = !DILocation(line: 22, column: 7, scope: !56)
!61 = !DILocalVariable(name: "B53", scope: !56, file: !2, line: 23, type: !10)
!62 = !DILocation(line: 23, column: 11, scope: !56)
!63 = !DILocation(line: 25, column: 8, scope: !56)
!64 = !DILocation(line: 25, column: 12, scope: !56)
!65 = !DILocation(line: 25, column: 3, scope: !56)
!66 = !DILocation(line: 26, column: 8, scope: !56)
!67 = !DILocation(line: 26, column: 12, scope: !56)
!68 = !DILocation(line: 26, column: 3, scope: !56)
!69 = !DILocation(line: 28, column: 9, scope: !56)
!70 = !DILocation(line: 28, column: 13, scope: !56)
!71 = !DILocation(line: 28, column: 3, scope: !56)
!72 = !DILocation(line: 29, column: 9, scope: !56)
!73 = !DILocation(line: 29, column: 13, scope: !56)
!74 = !DILocation(line: 29, column: 3, scope: !56)
!75 = !DILocation(line: 31, column: 3, scope: !56)
