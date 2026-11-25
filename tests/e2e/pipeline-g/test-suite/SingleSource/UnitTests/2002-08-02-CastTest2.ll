; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"s1   = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"us2  = %u\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @test(i16 noundef signext %0) #0 !dbg !24 {
  %2 = alloca i16, align 2
  %3 = alloca i16, align 2
  store i16 %0, ptr %2, align 2, !tbaa !31
    #dbg_declare(ptr %2, !29, !DIExpression(), !33)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !34
    #dbg_declare(ptr %3, !30, !DIExpression(), !35)
  %4 = load i16, ptr %2, align 2, !dbg !36, !tbaa !31
  store i16 %4, ptr %3, align 2, !dbg !37, !tbaa !31
  %5 = load i16, ptr %2, align 2, !dbg !38, !tbaa !31
  %6 = sext i16 %5 to i32, !dbg !38
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %6), !dbg !39
  %8 = load i16, ptr %3, align 2, !dbg !40, !tbaa !31
  %9 = zext i16 %8 to i32, !dbg !40
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %9), !dbg !41
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !42
  ret void, !dbg !43
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !44 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !50 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(i16 noundef signext -769), !dbg !53
  ret i32 0, !dbg !54
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!13, !14, !15, !16, !17}
!llvm.ident = !{!18}
!llvm.errno.tbaa = !{!19}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-08-02-CastTest2.c", directory: ".", checksumkind: CSK_MD5, checksum: "9c97f21153f3d1474dec9935e327cc4e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11}
!11 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!12 = !{!0, !7}
!13 = !{i32 7, !"Dwarf Version", i32 5}
!14 = !{i32 2, !"Debug Info Version", i32 3}
!15 = !{i32 8, !"PIC Level", i32 2}
!16 = !{i32 7, !"PIE Level", i32 2}
!17 = !{i32 7, !"uwtable", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = !{!20, !21, i64 0}
!20 = !{!"__libc_errno", !21, i64 0}
!21 = !{!"int", !22, i64 0}
!22 = !{!"omnipotent char", !23, i64 0}
!23 = !{!"Simple C/C++ TBAA"}
!24 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !25, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !28, keyInstructions: true)
!25 = !DISubroutineType(types: !26)
!26 = !{null, !27}
!27 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!28 = !{!29, !30}
!29 = !DILocalVariable(name: "s1", arg: 1, scope: !24, file: !2, line: 3, type: !27)
!30 = !DILocalVariable(name: "us2", scope: !24, file: !2, line: 4, type: !11)
!31 = !{!32, !32, i64 0}
!32 = !{!"short", !22, i64 0}
!33 = !DILocation(line: 3, column: 17, scope: !24)
!34 = !DILocation(line: 4, column: 3, scope: !24)
!35 = !DILocation(line: 4, column: 18, scope: !24)
!36 = !DILocation(line: 4, column: 41, scope: !24, atomGroup: 1, atomRank: 2)
!37 = !DILocation(line: 4, column: 18, scope: !24, atomGroup: 1, atomRank: 1)
!38 = !DILocation(line: 6, column: 27, scope: !24)
!39 = !DILocation(line: 6, column: 3, scope: !24)
!40 = !DILocation(line: 7, column: 27, scope: !24)
!41 = !DILocation(line: 7, column: 3, scope: !24)
!42 = !DILocation(line: 8, column: 1, scope: !24)
!43 = !DILocation(line: 8, column: 1, scope: !24, atomGroup: 2, atomRank: 1)
!44 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !45, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!45 = !DISubroutineType(types: !46)
!46 = !{!47, !48, null}
!47 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!48 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !49, size: 64)
!49 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!50 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 10, type: !51, scopeLine: 10, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, keyInstructions: true)
!51 = !DISubroutineType(types: !52)
!52 = !{!47}
!53 = !DILocation(line: 11, column: 3, scope: !50)
!54 = !DILocation(line: 12, column: 3, scope: !50, atomGroup: 1, atomRank: 1)
