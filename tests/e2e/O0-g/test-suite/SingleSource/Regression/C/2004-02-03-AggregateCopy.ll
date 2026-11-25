; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.agg = type { i32 }

@.str = private unnamed_addr constant [12 x i8] c"%d, %d, %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.agg, align 4
  %3 = alloca %struct.agg, align 4
  %4 = alloca %struct.agg, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !26)
  %5 = getelementptr inbounds nuw %struct.agg, ptr %2, i32 0, i32 0, !dbg !27
  store i32 123, ptr %5, align 4, !dbg !28
    #dbg_declare(ptr %3, !29, !DIExpression(), !30)
    #dbg_declare(ptr %4, !31, !DIExpression(), !32)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 4 %2, i64 4, i1 false), !dbg !33
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %4, i64 4, i1 false), !dbg !34
  %6 = getelementptr inbounds nuw %struct.agg, ptr %2, i32 0, i32 0, !dbg !35
  %7 = load i32, ptr %6, align 4, !dbg !35
  %8 = getelementptr inbounds nuw %struct.agg, ptr %3, i32 0, i32 0, !dbg !36
  %9 = load i32, ptr %8, align 4, !dbg !36
  %10 = getelementptr inbounds nuw %struct.agg, ptr %4, i32 0, i32 0, !dbg !37
  %11 = load i32, ptr %10, align 4, !dbg !37
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7, i32 noundef %9, i32 noundef %11), !dbg !38
  ret i32 0, !dbg !39
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c", directory: ".", checksumkind: CSK_MD5, checksum: "153b864fe623febb4dd84419ea7bab8e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !17, scopeLine: 7, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "A", scope: !16, file: !2, line: 8, type: !22)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "agg", file: !2, line: 5, baseType: !23)
!23 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 3, size: 32, elements: !24)
!24 = !{!25}
!25 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !23, file: !2, line: 4, baseType: !19, size: 32)
!26 = !DILocation(line: 8, column: 7, scope: !16)
!27 = !DILocation(line: 8, column: 13, scope: !16)
!28 = !DILocation(line: 8, column: 15, scope: !16)
!29 = !DILocalVariable(name: "B", scope: !16, file: !2, line: 9, type: !22)
!30 = !DILocation(line: 9, column: 7, scope: !16)
!31 = !DILocalVariable(name: "C", scope: !16, file: !2, line: 9, type: !22)
!32 = !DILocation(line: 9, column: 10, scope: !16)
!33 = !DILocation(line: 10, column: 11, scope: !16)
!34 = !DILocation(line: 10, column: 9, scope: !16)
!35 = !DILocation(line: 12, column: 28, scope: !16)
!36 = !DILocation(line: 12, column: 33, scope: !16)
!37 = !DILocation(line: 12, column: 38, scope: !16)
!38 = !DILocation(line: 12, column: 3, scope: !16)
!39 = !DILocation(line: 13, column: 3, scope: !16)
