; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [26 x i8] c"%d, %f, %d, %lld, %d, %f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @testfunc(i16 noundef signext %0, float noundef %1, i8 noundef signext %2, i64 noundef %3, i32 noundef %4, double noundef %5) #0 !dbg !20 {
  %7 = alloca i16, align 2
  %8 = alloca float, align 4
  %9 = alloca i8, align 1
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca double, align 8
  store i16 %0, ptr %7, align 2, !tbaa !35
    #dbg_declare(ptr %7, !29, !DIExpression(), !37)
  store float %1, ptr %8, align 4, !tbaa !38
    #dbg_declare(ptr %8, !30, !DIExpression(), !40)
  store i8 %2, ptr %9, align 1, !tbaa !41
    #dbg_declare(ptr %9, !31, !DIExpression(), !42)
  store i64 %3, ptr %10, align 8, !tbaa !43
    #dbg_declare(ptr %10, !32, !DIExpression(), !45)
  store i32 %4, ptr %11, align 4, !tbaa !46
    #dbg_declare(ptr %11, !33, !DIExpression(), !47)
  store double %5, ptr %12, align 8, !tbaa !48
    #dbg_declare(ptr %12, !34, !DIExpression(), !50)
  %13 = load i16, ptr %7, align 2, !dbg !51, !tbaa !35
  %14 = sext i16 %13 to i32, !dbg !51
  %15 = load float, ptr %8, align 4, !dbg !52, !tbaa !38
  %16 = fpext float %15 to double, !dbg !52
  %17 = load i8, ptr %9, align 1, !dbg !53, !tbaa !41
  %18 = sext i8 %17 to i32, !dbg !53
  %19 = load i64, ptr %10, align 8, !dbg !54, !tbaa !43
  %20 = load i32, ptr %11, align 4, !dbg !55, !tbaa !46
  %21 = load double, ptr %12, align 8, !dbg !56, !tbaa !48
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14, double noundef %16, i32 noundef %18, i64 noundef %19, i32 noundef %20, double noundef %21), !dbg !57
  ret void, !dbg !58
}

declare !dbg !59 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !64 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @testfunc(i16 noundef signext 12, float noundef 1.245000e+00, i8 noundef signext 120, i64 noundef 123456677890, i32 noundef -10, double noundef 4.500000e+15), !dbg !67
  ret i32 0, !dbg !68
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ArgumentTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "a5e227c67e58f9955a5bdb0fa9ec4c67")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 208, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 26)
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
!20 = distinct !DISubprogram(name: "testfunc", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !28, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23, !24, !4, !25, !26, !27}
!23 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!25 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!28 = !{!29, !30, !31, !32, !33, !34}
!29 = !DILocalVariable(name: "s", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!30 = !DILocalVariable(name: "X", arg: 2, scope: !20, file: !2, line: 3, type: !24)
!31 = !DILocalVariable(name: "C", arg: 3, scope: !20, file: !2, line: 3, type: !4)
!32 = !DILocalVariable(name: "LL", arg: 4, scope: !20, file: !2, line: 3, type: !25)
!33 = !DILocalVariable(name: "I", arg: 5, scope: !20, file: !2, line: 3, type: !26)
!34 = !DILocalVariable(name: "D", arg: 6, scope: !20, file: !2, line: 3, type: !27)
!35 = !{!36, !36, i64 0}
!36 = !{!"short", !18, i64 0}
!37 = !DILocation(line: 3, column: 21, scope: !20)
!38 = !{!39, !39, i64 0}
!39 = !{!"float", !18, i64 0}
!40 = !DILocation(line: 3, column: 30, scope: !20)
!41 = !{!18, !18, i64 0}
!42 = !DILocation(line: 3, column: 38, scope: !20)
!43 = !{!44, !44, i64 0}
!44 = !{!"long long", !18, i64 0}
!45 = !DILocation(line: 3, column: 51, scope: !20)
!46 = !{!17, !17, i64 0}
!47 = !DILocation(line: 3, column: 59, scope: !20)
!48 = !{!49, !49, i64 0}
!49 = !{!"double", !18, i64 0}
!50 = !DILocation(line: 3, column: 69, scope: !20)
!51 = !DILocation(line: 4, column: 39, scope: !20)
!52 = !DILocation(line: 4, column: 42, scope: !20)
!53 = !DILocation(line: 4, column: 45, scope: !20)
!54 = !DILocation(line: 4, column: 48, scope: !20)
!55 = !DILocation(line: 4, column: 52, scope: !20)
!56 = !DILocation(line: 4, column: 55, scope: !20)
!57 = !DILocation(line: 4, column: 2, scope: !20)
!58 = !DILocation(line: 5, column: 1, scope: !20, atomGroup: 1, atomRank: 1)
!59 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !60, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!60 = !DISubroutineType(types: !61)
!61 = !{!26, !62, null}
!62 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !63, size: 64)
!63 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!64 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 7, type: !65, scopeLine: 7, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!65 = !DISubroutineType(types: !66)
!66 = !{!26}
!67 = !DILocation(line: 8, column: 2, scope: !64)
!68 = !DILocation(line: 9, column: 9, scope: !64, atomGroup: 1, atomRank: 1)
