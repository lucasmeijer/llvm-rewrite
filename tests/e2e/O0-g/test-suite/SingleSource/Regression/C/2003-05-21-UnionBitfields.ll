; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { double }
%struct.anon = type { i32, i32 }

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @target_isinf(double noundef %0) #0 !dbg !16 {
  %2 = alloca double, align 8
  %3 = alloca %union.anon, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
    #dbg_declare(ptr %3, !35, !DIExpression(), !36)
  %4 = load double, ptr %2, align 8, !dbg !37
  store double %4, ptr %3, align 8, !dbg !38
  %5 = getelementptr inbounds nuw %struct.anon, ptr %3, i32 0, i32 1, !dbg !39
  %6 = load i32, ptr %5, align 4, !dbg !39
  %7 = lshr i32 %6, 20, !dbg !39
  %8 = and i32 %7, 2047, !dbg !39
  %9 = icmp eq i32 %8, 2047, !dbg !40
  br i1 %9, label %10, label %19, !dbg !41

10:                                               ; preds = %1
  %11 = getelementptr inbounds nuw %struct.anon, ptr %3, i32 0, i32 1, !dbg !42
  %12 = load i32, ptr %11, align 4, !dbg !42
  %13 = and i32 %12, 1048575, !dbg !42
  %14 = icmp eq i32 %13, 0, !dbg !43
  br i1 %14, label %15, label %19, !dbg !44

15:                                               ; preds = %10
  %16 = getelementptr inbounds nuw %struct.anon, ptr %3, i32 0, i32 0, !dbg !45
  %17 = load i32, ptr %16, align 8, !dbg !45
  %18 = icmp eq i32 %17, 0, !dbg !46
  br label %19

19:                                               ; preds = %15, %10, %1
  %20 = phi i1 [ false, %10 ], [ false, %1 ], [ %18, %15 ], !dbg !47
  %21 = zext i1 %20 to i32, !dbg !44
  ret i32 %21, !dbg !48
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !49 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @target_isinf(double noundef 1.234420e+03), !dbg !52
  %3 = call i32 @target_isinf(double noundef +inf), !dbg !53
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2, i32 noundef %3), !dbg !54
  ret i32 0, !dbg !55
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c", directory: ".", checksumkind: CSK_MD5, checksum: "5e68bac551bf8f21cf8f95c5469d7ec7")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "target_isinf", scope: !2, file: !2, line: 4, type: !17, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!21 = !{!22}
!22 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !16, file: !2, line: 5, size: 64, elements: !23)
!23 = !{!24, !25}
!24 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !22, file: !2, line: 6, baseType: !20, size: 64)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "big_endian", scope: !22, file: !2, line: 12, baseType: !26, size: 64)
!26 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !22, file: !2, line: 7, size: 64, elements: !27)
!27 = !{!28, !30, !31, !32}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "mantissa2", scope: !26, file: !2, line: 8, baseType: !29, size: 32)
!29 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "mantissa1", scope: !26, file: !2, line: 9, baseType: !29, size: 20, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "exponent", scope: !26, file: !2, line: 10, baseType: !29, size: 11, offset: 52, flags: DIFlagBitField, extraData: i64 32)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "sign", scope: !26, file: !2, line: 11, baseType: !29, size: 1, offset: 63, flags: DIFlagBitField, extraData: i64 32)
!33 = !DILocalVariable(name: "x", arg: 1, scope: !16, file: !2, line: 4, type: !20)
!34 = !DILocation(line: 4, column: 25, scope: !16)
!35 = !DILocalVariable(name: "u", scope: !16, file: !2, line: 13, type: !22)
!36 = !DILocation(line: 13, column: 5, scope: !16)
!37 = !DILocation(line: 15, column: 9, scope: !16)
!38 = !DILocation(line: 15, column: 7, scope: !16)
!39 = !DILocation(line: 16, column: 24, scope: !16)
!40 = !DILocation(line: 16, column: 33, scope: !16)
!41 = !DILocation(line: 16, column: 41, scope: !16)
!42 = !DILocation(line: 16, column: 57, scope: !16)
!43 = !DILocation(line: 16, column: 67, scope: !16)
!44 = !DILocation(line: 16, column: 72, scope: !16)
!45 = !DILocation(line: 16, column: 88, scope: !16)
!46 = !DILocation(line: 16, column: 98, scope: !16)
!47 = !DILocation(line: 0, scope: !16)
!48 = !DILocation(line: 16, column: 3, scope: !16)
!49 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !50, scopeLine: 19, spFlags: DISPFlagDefinition, unit: !7)
!50 = !DISubroutineType(types: !51)
!51 = !{!19}
!52 = !DILocation(line: 20, column: 21, scope: !49)
!53 = !DILocation(line: 20, column: 44, scope: !49)
!54 = !DILocation(line: 20, column: 3, scope: !49)
!55 = !DILocation(line: 21, column: 3, scope: !49)
