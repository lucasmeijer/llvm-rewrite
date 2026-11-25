; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [14 x i8] c"calloc strbuf\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [15 x i8] c"realloc strbuf\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"hello\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !17

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !40 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !52
    #dbg_declare(ptr %4, !44, !DIExpression(), !53)
  store ptr %1, ptr %5, align 8, !tbaa !54
    #dbg_declare(ptr %5, !45, !DIExpression(), !58)
  call void @llvm.lifetime.start.p0(ptr %6) #10, !dbg !59
    #dbg_declare(ptr %6, !46, !DIExpression(), !60)
  %12 = load i32, ptr %4, align 4, !dbg !61, !tbaa !52
  %13 = icmp eq i32 %12, 2, !dbg !62
  br i1 %13, label %14, label %19, !dbg !63

14:                                               ; preds = %2
  %15 = load ptr, ptr %5, align 8, !dbg !64, !tbaa !54
  %16 = getelementptr inbounds ptr, ptr %15, i64 1, !dbg !64
  %17 = load ptr, ptr %16, align 8, !dbg !64, !tbaa !65
  %18 = call i32 @atoi(ptr noundef %17) #11, !dbg !67
  br label %20, !dbg !68

19:                                               ; preds = %2
  br label %20, !dbg !68

20:                                               ; preds = %19, %14
  %21 = phi i32 [ %18, %14 ], [ 10000000, %19 ], !dbg !69
  store i32 %21, ptr %6, align 4, !dbg !70, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %7) #10, !dbg !71
    #dbg_declare(ptr %7, !47, !DIExpression(), !72)
  call void @llvm.lifetime.start.p0(ptr %8) #10, !dbg !71
    #dbg_declare(ptr %8, !48, !DIExpression(), !73)
  store i32 32, ptr %8, align 4, !dbg !74, !tbaa !52
  call void @llvm.lifetime.start.p0(ptr %9) #10, !dbg !75
    #dbg_declare(ptr %9, !49, !DIExpression(), !76)
  %22 = load i32, ptr %8, align 4, !dbg !77, !tbaa !52
  %23 = sext i32 %22 to i64, !dbg !77
  %24 = call noalias ptr @calloc(i64 noundef 1, i64 noundef %23) #12, !dbg !78
  store ptr %24, ptr %9, align 8, !dbg !79, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %10) #10, !dbg !80
    #dbg_declare(ptr %10, !50, !DIExpression(), !81)
  %25 = load ptr, ptr %9, align 8, !dbg !82, !tbaa !65
  store ptr %25, ptr %10, align 8, !dbg !83, !tbaa !65
  call void @llvm.lifetime.start.p0(ptr %11) #10, !dbg !84
    #dbg_declare(ptr %11, !51, !DIExpression(), !85)
  store i32 6, ptr %11, align 4, !dbg !86, !tbaa !52
  %26 = load ptr, ptr %9, align 8, !dbg !87, !tbaa !65
  %27 = icmp ne ptr %26, null, !dbg !89
  br i1 %27, label %29, label %28, !dbg !90

28:                                               ; preds = %20
  call void @perror(ptr noundef @.str) #13, !dbg !91
  call void @exit(i32 noundef 1) #14, !dbg !93
  unreachable, !dbg !93

29:                                               ; preds = %20
  store i32 0, ptr %7, align 4, !dbg !94, !tbaa !52
  br label %30, !dbg !96

30:                                               ; preds = %69, %29
  %31 = load i32, ptr %7, align 4, !dbg !97, !tbaa !52
  %32 = load i32, ptr %6, align 4, !dbg !99, !tbaa !52
  %33 = icmp slt i32 %31, %32, !dbg !100
  br i1 %33, label %34, label %72, !dbg !101

34:                                               ; preds = %30
  %35 = load ptr, ptr %9, align 8, !dbg !102, !tbaa !65
  %36 = load i32, ptr %8, align 4, !dbg !105, !tbaa !52
  %37 = sext i32 %36 to i64, !dbg !106
  %38 = getelementptr inbounds i8, ptr %35, i64 %37, !dbg !106
  %39 = load ptr, ptr %10, align 8, !dbg !107, !tbaa !65
  %40 = ptrtoint ptr %38 to i64, !dbg !108
  %41 = ptrtoint ptr %39 to i64, !dbg !108
  %42 = sub i64 %40, %41, !dbg !108
  %43 = load i32, ptr %11, align 4, !dbg !109, !tbaa !52
  %44 = add nsw i32 %43, 1, !dbg !110
  %45 = sext i32 %44 to i64, !dbg !111
  %46 = icmp slt i64 %42, %45, !dbg !112
  br i1 %46, label %47, label %62, !dbg !113

47:                                               ; preds = %34
  %48 = load i32, ptr %8, align 4, !dbg !114, !tbaa !52
  %49 = mul nsw i32 2, %48, !dbg !116
  store i32 %49, ptr %8, align 4, !dbg !117, !tbaa !52
  %50 = load ptr, ptr %9, align 8, !dbg !118, !tbaa !65
  %51 = load i32, ptr %8, align 4, !dbg !119, !tbaa !52
  %52 = sext i32 %51 to i64, !dbg !119
  %53 = call ptr @realloc(ptr noundef %50, i64 noundef %52) #15, !dbg !120
  store ptr %53, ptr %9, align 8, !dbg !121, !tbaa !65
  %54 = load ptr, ptr %9, align 8, !dbg !122, !tbaa !65
  %55 = icmp ne ptr %54, null, !dbg !124
  br i1 %55, label %57, label %56, !dbg !125

56:                                               ; preds = %47
  call void @perror(ptr noundef @.str.1) #13, !dbg !126
  call void @exit(i32 noundef 1) #14, !dbg !128
  unreachable, !dbg !128

57:                                               ; preds = %47
  %58 = load ptr, ptr %9, align 8, !dbg !129, !tbaa !65
  %59 = load ptr, ptr %9, align 8, !dbg !130, !tbaa !65
  %60 = call i64 @strlen(ptr noundef %59) #11, !dbg !131
  %61 = getelementptr inbounds nuw i8, ptr %58, i64 %60, !dbg !132
  store ptr %61, ptr %10, align 8, !dbg !133, !tbaa !65
  br label %62, !dbg !134

62:                                               ; preds = %57, %34
  %63 = load ptr, ptr %10, align 8, !dbg !135, !tbaa !65
  %64 = call ptr @strcat(ptr noundef %63, ptr noundef @.str.2) #10, !dbg !136
  %65 = load i32, ptr %11, align 4, !dbg !137, !tbaa !52
  %66 = load ptr, ptr %10, align 8, !dbg !138, !tbaa !65
  %67 = sext i32 %65 to i64, !dbg !138
  %68 = getelementptr inbounds i8, ptr %66, i64 %67, !dbg !139
  store ptr %68, ptr %10, align 8, !dbg !140, !tbaa !65
  br label %69, !dbg !141

69:                                               ; preds = %62
  %70 = load i32, ptr %7, align 4, !dbg !142, !tbaa !52
  %71 = add nsw i32 %70, 1, !dbg !143
  store i32 %71, ptr %7, align 4, !dbg !144, !tbaa !52
  br label %30, !dbg !145, !llvm.loop !146

72:                                               ; preds = %30
  %73 = load ptr, ptr %9, align 8, !dbg !150, !tbaa !65
  %74 = call i64 @strlen(ptr noundef %73) #11, !dbg !151
  %75 = trunc i64 %74 to i32, !dbg !152
  %76 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %75), !dbg !153
  %77 = load ptr, ptr %9, align 8, !dbg !154, !tbaa !65
  call void @free(ptr noundef %77) #10, !dbg !155
  call void @llvm.lifetime.end.p0(ptr %11) #10, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %10) #10, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %9) #10, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %8) #10, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %7) #10, !dbg !156
  call void @llvm.lifetime.end.p0(ptr %6) #10, !dbg !156
  ret i32 0, !dbg !157
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !158 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !65
    #dbg_declare(ptr %2, !165, !DIExpression(), !166)
  %3 = load ptr, ptr %2, align 8, !dbg !167, !tbaa !65
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #10, !dbg !168
  %5 = trunc i64 %4 to i32, !dbg !169
  ret i32 %5, !dbg !170
}

; Function Attrs: nounwind allocsize(0,1)
declare !dbg !171 noalias ptr @calloc(i64 noundef, i64 noundef) #3

; Function Attrs: cold
declare !dbg !177 void @perror(ptr noundef) #4

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #5

; Function Attrs: nounwind allocsize(1)
declare !dbg !181 ptr @realloc(ptr noundef, i64 noundef) #6

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !184 i64 @strlen(ptr noundef) #7

; Function Attrs: nounwind
declare !dbg !188 ptr @strcat(ptr noundef, ptr noundef) #8

declare !dbg !193 i32 @printf(ptr noundef, ...) #9

; Function Attrs: nounwind
declare !dbg !196 void @free(ptr noundef) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !199 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #8

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0,1) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { cold "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind allocsize(1) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { nounwind }
attributes #11 = { nounwind willreturn memory(read) }
attributes #12 = { nounwind allocsize(0,1) }
attributes #13 = { cold }
attributes #14 = { noreturn nounwind }
attributes #15 = { nounwind allocsize(1) }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!29, !30, !31, !32, !33}
!llvm.ident = !{!34}
!llvm.errno.tbaa = !{!35}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/strcat.c", directory: ".", checksumkind: CSK_MD5, checksum: "0589f3960eb00cd1ac7866f577da1c82")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 15)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 32, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 4)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !23, globals: !28, splitDebugInlining: false, nameTableKind: None)
!23 = !{!24, !25, !27}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!28 = !{!0, !7, !12, !17}
!29 = !{i32 7, !"Dwarf Version", i32 5}
!30 = !{i32 2, !"Debug Info Version", i32 3}
!31 = !{i32 8, !"PIC Level", i32 2}
!32 = !{i32 7, !"PIE Level", i32 2}
!33 = !{i32 7, !"uwtable", i32 2}
!34 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!35 = !{!36, !37, i64 0}
!36 = !{!"__libc_errno", !37, i64 0}
!37 = !{!"int", !38, i64 0}
!38 = !{!"omnipotent char", !39, i64 0}
!39 = !{!"Simple C/C++ TBAA"}
!40 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !41, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !43, keyInstructions: true)
!41 = !DISubroutineType(types: !42)
!42 = !{!24, !24, !25}
!43 = !{!44, !45, !46, !47, !48, !49, !50, !51}
!44 = !DILocalVariable(name: "argc", arg: 1, scope: !40, file: !2, line: 13, type: !24)
!45 = !DILocalVariable(name: "argv", arg: 2, scope: !40, file: !2, line: 13, type: !25)
!46 = !DILocalVariable(name: "n", scope: !40, file: !2, line: 14, type: !24)
!47 = !DILocalVariable(name: "i", scope: !40, file: !2, line: 15, type: !24)
!48 = !DILocalVariable(name: "buflen", scope: !40, file: !2, line: 15, type: !24)
!49 = !DILocalVariable(name: "strbuf", scope: !40, file: !2, line: 16, type: !26)
!50 = !DILocalVariable(name: "strend", scope: !40, file: !2, line: 17, type: !26)
!51 = !DILocalVariable(name: "stufflen", scope: !40, file: !2, line: 18, type: !24)
!52 = !{!37, !37, i64 0}
!53 = !DILocation(line: 13, column: 10, scope: !40)
!54 = !{!55, !55, i64 0}
!55 = !{!"p2 omnipotent char", !56, i64 0}
!56 = !{!"any p2 pointer", !57, i64 0}
!57 = !{!"any pointer", !38, i64 0}
!58 = !DILocation(line: 13, column: 22, scope: !40)
!59 = !DILocation(line: 14, column: 5, scope: !40)
!60 = !DILocation(line: 14, column: 9, scope: !40)
!61 = !DILocation(line: 14, column: 15, scope: !40)
!62 = !DILocation(line: 14, column: 20, scope: !40, atomGroup: 2, atomRank: 2)
!63 = !DILocation(line: 14, column: 14, scope: !40, atomGroup: 2, atomRank: 1)
!64 = !DILocation(line: 14, column: 33, scope: !40)
!65 = !{!66, !66, i64 0}
!66 = !{!"p1 omnipotent char", !57, i64 0}
!67 = !DILocation(line: 14, column: 28, scope: !40)
!68 = !DILocation(line: 14, column: 14, scope: !40)
!69 = !DILocation(line: 14, column: 14, scope: !40, atomGroup: 1, atomRank: 2)
!70 = !DILocation(line: 14, column: 9, scope: !40, atomGroup: 1, atomRank: 1)
!71 = !DILocation(line: 15, column: 5, scope: !40)
!72 = !DILocation(line: 15, column: 9, scope: !40)
!73 = !DILocation(line: 15, column: 12, scope: !40)
!74 = !DILocation(line: 15, column: 12, scope: !40, atomGroup: 3, atomRank: 1)
!75 = !DILocation(line: 16, column: 5, scope: !40)
!76 = !DILocation(line: 16, column: 11, scope: !40)
!77 = !DILocation(line: 16, column: 41, scope: !40)
!78 = !DILocation(line: 16, column: 20, scope: !40, atomGroup: 4, atomRank: 2)
!79 = !DILocation(line: 16, column: 11, scope: !40, atomGroup: 4, atomRank: 1)
!80 = !DILocation(line: 17, column: 5, scope: !40)
!81 = !DILocation(line: 17, column: 11, scope: !40)
!82 = !DILocation(line: 17, column: 20, scope: !40, atomGroup: 5, atomRank: 2)
!83 = !DILocation(line: 17, column: 11, scope: !40, atomGroup: 5, atomRank: 1)
!84 = !DILocation(line: 18, column: 5, scope: !40)
!85 = !DILocation(line: 18, column: 9, scope: !40)
!86 = !DILocation(line: 18, column: 9, scope: !40, atomGroup: 6, atomRank: 1)
!87 = !DILocation(line: 20, column: 10, scope: !88)
!88 = distinct !DILexicalBlock(scope: !40, file: !2, line: 20, column: 9)
!89 = !DILocation(line: 20, column: 10, scope: !88, atomGroup: 7, atomRank: 2)
!90 = !DILocation(line: 20, column: 9, scope: !88, atomGroup: 7, atomRank: 1)
!91 = !DILocation(line: 20, column: 20, scope: !92)
!92 = distinct !DILexicalBlock(scope: !88, file: !2, line: 20, column: 18)
!93 = !DILocation(line: 20, column: 45, scope: !92)
!94 = !DILocation(line: 21, column: 11, scope: !95, atomGroup: 8, atomRank: 1)
!95 = distinct !DILexicalBlock(scope: !40, file: !2, line: 21, column: 5)
!96 = !DILocation(line: 21, column: 10, scope: !95)
!97 = !DILocation(line: 21, column: 15, scope: !98)
!98 = distinct !DILexicalBlock(scope: !95, file: !2, line: 21, column: 5)
!99 = !DILocation(line: 21, column: 17, scope: !98)
!100 = !DILocation(line: 21, column: 16, scope: !98, atomGroup: 9, atomRank: 1)
!101 = !DILocation(line: 21, column: 5, scope: !95, atomGroup: 10, atomRank: 1)
!102 = !DILocation(line: 22, column: 8, scope: !103)
!103 = distinct !DILexicalBlock(scope: !104, file: !2, line: 22, column: 6)
!104 = distinct !DILexicalBlock(scope: !98, file: !2, line: 21, column: 25)
!105 = !DILocation(line: 22, column: 15, scope: !103)
!106 = !DILocation(line: 22, column: 14, scope: !103)
!107 = !DILocation(line: 22, column: 23, scope: !103)
!108 = !DILocation(line: 22, column: 22, scope: !103)
!109 = !DILocation(line: 22, column: 34, scope: !103)
!110 = !DILocation(line: 22, column: 42, scope: !103)
!111 = !DILocation(line: 22, column: 33, scope: !103)
!112 = !DILocation(line: 22, column: 31, scope: !103, atomGroup: 11, atomRank: 2)
!113 = !DILocation(line: 22, column: 31, scope: !103, atomGroup: 11, atomRank: 1)
!114 = !DILocation(line: 23, column: 17, scope: !115)
!115 = distinct !DILexicalBlock(scope: !103, file: !2, line: 22, column: 47)
!116 = !DILocation(line: 23, column: 16, scope: !115, atomGroup: 12, atomRank: 2)
!117 = !DILocation(line: 23, column: 13, scope: !115, atomGroup: 12, atomRank: 1)
!118 = !DILocation(line: 24, column: 23, scope: !115)
!119 = !DILocation(line: 24, column: 31, scope: !115)
!120 = !DILocation(line: 24, column: 15, scope: !115, atomGroup: 13, atomRank: 2)
!121 = !DILocation(line: 24, column: 13, scope: !115, atomGroup: 13, atomRank: 1)
!122 = !DILocation(line: 25, column: 11, scope: !123)
!123 = distinct !DILexicalBlock(scope: !115, file: !2, line: 25, column: 10)
!124 = !DILocation(line: 25, column: 11, scope: !123, atomGroup: 14, atomRank: 2)
!125 = !DILocation(line: 25, column: 10, scope: !123, atomGroup: 14, atomRank: 1)
!126 = !DILocation(line: 25, column: 21, scope: !127)
!127 = distinct !DILexicalBlock(scope: !123, file: !2, line: 25, column: 19)
!128 = !DILocation(line: 25, column: 47, scope: !127)
!129 = !DILocation(line: 26, column: 15, scope: !115)
!130 = !DILocation(line: 26, column: 31, scope: !115)
!131 = !DILocation(line: 26, column: 24, scope: !115)
!132 = !DILocation(line: 26, column: 22, scope: !115, atomGroup: 15, atomRank: 2)
!133 = !DILocation(line: 26, column: 13, scope: !115, atomGroup: 15, atomRank: 1)
!134 = !DILocation(line: 27, column: 2, scope: !115)
!135 = !DILocation(line: 29, column: 9, scope: !104)
!136 = !DILocation(line: 29, column: 2, scope: !104)
!137 = !DILocation(line: 30, column: 12, scope: !104)
!138 = !DILocation(line: 30, column: 9, scope: !104)
!139 = !DILocation(line: 30, column: 9, scope: !104, atomGroup: 16, atomRank: 2)
!140 = !DILocation(line: 30, column: 9, scope: !104, atomGroup: 16, atomRank: 1)
!141 = !DILocation(line: 31, column: 5, scope: !104, atomGroup: 18, atomRank: 1)
!142 = !DILocation(line: 21, column: 21, scope: !98)
!143 = !DILocation(line: 21, column: 21, scope: !98, atomGroup: 17, atomRank: 2)
!144 = !DILocation(line: 21, column: 21, scope: !98, atomGroup: 17, atomRank: 1)
!145 = !DILocation(line: 21, column: 5, scope: !98)
!146 = distinct !{!146, !147, !148, !149}
!147 = !DILocation(line: 21, column: 5, scope: !95)
!148 = !DILocation(line: 31, column: 5, scope: !95)
!149 = !{!"llvm.loop.mustprogress"}
!150 = !DILocation(line: 32, column: 32, scope: !40)
!151 = !DILocation(line: 32, column: 25, scope: !40)
!152 = !DILocation(line: 32, column: 20, scope: !40)
!153 = !DILocation(line: 32, column: 5, scope: !40)
!154 = !DILocation(line: 33, column: 10, scope: !40)
!155 = !DILocation(line: 33, column: 5, scope: !40)
!156 = !DILocation(line: 36, column: 1, scope: !40)
!157 = !DILocation(line: 35, column: 5, scope: !40, atomGroup: 20, atomRank: 1)
!158 = distinct !DISubprogram(name: "atoi", scope: !159, file: !159, line: 485, type: !160, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !164, keyInstructions: true)
!159 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!160 = !DISubroutineType(types: !161)
!161 = !{!24, !162}
!162 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !163, size: 64)
!163 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!164 = !{!165}
!165 = !DILocalVariable(name: "__nptr", arg: 1, scope: !158, file: !159, line: 485, type: !162)
!166 = !DILocation(line: 485, column: 26, scope: !158)
!167 = !DILocation(line: 487, column: 24, scope: !158)
!168 = !DILocation(line: 487, column: 16, scope: !158, atomGroup: 1, atomRank: 3)
!169 = !DILocation(line: 487, column: 10, scope: !158, atomGroup: 1, atomRank: 2)
!170 = !DILocation(line: 487, column: 3, scope: !158, atomGroup: 1, atomRank: 1)
!171 = !DISubprogram(name: "calloc", scope: !159, file: !159, line: 679, type: !172, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!172 = !DISubroutineType(types: !173)
!173 = !{!27, !174, !174}
!174 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !175, line: 18, baseType: !176)
!175 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!176 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!177 = !DISubprogram(name: "perror", scope: !178, file: !178, line: 872, type: !179, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!178 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!179 = !DISubroutineType(types: !180)
!180 = !{null, !162}
!181 = !DISubprogram(name: "realloc", scope: !159, file: !159, line: 687, type: !182, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!182 = !DISubroutineType(types: !183)
!183 = !{!27, !27, !174}
!184 = !DISubprogram(name: "strlen", scope: !185, file: !185, line: 439, type: !186, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!185 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!186 = !DISubroutineType(types: !187)
!187 = !{!176, !162}
!188 = !DISubprogram(name: "strcat", scope: !185, file: !185, line: 164, type: !189, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!189 = !DISubroutineType(types: !190)
!190 = !{!26, !191, !192}
!191 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !26)
!192 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !162)
!193 = !DISubprogram(name: "printf", scope: !178, file: !178, line: 370, type: !194, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!194 = !DISubroutineType(types: !195)
!195 = !{!24, !192, null}
!196 = !DISubprogram(name: "free", scope: !159, file: !159, line: 691, type: !197, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!197 = !DISubroutineType(types: !198)
!198 = !{null, !27}
!199 = !DISubprogram(name: "strtol", scope: !159, file: !159, line: 181, type: !200, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!200 = !DISubroutineType(types: !201)
!201 = !{!202, !192, !203, !24}
!202 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!203 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !25)
