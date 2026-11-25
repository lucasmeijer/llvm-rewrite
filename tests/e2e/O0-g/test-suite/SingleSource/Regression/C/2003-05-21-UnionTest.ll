; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { double, [8 x i8] }

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @__signbit(double noundef %0) #0 !dbg !16 {
  %2 = alloca double, align 8
  %3 = alloca %union.anon, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !29, !DIExpression(), !30)
    #dbg_declare(ptr %3, !31, !DIExpression(), !32)
  %4 = load double, ptr %2, align 8, !dbg !33
  store double %4, ptr %3, align 8, !dbg !34
  %5 = getelementptr i8, ptr %3, i64 8, !dbg !34
  call void @llvm.memset.p0.i64(ptr align 8 %5, i8 0, i64 8, i1 false), !dbg !34
  %6 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1, !dbg !35
  %7 = load i32, ptr %6, align 4, !dbg !35
  %8 = icmp slt i32 %7, 0, !dbg !36
  %9 = zext i1 %8 to i32, !dbg !36
  ret i32 %9, !dbg !37
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !38 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @__signbit(double noundef -1.000000e+00), !dbg !41
  %3 = call i32 @__signbit(double noundef 2.000000e+00), !dbg !42
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2, i32 noundef %3), !dbg !43
  ret i32 0, !dbg !44
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "508276cb3fb41f6bcd7e41f673ef1074")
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
!16 = distinct !DISubprogram(name: "__signbit", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!21 = !{!22}
!22 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !16, file: !2, line: 4, size: 128, elements: !23)
!23 = !{!24, !25}
!24 = !DIDerivedType(tag: DW_TAG_member, name: "__d", scope: !22, file: !2, line: 4, baseType: !20, size: 64)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "__i", scope: !22, file: !2, line: 4, baseType: !26, size: 96)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, size: 96, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 3)
!29 = !DILocalVariable(name: "__x", arg: 1, scope: !16, file: !2, line: 3, type: !20)
!30 = !DILocation(line: 3, column: 23, scope: !16)
!31 = !DILocalVariable(name: "__u", scope: !16, file: !2, line: 4, type: !22)
!32 = !DILocation(line: 4, column: 37, scope: !16)
!33 = !DILocation(line: 4, column: 50, scope: !16)
!34 = !DILocation(line: 4, column: 43, scope: !16)
!35 = !DILocation(line: 5, column: 10, scope: !16)
!36 = !DILocation(line: 5, column: 21, scope: !16)
!37 = !DILocation(line: 5, column: 3, scope: !16)
!38 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !39, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !7)
!39 = !DISubroutineType(types: !40)
!40 = !{!19}
!41 = !DILocation(line: 9, column: 21, scope: !38)
!42 = !DILocation(line: 9, column: 36, scope: !38)
!43 = !DILocation(line: 9, column: 3, scope: !38)
!44 = !DILocation(line: 10, column: 3, scope: !38)
