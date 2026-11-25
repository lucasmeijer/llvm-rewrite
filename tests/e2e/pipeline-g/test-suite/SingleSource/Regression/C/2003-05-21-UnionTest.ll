; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { double, [8 x i8] }

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @__signbit(double noundef %0) #0 !dbg !20 {
  %2 = alloca double, align 8
  %3 = alloca %union.anon, align 8
  store double %0, ptr %2, align 8, !tbaa !35
    #dbg_declare(ptr %2, !26, !DIExpression(), !37)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !38
    #dbg_declare(ptr %3, !34, !DIExpression(), !39)
  %4 = load double, ptr %2, align 8, !dbg !40, !tbaa !35
  store double %4, ptr %3, align 8, !dbg !41, !tbaa !42
  %5 = getelementptr i8, ptr %3, i64 8, !dbg !43
  call void @llvm.memset.p0.i64(ptr align 8 %5, i8 0, i64 8, i1 false), !dbg !43
  %6 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1, !dbg !44
  %7 = load i32, ptr %6, align 4, !dbg !44, !tbaa !42
  %8 = icmp slt i32 %7, 0, !dbg !45
  %9 = zext i1 %8 to i32, !dbg !46
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !47
  ret i32 %9, !dbg !48
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !49 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @__signbit(double noundef -1.000000e+00), !dbg !52
  %3 = call i32 @__signbit(double noundef 2.000000e+00), !dbg !53
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2, i32 noundef %3), !dbg !54
  ret i32 0, !dbg !55
}

declare !dbg !56 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "508276cb3fb41f6bcd7e41f673ef1074")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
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
!20 = distinct !DISubprogram(name: "__signbit", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !25, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!25 = !{!26, !27, !34}
!26 = !DILocalVariable(name: "__x", arg: 1, scope: !20, file: !2, line: 3, type: !24)
!27 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !20, file: !2, line: 4, size: 128, elements: !28)
!28 = !{!29, !30}
!29 = !DIDerivedType(tag: DW_TAG_member, name: "__d", scope: !27, file: !2, line: 4, baseType: !24, size: 64)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "__i", scope: !27, file: !2, line: 4, baseType: !31, size: 96)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 96, elements: !32)
!32 = !{!33}
!33 = !DISubrange(count: 3)
!34 = !DILocalVariable(name: "__u", scope: !20, file: !2, line: 4, type: !27)
!35 = !{!36, !36, i64 0}
!36 = !{!"double", !18, i64 0}
!37 = !DILocation(line: 3, column: 23, scope: !20)
!38 = !DILocation(line: 4, column: 3, scope: !20)
!39 = !DILocation(line: 4, column: 37, scope: !20)
!40 = !DILocation(line: 4, column: 50, scope: !20, atomGroup: 1, atomRank: 2)
!41 = !DILocation(line: 4, column: 43, scope: !20, atomGroup: 1, atomRank: 1)
!42 = !{!18, !18, i64 0}
!43 = !DILocation(line: 4, column: 43, scope: !20)
!44 = !DILocation(line: 5, column: 10, scope: !20)
!45 = !DILocation(line: 5, column: 21, scope: !20, atomGroup: 3, atomRank: 3)
!46 = !DILocation(line: 5, column: 21, scope: !20, atomGroup: 3, atomRank: 2)
!47 = !DILocation(line: 6, column: 1, scope: !20)
!48 = !DILocation(line: 5, column: 3, scope: !20, atomGroup: 3, atomRank: 1)
!49 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !50, scopeLine: 8, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!50 = !DISubroutineType(types: !51)
!51 = !{!23}
!52 = !DILocation(line: 9, column: 21, scope: !49)
!53 = !DILocation(line: 9, column: 36, scope: !49)
!54 = !DILocation(line: 9, column: 3, scope: !49)
!55 = !DILocation(line: 10, column: 3, scope: !49, atomGroup: 1, atomRank: 1)
!56 = !DISubprogram(name: "printf", scope: !57, file: !57, line: 370, type: !58, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!57 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!58 = !DISubroutineType(types: !59)
!59 = !{!23, !60, null}
!60 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !61)
!61 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!62 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
