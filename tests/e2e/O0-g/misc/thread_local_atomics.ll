; @source: tests/e2e/src/misc/thread_local_atomics.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/thread_local_atomics.c'
source_filename = "tests/e2e/src/misc/thread_local_atomics.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@tls_counter = internal thread_local global i32 7, align 4, !dbg !0
@shared = internal global i32 0, align 4, !dbg !11
@big = internal global i64 1, align 8, !dbg !17
@.str = private unnamed_addr constant [14 x i8] c"%d %d %d %ld\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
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
    #dbg_declare(ptr %2, !33, !DIExpression(), !35)
  store i32 0, ptr %2, align 4, !dbg !35
  br label %14, !dbg !36

14:                                               ; preds = %45, %0
  %15 = load i32, ptr %2, align 4, !dbg !37
  %16 = icmp slt i32 %15, 10, !dbg !39
  br i1 %16, label %17, label %48, !dbg !40

17:                                               ; preds = %14
  %18 = load i32, ptr %2, align 4, !dbg !41
  %19 = call align 4 ptr @llvm.threadlocal.address.p0(ptr align 4 @tls_counter), !dbg !43
  %20 = load i32, ptr %19, align 4, !dbg !44
  %21 = add nsw i32 %20, %18, !dbg !44
  store i32 %21, ptr %19, align 4, !dbg !44
  %22 = load i32, ptr %2, align 4, !dbg !45
  %23 = mul nsw i32 %22, 2, !dbg !46
  store i32 %23, ptr %3, align 4, !dbg !47
  %24 = load i32, ptr %3, align 4, !dbg !47
  %25 = atomicrmw add ptr @shared, i32 %24 seq_cst, align 4, !dbg !47
  store i32 %25, ptr %4, align 4, !dbg !47
  %26 = load i32, ptr %4, align 4, !dbg !47
    #dbg_declare(ptr %5, !48, !DIExpression(), !49)
  %27 = load atomic i64, ptr @big seq_cst, align 8, !dbg !50
  store i64 %27, ptr %6, align 8, !dbg !50
  %28 = load i64, ptr %6, align 8, !dbg !50
  store i64 %28, ptr %5, align 8, !dbg !49
  br label %29, !dbg !51

29:                                               ; preds = %43, %17
  %30 = load i64, ptr %5, align 8, !dbg !52
  %31 = mul nsw i64 %30, 3, !dbg !53
  store i64 %31, ptr %7, align 8, !dbg !54
  %32 = load i64, ptr %5, align 8, !dbg !54
  %33 = load i64, ptr %7, align 8, !dbg !54
  %34 = cmpxchg weak ptr @big, i64 %32, i64 %33 seq_cst seq_cst, align 8, !dbg !54
  %35 = extractvalue { i64, i1 } %34, 0, !dbg !54
  %36 = extractvalue { i64, i1 } %34, 1, !dbg !54
  br i1 %36, label %38, label %37, !dbg !54

37:                                               ; preds = %29
  store i64 %35, ptr %5, align 8, !dbg !54
  br label %38, !dbg !54

38:                                               ; preds = %37, %29
  %39 = zext i1 %36 to i8, !dbg !54
  store i8 %39, ptr %8, align 1, !dbg !54
  %40 = load i8, ptr %8, align 1, !dbg !54
  %41 = icmp ne i8 %40, 0, !dbg !54
  %42 = xor i1 %41, true, !dbg !55
  br i1 %42, label %43, label %44, !dbg !51

43:                                               ; preds = %38
  br label %29, !dbg !51, !llvm.loop !56

44:                                               ; preds = %38
  br label %45, !dbg !59

45:                                               ; preds = %44
  %46 = load i32, ptr %2, align 4, !dbg !60
  %47 = add nsw i32 %46, 1, !dbg !60
  store i32 %47, ptr %2, align 4, !dbg !60
  br label %14, !dbg !61, !llvm.loop !62

48:                                               ; preds = %14
    #dbg_declare(ptr %9, !64, !DIExpression(), !65)
  store i32 -1, ptr %10, align 4, !dbg !66
  %49 = load i32, ptr %10, align 4, !dbg !66
  %50 = atomicrmw xchg ptr @shared, i32 %49 seq_cst, align 4, !dbg !66
  store i32 %50, ptr %11, align 4, !dbg !66
  %51 = load i32, ptr %11, align 4, !dbg !66
  store i32 %51, ptr %9, align 4, !dbg !65
  %52 = call align 4 ptr @llvm.threadlocal.address.p0(ptr align 4 @tls_counter), !dbg !67
  %53 = load i32, ptr %52, align 4, !dbg !67
  %54 = load i32, ptr %9, align 4, !dbg !68
  %55 = load atomic i32, ptr @shared seq_cst, align 4, !dbg !69
  store i32 %55, ptr %12, align 4, !dbg !69
  %56 = load i32, ptr %12, align 4, !dbg !69
  %57 = load atomic i64, ptr @big seq_cst, align 8, !dbg !70
  store i64 %57, ptr %13, align 8, !dbg !70
  %58 = load i64, ptr %13, align 8, !dbg !70
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %53, i32 noundef %54, i32 noundef %56, i64 noundef %58), !dbg !71
  ret i32 0, !dbg !72
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare nonnull ptr @llvm.threadlocal.address.p0(ptr nonnull) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!22, !23, !24, !25, !26, !27}
!llvm.ident = !{!28}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "tls_counter", scope: !2, file: !3, line: 3, type: !16, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!27 = !{i32 7, !"frame-pointer", i32 2}
!28 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!29 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 6, type: !30, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !32)
!30 = !DISubroutineType(types: !31)
!31 = !{!16}
!32 = !{}
!33 = !DILocalVariable(name: "i", scope: !34, file: !3, line: 7, type: !16)
!34 = distinct !DILexicalBlock(scope: !29, file: !3, line: 7, column: 3)
!35 = !DILocation(line: 7, column: 12, scope: !34)
!36 = !DILocation(line: 7, column: 8, scope: !34)
!37 = !DILocation(line: 7, column: 19, scope: !38)
!38 = distinct !DILexicalBlock(scope: !34, file: !3, line: 7, column: 3)
!39 = !DILocation(line: 7, column: 21, scope: !38)
!40 = !DILocation(line: 7, column: 3, scope: !34)
!41 = !DILocation(line: 8, column: 20, scope: !42)
!42 = distinct !DILexicalBlock(scope: !38, file: !3, line: 7, column: 32)
!43 = !DILocation(line: 8, column: 5, scope: !42)
!44 = !DILocation(line: 8, column: 17, scope: !42)
!45 = !DILocation(line: 9, column: 31, scope: !42)
!46 = !DILocation(line: 9, column: 33, scope: !42)
!47 = !DILocation(line: 9, column: 5, scope: !42)
!48 = !DILocalVariable(name: "expected", scope: !42, file: !3, line: 10, type: !21)
!49 = !DILocation(line: 10, column: 10, scope: !42)
!50 = !DILocation(line: 10, column: 21, scope: !42)
!51 = !DILocation(line: 11, column: 5, scope: !42)
!52 = !DILocation(line: 11, column: 59, scope: !42)
!53 = !DILocation(line: 11, column: 68, scope: !42)
!54 = !DILocation(line: 11, column: 13, scope: !42)
!55 = !DILocation(line: 11, column: 12, scope: !42)
!56 = distinct !{!56, !51, !57, !58}
!57 = !DILocation(line: 11, column: 75, scope: !42)
!58 = !{!"llvm.loop.mustprogress"}
!59 = !DILocation(line: 12, column: 3, scope: !42)
!60 = !DILocation(line: 7, column: 28, scope: !38)
!61 = !DILocation(line: 7, column: 3, scope: !38)
!62 = distinct !{!62, !40, !63, !58}
!63 = !DILocation(line: 12, column: 3, scope: !34)
!64 = !DILocalVariable(name: "old", scope: !29, file: !3, line: 13, type: !16)
!65 = !DILocation(line: 13, column: 7, scope: !29)
!66 = !DILocation(line: 13, column: 13, scope: !29)
!67 = !DILocation(line: 14, column: 28, scope: !29)
!68 = !DILocation(line: 14, column: 41, scope: !29)
!69 = !DILocation(line: 14, column: 46, scope: !29)
!70 = !DILocation(line: 14, column: 68, scope: !29)
!71 = !DILocation(line: 14, column: 3, scope: !29)
!72 = !DILocation(line: 15, column: 3, scope: !29)
