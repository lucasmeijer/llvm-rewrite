; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { [9 x i8] }

@f = dso_local global i32 0, align 4, !dbg !0
@__const.main.m = private unnamed_addr constant { i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 5, i8 0, i8 -40, i8 -1, i8 -1, i8 79, i8 0, i8 20, i8 0 }, align 1
@h = dso_local global %struct.S zeroinitializer, align 1, !dbg !13
@.str = private unnamed_addr constant [2 x i8] c"1\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !34 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.S, align 1
  store i32 0, ptr %1, align 4
  br label %3, !dbg !38

3:                                                ; preds = %7, %0
  %4 = load i32, ptr @f, align 4, !dbg !39
  %5 = icmp ne i32 %4, 0, !dbg !42
  br i1 %5, label %6, label %10, !dbg !42

6:                                                ; preds = %3
    #dbg_declare(ptr %2, !43, !DIExpression(), !45)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %2, ptr align 1 @__const.main.m, i64 9, i1 false), !dbg !45
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 @h, ptr align 1 %2, i64 9, i1 false), !dbg !46
  br label %7, !dbg !47

7:                                                ; preds = %6
  %8 = load i32, ptr @f, align 4, !dbg !48
  %9 = add nsw i32 %8, 1, !dbg !48
  store i32 %9, ptr @f, align 4, !dbg !48
  br label %3, !dbg !49, !llvm.loop !50

10:                                               ; preds = %3
  %11 = load i72, ptr @h, align 1, !dbg !53
  %12 = shl i72 %11, 14, !dbg !53
  %13 = ashr i72 %12, 57, !dbg !53
  %14 = trunc i72 %13 to i32, !dbg !53
  %15 = sext i32 %14 to i64, !dbg !55
  %16 = load i72, ptr @h, align 1, !dbg !56
  %17 = shl i72 %16, 14, !dbg !56
  %18 = ashr i72 %17, 57, !dbg !56
  %19 = trunc i72 %18 to i32, !dbg !56
  %20 = load i72, ptr @h, align 1, !dbg !57
  %21 = shl i72 %20, 14, !dbg !57
  %22 = ashr i72 %21, 57, !dbg !57
  %23 = trunc i72 %22 to i32, !dbg !57
  %24 = mul nsw i32 %19, %23, !dbg !58
  %25 = sext i32 %24 to i64, !dbg !59
  %26 = sub nsw i64 0, %25, !dbg !60
  %27 = icmp ne i64 %15, %26, !dbg !61
  br i1 %27, label %28, label %30, !dbg !61

28:                                               ; preds = %10
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !62
  br label %30, !dbg !62

30:                                               ; preds = %28, %10
  ret i32 0, !dbg !63
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!27, !28, !29, !30, !31, !32}
!llvm.ident = !{!33}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 15, type: !22, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "22564216819c8ae1ee0fc2cafb1cc828")
!4 = !{!5}
!5 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!6 = !{!7, !13, !0}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 16, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 2)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(name: "h", scope: !2, file: !3, line: 14, type: !15, isLocal: false, isDefinition: true)
!15 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "S", file: !3, line: 8, size: 72, align: 8, elements: !16)
!16 = !{!17, !23, !24, !25, !26}
!17 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !15, file: !3, line: 9, baseType: !18, size: 18, flags: DIFlagBitField, extraData: i64 0)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !19, line: 26, baseType: !20)
!19 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !21, line: 41, baseType: !22)
!21 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!22 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !15, file: !3, line: 10, baseType: !18, size: 1, offset: 18, flags: DIFlagBitField, extraData: i64 0)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !15, file: !3, line: 11, baseType: !18, size: 24, offset: 19, flags: DIFlagBitField, extraData: i64 0)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !15, file: !3, line: 12, baseType: !18, size: 15, offset: 43, flags: DIFlagBitField, extraData: i64 0)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !15, file: !3, line: 13, baseType: !18, size: 14, offset: 58, flags: DIFlagBitField, extraData: i64 0)
!27 = !{i32 7, !"Dwarf Version", i32 5}
!28 = !{i32 2, !"Debug Info Version", i32 3}
!29 = !{i32 8, !"PIC Level", i32 2}
!30 = !{i32 7, !"PIE Level", i32 2}
!31 = !{i32 7, !"uwtable", i32 2}
!32 = !{i32 7, !"frame-pointer", i32 2}
!33 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!34 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !35, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !37)
!35 = !DISubroutineType(types: !36)
!36 = !{!22}
!37 = !{}
!38 = !DILocation(line: 17, column: 3, scope: !34)
!39 = !DILocation(line: 17, column: 10, scope: !40)
!40 = distinct !DILexicalBlock(scope: !41, file: !3, line: 17, column: 3)
!41 = distinct !DILexicalBlock(scope: !34, file: !3, line: 17, column: 3)
!42 = !DILocation(line: 17, column: 3, scope: !41)
!43 = !DILocalVariable(name: "m", scope: !44, file: !3, line: 18, type: !15)
!44 = distinct !DILexicalBlock(scope: !40, file: !3, line: 17, column: 18)
!45 = !DILocation(line: 18, column: 14, scope: !44)
!46 = !DILocation(line: 19, column: 9, scope: !44)
!47 = !DILocation(line: 20, column: 3, scope: !44)
!48 = !DILocation(line: 17, column: 14, scope: !40)
!49 = !DILocation(line: 17, column: 3, scope: !40)
!50 = distinct !{!50, !42, !51, !52}
!51 = !DILocation(line: 20, column: 3, scope: !41)
!52 = !{!"llvm.loop.mustprogress"}
!53 = !DILocation(line: 21, column: 9, scope: !54)
!54 = distinct !DILexicalBlock(scope: !34, file: !3, line: 21, column: 7)
!55 = !DILocation(line: 21, column: 7, scope: !54)
!56 = !DILocation(line: 21, column: 26, scope: !54)
!57 = !DILocation(line: 21, column: 32, scope: !54)
!58 = !DILocation(line: 21, column: 28, scope: !54)
!59 = !DILocation(line: 21, column: 24, scope: !54)
!60 = !DILocation(line: 21, column: 22, scope: !54)
!61 = !DILocation(line: 21, column: 11, scope: !54)
!62 = !DILocation(line: 22, column: 5, scope: !54)
!63 = !DILocation(line: 23, column: 3, scope: !34)
