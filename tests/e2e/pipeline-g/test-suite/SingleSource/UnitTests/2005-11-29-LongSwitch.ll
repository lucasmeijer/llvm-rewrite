; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [10 x i8] c"foo = %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @foo(i64 noundef %0) #0 !dbg !20 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !27
    #dbg_declare(ptr %3, !26, !DIExpression(), !29)
  %4 = load i64, ptr %3, align 8, !dbg !30, !tbaa !27
  switch i64 %4, label %7 [
    i64 0, label %5
    i64 -1, label %6
  ], !dbg !31

5:                                                ; preds = %1
  store i32 1, ptr %2, align 4, !dbg !32
  br label %8, !dbg !32

6:                                                ; preds = %1
  store i32 2, ptr %2, align 4, !dbg !34
  br label %8, !dbg !34

7:                                                ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !35
  br label %8, !dbg !35

8:                                                ; preds = %7, %6, %5
  %9 = load i32, ptr %2, align 4, !dbg !36
  ret i32 %9, !dbg !37
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !38 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !43
    #dbg_declare(ptr %2, !42, !DIExpression(), !44)
  %3 = call i32 @foo(i64 noundef 4294967295), !dbg !45
  store i32 %3, ptr %2, align 4, !dbg !46, !tbaa !47
  %4 = load i32, ptr %2, align 4, !dbg !48, !tbaa !47
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !49
  %6 = load i32, ptr %2, align 4, !dbg !50, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !51
  ret i32 %6, !dbg !52
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !53 i32 @printf(ptr noundef, ...) #2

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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 17, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-11-29-LongSwitch.c", directory: ".", checksumkind: CSK_MD5, checksum: "c1d14a2d4109b7df4520c507bd8d5ef1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 10)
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
!20 = distinct !DISubprogram(name: "foo", scope: !2, file: !2, line: 5, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !25, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!25 = !{!26}
!26 = !DILocalVariable(name: "v", arg: 1, scope: !20, file: !2, line: 5, type: !24)
!27 = !{!28, !28, i64 0}
!28 = !{!"long long", !18, i64 0}
!29 = !DILocation(line: 5, column: 19, scope: !20)
!30 = !DILocation(line: 6, column: 13, scope: !20, atomGroup: 1, atomRank: 2)
!31 = !DILocation(line: 6, column: 5, scope: !20, atomGroup: 1, atomRank: 1)
!32 = !DILocation(line: 8, column: 9, scope: !33, atomGroup: 2, atomRank: 1)
!33 = distinct !DILexicalBlock(scope: !20, file: !2, line: 6, column: 16)
!34 = !DILocation(line: 10, column: 9, scope: !33, atomGroup: 3, atomRank: 1)
!35 = !DILocation(line: 12, column: 5, scope: !20, atomGroup: 4, atomRank: 1)
!36 = !DILocation(line: 13, column: 1, scope: !20, atomGroup: 5, atomRank: 2)
!37 = !DILocation(line: 13, column: 1, scope: !20, atomGroup: 5, atomRank: 1)
!38 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !39, scopeLine: 15, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !41, keyInstructions: true)
!39 = !DISubroutineType(types: !40)
!40 = !{!23}
!41 = !{!42}
!42 = !DILocalVariable(name: "r", scope: !38, file: !2, line: 16, type: !23)
!43 = !DILocation(line: 16, column: 5, scope: !38)
!44 = !DILocation(line: 16, column: 9, scope: !38)
!45 = !DILocation(line: 16, column: 13, scope: !38, atomGroup: 1, atomRank: 2)
!46 = !DILocation(line: 16, column: 9, scope: !38, atomGroup: 1, atomRank: 1)
!47 = !{!17, !17, i64 0}
!48 = !DILocation(line: 17, column: 26, scope: !38)
!49 = !DILocation(line: 17, column: 5, scope: !38)
!50 = !DILocation(line: 18, column: 12, scope: !38, atomGroup: 3, atomRank: 2)
!51 = !DILocation(line: 19, column: 1, scope: !38)
!52 = !DILocation(line: 18, column: 5, scope: !38, atomGroup: 3, atomRank: 1)
!53 = !DISubprogram(name: "printf", scope: !54, file: !54, line: 370, type: !55, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!54 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!55 = !DISubroutineType(types: !56)
!56 = !{!23, !57, null}
!57 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !58)
!58 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !59, size: 64)
!59 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
