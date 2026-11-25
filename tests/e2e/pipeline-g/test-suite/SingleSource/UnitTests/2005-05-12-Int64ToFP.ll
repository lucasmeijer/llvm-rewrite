; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [22 x i8] c"%llu = %f  %lld = %f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !31
    #dbg_declare(ptr %2, !28, !DIExpression(), !32)
  store i64 124, ptr %2, align 8, !dbg !33, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !31
    #dbg_declare(ptr %3, !30, !DIExpression(), !36)
  br label %4, !dbg !37

4:                                                ; preds = %15, %0
  %5 = load i64, ptr %2, align 8, !dbg !38, !tbaa !34
  store i64 %5, ptr %3, align 8, !dbg !40, !tbaa !34
  %6 = load i64, ptr %3, align 8, !dbg !41, !tbaa !34
  %7 = load i64, ptr %3, align 8, !dbg !42, !tbaa !34
  %8 = uitofp i64 %7 to double, !dbg !43
  %9 = load i64, ptr %3, align 8, !dbg !44, !tbaa !34
  %10 = load i64, ptr %3, align 8, !dbg !45, !tbaa !34
  %11 = sitofp i64 %10 to double, !dbg !46
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %6, double noundef %8, i64 noundef %9, double noundef %11), !dbg !47
  %13 = load i64, ptr %2, align 8, !dbg !48, !tbaa !34
  %14 = add i64 %13, 1152921504606846976, !dbg !49
  store i64 %14, ptr %2, align 8, !dbg !50, !tbaa !34
  br label %15, !dbg !51

15:                                               ; preds = %4
  %16 = load i64, ptr %3, align 8, !dbg !52, !tbaa !34
  %17 = load i64, ptr %2, align 8, !dbg !53, !tbaa !34
  %18 = icmp ult i64 %16, %17, !dbg !54
  br i1 %18, label %4, label %19, !dbg !55, !llvm.loop !56

19:                                               ; preds = %15
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !59
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !59
  ret i32 0, !dbg !60
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !61 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!12, !13, !14, !15, !16}
!llvm.ident = !{!17}
!llvm.errno.tbaa = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c", directory: ".", checksumkind: CSK_MD5, checksum: "f37e21491438c43c85dc7b104613a3b6")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 176, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 22)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !11, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10}
!9 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!10 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!11 = !{!0}
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = !{!19, !20, i64 0}
!19 = !{!"__libc_errno", !20, i64 0}
!20 = !{!"int", !21, i64 0}
!21 = !{!"omnipotent char", !22, i64 0}
!22 = !{!"Simple C/C++ TBAA"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !24, scopeLine: 5, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !27, keyInstructions: true)
!24 = !DISubroutineType(types: !25)
!25 = !{!26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{!28, !30}
!28 = !DILocalVariable(name: "NX", scope: !23, file: !2, line: 6, type: !29)
!29 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!30 = !DILocalVariable(name: "X", scope: !23, file: !2, line: 6, type: !29)
!31 = !DILocation(line: 6, column: 3, scope: !23)
!32 = !DILocation(line: 6, column: 22, scope: !23)
!33 = !DILocation(line: 6, column: 22, scope: !23, atomGroup: 1, atomRank: 1)
!34 = !{!35, !35, i64 0}
!35 = !{!"long long", !21, i64 0}
!36 = !DILocation(line: 6, column: 32, scope: !23)
!37 = !DILocation(line: 8, column: 3, scope: !23)
!38 = !DILocation(line: 9, column: 9, scope: !39, atomGroup: 2, atomRank: 2)
!39 = distinct !DILexicalBlock(scope: !23, file: !2, line: 8, column: 6)
!40 = !DILocation(line: 9, column: 7, scope: !39, atomGroup: 2, atomRank: 1)
!41 = !DILocation(line: 10, column: 38, scope: !39)
!42 = !DILocation(line: 10, column: 49, scope: !39)
!43 = !DILocation(line: 10, column: 41, scope: !39)
!44 = !DILocation(line: 10, column: 52, scope: !39)
!45 = !DILocation(line: 10, column: 81, scope: !39)
!46 = !DILocation(line: 10, column: 55, scope: !39)
!47 = !DILocation(line: 10, column: 5, scope: !39)
!48 = !DILocation(line: 11, column: 8, scope: !39)
!49 = !DILocation(line: 11, column: 8, scope: !39, atomGroup: 3, atomRank: 2)
!50 = !DILocation(line: 11, column: 8, scope: !39, atomGroup: 3, atomRank: 1)
!51 = !DILocation(line: 12, column: 3, scope: !39)
!52 = !DILocation(line: 12, column: 12, scope: !23)
!53 = !DILocation(line: 12, column: 16, scope: !23)
!54 = !DILocation(line: 12, column: 14, scope: !23, atomGroup: 4, atomRank: 1)
!55 = !DILocation(line: 12, column: 3, scope: !39, atomGroup: 5, atomRank: 1)
!56 = distinct !{!56, !37, !57, !58}
!57 = !DILocation(line: 12, column: 18, scope: !23)
!58 = !{!"llvm.loop.mustprogress"}
!59 = !DILocation(line: 15, column: 1, scope: !23)
!60 = !DILocation(line: 14, column: 3, scope: !23, atomGroup: 7, atomRank: 1)
!61 = !DISubprogram(name: "printf", scope: !62, file: !62, line: 370, type: !63, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!62 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!63 = !DISubroutineType(types: !64)
!64 = !{!26, !65, null}
!65 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !66)
!66 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !67, size: 64)
!67 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
