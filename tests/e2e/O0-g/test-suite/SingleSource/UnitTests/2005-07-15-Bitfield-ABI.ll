; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { i32 }

@.str = private unnamed_addr constant [4 x i8] c"%x\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(ptr noundef %0, i32 noundef %1) #0 !dbg !16 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !27, !DIExpression(), !28)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !29, !DIExpression(), !30)
  %5 = load i32, ptr %4, align 4, !dbg !31
  %6 = load ptr, ptr %3, align 8, !dbg !32
  %7 = load i32, ptr %6, align 4, !dbg !33
  %8 = and i32 %5, 15, !dbg !33
  %9 = shl i32 %8, 6, !dbg !33
  %10 = and i32 %7, -961, !dbg !33
  %11 = or i32 %10, %9, !dbg !33
  store i32 %11, ptr %6, align 4, !dbg !33
  %12 = shl i32 %8, 28, !dbg !33
  %13 = ashr i32 %12, 28, !dbg !33
  ret void, !dbg !34
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  %2 = alloca %union.anon, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !43, !DIExpression(), !44)
  store i32 -1, ptr %2, align 4, !dbg !45
  call void @test(ptr noundef %2, i32 noundef 0), !dbg !46
  %3 = load i32, ptr %2, align 4, !dbg !47
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %3), !dbg !48
  ret i32 0, !dbg !49
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c", directory: ".", checksumkind: CSK_MD5, checksum: "912266ffc7866def147ff05463ba479f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 9, type: !17, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !26)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19, !23}
!19 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !20, size: 64)
!20 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "X", file: !2, line: 3, size: 32, elements: !21)
!21 = !{!22, !24, !25}
!22 = !DIDerivedType(tag: DW_TAG_member, name: "Q", scope: !20, file: !2, line: 4, baseType: !23, size: 6, flags: DIFlagBitField, extraData: i64 0)
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !20, file: !2, line: 5, baseType: !23, size: 4, offset: 6, flags: DIFlagBitField, extraData: i64 0)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "Z", scope: !20, file: !2, line: 6, baseType: !23, size: 22, offset: 10, flags: DIFlagBitField, extraData: i64 0)
!26 = !{}
!27 = !DILocalVariable(name: "P", arg: 1, scope: !16, file: !2, line: 9, type: !19)
!28 = !DILocation(line: 9, column: 21, scope: !16)
!29 = !DILocalVariable(name: "A", arg: 2, scope: !16, file: !2, line: 9, type: !23)
!30 = !DILocation(line: 9, column: 28, scope: !16)
!31 = !DILocation(line: 10, column: 11, scope: !16)
!32 = !DILocation(line: 10, column: 4, scope: !16)
!33 = !DILocation(line: 10, column: 9, scope: !16)
!34 = !DILocation(line: 11, column: 1, scope: !16)
!35 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !36, scopeLine: 15, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !38)
!36 = !DISubroutineType(types: !37)
!37 = !{!23}
!38 = !{!39}
!39 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !35, file: !2, line: 16, size: 32, elements: !40)
!40 = !{!41, !42}
!41 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !39, file: !2, line: 17, baseType: !23, size: 32)
!42 = !DIDerivedType(tag: DW_TAG_member, name: "Z", scope: !39, file: !2, line: 18, baseType: !20, size: 32)
!43 = !DILocalVariable(name: "U", scope: !35, file: !2, line: 19, type: !39)
!44 = !DILocation(line: 19, column: 5, scope: !35)
!45 = !DILocation(line: 20, column: 7, scope: !35)
!46 = !DILocation(line: 21, column: 3, scope: !35)
!47 = !DILocation(line: 22, column: 20, scope: !35)
!48 = !DILocation(line: 22, column: 3, scope: !35)
!49 = !DILocation(line: 23, column: 3, scope: !35)
