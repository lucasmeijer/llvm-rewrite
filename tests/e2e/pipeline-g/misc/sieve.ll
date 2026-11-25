; @source: tests/e2e/src/misc/sieve.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/sieve.c'
source_filename = "tests/e2e/src/misc/sieve.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@main.composite = internal global [10001 x i8] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !9

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !2 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.memset.p0.i64(ptr align 16 @main.composite, i8 0, i64 10001, i1 false), !dbg !38
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !39
    #dbg_declare(ptr %2, !16, !DIExpression(), !40)
  store i32 0, ptr %2, align 4, !dbg !41, !tbaa !42
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !39
    #dbg_declare(ptr %3, !17, !DIExpression(), !43)
  store i32 0, ptr %3, align 4, !dbg !44, !tbaa !42
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !45
    #dbg_declare(ptr %4, !18, !DIExpression(), !46)
  store i32 2, ptr %4, align 4, !dbg !47, !tbaa !42
  br label %7, !dbg !45

7:                                                ; preds = %37, %0
  %8 = load i32, ptr %4, align 4, !dbg !48, !tbaa !42
  %9 = icmp sle i32 %8, 10000, !dbg !49
  br i1 %9, label %11, label %10, !dbg !50

10:                                               ; preds = %7
  store i32 2, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !51
  br label %40

11:                                               ; preds = %7
  %12 = load i32, ptr %4, align 4, !dbg !52, !tbaa !42
  %13 = sext i32 %12 to i64, !dbg !54
  %14 = getelementptr inbounds [10001 x i8], ptr @main.composite, i64 0, i64 %13, !dbg !54
  %15 = load i8, ptr %14, align 1, !dbg !54, !tbaa !55
  %16 = icmp ne i8 %15, 0, !dbg !56
  br i1 %16, label %17, label %18, !dbg !57

17:                                               ; preds = %11
  br label %37, !dbg !58

18:                                               ; preds = %11
  %19 = load i32, ptr %2, align 4, !dbg !59, !tbaa !42
  %20 = add nsw i32 %19, 1, !dbg !60
  store i32 %20, ptr %2, align 4, !dbg !61, !tbaa !42
  %21 = load i32, ptr %4, align 4, !dbg !62, !tbaa !42
  store i32 %21, ptr %3, align 4, !dbg !63, !tbaa !42
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !64
    #dbg_declare(ptr %6, !20, !DIExpression(), !65)
  %22 = load i32, ptr %4, align 4, !dbg !66, !tbaa !42
  %23 = mul nsw i32 %22, 2, !dbg !67
  store i32 %23, ptr %6, align 4, !dbg !68, !tbaa !42
  br label %24, !dbg !64

24:                                               ; preds = %32, %18
  %25 = load i32, ptr %6, align 4, !dbg !69, !tbaa !42
  %26 = icmp sle i32 %25, 10000, !dbg !71
  br i1 %26, label %28, label %27, !dbg !72

27:                                               ; preds = %24
  store i32 5, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !73
  br label %36

28:                                               ; preds = %24
  %29 = load i32, ptr %6, align 4, !dbg !74, !tbaa !42
  %30 = sext i32 %29 to i64, !dbg !75
  %31 = getelementptr inbounds [10001 x i8], ptr @main.composite, i64 0, i64 %30, !dbg !75
  store i8 1, ptr %31, align 1, !dbg !76, !tbaa !55
  br label %32, !dbg !77

32:                                               ; preds = %28
  %33 = load i32, ptr %4, align 4, !dbg !78, !tbaa !42
  %34 = load i32, ptr %6, align 4, !dbg !79, !tbaa !42
  %35 = add nsw i32 %34, %33, !dbg !80
  store i32 %35, ptr %6, align 4, !dbg !81, !tbaa !42
  br label %24, !dbg !73, !llvm.loop !82

36:                                               ; preds = %27
  br label %37, !dbg !86

37:                                               ; preds = %36, %17
  %38 = load i32, ptr %4, align 4, !dbg !87, !tbaa !42
  %39 = add nsw i32 %38, 1, !dbg !88
  store i32 %39, ptr %4, align 4, !dbg !89, !tbaa !42
  br label %7, !dbg !51, !llvm.loop !90

40:                                               ; preds = %10
  %41 = load i32, ptr %2, align 4, !dbg !93, !tbaa !42
  %42 = load i32, ptr %3, align 4, !dbg !94, !tbaa !42
  %43 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %41, i32 noundef %42), !dbg !95
  store i32 0, ptr %1, align 4, !dbg !96
  store i32 1, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !97
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !97
  %44 = load i32, ptr %1, align 4, !dbg !98
  ret i32 %44, !dbg !99
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

declare !dbg !100 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!27, !28, !29, !30, !31}
!llvm.ident = !{!32}
!llvm.errno.tbaa = !{!33}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "composite", scope: !2, file: !3, line: 4, type: !24, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 3, type: !4, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !15, keyInstructions: true)
!3 = !DIFile(filename: "tests/e2e/src/misc/sieve.c", directory: ".", checksumkind: CSK_MD5, checksum: "78211921a7d6def9470c7288da6e44a3")
!4 = !DISubroutineType(types: !5)
!5 = !{!6}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !3, line: 12, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 56, elements: !13)
!12 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!13 = !{!14}
!14 = !DISubrange(count: 7)
!15 = !{!0, !16, !17, !18, !20}
!16 = !DILocalVariable(name: "count", scope: !2, file: !3, line: 6, type: !6)
!17 = !DILocalVariable(name: "last", scope: !2, file: !3, line: 6, type: !6)
!18 = !DILocalVariable(name: "i", scope: !19, file: !3, line: 7, type: !6)
!19 = distinct !DILexicalBlock(scope: !2, file: !3, line: 7, column: 3)
!20 = !DILocalVariable(name: "j", scope: !21, file: !3, line: 10, type: !6)
!21 = distinct !DILexicalBlock(scope: !22, file: !3, line: 10, column: 5)
!22 = distinct !DILexicalBlock(scope: !23, file: !3, line: 7, column: 36)
!23 = distinct !DILexicalBlock(scope: !19, file: !3, line: 7, column: 3)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 80008, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 10001)
!27 = !{i32 7, !"Dwarf Version", i32 5}
!28 = !{i32 2, !"Debug Info Version", i32 3}
!29 = !{i32 8, !"PIC Level", i32 2}
!30 = !{i32 7, !"PIE Level", i32 2}
!31 = !{i32 7, !"uwtable", i32 2}
!32 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!33 = !{!34, !35, i64 0}
!34 = !{!"__libc_errno", !35, i64 0}
!35 = !{!"int", !36, i64 0}
!36 = !{!"omnipotent char", !37, i64 0}
!37 = !{!"Simple C/C++ TBAA"}
!38 = !DILocation(line: 5, column: 3, scope: !2, atomGroup: 1, atomRank: 1)
!39 = !DILocation(line: 6, column: 3, scope: !2)
!40 = !DILocation(line: 6, column: 7, scope: !2)
!41 = !DILocation(line: 6, column: 7, scope: !2, atomGroup: 2, atomRank: 1)
!42 = !{!35, !35, i64 0}
!43 = !DILocation(line: 6, column: 18, scope: !2)
!44 = !DILocation(line: 6, column: 18, scope: !2, atomGroup: 3, atomRank: 1)
!45 = !DILocation(line: 7, column: 8, scope: !19)
!46 = !DILocation(line: 7, column: 12, scope: !19)
!47 = !DILocation(line: 7, column: 12, scope: !19, atomGroup: 4, atomRank: 1)
!48 = !DILocation(line: 7, column: 19, scope: !23)
!49 = !DILocation(line: 7, column: 21, scope: !23, atomGroup: 5, atomRank: 1)
!50 = !DILocation(line: 7, column: 3, scope: !19, atomGroup: 6, atomRank: 1)
!51 = !DILocation(line: 7, column: 3, scope: !23)
!52 = !DILocation(line: 8, column: 19, scope: !53)
!53 = distinct !DILexicalBlock(scope: !22, file: !3, line: 8, column: 9)
!54 = !DILocation(line: 8, column: 9, scope: !53)
!55 = !{!36, !36, i64 0}
!56 = !DILocation(line: 8, column: 9, scope: !53, atomGroup: 7, atomRank: 2)
!57 = !DILocation(line: 8, column: 9, scope: !53, atomGroup: 7, atomRank: 1)
!58 = !DILocation(line: 8, column: 23, scope: !53, atomGroup: 8, atomRank: 1)
!59 = !DILocation(line: 9, column: 10, scope: !22)
!60 = !DILocation(line: 9, column: 10, scope: !22, atomGroup: 9, atomRank: 2)
!61 = !DILocation(line: 9, column: 10, scope: !22, atomGroup: 9, atomRank: 1)
!62 = !DILocation(line: 9, column: 21, scope: !22, atomGroup: 10, atomRank: 2)
!63 = !DILocation(line: 9, column: 19, scope: !22, atomGroup: 10, atomRank: 1)
!64 = !DILocation(line: 10, column: 10, scope: !21)
!65 = !DILocation(line: 10, column: 14, scope: !21)
!66 = !DILocation(line: 10, column: 18, scope: !21)
!67 = !DILocation(line: 10, column: 20, scope: !21, atomGroup: 11, atomRank: 2)
!68 = !DILocation(line: 10, column: 14, scope: !21, atomGroup: 11, atomRank: 1)
!69 = !DILocation(line: 10, column: 25, scope: !70)
!70 = distinct !DILexicalBlock(scope: !21, file: !3, line: 10, column: 5)
!71 = !DILocation(line: 10, column: 27, scope: !70, atomGroup: 12, atomRank: 1)
!72 = !DILocation(line: 10, column: 5, scope: !21, atomGroup: 13, atomRank: 1)
!73 = !DILocation(line: 10, column: 5, scope: !70)
!74 = !DILocation(line: 10, column: 55, scope: !70)
!75 = !DILocation(line: 10, column: 45, scope: !70)
!76 = !DILocation(line: 10, column: 58, scope: !70, atomGroup: 14, atomRank: 1)
!77 = !DILocation(line: 10, column: 45, scope: !70, atomGroup: 16, atomRank: 1)
!78 = !DILocation(line: 10, column: 42, scope: !70)
!79 = !DILocation(line: 10, column: 39, scope: !70)
!80 = !DILocation(line: 10, column: 39, scope: !70, atomGroup: 15, atomRank: 2)
!81 = !DILocation(line: 10, column: 39, scope: !70, atomGroup: 15, atomRank: 1)
!82 = distinct !{!82, !83, !84, !85}
!83 = !DILocation(line: 10, column: 5, scope: !21)
!84 = !DILocation(line: 10, column: 60, scope: !21)
!85 = !{!"llvm.loop.mustprogress"}
!86 = !DILocation(line: 11, column: 3, scope: !22, atomGroup: 18, atomRank: 1)
!87 = !DILocation(line: 7, column: 32, scope: !23)
!88 = !DILocation(line: 7, column: 32, scope: !23, atomGroup: 17, atomRank: 2)
!89 = !DILocation(line: 7, column: 32, scope: !23, atomGroup: 17, atomRank: 1)
!90 = distinct !{!90, !91, !92, !85}
!91 = !DILocation(line: 7, column: 3, scope: !19)
!92 = !DILocation(line: 11, column: 3, scope: !19)
!93 = !DILocation(line: 12, column: 21, scope: !2)
!94 = !DILocation(line: 12, column: 28, scope: !2)
!95 = !DILocation(line: 12, column: 3, scope: !2)
!96 = !DILocation(line: 13, column: 3, scope: !2, atomGroup: 19, atomRank: 1)
!97 = !DILocation(line: 14, column: 1, scope: !2)
!98 = !DILocation(line: 14, column: 1, scope: !2, atomGroup: 20, atomRank: 2)
!99 = !DILocation(line: 14, column: 1, scope: !2, atomGroup: 20, atomRank: 1)
!100 = !DISubprogram(name: "printf", scope: !101, file: !101, line: 370, type: !102, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!101 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!102 = !DISubroutineType(types: !103)
!103 = !{!6, !104, null}
!104 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !105)
!105 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !106, size: 64)
!106 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !12)
