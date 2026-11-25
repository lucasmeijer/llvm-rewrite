; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i64 @fib(i64 noundef %0) #0 !dbg !20 {
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !26
    #dbg_declare(ptr %3, !25, !DIExpression(), !28)
  %4 = load i64, ptr %3, align 8, !dbg !29, !tbaa !26
  %5 = icmp ult i64 %4, 2, !dbg !31
  br i1 %5, label %6, label %7, !dbg !32

6:                                                ; preds = %1
  store i64 1, ptr %2, align 8, !dbg !33
  br label %15, !dbg !33

7:                                                ; preds = %1
  %8 = load i64, ptr %3, align 8, !dbg !34, !tbaa !26
  %9 = sub i64 %8, 2, !dbg !35
  %10 = call i64 @fib(i64 noundef %9), !dbg !36
  %11 = load i64, ptr %3, align 8, !dbg !37, !tbaa !26
  %12 = sub i64 %11, 1, !dbg !38
  %13 = call i64 @fib(i64 noundef %12), !dbg !39
  %14 = add i64 %10, %13, !dbg !40
  store i64 %14, ptr %2, align 8, !dbg !41
  br label %15, !dbg !41

15:                                               ; preds = %7, %6
  %16 = load i64, ptr %2, align 8, !dbg !42
  ret i64 %16, !dbg !43
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !44 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !54
    #dbg_declare(ptr %4, !51, !DIExpression(), !55)
  store ptr %1, ptr %5, align 8, !tbaa !56
    #dbg_declare(ptr %5, !52, !DIExpression(), !60)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !61
    #dbg_declare(ptr %6, !53, !DIExpression(), !62)
  %7 = load i32, ptr %4, align 4, !dbg !63, !tbaa !54
  %8 = icmp eq i32 %7, 2, !dbg !64
  br i1 %8, label %9, label %14, !dbg !65

9:                                                ; preds = %2
  %10 = load ptr, ptr %5, align 8, !dbg !66, !tbaa !56
  %11 = getelementptr inbounds ptr, ptr %10, i64 1, !dbg !66
  %12 = load ptr, ptr %11, align 8, !dbg !66, !tbaa !67
  %13 = call i32 @atoi(ptr noundef %12), !dbg !69
  br label %15, !dbg !70

14:                                               ; preds = %2
  br label %15, !dbg !70

15:                                               ; preds = %14, %9
  %16 = phi i32 [ %13, %9 ], [ 43, %14 ], !dbg !71
  store i32 %16, ptr %6, align 4, !dbg !72, !tbaa !54
  %17 = load i32, ptr %6, align 4, !dbg !73, !tbaa !54
  %18 = sext i32 %17 to i64, !dbg !73
  %19 = call i64 @fib(i64 noundef %18), !dbg !74
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %19), !dbg !75
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !76
  ret i32 0, !dbg !77
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !78 i32 @atoi(ptr noundef) #2

declare !dbg !81 i32 @printf(ptr noundef, ...) #2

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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/fib2.c", directory: ".", checksumkind: CSK_MD5, checksum: "0f3769cf51ea52a6a682404d36ca5941")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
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
!20 = distinct !DISubprogram(name: "fib", scope: !2, file: !2, line: 10, type: !21, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23}
!23 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!24 = !{!25}
!25 = !DILocalVariable(name: "n", arg: 1, scope: !20, file: !2, line: 10, type: !23)
!26 = !{!27, !27, i64 0}
!27 = !{!"long", !18, i64 0}
!28 = !DILocation(line: 10, column: 19, scope: !20)
!29 = !DILocation(line: 11, column: 9, scope: !30)
!30 = distinct !DILexicalBlock(scope: !20, file: !2, line: 11, column: 9)
!31 = !DILocation(line: 11, column: 11, scope: !30, atomGroup: 1, atomRank: 2)
!32 = !DILocation(line: 11, column: 11, scope: !30, atomGroup: 1, atomRank: 1)
!33 = !DILocation(line: 12, column: 2, scope: !30, atomGroup: 2, atomRank: 1)
!34 = !DILocation(line: 14, column: 13, scope: !30)
!35 = !DILocation(line: 14, column: 14, scope: !30)
!36 = !DILocation(line: 14, column: 9, scope: !30)
!37 = !DILocation(line: 14, column: 24, scope: !30)
!38 = !DILocation(line: 14, column: 25, scope: !30)
!39 = !DILocation(line: 14, column: 20, scope: !30)
!40 = !DILocation(line: 14, column: 18, scope: !30, atomGroup: 3, atomRank: 2)
!41 = !DILocation(line: 14, column: 2, scope: !30, atomGroup: 3, atomRank: 1)
!42 = !DILocation(line: 15, column: 1, scope: !20, atomGroup: 4, atomRank: 2)
!43 = !DILocation(line: 15, column: 1, scope: !20, atomGroup: 4, atomRank: 1)
!44 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 18, type: !45, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !50, keyInstructions: true)
!45 = !DISubroutineType(types: !46)
!46 = !{!47, !47, !48}
!47 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!48 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !49, size: 64)
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!50 = !{!51, !52, !53}
!51 = !DILocalVariable(name: "argc", arg: 1, scope: !44, file: !2, line: 18, type: !47)
!52 = !DILocalVariable(name: "argv", arg: 2, scope: !44, file: !2, line: 18, type: !48)
!53 = !DILocalVariable(name: "N", scope: !44, file: !2, line: 24, type: !47)
!54 = !{!17, !17, i64 0}
!55 = !DILocation(line: 18, column: 10, scope: !44)
!56 = !{!57, !57, i64 0}
!57 = !{!"p2 omnipotent char", !58, i64 0}
!58 = !{!"any p2 pointer", !59, i64 0}
!59 = !{!"any pointer", !18, i64 0}
!60 = !DILocation(line: 18, column: 22, scope: !44)
!61 = !DILocation(line: 24, column: 5, scope: !44)
!62 = !DILocation(line: 24, column: 9, scope: !44)
!63 = !DILocation(line: 24, column: 15, scope: !44)
!64 = !DILocation(line: 24, column: 20, scope: !44, atomGroup: 2, atomRank: 2)
!65 = !DILocation(line: 24, column: 14, scope: !44, atomGroup: 2, atomRank: 1)
!66 = !DILocation(line: 24, column: 33, scope: !44)
!67 = !{!68, !68, i64 0}
!68 = !{!"p1 omnipotent char", !59, i64 0}
!69 = !DILocation(line: 24, column: 28, scope: !44)
!70 = !DILocation(line: 24, column: 14, scope: !44)
!71 = !DILocation(line: 24, column: 14, scope: !44, atomGroup: 1, atomRank: 2)
!72 = !DILocation(line: 24, column: 9, scope: !44, atomGroup: 1, atomRank: 1)
!73 = !DILocation(line: 25, column: 25, scope: !44)
!74 = !DILocation(line: 25, column: 21, scope: !44)
!75 = !DILocation(line: 25, column: 5, scope: !44)
!76 = !DILocation(line: 27, column: 1, scope: !44)
!77 = !DILocation(line: 26, column: 5, scope: !44, atomGroup: 4, atomRank: 1)
!78 = !DISubprogram(name: "atoi", scope: !2, file: !2, line: 6, type: !79, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!79 = !DISubroutineType(types: !80)
!80 = !{!47, !49}
!81 = !DISubprogram(name: "printf", scope: !82, file: !82, line: 370, type: !83, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!82 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!83 = !DISubroutineType(types: !84)
!84 = !{!47, !85, null}
!85 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !86)
!86 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !87, size: 64)
!87 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
