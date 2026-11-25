; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"Sum1 = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"Sum2 = %d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !27 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !36
    #dbg_declare(ptr %4, !31, !DIExpression(), !37)
  store ptr %1, ptr %5, align 8, !tbaa !38
    #dbg_declare(ptr %5, !32, !DIExpression(), !42)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !43
    #dbg_declare(ptr %6, !33, !DIExpression(), !44)
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !45
    #dbg_declare(ptr %7, !34, !DIExpression(), !46)
  %8 = load i32, ptr %4, align 4, !dbg !47, !tbaa !36
  %9 = icmp slt i32 %8, 2, !dbg !48
  br i1 %9, label %10, label %11, !dbg !49

10:                                               ; preds = %2
  br label %16, !dbg !50

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !51, !tbaa !38
  %13 = getelementptr inbounds ptr, ptr %12, i64 1, !dbg !51
  %14 = load ptr, ptr %13, align 8, !dbg !51, !tbaa !52
  %15 = call i32 @atoi(ptr noundef %14) #7, !dbg !54
  br label %16, !dbg !50

16:                                               ; preds = %11, %10
  %17 = phi i32 [ 100, %10 ], [ %15, %11 ], !dbg !55
  store i32 %17, ptr %6, align 4, !dbg !56, !tbaa !36
  %18 = load i32, ptr %6, align 4, !dbg !57, !tbaa !36
  %19 = sext i32 %18 to i64, !dbg !57
  %20 = mul i64 4, %19, !dbg !58
  %21 = call noalias ptr @malloc(i64 noundef %20) #8, !dbg !59
  store ptr %21, ptr %7, align 8, !dbg !60, !tbaa !61
  %22 = load ptr, ptr %7, align 8, !dbg !63, !tbaa !61
  %23 = load i32, ptr %6, align 4, !dbg !64, !tbaa !36
  call void @FillArray(ptr noundef %22, i32 noundef %23), !dbg !65
  %24 = load ptr, ptr %7, align 8, !dbg !66, !tbaa !61
  %25 = call i32 @SumArray(ptr noundef %24, i32 noundef 100), !dbg !67
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25), !dbg !68
  %27 = load ptr, ptr %7, align 8, !dbg !69, !tbaa !61
  %28 = call i32 @SumArray2(ptr noundef %27, i32 noundef 100), !dbg !70
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %28), !dbg !71
  %30 = load ptr, ptr %7, align 8, !dbg !72, !tbaa !61
  call void @free(ptr noundef %30) #6, !dbg !73
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !74
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !74
  ret i32 0, !dbg !75
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !76 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !52
    #dbg_declare(ptr %2, !83, !DIExpression(), !84)
  %3 = load ptr, ptr %2, align 8, !dbg !85, !tbaa !52
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #6, !dbg !86
  %5 = trunc i64 %4 to i32, !dbg !87
  ret i32 %5, !dbg !88
}

; Function Attrs: nounwind allocsize(0)
declare !dbg !89 noalias ptr @malloc(i64 noundef) #3

; Function Attrs: nounwind uwtable
define internal void @FillArray(ptr noundef %0, i32 noundef %1) #0 !dbg !95 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !61
    #dbg_declare(ptr %3, !100, !DIExpression(), !103)
  store i32 %1, ptr %4, align 4, !tbaa !36
    #dbg_declare(ptr %4, !101, !DIExpression(), !104)
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !105
    #dbg_declare(ptr %5, !102, !DIExpression(), !106)
  store i32 0, ptr %5, align 4, !dbg !107, !tbaa !36
  br label %6, !dbg !109

6:                                                ; preds = %16, %2
  %7 = load i32, ptr %5, align 4, !dbg !110, !tbaa !36
  %8 = load i32, ptr %4, align 4, !dbg !112, !tbaa !36
  %9 = icmp ult i32 %7, %8, !dbg !113
  br i1 %9, label %10, label %19, !dbg !114

10:                                               ; preds = %6
  %11 = load i32, ptr %5, align 4, !dbg !115, !tbaa !36
  %12 = load ptr, ptr %3, align 8, !dbg !116, !tbaa !61
  %13 = load i32, ptr %5, align 4, !dbg !117, !tbaa !36
  %14 = zext i32 %13 to i64, !dbg !116
  %15 = getelementptr inbounds nuw i32, ptr %12, i64 %14, !dbg !116
  store i32 %11, ptr %15, align 4, !dbg !118, !tbaa !36
  br label %16, !dbg !119

16:                                               ; preds = %10
  %17 = load i32, ptr %5, align 4, !dbg !120, !tbaa !36
  %18 = add i32 %17, 1, !dbg !121
  store i32 %18, ptr %5, align 4, !dbg !122, !tbaa !36
  br label %6, !dbg !123, !llvm.loop !124

19:                                               ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !128
  ret void, !dbg !129
}

declare !dbg !130 i32 @printf(ptr noundef, ...) #4

; Function Attrs: nounwind uwtable
define internal i32 @SumArray(ptr noundef %0, i32 noundef %1) #0 !dbg !135 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !61
    #dbg_declare(ptr %3, !139, !DIExpression(), !143)
  store i32 %1, ptr %4, align 4, !tbaa !36
    #dbg_declare(ptr %4, !140, !DIExpression(), !144)
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !145
    #dbg_declare(ptr %5, !141, !DIExpression(), !146)
  store i32 0, ptr %5, align 4, !dbg !147, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !148
    #dbg_declare(ptr %6, !142, !DIExpression(), !149)
  store i32 0, ptr %6, align 4, !dbg !150, !tbaa !36
  br label %7, !dbg !152

7:                                                ; preds = %19, %2
  %8 = load i32, ptr %6, align 4, !dbg !153, !tbaa !36
  %9 = load i32, ptr %4, align 4, !dbg !155, !tbaa !36
  %10 = icmp ult i32 %8, %9, !dbg !156
  br i1 %10, label %11, label %22, !dbg !157

11:                                               ; preds = %7
  %12 = load ptr, ptr %3, align 8, !dbg !158, !tbaa !61
  %13 = load i32, ptr %6, align 4, !dbg !159, !tbaa !36
  %14 = zext i32 %13 to i64, !dbg !158
  %15 = getelementptr inbounds nuw i32, ptr %12, i64 %14, !dbg !158
  %16 = load i32, ptr %15, align 4, !dbg !158, !tbaa !36
  %17 = load i32, ptr %5, align 4, !dbg !160, !tbaa !36
  %18 = add nsw i32 %17, %16, !dbg !161
  store i32 %18, ptr %5, align 4, !dbg !162, !tbaa !36
  br label %19, !dbg !163

19:                                               ; preds = %11
  %20 = load i32, ptr %6, align 4, !dbg !164, !tbaa !36
  %21 = add i32 %20, 1, !dbg !165
  store i32 %21, ptr %6, align 4, !dbg !166, !tbaa !36
  br label %7, !dbg !167, !llvm.loop !168

22:                                               ; preds = %7
  %23 = load i32, ptr %5, align 4, !dbg !171, !tbaa !36
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !172
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !172
  ret i32 %23, !dbg !173
}

; Function Attrs: nounwind uwtable
define internal i32 @SumArray2(ptr noundef %0, i32 noundef %1) #0 !dbg !174 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !61
    #dbg_declare(ptr %3, !176, !DIExpression(), !180)
  store i32 %1, ptr %4, align 4, !tbaa !36
    #dbg_declare(ptr %4, !177, !DIExpression(), !181)
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !182
    #dbg_declare(ptr %5, !178, !DIExpression(), !183)
  store i32 0, ptr %5, align 4, !dbg !184, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !185
    #dbg_declare(ptr %6, !179, !DIExpression(), !186)
  store i32 0, ptr %6, align 4, !dbg !187, !tbaa !36
  br label %7, !dbg !189

7:                                                ; preds = %17, %2
  %8 = load i32, ptr %6, align 4, !dbg !190, !tbaa !36
  %9 = load i32, ptr %4, align 4, !dbg !192, !tbaa !36
  %10 = icmp ult i32 %8, %9, !dbg !193
  br i1 %10, label %11, label %20, !dbg !194

11:                                               ; preds = %7
  %12 = load ptr, ptr %3, align 8, !dbg !195, !tbaa !61
  %13 = getelementptr inbounds nuw i32, ptr %12, i32 1, !dbg !196
  store ptr %13, ptr %3, align 8, !dbg !197, !tbaa !61
  %14 = load i32, ptr %12, align 4, !dbg !198, !tbaa !36
  %15 = load i32, ptr %5, align 4, !dbg !199, !tbaa !36
  %16 = add nsw i32 %15, %14, !dbg !200
  store i32 %16, ptr %5, align 4, !dbg !201, !tbaa !36
  br label %17, !dbg !202

17:                                               ; preds = %11
  %18 = load i32, ptr %6, align 4, !dbg !203, !tbaa !36
  %19 = add i32 %18, 1, !dbg !204
  store i32 %19, ptr %6, align 4, !dbg !205, !tbaa !36
  br label %7, !dbg !206, !llvm.loop !207

20:                                               ; preds = %7
  %21 = load i32, ptr %5, align 4, !dbg !210, !tbaa !36
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !211
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !211
  ret i32 %21, !dbg !212
}

; Function Attrs: nounwind
declare !dbg !213 void @free(ptr noundef) #5

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !216 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(read) }
attributes #8 = { nounwind allocsize(0) }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 40, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/sumarraymalloc.c", directory: ".", checksumkind: CSK_MD5, checksum: "1de952081d771fcdc9b32899aff20057")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 41, type: !3, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !15, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11, !12, !14}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !13, size: 64)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 31, type: !28, scopeLine: 32, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !30, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!11, !11, !12}
!30 = !{!31, !32, !33, !34}
!31 = !DILocalVariable(name: "argc", arg: 1, scope: !27, file: !2, line: 31, type: !11)
!32 = !DILocalVariable(name: "argv", arg: 2, scope: !27, file: !2, line: 31, type: !12)
!33 = !DILocalVariable(name: "size", scope: !27, file: !2, line: 33, type: !11)
!34 = !DILocalVariable(name: "MyArray", scope: !27, file: !2, line: 34, type: !35)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!36 = !{!24, !24, i64 0}
!37 = !DILocation(line: 31, column: 10, scope: !27)
!38 = !{!39, !39, i64 0}
!39 = !{!"p2 omnipotent char", !40, i64 0}
!40 = !{!"any p2 pointer", !41, i64 0}
!41 = !{!"any pointer", !25, i64 0}
!42 = !DILocation(line: 31, column: 23, scope: !27)
!43 = !DILocation(line: 33, column: 3, scope: !27)
!44 = !DILocation(line: 33, column: 7, scope: !27)
!45 = !DILocation(line: 34, column: 3, scope: !27)
!46 = !DILocation(line: 34, column: 8, scope: !27)
!47 = !DILocation(line: 36, column: 11, scope: !27)
!48 = !DILocation(line: 36, column: 16, scope: !27, atomGroup: 2, atomRank: 2)
!49 = !DILocation(line: 36, column: 10, scope: !27, atomGroup: 2, atomRank: 1)
!50 = !DILocation(line: 36, column: 10, scope: !27)
!51 = !DILocation(line: 36, column: 34, scope: !27)
!52 = !{!53, !53, i64 0}
!53 = !{!"p1 omnipotent char", !41, i64 0}
!54 = !DILocation(line: 36, column: 29, scope: !27)
!55 = !DILocation(line: 36, column: 10, scope: !27, atomGroup: 1, atomRank: 2)
!56 = !DILocation(line: 36, column: 8, scope: !27, atomGroup: 1, atomRank: 1)
!57 = !DILocation(line: 37, column: 33, scope: !27)
!58 = !DILocation(line: 37, column: 31, scope: !27)
!59 = !DILocation(line: 37, column: 13, scope: !27, atomGroup: 3, atomRank: 2)
!60 = !DILocation(line: 37, column: 11, scope: !27, atomGroup: 3, atomRank: 1)
!61 = !{!62, !62, i64 0}
!62 = !{!"p1 int", !41, i64 0}
!63 = !DILocation(line: 39, column: 13, scope: !27)
!64 = !DILocation(line: 39, column: 22, scope: !27)
!65 = !DILocation(line: 39, column: 3, scope: !27)
!66 = !DILocation(line: 40, column: 34, scope: !27)
!67 = !DILocation(line: 40, column: 25, scope: !27)
!68 = !DILocation(line: 40, column: 3, scope: !27)
!69 = !DILocation(line: 41, column: 35, scope: !27)
!70 = !DILocation(line: 41, column: 25, scope: !27)
!71 = !DILocation(line: 41, column: 3, scope: !27)
!72 = !DILocation(line: 42, column: 8, scope: !27)
!73 = !DILocation(line: 42, column: 3, scope: !27)
!74 = !DILocation(line: 44, column: 1, scope: !27)
!75 = !DILocation(line: 43, column: 3, scope: !27, atomGroup: 5, atomRank: 1)
!76 = distinct !DISubprogram(name: "atoi", scope: !77, file: !77, line: 485, type: !78, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !82, keyInstructions: true)
!77 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!78 = !DISubroutineType(types: !79)
!79 = !{!11, !80}
!80 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !81, size: 64)
!81 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!82 = !{!83}
!83 = !DILocalVariable(name: "__nptr", arg: 1, scope: !76, file: !77, line: 485, type: !80)
!84 = !DILocation(line: 485, column: 26, scope: !76)
!85 = !DILocation(line: 487, column: 24, scope: !76)
!86 = !DILocation(line: 487, column: 16, scope: !76, atomGroup: 1, atomRank: 3)
!87 = !DILocation(line: 487, column: 10, scope: !76, atomGroup: 1, atomRank: 2)
!88 = !DILocation(line: 487, column: 3, scope: !76, atomGroup: 1, atomRank: 1)
!89 = !DISubprogram(name: "malloc", scope: !77, file: !77, line: 676, type: !90, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!90 = !DISubroutineType(types: !91)
!91 = !{!14, !92}
!92 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !93, line: 18, baseType: !94)
!93 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!94 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!95 = distinct !DISubprogram(name: "FillArray", scope: !2, file: !2, line: 24, type: !96, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !99, keyInstructions: true)
!96 = !DISubroutineType(types: !97)
!97 = !{null, !35, !98}
!98 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!99 = !{!100, !101, !102}
!100 = !DILocalVariable(name: "Array", arg: 1, scope: !95, file: !2, line: 24, type: !35)
!101 = !DILocalVariable(name: "Num", arg: 2, scope: !95, file: !2, line: 24, type: !98)
!102 = !DILocalVariable(name: "i", scope: !95, file: !2, line: 25, type: !98)
!103 = !DILocation(line: 24, column: 28, scope: !95)
!104 = !DILocation(line: 24, column: 44, scope: !95)
!105 = !DILocation(line: 25, column: 3, scope: !95)
!106 = !DILocation(line: 25, column: 12, scope: !95)
!107 = !DILocation(line: 26, column: 10, scope: !108, atomGroup: 1, atomRank: 1)
!108 = distinct !DILexicalBlock(scope: !95, file: !2, line: 26, column: 3)
!109 = !DILocation(line: 26, column: 8, scope: !108)
!110 = !DILocation(line: 26, column: 15, scope: !111)
!111 = distinct !DILexicalBlock(scope: !108, file: !2, line: 26, column: 3)
!112 = !DILocation(line: 26, column: 19, scope: !111)
!113 = !DILocation(line: 26, column: 17, scope: !111, atomGroup: 2, atomRank: 1)
!114 = !DILocation(line: 26, column: 3, scope: !108, atomGroup: 3, atomRank: 1)
!115 = !DILocation(line: 27, column: 16, scope: !111, atomGroup: 4, atomRank: 2)
!116 = !DILocation(line: 27, column: 5, scope: !111)
!117 = !DILocation(line: 27, column: 11, scope: !111)
!118 = !DILocation(line: 27, column: 14, scope: !111, atomGroup: 4, atomRank: 1)
!119 = !DILocation(line: 27, column: 5, scope: !111, atomGroup: 6, atomRank: 1)
!120 = !DILocation(line: 26, column: 24, scope: !111)
!121 = !DILocation(line: 26, column: 24, scope: !111, atomGroup: 5, atomRank: 2)
!122 = !DILocation(line: 26, column: 24, scope: !111, atomGroup: 5, atomRank: 1)
!123 = !DILocation(line: 26, column: 3, scope: !111)
!124 = distinct !{!124, !125, !126, !127}
!125 = !DILocation(line: 26, column: 3, scope: !108)
!126 = !DILocation(line: 27, column: 16, scope: !108)
!127 = !{!"llvm.loop.mustprogress"}
!128 = !DILocation(line: 28, column: 1, scope: !95)
!129 = !DILocation(line: 28, column: 1, scope: !95, atomGroup: 7, atomRank: 1)
!130 = !DISubprogram(name: "printf", scope: !131, file: !131, line: 370, type: !132, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!131 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!132 = !DISubroutineType(types: !133)
!133 = !{!11, !134, null}
!134 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !80)
!135 = distinct !DISubprogram(name: "SumArray", scope: !2, file: !2, line: 6, type: !136, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !138, keyInstructions: true)
!136 = !DISubroutineType(types: !137)
!137 = !{!11, !35, !98}
!138 = !{!139, !140, !141, !142}
!139 = !DILocalVariable(name: "Array", arg: 1, scope: !135, file: !2, line: 6, type: !35)
!140 = !DILocalVariable(name: "Num", arg: 2, scope: !135, file: !2, line: 6, type: !98)
!141 = !DILocalVariable(name: "Result", scope: !135, file: !2, line: 7, type: !11)
!142 = !DILocalVariable(name: "i", scope: !135, file: !2, line: 8, type: !98)
!143 = !DILocation(line: 6, column: 26, scope: !135)
!144 = !DILocation(line: 6, column: 42, scope: !135)
!145 = !DILocation(line: 7, column: 3, scope: !135)
!146 = !DILocation(line: 7, column: 7, scope: !135)
!147 = !DILocation(line: 7, column: 7, scope: !135, atomGroup: 1, atomRank: 1)
!148 = !DILocation(line: 8, column: 3, scope: !135)
!149 = !DILocation(line: 8, column: 12, scope: !135)
!150 = !DILocation(line: 9, column: 10, scope: !151, atomGroup: 2, atomRank: 1)
!151 = distinct !DILexicalBlock(scope: !135, file: !2, line: 9, column: 3)
!152 = !DILocation(line: 9, column: 8, scope: !151)
!153 = !DILocation(line: 9, column: 15, scope: !154)
!154 = distinct !DILexicalBlock(scope: !151, file: !2, line: 9, column: 3)
!155 = !DILocation(line: 9, column: 19, scope: !154)
!156 = !DILocation(line: 9, column: 17, scope: !154, atomGroup: 3, atomRank: 1)
!157 = !DILocation(line: 9, column: 3, scope: !151, atomGroup: 4, atomRank: 1)
!158 = !DILocation(line: 10, column: 15, scope: !154)
!159 = !DILocation(line: 10, column: 21, scope: !154)
!160 = !DILocation(line: 10, column: 12, scope: !154)
!161 = !DILocation(line: 10, column: 12, scope: !154, atomGroup: 5, atomRank: 2)
!162 = !DILocation(line: 10, column: 12, scope: !154, atomGroup: 5, atomRank: 1)
!163 = !DILocation(line: 10, column: 5, scope: !154, atomGroup: 7, atomRank: 1)
!164 = !DILocation(line: 9, column: 24, scope: !154)
!165 = !DILocation(line: 9, column: 24, scope: !154, atomGroup: 6, atomRank: 2)
!166 = !DILocation(line: 9, column: 24, scope: !154, atomGroup: 6, atomRank: 1)
!167 = !DILocation(line: 9, column: 3, scope: !154)
!168 = distinct !{!168, !169, !170, !127}
!169 = !DILocation(line: 9, column: 3, scope: !151)
!170 = !DILocation(line: 10, column: 22, scope: !151)
!171 = !DILocation(line: 12, column: 10, scope: !135, atomGroup: 9, atomRank: 2)
!172 = !DILocation(line: 13, column: 1, scope: !135)
!173 = !DILocation(line: 12, column: 3, scope: !135, atomGroup: 9, atomRank: 1)
!174 = distinct !DISubprogram(name: "SumArray2", scope: !2, file: !2, line: 15, type: !136, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !175, keyInstructions: true)
!175 = !{!176, !177, !178, !179}
!176 = !DILocalVariable(name: "Array", arg: 1, scope: !174, file: !2, line: 15, type: !35)
!177 = !DILocalVariable(name: "Num", arg: 2, scope: !174, file: !2, line: 15, type: !98)
!178 = !DILocalVariable(name: "Result", scope: !174, file: !2, line: 16, type: !11)
!179 = !DILocalVariable(name: "i", scope: !174, file: !2, line: 17, type: !98)
!180 = !DILocation(line: 15, column: 27, scope: !174)
!181 = !DILocation(line: 15, column: 43, scope: !174)
!182 = !DILocation(line: 16, column: 3, scope: !174)
!183 = !DILocation(line: 16, column: 7, scope: !174)
!184 = !DILocation(line: 16, column: 7, scope: !174, atomGroup: 1, atomRank: 1)
!185 = !DILocation(line: 17, column: 3, scope: !174)
!186 = !DILocation(line: 17, column: 12, scope: !174)
!187 = !DILocation(line: 18, column: 10, scope: !188, atomGroup: 2, atomRank: 1)
!188 = distinct !DILexicalBlock(scope: !174, file: !2, line: 18, column: 3)
!189 = !DILocation(line: 18, column: 8, scope: !188)
!190 = !DILocation(line: 18, column: 15, scope: !191)
!191 = distinct !DILexicalBlock(scope: !188, file: !2, line: 18, column: 3)
!192 = !DILocation(line: 18, column: 19, scope: !191)
!193 = !DILocation(line: 18, column: 17, scope: !191, atomGroup: 3, atomRank: 1)
!194 = !DILocation(line: 18, column: 3, scope: !188, atomGroup: 4, atomRank: 1)
!195 = !DILocation(line: 19, column: 21, scope: !191)
!196 = !DILocation(line: 19, column: 21, scope: !191, atomGroup: 6, atomRank: 2)
!197 = !DILocation(line: 19, column: 21, scope: !191, atomGroup: 6, atomRank: 1)
!198 = !DILocation(line: 19, column: 15, scope: !191)
!199 = !DILocation(line: 19, column: 12, scope: !191)
!200 = !DILocation(line: 19, column: 12, scope: !191, atomGroup: 5, atomRank: 2)
!201 = !DILocation(line: 19, column: 12, scope: !191, atomGroup: 5, atomRank: 1)
!202 = !DILocation(line: 19, column: 5, scope: !191, atomGroup: 8, atomRank: 1)
!203 = !DILocation(line: 18, column: 24, scope: !191)
!204 = !DILocation(line: 18, column: 24, scope: !191, atomGroup: 7, atomRank: 2)
!205 = !DILocation(line: 18, column: 24, scope: !191, atomGroup: 7, atomRank: 1)
!206 = !DILocation(line: 18, column: 3, scope: !191)
!207 = distinct !{!207, !208, !209, !127}
!208 = !DILocation(line: 18, column: 3, scope: !188)
!209 = !DILocation(line: 19, column: 21, scope: !188)
!210 = !DILocation(line: 21, column: 10, scope: !174, atomGroup: 10, atomRank: 2)
!211 = !DILocation(line: 22, column: 1, scope: !174)
!212 = !DILocation(line: 21, column: 3, scope: !174, atomGroup: 10, atomRank: 1)
!213 = !DISubprogram(name: "free", scope: !77, file: !77, line: 691, type: !214, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!214 = !DISubroutineType(types: !215)
!215 = !{null, !14}
!216 = !DISubprogram(name: "strtol", scope: !77, file: !77, line: 181, type: !217, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!217 = !DISubroutineType(types: !218)
!218 = !{!219, !134, !220, !11}
!219 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!220 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !12)
