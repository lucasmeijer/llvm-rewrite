; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.agg = type { i32 }

@.str = private unnamed_addr constant [12 x i8] c"%d, %d, %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.agg, align 4
  %3 = alloca %struct.agg, align 4
  %4 = alloca %struct.agg, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !32
    #dbg_declare(ptr %2, !25, !DIExpression(), !33)
  %5 = getelementptr inbounds nuw %struct.agg, ptr %2, i32 0, i32 0, !dbg !34
  store i32 123, ptr %5, align 4, !dbg !35, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !38
    #dbg_declare(ptr %3, !30, !DIExpression(), !39)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !38
    #dbg_declare(ptr %4, !31, !DIExpression(), !40)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 4 %2, i64 4, i1 false), !dbg !41, !tbaa.struct !42
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %4, i64 4, i1 false), !dbg !44, !tbaa.struct !42
  %6 = getelementptr inbounds nuw %struct.agg, ptr %2, i32 0, i32 0, !dbg !45
  %7 = load i32, ptr %6, align 4, !dbg !45, !tbaa !36
  %8 = getelementptr inbounds nuw %struct.agg, ptr %3, i32 0, i32 0, !dbg !46
  %9 = load i32, ptr %8, align 4, !dbg !46, !tbaa !36
  %10 = getelementptr inbounds nuw %struct.agg, ptr %4, i32 0, i32 0, !dbg !47
  %11 = load i32, ptr %10, align 4, !dbg !47, !tbaa !36
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7, i32 noundef %9, i32 noundef %11), !dbg !48
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !49
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !49
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !49
  ret i32 0, !dbg !50
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !51 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2004-02-03-AggregateCopy.c", directory: ".", checksumkind: CSK_MD5, checksum: "153b864fe623febb4dd84419ea7bab8e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !21, scopeLine: 7, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !30, !31}
!25 = !DILocalVariable(name: "A", scope: !20, file: !2, line: 8, type: !26)
!26 = !DIDerivedType(tag: DW_TAG_typedef, name: "agg", file: !2, line: 5, baseType: !27)
!27 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 3, size: 32, elements: !28)
!28 = !{!29}
!29 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !27, file: !2, line: 4, baseType: !23, size: 32)
!30 = !DILocalVariable(name: "B", scope: !20, file: !2, line: 9, type: !26)
!31 = !DILocalVariable(name: "C", scope: !20, file: !2, line: 9, type: !26)
!32 = !DILocation(line: 8, column: 3, scope: !20)
!33 = !DILocation(line: 8, column: 7, scope: !20)
!34 = !DILocation(line: 8, column: 13, scope: !20)
!35 = !DILocation(line: 8, column: 15, scope: !20, atomGroup: 1, atomRank: 1)
!36 = !{!37, !17, i64 0}
!37 = !{!"", !17, i64 0}
!38 = !DILocation(line: 9, column: 3, scope: !20)
!39 = !DILocation(line: 9, column: 7, scope: !20)
!40 = !DILocation(line: 9, column: 10, scope: !20)
!41 = !DILocation(line: 10, column: 11, scope: !20, atomGroup: 3, atomRank: 1)
!42 = !{i64 0, i64 4, !43}
!43 = !{!17, !17, i64 0}
!44 = !DILocation(line: 10, column: 9, scope: !20, atomGroup: 3, atomRank: 1)
!45 = !DILocation(line: 12, column: 28, scope: !20)
!46 = !DILocation(line: 12, column: 33, scope: !20)
!47 = !DILocation(line: 12, column: 38, scope: !20)
!48 = !DILocation(line: 12, column: 3, scope: !20)
!49 = !DILocation(line: 14, column: 1, scope: !20)
!50 = !DILocation(line: 13, column: 3, scope: !20, atomGroup: 5, atomRank: 1)
!51 = !DISubprogram(name: "printf", scope: !52, file: !52, line: 370, type: !53, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!52 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!53 = !DISubroutineType(types: !54)
!54 = !{!23, !55, null}
!55 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !56)
!56 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !57, size: 64)
!57 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
