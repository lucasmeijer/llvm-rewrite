; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { i32 }
%union.anon.0 = type { i32 }

@GlobalUnion = dso_local global %union.anon { i32 1891631104 }, align 4, !dbg !0
@__const.main.LocalUnion = private unnamed_addr constant %union.anon.0 { i32 2143289344 }, align 4
@.str = private unnamed_addr constant [7 x i8] c"%f %f\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !24 {
  %1 = alloca i32, align 4
  %2 = alloca %union.anon.0, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.LocalUnion, i64 4, i1 false), !dbg !34
  %3 = load float, ptr @GlobalUnion, align 4, !dbg !35
  %4 = fpext float %3 to double, !dbg !36
  %5 = load float, ptr %2, align 4, !dbg !37
  %6 = fpext float %5 to double, !dbg !38
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4, double noundef %6), !dbg !39
  ret i32 0, !dbg !40
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21, !22}
!llvm.ident = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "GlobalUnion", scope: !2, file: !3, line: 3, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c", directory: ".", checksumkind: CSK_MD5, checksum: "d6c4abc068de3f7fff8a37681d96b42c")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 8, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 56, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 7)
!11 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !3, line: 3, size: 32, elements: !12)
!12 = !{!13, !15}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "__l", scope: !11, file: !3, line: 3, baseType: !14, size: 32)
!14 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!15 = !DIDerivedType(tag: DW_TAG_member, name: "__d", scope: !11, file: !3, line: 3, baseType: !16, size: 32)
!16 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{i32 7, !"frame-pointer", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 5, type: !25, scopeLine: 5, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !28)
!25 = !DISubroutineType(types: !26)
!26 = !{!27}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !{!29}
!29 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !24, file: !3, line: 6, size: 32, elements: !30)
!30 = !{!31, !32}
!31 = !DIDerivedType(tag: DW_TAG_member, name: "__l", scope: !29, file: !3, line: 6, baseType: !14, size: 32)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "__d", scope: !29, file: !3, line: 6, baseType: !16, size: 32)
!33 = !DILocalVariable(name: "LocalUnion", scope: !24, file: !3, line: 6, type: !29)
!34 = !DILocation(line: 6, column: 38, scope: !24)
!35 = !DILocation(line: 8, column: 33, scope: !24)
!36 = !DILocation(line: 8, column: 21, scope: !24)
!37 = !DILocation(line: 8, column: 49, scope: !24)
!38 = !DILocation(line: 8, column: 38, scope: !24)
!39 = !DILocation(line: 8, column: 3, scope: !24)
!40 = !DILocation(line: 10, column: 3, scope: !24)
