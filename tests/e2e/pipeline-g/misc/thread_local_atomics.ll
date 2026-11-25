; @source: tests/e2e/src/misc/thread_local_atomics.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/thread_local_atomics.c'
source_filename = "tests/e2e/src/misc/thread_local_atomics.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@tls_counter = internal thread_local global i32 7, align 4, !dbg !0
@shared = internal global i32 0, align 4, !dbg !11
@big = internal global i64 1, align 8, !dbg !17
@.str = private unnamed_addr constant [14 x i8] c"%d %d %d %ld\0A\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !33 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i8, align 1
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !43
    #dbg_declare(ptr %2, !37, !DIExpression(), !44)
  store i32 0, ptr %2, align 4, !dbg !45, !tbaa !46
  br label %14, !dbg !43

14:                                               ; preds = %46, %0
  %15 = load i32, ptr %2, align 4, !dbg !47, !tbaa !46
  %16 = icmp slt i32 %15, 10, !dbg !48
  br i1 %16, label %18, label %17, !dbg !49

17:                                               ; preds = %14
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !50
  br label %49

18:                                               ; preds = %14
  %19 = load i32, ptr %2, align 4, !dbg !51, !tbaa !46
  %20 = call align 4 ptr @llvm.threadlocal.address.p0(ptr align 4 @tls_counter), !dbg !52
  %21 = load i32, ptr %20, align 4, !dbg !53, !tbaa !46
  %22 = add nsw i32 %21, %19, !dbg !54
  store i32 %22, ptr %20, align 4, !dbg !55, !tbaa !46
  %23 = load i32, ptr %2, align 4, !dbg !56, !tbaa !46
  %24 = mul nsw i32 %23, 2, !dbg !57
  store i32 %24, ptr %3, align 4, !dbg !58, !tbaa !46
  %25 = load i32, ptr %3, align 4, !dbg !59
  %26 = atomicrmw add ptr @shared, i32 %25 seq_cst, align 4, !dbg !60
  store i32 %26, ptr %4, align 4, !dbg !58
  %27 = load i32, ptr %4, align 4, !dbg !59, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !61
    #dbg_declare(ptr %5, !39, !DIExpression(), !62)
  %28 = load atomic i64, ptr @big seq_cst, align 8, !dbg !63
  store i64 %28, ptr %6, align 8, !dbg !64
  %29 = load i64, ptr %6, align 8, !dbg !65, !tbaa !66
  store i64 %29, ptr %5, align 8, !dbg !68, !tbaa !66
  br label %30, !dbg !69

30:                                               ; preds = %44, %18
  %31 = load i64, ptr %5, align 8, !dbg !70, !tbaa !66
  %32 = mul nsw i64 %31, 3, !dbg !71
  store i64 %32, ptr %7, align 8, !dbg !72, !tbaa !66
  %33 = load i64, ptr %5, align 8, !dbg !73
  %34 = load i64, ptr %7, align 8, !dbg !73
  %35 = cmpxchg weak ptr @big, i64 %33, i64 %34 seq_cst seq_cst, align 8, !dbg !73
  %36 = extractvalue { i64, i1 } %35, 0, !dbg !74
  %37 = extractvalue { i64, i1 } %35, 1, !dbg !75
  br i1 %37, label %39, label %38, !dbg !73

38:                                               ; preds = %30
  store i64 %36, ptr %5, align 8, !dbg !72
  br label %39, !dbg !73

39:                                               ; preds = %38, %30
  %40 = zext i1 %37 to i8, !dbg !74
  store i8 %40, ptr %8, align 1, !dbg !72, !tbaa !76
  %41 = load i8, ptr %8, align 1, !dbg !73, !tbaa !76, !range !78, !noundef !79
  %42 = trunc i8 %41 to i1, !dbg !73
  %43 = xor i1 %42, true, !dbg !80
  br i1 %43, label %44, label %45, !dbg !81

44:                                               ; preds = %39
  br label %30, !dbg !69, !llvm.loop !82

45:                                               ; preds = %39
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !85
  br label %46, !dbg !86

46:                                               ; preds = %45
  %47 = load i32, ptr %2, align 4, !dbg !87, !tbaa !46
  %48 = add nsw i32 %47, 1, !dbg !88
  store i32 %48, ptr %2, align 4, !dbg !89, !tbaa !46
  br label %14, !dbg !50, !llvm.loop !90

49:                                               ; preds = %17
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !93
    #dbg_declare(ptr %9, !42, !DIExpression(), !94)
  store i32 -1, ptr %10, align 4, !dbg !95, !tbaa !46
  %50 = load i32, ptr %10, align 4, !dbg !96
  %51 = atomicrmw xchg ptr @shared, i32 %50 seq_cst, align 4, !dbg !97
  store i32 %51, ptr %11, align 4, !dbg !95
  %52 = load i32, ptr %11, align 4, !dbg !98, !tbaa !46
  store i32 %52, ptr %9, align 4, !dbg !99, !tbaa !46
  %53 = call align 4 ptr @llvm.threadlocal.address.p0(ptr align 4 @tls_counter), !dbg !100
  %54 = load i32, ptr %53, align 4, !dbg !100, !tbaa !46
  %55 = load i32, ptr %9, align 4, !dbg !101, !tbaa !46
  %56 = load atomic i32, ptr @shared seq_cst, align 4, !dbg !102
  store i32 %56, ptr %12, align 4, !dbg !103
  %57 = load i32, ptr %12, align 4, !dbg !104, !tbaa !46
  %58 = load atomic i64, ptr @big seq_cst, align 8, !dbg !105
  store i64 %58, ptr %13, align 8, !dbg !106
  %59 = load i64, ptr %13, align 8, !dbg !107, !tbaa !66
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %54, i32 noundef %55, i32 noundef %57, i64 noundef %59), !dbg !108
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !109
  ret i32 0, !dbg !110
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare nonnull ptr @llvm.threadlocal.address.p0(ptr nonnull) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !111 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!22, !23, !24, !25, !26}
!llvm.ident = !{!27}
!llvm.errno.tbaa = !{!28}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "tls_counter", scope: !2, file: !3, line: 3, type: !16, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/misc/thread_local_atomics.c", directory: ".", checksumkind: CSK_MD5, checksum: "5fbb80f578626cee9ed0012ae3451b54")
!4 = !{!5, !0, !11, !17}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 14, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 112, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 14)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "shared", scope: !2, file: !3, line: 4, type: !13, isLocal: true, isDefinition: true)
!13 = !DIDerivedType(tag: DW_TAG_typedef, name: "atomic_int", file: !14, line: 104, baseType: !15)
!14 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/stdatomic.h", directory: "", checksumkind: CSK_MD5, checksum: "f17199a988fe91afffaf0f943ef87096")
!15 = !DIDerivedType(tag: DW_TAG_atomic_type, baseType: !16)
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(name: "big", scope: !2, file: !3, line: 5, type: !19, isLocal: true, isDefinition: true)
!19 = !DIDerivedType(tag: DW_TAG_typedef, name: "atomic_long", file: !14, line: 106, baseType: !20)
!20 = !DIDerivedType(tag: DW_TAG_atomic_type, baseType: !21)
!21 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!22 = !{i32 7, !"Dwarf Version", i32 5}
!23 = !{i32 2, !"Debug Info Version", i32 3}
!24 = !{i32 8, !"PIC Level", i32 2}
!25 = !{i32 7, !"PIE Level", i32 2}
!26 = !{i32 7, !"uwtable", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = !{!29, !30, i64 0}
!29 = !{!"__libc_errno", !30, i64 0}
!30 = !{!"int", !31, i64 0}
!31 = !{!"omnipotent char", !32, i64 0}
!32 = !{!"Simple C/C++ TBAA"}
!33 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 6, type: !34, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !36, keyInstructions: true)
!34 = !DISubroutineType(types: !35)
!35 = !{!16}
!36 = !{!37, !39, !42}
!37 = !DILocalVariable(name: "i", scope: !38, file: !3, line: 7, type: !16)
!38 = distinct !DILexicalBlock(scope: !33, file: !3, line: 7, column: 3)
!39 = !DILocalVariable(name: "expected", scope: !40, file: !3, line: 10, type: !21)
!40 = distinct !DILexicalBlock(scope: !41, file: !3, line: 7, column: 32)
!41 = distinct !DILexicalBlock(scope: !38, file: !3, line: 7, column: 3)
!42 = !DILocalVariable(name: "old", scope: !33, file: !3, line: 13, type: !16)
!43 = !DILocation(line: 7, column: 8, scope: !38)
!44 = !DILocation(line: 7, column: 12, scope: !38)
!45 = !DILocation(line: 7, column: 12, scope: !38, atomGroup: 1, atomRank: 1)
!46 = !{!30, !30, i64 0}
!47 = !DILocation(line: 7, column: 19, scope: !41)
!48 = !DILocation(line: 7, column: 21, scope: !41, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 7, column: 3, scope: !38, atomGroup: 3, atomRank: 1)
!50 = !DILocation(line: 7, column: 3, scope: !41)
!51 = !DILocation(line: 8, column: 20, scope: !40)
!52 = !DILocation(line: 8, column: 5, scope: !40)
!53 = !DILocation(line: 8, column: 17, scope: !40)
!54 = !DILocation(line: 8, column: 17, scope: !40, atomGroup: 4, atomRank: 2)
!55 = !DILocation(line: 8, column: 17, scope: !40, atomGroup: 4, atomRank: 1)
!56 = !DILocation(line: 9, column: 31, scope: !40)
!57 = !DILocation(line: 9, column: 33, scope: !40, atomGroup: 5, atomRank: 2)
!58 = !DILocation(line: 9, column: 5, scope: !40, atomGroup: 5, atomRank: 1)
!59 = !DILocation(line: 9, column: 5, scope: !40)
!60 = !DILocation(line: 9, column: 5, scope: !40, atomGroup: 5, atomRank: 2)
!61 = !DILocation(line: 10, column: 5, scope: !40)
!62 = !DILocation(line: 10, column: 10, scope: !40)
!63 = !DILocation(line: 10, column: 21, scope: !40, atomGroup: 7, atomRank: 2)
!64 = !DILocation(line: 10, column: 21, scope: !40, atomGroup: 7, atomRank: 1)
!65 = !DILocation(line: 10, column: 21, scope: !40, atomGroup: 6, atomRank: 2)
!66 = !{!67, !67, i64 0}
!67 = !{!"long", !31, i64 0}
!68 = !DILocation(line: 10, column: 10, scope: !40, atomGroup: 6, atomRank: 1)
!69 = !DILocation(line: 11, column: 5, scope: !40)
!70 = !DILocation(line: 11, column: 59, scope: !40)
!71 = !DILocation(line: 11, column: 68, scope: !40, atomGroup: 8, atomRank: 2)
!72 = !DILocation(line: 11, column: 13, scope: !40, atomGroup: 8, atomRank: 1)
!73 = !DILocation(line: 11, column: 13, scope: !40)
!74 = !DILocation(line: 11, column: 13, scope: !40, atomGroup: 8, atomRank: 2)
!75 = !DILocation(line: 11, column: 13, scope: !40, atomGroup: 8, atomRank: 3)
!76 = !{!77, !77, i64 0}
!77 = !{!"_Bool", !31, i64 0}
!78 = !{i8 0, i8 2}
!79 = !{}
!80 = !DILocation(line: 11, column: 12, scope: !40, atomGroup: 9, atomRank: 1)
!81 = !DILocation(line: 11, column: 5, scope: !40, atomGroup: 10, atomRank: 1)
!82 = distinct !{!82, !69, !83, !84}
!83 = !DILocation(line: 11, column: 75, scope: !40)
!84 = !{!"llvm.loop.mustprogress"}
!85 = !DILocation(line: 12, column: 3, scope: !41)
!86 = !DILocation(line: 12, column: 3, scope: !40, atomGroup: 12, atomRank: 1)
!87 = !DILocation(line: 7, column: 28, scope: !41)
!88 = !DILocation(line: 7, column: 28, scope: !41, atomGroup: 11, atomRank: 2)
!89 = !DILocation(line: 7, column: 28, scope: !41, atomGroup: 11, atomRank: 1)
!90 = distinct !{!90, !91, !92, !84}
!91 = !DILocation(line: 7, column: 3, scope: !38)
!92 = !DILocation(line: 12, column: 3, scope: !38)
!93 = !DILocation(line: 13, column: 3, scope: !33)
!94 = !DILocation(line: 13, column: 7, scope: !33)
!95 = !DILocation(line: 13, column: 13, scope: !33, atomGroup: 14, atomRank: 1)
!96 = !DILocation(line: 13, column: 13, scope: !33)
!97 = !DILocation(line: 13, column: 13, scope: !33, atomGroup: 14, atomRank: 2)
!98 = !DILocation(line: 13, column: 13, scope: !33, atomGroup: 13, atomRank: 2)
!99 = !DILocation(line: 13, column: 7, scope: !33, atomGroup: 13, atomRank: 1)
!100 = !DILocation(line: 14, column: 28, scope: !33)
!101 = !DILocation(line: 14, column: 41, scope: !33)
!102 = !DILocation(line: 14, column: 46, scope: !33, atomGroup: 15, atomRank: 2)
!103 = !DILocation(line: 14, column: 46, scope: !33, atomGroup: 15, atomRank: 1)
!104 = !DILocation(line: 14, column: 46, scope: !33)
!105 = !DILocation(line: 14, column: 68, scope: !33, atomGroup: 16, atomRank: 2)
!106 = !DILocation(line: 14, column: 68, scope: !33, atomGroup: 16, atomRank: 1)
!107 = !DILocation(line: 14, column: 68, scope: !33)
!108 = !DILocation(line: 14, column: 3, scope: !33)
!109 = !DILocation(line: 16, column: 1, scope: !33)
!110 = !DILocation(line: 15, column: 3, scope: !33, atomGroup: 18, atomRank: 1)
!111 = !DISubprogram(name: "printf", scope: !112, file: !112, line: 370, type: !113, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!112 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!113 = !DISubroutineType(types: !114)
!114 = !{!16, !115, null}
!115 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !116)
!116 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !117, size: 64)
!117 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
