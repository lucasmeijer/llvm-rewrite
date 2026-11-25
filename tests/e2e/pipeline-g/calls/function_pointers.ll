; @source: tests/e2e/src/calls/function_pointers.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/function_pointers.c'
source_filename = "tests/e2e/src/calls/function_pointers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@table = internal global [3 x ptr] [ptr @add, ptr @sub, ptr @mul], align 16, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !37
    #dbg_declare(ptr %2, !34, !DIExpression(), !38)
  store i32 1, ptr %2, align 4, !dbg !39, !tbaa !40
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !41
    #dbg_declare(ptr %3, !35, !DIExpression(), !42)
  store i32 0, ptr %3, align 4, !dbg !43, !tbaa !40
  br label %4, !dbg !41

4:                                                ; preds = %18, %0
  %5 = load i32, ptr %3, align 4, !dbg !44, !tbaa !40
  %6 = icmp slt i32 %5, 12, !dbg !46
  br i1 %6, label %8, label %7, !dbg !47

7:                                                ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !48
  br label %21

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !dbg !49, !tbaa !40
  %10 = srem i32 %9, 3, !dbg !50
  %11 = sext i32 %10 to i64, !dbg !51
  %12 = getelementptr inbounds [3 x ptr], ptr @table, i64 0, i64 %11, !dbg !51
  %13 = load ptr, ptr %12, align 8, !dbg !51, !tbaa !52
  %14 = load i32, ptr %2, align 4, !dbg !54, !tbaa !40
  %15 = load i32, ptr %3, align 4, !dbg !55, !tbaa !40
  %16 = add nsw i32 %15, 2, !dbg !56
  %17 = call i32 @apply(ptr noundef %13, i32 noundef %14, i32 noundef %16), !dbg !57
  store i32 %17, ptr %2, align 4, !dbg !58, !tbaa !40
  br label %18, !dbg !59

18:                                               ; preds = %8
  %19 = load i32, ptr %3, align 4, !dbg !60, !tbaa !40
  %20 = add nsw i32 %19, 1, !dbg !61
  store i32 %20, ptr %3, align 4, !dbg !62, !tbaa !40
  br label %4, !dbg !48, !llvm.loop !63

21:                                               ; preds = %7
  %22 = load i32, ptr %2, align 4, !dbg !67, !tbaa !40
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %22), !dbg !68
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !69
  ret i32 0, !dbg !70
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @apply(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !71 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !52
    #dbg_declare(ptr %4, !75, !DIExpression(), !78)
  store i32 %1, ptr %5, align 4, !tbaa !40
    #dbg_declare(ptr %5, !76, !DIExpression(), !79)
  store i32 %2, ptr %6, align 4, !tbaa !40
    #dbg_declare(ptr %6, !77, !DIExpression(), !80)
  %7 = load ptr, ptr %4, align 8, !dbg !81, !tbaa !52
  %8 = load i32, ptr %5, align 4, !dbg !82, !tbaa !40
  %9 = load i32, ptr %6, align 4, !dbg !83, !tbaa !40
  %10 = call i32 %7(i32 noundef %8, i32 noundef %9), !dbg !84
  ret i32 %10, !dbg !85
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !86 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @add(i32 noundef %0, i32 noundef %1) #0 !dbg !93 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !40
    #dbg_declare(ptr %3, !95, !DIExpression(), !97)
  store i32 %1, ptr %4, align 4, !tbaa !40
    #dbg_declare(ptr %4, !96, !DIExpression(), !98)
  %5 = load i32, ptr %3, align 4, !dbg !99, !tbaa !40
  %6 = load i32, ptr %4, align 4, !dbg !100, !tbaa !40
  %7 = add nsw i32 %5, %6, !dbg !101
  ret i32 %7, !dbg !102
}

; Function Attrs: nounwind uwtable
define internal i32 @sub(i32 noundef %0, i32 noundef %1) #0 !dbg !103 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !40
    #dbg_declare(ptr %3, !105, !DIExpression(), !107)
  store i32 %1, ptr %4, align 4, !tbaa !40
    #dbg_declare(ptr %4, !106, !DIExpression(), !108)
  %5 = load i32, ptr %3, align 4, !dbg !109, !tbaa !40
  %6 = load i32, ptr %4, align 4, !dbg !110, !tbaa !40
  %7 = sub nsw i32 %5, %6, !dbg !111
  ret i32 %7, !dbg !112
}

; Function Attrs: nounwind uwtable
define internal i32 @mul(i32 noundef %0, i32 noundef %1) #0 !dbg !113 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !40
    #dbg_declare(ptr %3, !115, !DIExpression(), !117)
  store i32 %1, ptr %4, align 4, !tbaa !40
    #dbg_declare(ptr %4, !116, !DIExpression(), !118)
  %5 = load i32, ptr %3, align 4, !dbg !119, !tbaa !40
  %6 = load i32, ptr %4, align 4, !dbg !120, !tbaa !40
  %7 = mul nsw i32 %5, %6, !dbg !121
  ret i32 %7, !dbg !122
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "table", scope: !2, file: !3, line: 6, type: !11, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/calls/function_pointers.c", directory: ".", checksumkind: CSK_MD5, checksum: "7a44980535d76900197b1b59bf88ce80")
!4 = !{!5, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 11, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 32, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 4)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 192, elements: !17)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "op", file: !3, line: 5, baseType: !13)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16, !16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18}
!18 = !DISubrange(count: 3)
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 8, type: !31, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !33, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!16}
!33 = !{!34, !35}
!34 = !DILocalVariable(name: "acc", scope: !30, file: !3, line: 9, type: !16)
!35 = !DILocalVariable(name: "i", scope: !36, file: !3, line: 10, type: !16)
!36 = distinct !DILexicalBlock(scope: !30, file: !3, line: 10, column: 3)
!37 = !DILocation(line: 9, column: 3, scope: !30)
!38 = !DILocation(line: 9, column: 7, scope: !30)
!39 = !DILocation(line: 9, column: 7, scope: !30, atomGroup: 1, atomRank: 1)
!40 = !{!27, !27, i64 0}
!41 = !DILocation(line: 10, column: 8, scope: !36)
!42 = !DILocation(line: 10, column: 12, scope: !36)
!43 = !DILocation(line: 10, column: 12, scope: !36, atomGroup: 2, atomRank: 1)
!44 = !DILocation(line: 10, column: 19, scope: !45)
!45 = distinct !DILexicalBlock(scope: !36, file: !3, line: 10, column: 3)
!46 = !DILocation(line: 10, column: 21, scope: !45, atomGroup: 3, atomRank: 1)
!47 = !DILocation(line: 10, column: 3, scope: !36, atomGroup: 4, atomRank: 1)
!48 = !DILocation(line: 10, column: 3, scope: !45)
!49 = !DILocation(line: 10, column: 50, scope: !45)
!50 = !DILocation(line: 10, column: 52, scope: !45)
!51 = !DILocation(line: 10, column: 44, scope: !45)
!52 = !{!53, !53, i64 0}
!53 = !{!"any pointer", !28, i64 0}
!54 = !DILocation(line: 10, column: 58, scope: !45)
!55 = !DILocation(line: 10, column: 63, scope: !45)
!56 = !DILocation(line: 10, column: 65, scope: !45)
!57 = !DILocation(line: 10, column: 38, scope: !45, atomGroup: 5, atomRank: 2)
!58 = !DILocation(line: 10, column: 36, scope: !45, atomGroup: 5, atomRank: 1)
!59 = !DILocation(line: 10, column: 32, scope: !45, atomGroup: 7, atomRank: 1)
!60 = !DILocation(line: 10, column: 28, scope: !45)
!61 = !DILocation(line: 10, column: 28, scope: !45, atomGroup: 6, atomRank: 2)
!62 = !DILocation(line: 10, column: 28, scope: !45, atomGroup: 6, atomRank: 1)
!63 = distinct !{!63, !64, !65, !66}
!64 = !DILocation(line: 10, column: 3, scope: !36)
!65 = !DILocation(line: 10, column: 68, scope: !36)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 11, column: 18, scope: !30)
!68 = !DILocation(line: 11, column: 3, scope: !30)
!69 = !DILocation(line: 13, column: 1, scope: !30)
!70 = !DILocation(line: 12, column: 3, scope: !30, atomGroup: 9, atomRank: 1)
!71 = distinct !DISubprogram(name: "apply", scope: !3, file: !3, line: 7, type: !72, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !74, keyInstructions: true)
!72 = !DISubroutineType(types: !73)
!73 = !{!16, !12, !16, !16}
!74 = !{!75, !76, !77}
!75 = !DILocalVariable(name: "f", arg: 1, scope: !71, file: !3, line: 7, type: !12)
!76 = !DILocalVariable(name: "a", arg: 2, scope: !71, file: !3, line: 7, type: !16)
!77 = !DILocalVariable(name: "b", arg: 3, scope: !71, file: !3, line: 7, type: !16)
!78 = !DILocation(line: 7, column: 21, scope: !71)
!79 = !DILocation(line: 7, column: 28, scope: !71)
!80 = !DILocation(line: 7, column: 35, scope: !71)
!81 = !DILocation(line: 7, column: 47, scope: !71)
!82 = !DILocation(line: 7, column: 49, scope: !71)
!83 = !DILocation(line: 7, column: 52, scope: !71)
!84 = !DILocation(line: 7, column: 47, scope: !71, atomGroup: 1, atomRank: 2)
!85 = !DILocation(line: 7, column: 40, scope: !71, atomGroup: 1, atomRank: 1)
!86 = !DISubprogram(name: "printf", scope: !87, file: !87, line: 370, type: !88, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!87 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!88 = !DISubroutineType(types: !89)
!89 = !{!16, !90, null}
!90 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !91)
!91 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !92, size: 64)
!92 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!93 = distinct !DISubprogram(name: "add", scope: !3, file: !3, line: 2, type: !14, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !94, keyInstructions: true)
!94 = !{!95, !96}
!95 = !DILocalVariable(name: "a", arg: 1, scope: !93, file: !3, line: 2, type: !16)
!96 = !DILocalVariable(name: "b", arg: 2, scope: !93, file: !3, line: 2, type: !16)
!97 = !DILocation(line: 2, column: 20, scope: !93)
!98 = !DILocation(line: 2, column: 27, scope: !93)
!99 = !DILocation(line: 2, column: 39, scope: !93)
!100 = !DILocation(line: 2, column: 43, scope: !93)
!101 = !DILocation(line: 2, column: 41, scope: !93, atomGroup: 1, atomRank: 2)
!102 = !DILocation(line: 2, column: 32, scope: !93, atomGroup: 1, atomRank: 1)
!103 = distinct !DISubprogram(name: "sub", scope: !3, file: !3, line: 3, type: !14, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !104, keyInstructions: true)
!104 = !{!105, !106}
!105 = !DILocalVariable(name: "a", arg: 1, scope: !103, file: !3, line: 3, type: !16)
!106 = !DILocalVariable(name: "b", arg: 2, scope: !103, file: !3, line: 3, type: !16)
!107 = !DILocation(line: 3, column: 20, scope: !103)
!108 = !DILocation(line: 3, column: 27, scope: !103)
!109 = !DILocation(line: 3, column: 39, scope: !103)
!110 = !DILocation(line: 3, column: 43, scope: !103)
!111 = !DILocation(line: 3, column: 41, scope: !103, atomGroup: 1, atomRank: 2)
!112 = !DILocation(line: 3, column: 32, scope: !103, atomGroup: 1, atomRank: 1)
!113 = distinct !DISubprogram(name: "mul", scope: !3, file: !3, line: 4, type: !14, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !114, keyInstructions: true)
!114 = !{!115, !116}
!115 = !DILocalVariable(name: "a", arg: 1, scope: !113, file: !3, line: 4, type: !16)
!116 = !DILocalVariable(name: "b", arg: 2, scope: !113, file: !3, line: 4, type: !16)
!117 = !DILocation(line: 4, column: 20, scope: !113)
!118 = !DILocation(line: 4, column: 27, scope: !113)
!119 = !DILocation(line: 4, column: 39, scope: !113)
!120 = !DILocation(line: 4, column: 43, scope: !113)
!121 = !DILocation(line: 4, column: 41, scope: !113, atomGroup: 1, atomRank: 2)
!122 = !DILocation(line: 4, column: 32, scope: !113, atomGroup: 1, atomRank: 1)
