; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @test(i32 noundef %0) #0 !dbg !20 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store i32 %0, ptr %2, align 4, !tbaa !32
    #dbg_declare(ptr %2, !25, !DIExpression(), !33)
  %5 = load i32, ptr %2, align 4, !dbg !34, !tbaa !32
  %6 = zext i32 %5 to i64, !dbg !35
  %7 = call ptr @llvm.stacksave.p0(), !dbg !35
  store ptr %7, ptr %3, align 8, !dbg !35
  %8 = alloca i32, i64 %6, align 16, !dbg !35
  store i64 %6, ptr %4, align 8, !dbg !35
    #dbg_declare(ptr %4, !26, !DIExpression(), !36)
    #dbg_declare(ptr %8, !28, !DIExpression(), !37)
  %9 = getelementptr inbounds i32, ptr %8, i64 2, !dbg !38
  store i32 0, ptr %9, align 8, !dbg !39, !tbaa !32
  %10 = getelementptr inbounds i32, ptr %8, i64 2, !dbg !40
  %11 = load i32, ptr %10, align 8, !dbg !41, !tbaa !32
  %12 = load ptr, ptr %3, align 8, !dbg !42
  call void @llvm.stackrestore.p0(ptr %12), !dbg !42
  ret i32 %11, !dbg !43
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !44 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @test(i32 noundef 4), !dbg !47
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2), !dbg !48
  ret i32 0, !dbg !49
}

declare !dbg !50 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-VarSizeArray.c", directory: ".", checksumkind: CSK_MD5, checksum: "490fa5b2eaef4866a65dbee0ce062f15")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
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
!20 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26, !28}
!25 = !DILocalVariable(name: "Num", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!26 = !DILocalVariable(name: "__vla_expr0", scope: !20, type: !27, flags: DIFlagArtificial)
!27 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!28 = !DILocalVariable(name: "Arr", scope: !20, file: !2, line: 4, type: !29)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: !26)
!32 = !{!17, !17, i64 0}
!33 = !DILocation(line: 3, column: 14, scope: !20)
!34 = !DILocation(line: 4, column: 11, scope: !20)
!35 = !DILocation(line: 4, column: 3, scope: !20)
!36 = !DILocation(line: 0, scope: !20)
!37 = !DILocation(line: 4, column: 7, scope: !20)
!38 = !DILocation(line: 5, column: 3, scope: !20)
!39 = !DILocation(line: 5, column: 10, scope: !20, atomGroup: 1, atomRank: 1)
!40 = !DILocation(line: 6, column: 10, scope: !20)
!41 = !DILocation(line: 6, column: 10, scope: !20, atomGroup: 3, atomRank: 2)
!42 = !DILocation(line: 7, column: 1, scope: !20)
!43 = !DILocation(line: 7, column: 1, scope: !20, atomGroup: 3, atomRank: 1)
!44 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !45, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!45 = !DISubroutineType(types: !46)
!46 = !{!23}
!47 = !DILocation(line: 10, column: 18, scope: !44)
!48 = !DILocation(line: 10, column: 3, scope: !44)
!49 = !DILocation(line: 11, column: 3, scope: !44, atomGroup: 1, atomRank: 1)
!50 = !DISubprogram(name: "printf", scope: !51, file: !51, line: 370, type: !52, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!51 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!52 = !DISubroutineType(types: !53)
!53 = !{!23, !54, null}
!54 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !55)
!55 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !56, size: 64)
!56 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
