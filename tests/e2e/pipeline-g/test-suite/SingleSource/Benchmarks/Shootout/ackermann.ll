; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"Ack(3,%d): %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @Ack(i32 noundef %0, i32 noundef %1) #0 !dbg !25 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !31
    #dbg_declare(ptr %4, !29, !DIExpression(), !32)
  store i32 %1, ptr %5, align 4, !tbaa !31
    #dbg_declare(ptr %5, !30, !DIExpression(), !33)
  %6 = load i32, ptr %4, align 4, !dbg !34, !tbaa !31
  %7 = icmp eq i32 %6, 0, !dbg !36
  br i1 %7, label %8, label %11, !dbg !37

8:                                                ; preds = %2
  %9 = load i32, ptr %5, align 4, !dbg !38, !tbaa !31
  %10 = add nsw i32 %9, 1, !dbg !39
  store i32 %10, ptr %3, align 4, !dbg !40
  br label %26, !dbg !40

11:                                               ; preds = %2
  %12 = load i32, ptr %5, align 4, !dbg !41, !tbaa !31
  %13 = icmp eq i32 %12, 0, !dbg !43
  br i1 %13, label %14, label %18, !dbg !44

14:                                               ; preds = %11
  %15 = load i32, ptr %4, align 4, !dbg !45, !tbaa !31
  %16 = sub nsw i32 %15, 1, !dbg !46
  %17 = call i32 @Ack(i32 noundef %16, i32 noundef 1), !dbg !47
  store i32 %17, ptr %3, align 4, !dbg !48
  br label %26, !dbg !48

18:                                               ; preds = %11
  %19 = load i32, ptr %4, align 4, !dbg !49, !tbaa !31
  %20 = sub nsw i32 %19, 1, !dbg !50
  %21 = load i32, ptr %4, align 4, !dbg !51, !tbaa !31
  %22 = load i32, ptr %5, align 4, !dbg !52, !tbaa !31
  %23 = sub nsw i32 %22, 1, !dbg !53
  %24 = call i32 @Ack(i32 noundef %21, i32 noundef %23), !dbg !54
  %25 = call i32 @Ack(i32 noundef %20, i32 noundef %24), !dbg !55
  store i32 %25, ptr %3, align 4, !dbg !56
  br label %26, !dbg !56

26:                                               ; preds = %18, %14, %8
  %27 = load i32, ptr %3, align 4, !dbg !57
  ret i32 %27, !dbg !58
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !59 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !31
    #dbg_declare(ptr %4, !63, !DIExpression(), !66)
  store ptr %1, ptr %5, align 8, !tbaa !67
    #dbg_declare(ptr %5, !64, !DIExpression(), !71)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !72
    #dbg_declare(ptr %6, !65, !DIExpression(), !73)
  %7 = load i32, ptr %4, align 4, !dbg !74, !tbaa !31
  %8 = icmp eq i32 %7, 2, !dbg !75
  br i1 %8, label %9, label %14, !dbg !76

9:                                                ; preds = %2
  %10 = load ptr, ptr %5, align 8, !dbg !77, !tbaa !67
  %11 = getelementptr inbounds ptr, ptr %10, i64 1, !dbg !77
  %12 = load ptr, ptr %11, align 8, !dbg !77, !tbaa !78
  %13 = call i32 @atoi(ptr noundef %12) #6, !dbg !80
  br label %15, !dbg !81

14:                                               ; preds = %2
  br label %15, !dbg !81

15:                                               ; preds = %14, %9
  %16 = phi i32 [ %13, %9 ], [ 8, %14 ], !dbg !82
  store i32 %16, ptr %6, align 4, !dbg !83, !tbaa !31
  %17 = load i32, ptr %6, align 4, !dbg !84, !tbaa !31
  %18 = load i32, ptr %6, align 4, !dbg !85, !tbaa !31
  %19 = call i32 @Ack(i32 noundef 3, i32 noundef %18), !dbg !86
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %17, i32 noundef %19), !dbg !87
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !88
  ret i32 0, !dbg !89
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !90 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !78
    #dbg_declare(ptr %2, !97, !DIExpression(), !98)
  %3 = load ptr, ptr %2, align 8, !dbg !99, !tbaa !78
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #5, !dbg !100
  %5 = trunc i64 %4 to i32, !dbg !101
  ret i32 %5, !dbg !102
}

declare !dbg !103 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !108 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/ackermann.c", directory: ".", checksumkind: CSK_MD5, checksum: "9dab9f056dc9fdbba5c5a316cc65164a")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !13, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10, !12}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!13 = !{!0}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "Ack", scope: !2, file: !2, line: 10, type: !26, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !28, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!9, !9, !9}
!28 = !{!29, !30}
!29 = !DILocalVariable(name: "M", arg: 1, scope: !25, file: !2, line: 10, type: !9)
!30 = !DILocalVariable(name: "N", arg: 2, scope: !25, file: !2, line: 10, type: !9)
!31 = !{!22, !22, i64 0}
!32 = !DILocation(line: 10, column: 9, scope: !25)
!33 = !DILocation(line: 10, column: 16, scope: !25)
!34 = !DILocation(line: 11, column: 9, scope: !35)
!35 = distinct !DILexicalBlock(scope: !25, file: !2, line: 11, column: 9)
!36 = !DILocation(line: 11, column: 11, scope: !35, atomGroup: 1, atomRank: 2)
!37 = !DILocation(line: 11, column: 11, scope: !35, atomGroup: 1, atomRank: 1)
!38 = !DILocation(line: 11, column: 25, scope: !35)
!39 = !DILocation(line: 11, column: 27, scope: !35, atomGroup: 2, atomRank: 2)
!40 = !DILocation(line: 11, column: 17, scope: !35, atomGroup: 2, atomRank: 1)
!41 = !DILocation(line: 12, column: 9, scope: !42)
!42 = distinct !DILexicalBlock(scope: !25, file: !2, line: 12, column: 9)
!43 = !DILocation(line: 12, column: 11, scope: !42, atomGroup: 3, atomRank: 2)
!44 = !DILocation(line: 12, column: 11, scope: !42, atomGroup: 3, atomRank: 1)
!45 = !DILocation(line: 12, column: 29, scope: !42)
!46 = !DILocation(line: 12, column: 31, scope: !42)
!47 = !DILocation(line: 12, column: 25, scope: !42, atomGroup: 4, atomRank: 2)
!48 = !DILocation(line: 12, column: 17, scope: !42, atomGroup: 4, atomRank: 1)
!49 = !DILocation(line: 13, column: 17, scope: !25)
!50 = !DILocation(line: 13, column: 19, scope: !25)
!51 = !DILocation(line: 13, column: 28, scope: !25)
!52 = !DILocation(line: 13, column: 32, scope: !25)
!53 = !DILocation(line: 13, column: 34, scope: !25)
!54 = !DILocation(line: 13, column: 24, scope: !25)
!55 = !DILocation(line: 13, column: 13, scope: !25, atomGroup: 5, atomRank: 2)
!56 = !DILocation(line: 13, column: 5, scope: !25, atomGroup: 5, atomRank: 1)
!57 = !DILocation(line: 14, column: 1, scope: !25, atomGroup: 6, atomRank: 2)
!58 = !DILocation(line: 14, column: 1, scope: !25, atomGroup: 6, atomRank: 1)
!59 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !60, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !62, keyInstructions: true)
!60 = !DISubroutineType(types: !61)
!61 = !{!9, !9, !10}
!62 = !{!63, !64, !65}
!63 = !DILocalVariable(name: "argc", arg: 1, scope: !59, file: !2, line: 17, type: !9)
!64 = !DILocalVariable(name: "argv", arg: 2, scope: !59, file: !2, line: 17, type: !10)
!65 = !DILocalVariable(name: "n", scope: !59, file: !2, line: 18, type: !9)
!66 = !DILocation(line: 17, column: 10, scope: !59)
!67 = !{!68, !68, i64 0}
!68 = !{!"p2 omnipotent char", !69, i64 0}
!69 = !{!"any p2 pointer", !70, i64 0}
!70 = !{!"any pointer", !23, i64 0}
!71 = !DILocation(line: 17, column: 22, scope: !59)
!72 = !DILocation(line: 18, column: 5, scope: !59)
!73 = !DILocation(line: 18, column: 9, scope: !59)
!74 = !DILocation(line: 18, column: 15, scope: !59)
!75 = !DILocation(line: 18, column: 20, scope: !59, atomGroup: 2, atomRank: 2)
!76 = !DILocation(line: 18, column: 14, scope: !59, atomGroup: 2, atomRank: 1)
!77 = !DILocation(line: 18, column: 33, scope: !59)
!78 = !{!79, !79, i64 0}
!79 = !{!"p1 omnipotent char", !70, i64 0}
!80 = !DILocation(line: 18, column: 28, scope: !59)
!81 = !DILocation(line: 18, column: 14, scope: !59)
!82 = !DILocation(line: 18, column: 14, scope: !59, atomGroup: 1, atomRank: 2)
!83 = !DILocation(line: 18, column: 9, scope: !59, atomGroup: 1, atomRank: 1)
!84 = !DILocation(line: 20, column: 31, scope: !59)
!85 = !DILocation(line: 20, column: 41, scope: !59)
!86 = !DILocation(line: 20, column: 34, scope: !59)
!87 = !DILocation(line: 20, column: 5, scope: !59)
!88 = !DILocation(line: 22, column: 1, scope: !59)
!89 = !DILocation(line: 21, column: 5, scope: !59, atomGroup: 4, atomRank: 1)
!90 = distinct !DISubprogram(name: "atoi", scope: !91, file: !91, line: 485, type: !92, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !96, keyInstructions: true)
!91 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!92 = !DISubroutineType(types: !93)
!93 = !{!9, !94}
!94 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !95, size: 64)
!95 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!96 = !{!97}
!97 = !DILocalVariable(name: "__nptr", arg: 1, scope: !90, file: !91, line: 485, type: !94)
!98 = !DILocation(line: 485, column: 26, scope: !90)
!99 = !DILocation(line: 487, column: 24, scope: !90)
!100 = !DILocation(line: 487, column: 16, scope: !90, atomGroup: 1, atomRank: 3)
!101 = !DILocation(line: 487, column: 10, scope: !90, atomGroup: 1, atomRank: 2)
!102 = !DILocation(line: 487, column: 3, scope: !90, atomGroup: 1, atomRank: 1)
!103 = !DISubprogram(name: "printf", scope: !104, file: !104, line: 370, type: !105, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!104 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!105 = !DISubroutineType(types: !106)
!106 = !{!9, !107, null}
!107 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !94)
!108 = !DISubprogram(name: "strtol", scope: !91, file: !91, line: 181, type: !109, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!109 = !DISubroutineType(types: !110)
!110 = !{!111, !107, !112, !9}
!111 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!112 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !10)
