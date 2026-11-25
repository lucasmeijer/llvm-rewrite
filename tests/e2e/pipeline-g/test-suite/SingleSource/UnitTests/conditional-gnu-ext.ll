; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@getComplex.count = internal global i32 0, align 4, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i64 @getComplex(i64 noundef %0) #0 !dbg !2 {
  %2 = alloca { i32, i32 }, align 4
  %3 = alloca { i32, i32 }, align 4
  store i64 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !9, !DIExpression(), !22)
  %4 = load i32, ptr @getComplex.count, align 4, !dbg !23, !tbaa !25
  %5 = add nsw i32 %4, 1, !dbg !26
  store i32 %5, ptr @getComplex.count, align 4, !dbg !27, !tbaa !25
  %6 = icmp ne i32 %4, 0, !dbg !28
  br i1 %6, label %7, label %8, !dbg !29

7:                                                ; preds = %1
  call void @abort() #3, !dbg !30
  unreachable, !dbg !30

8:                                                ; preds = %1
  %9 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 0, !dbg !31
  %10 = load i32, ptr %9, align 4, !dbg !32
  %11 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 1, !dbg !31
  %12 = load i32, ptr %11, align 4, !dbg !32
  %13 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 0, !dbg !33
  %14 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 1, !dbg !33
  store i32 %10, ptr %13, align 4, !dbg !34
  store i32 %12, ptr %14, align 4, !dbg !34
  %15 = load i64, ptr %2, align 4, !dbg !35
  ret i64 %15, !dbg !34
}

; Function Attrs: noreturn nounwind
declare void @abort() #1

; Function Attrs: nounwind uwtable
define dso_local i64 @doo() #0 !dbg !36 {
  %1 = alloca { i32, i32 }, align 4
  %2 = alloca { i32, i32 }, align 4
  %3 = alloca { i32, i32 }, align 4
  %4 = alloca { i32, i32 }, align 4
  %5 = alloca { i32, i32 }, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !42
    #dbg_declare(ptr %2, !40, !DIExpression(), !43)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !44
    #dbg_declare(ptr %3, !41, !DIExpression(), !45)
  %6 = getelementptr inbounds nuw { i32, i32 }, ptr %4, i32 0, i32 0, !dbg !46
  %7 = getelementptr inbounds nuw { i32, i32 }, ptr %4, i32 0, i32 1, !dbg !46
  store i32 1, ptr %6, align 4, !dbg !47
  store i32 2, ptr %7, align 4, !dbg !47
  %8 = load i64, ptr %4, align 4, !dbg !46
  %9 = call i64 @getComplex(i64 noundef %8), !dbg !48
  store i64 %9, ptr %5, align 4, !dbg !47
  %10 = getelementptr inbounds nuw { i32, i32 }, ptr %5, i32 0, i32 0, !dbg !46
  %11 = load i32, ptr %10, align 4, !dbg !46
  %12 = getelementptr inbounds nuw { i32, i32 }, ptr %5, i32 0, i32 1, !dbg !46
  %13 = load i32, ptr %12, align 4, !dbg !46
  %14 = icmp ne i32 %11, 0, !dbg !46
  %15 = icmp ne i32 %13, 0, !dbg !46
  %16 = or i1 %14, %15, !dbg !49
  br i1 %16, label %17, label %18, !dbg !50

17:                                               ; preds = %0
  br label %23, !dbg !46

18:                                               ; preds = %0
  %19 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 0, !dbg !51
  %20 = load i32, ptr %19, align 4, !dbg !51
  %21 = getelementptr inbounds nuw { i32, i32 }, ptr %3, i32 0, i32 1, !dbg !51
  %22 = load i32, ptr %21, align 4, !dbg !51
  br label %23, !dbg !46

23:                                               ; preds = %18, %17
  %24 = phi i32 [ %11, %17 ], [ %20, %18 ], !dbg !48
  %25 = phi i32 [ %13, %17 ], [ %22, %18 ], !dbg !48
  %26 = getelementptr inbounds nuw { i32, i32 }, ptr %1, i32 0, i32 0, !dbg !52
  %27 = getelementptr inbounds nuw { i32, i32 }, ptr %1, i32 0, i32 1, !dbg !52
  store i32 %24, ptr %26, align 4, !dbg !53
  store i32 %25, ptr %27, align 4, !dbg !53
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !54
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !54
  %28 = load i64, ptr %1, align 4, !dbg !55
  ret i64 %28, !dbg !56
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !57 {
  %1 = alloca i32, align 4
  %2 = alloca { i32, i32 }, align 4
  store i32 0, ptr %1, align 4
  %3 = call i64 @doo(), !dbg !60
  store i64 %3, ptr %2, align 4, !dbg !60
  %4 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 0, !dbg !60
  %5 = load i32, ptr %4, align 4, !dbg !60
  %6 = getelementptr inbounds nuw { i32, i32 }, ptr %2, i32 0, i32 1, !dbg !60
  %7 = load i32, ptr %6, align 4, !dbg !60
  ret i32 0, !dbg !61
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { noreturn nounwind }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15}
!llvm.ident = !{!16}
!llvm.errno.tbaa = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "count", scope: !2, file: !3, line: 5, type: !10, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "getComplex", scope: !3, file: !3, line: 4, type: !4, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !8, keyInstructions: true)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/conditional-gnu-ext.c", directory: ".", checksumkind: CSK_MD5, checksum: "36d653be534cacd03bdd10435701f71f")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !6}
!6 = !DIBasicType(name: "complex", size: 64, encoding: 128)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !0}
!9 = !DILocalVariable(name: "val", arg: 1, scope: !2, file: !3, line: 4, type: !6)
!10 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!17 = !{!18, !19, i64 0}
!18 = !{!"__libc_errno", !19, i64 0}
!19 = !{!"int", !20, i64 0}
!20 = !{!"omnipotent char", !21, i64 0}
!21 = !{!"Simple C/C++ TBAA"}
!22 = !DILocation(line: 4, column: 38, scope: !2)
!23 = !DILocation(line: 6, column: 12, scope: !24)
!24 = distinct !DILexicalBlock(scope: !2, file: !3, line: 6, column: 7)
!25 = !{!19, !19, i64 0}
!26 = !DILocation(line: 6, column: 12, scope: !24, atomGroup: 1, atomRank: 2)
!27 = !DILocation(line: 6, column: 12, scope: !24, atomGroup: 1, atomRank: 1)
!28 = !DILocation(line: 6, column: 12, scope: !24, atomGroup: 2, atomRank: 2)
!29 = !DILocation(line: 6, column: 12, scope: !24, atomGroup: 2, atomRank: 1)
!30 = !DILocation(line: 7, column: 5, scope: !24)
!31 = !DILocation(line: 8, column: 10, scope: !2)
!32 = !DILocation(line: 8, column: 10, scope: !2, atomGroup: 3, atomRank: 2)
!33 = !DILocation(line: 8, column: 3, scope: !2)
!34 = !DILocation(line: 8, column: 3, scope: !2, atomGroup: 3, atomRank: 1)
!35 = !DILocation(line: 8, column: 3, scope: !2, atomGroup: 3, atomRank: 2)
!36 = distinct !DISubprogram(name: "doo", scope: !3, file: !3, line: 11, type: !37, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !39, keyInstructions: true)
!37 = !DISubroutineType(types: !38)
!38 = !{!6}
!39 = !{!40, !41}
!40 = !DILocalVariable(name: "cond", scope: !36, file: !3, line: 12, type: !6)
!41 = !DILocalVariable(name: "rhs", scope: !36, file: !3, line: 13, type: !6)
!42 = !DILocation(line: 12, column: 5, scope: !36)
!43 = !DILocation(line: 12, column: 18, scope: !36)
!44 = !DILocation(line: 13, column: 5, scope: !36)
!45 = !DILocation(line: 13, column: 18, scope: !36)
!46 = !DILocation(line: 15, column: 12, scope: !36)
!47 = !DILocation(line: 15, column: 12, scope: !36, atomGroup: 1, atomRank: 1)
!48 = !DILocation(line: 15, column: 12, scope: !36, atomGroup: 1, atomRank: 2)
!49 = !DILocation(line: 15, column: 12, scope: !36, atomGroup: 2, atomRank: 2)
!50 = !DILocation(line: 15, column: 12, scope: !36, atomGroup: 2, atomRank: 1)
!51 = !DILocation(line: 15, column: 33, scope: !36)
!52 = !DILocation(line: 15, column: 5, scope: !36)
!53 = !DILocation(line: 15, column: 5, scope: !36, atomGroup: 1, atomRank: 1)
!54 = !DILocation(line: 16, column: 1, scope: !36)
!55 = !DILocation(line: 16, column: 1, scope: !36, atomGroup: 3, atomRank: 2)
!56 = !DILocation(line: 16, column: 1, scope: !36, atomGroup: 3, atomRank: 1)
!57 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 18, type: !58, scopeLine: 18, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!58 = !DISubroutineType(types: !59)
!59 = !{!10}
!60 = !DILocation(line: 19, column: 3, scope: !57)
!61 = !DILocation(line: 20, column: 3, scope: !57, atomGroup: 1, atomRank: 1)
