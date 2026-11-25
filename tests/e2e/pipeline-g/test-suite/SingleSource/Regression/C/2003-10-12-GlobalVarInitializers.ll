; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-10-12-GlobalVarInitializers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { i32 }
%union.anon.0 = type { i32 }

@GlobalUnion = dso_local global %union.anon { i32 1891631104 }, align 4, !dbg !0
@__const.main.LocalUnion = private unnamed_addr constant %union.anon.0 { i32 2143289344 }, align 4
@.str = private unnamed_addr constant [7 x i8] c"%f %f\0A\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  %2 = alloca %union.anon.0, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !38
    #dbg_declare(ptr %2, !37, !DIExpression(), !39)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.LocalUnion, i64 4, i1 false), !dbg !40
  %3 = load float, ptr @GlobalUnion, align 4, !dbg !41, !tbaa !42
  %4 = fpext float %3 to double, !dbg !43
  %5 = load float, ptr %2, align 4, !dbg !44, !tbaa !42
  %6 = fpext float %5 to double, !dbg !45
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4, double noundef %6), !dbg !46
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !47
  ret i32 0, !dbg !48
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !49 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21}
!llvm.ident = !{!22}
!llvm.errno.tbaa = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "GlobalUnion", scope: !2, file: !3, line: 3, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = !{!24, !25, i64 0}
!24 = !{!"__libc_errno", !25, i64 0}
!25 = !{!"int", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C/C++ TBAA"}
!28 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 5, type: !29, scopeLine: 5, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !32, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{!31}
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !{!33, !37}
!33 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !28, file: !3, line: 6, size: 32, elements: !34)
!34 = !{!35, !36}
!35 = !DIDerivedType(tag: DW_TAG_member, name: "__l", scope: !33, file: !3, line: 6, baseType: !14, size: 32)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "__d", scope: !33, file: !3, line: 6, baseType: !16, size: 32)
!37 = !DILocalVariable(name: "LocalUnion", scope: !28, file: !3, line: 6, type: !33)
!38 = !DILocation(line: 6, column: 3, scope: !28)
!39 = !DILocation(line: 6, column: 38, scope: !28)
!40 = !DILocation(line: 6, column: 38, scope: !28, atomGroup: 1, atomRank: 1)
!41 = !DILocation(line: 8, column: 33, scope: !28)
!42 = !{!26, !26, i64 0}
!43 = !DILocation(line: 8, column: 21, scope: !28)
!44 = !DILocation(line: 8, column: 49, scope: !28)
!45 = !DILocation(line: 8, column: 38, scope: !28)
!46 = !DILocation(line: 8, column: 3, scope: !28)
!47 = !DILocation(line: 11, column: 1, scope: !28)
!48 = !DILocation(line: 10, column: 3, scope: !28, atomGroup: 3, atomRank: 1)
!49 = !DISubprogram(name: "printf", scope: !50, file: !50, line: 370, type: !51, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!50 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!51 = !DISubroutineType(types: !52)
!52 = !{!31, !53, null}
!53 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !54)
!54 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !55, size: 64)
!55 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
