; @source: tests/e2e/src/intrinsics/frame_return_address.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/frame_return_address.c'
source_filename = "tests/e2e/src/intrinsics/frame_return_address.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%ld %ld %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca [64 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !37
    #dbg_declare(ptr %2, !25, !DIExpression(), !38)
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !39
    #dbg_declare(ptr %3, !29, !DIExpression(), !40)
  store i32 0, ptr %3, align 4, !dbg !41, !tbaa !42
  br label %7, !dbg !39

7:                                                ; preds = %33, %0
  %8 = load i32, ptr %3, align 4, !dbg !43, !tbaa !42
  %9 = icmp slt i32 %8, 64, !dbg !45
  br i1 %9, label %11, label %10, !dbg !46

10:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !47
  br label %36

11:                                               ; preds = %7
  %12 = load i32, ptr %3, align 4, !dbg !48, !tbaa !42
  %13 = add nsw i32 %12, 8, !dbg !50
  %14 = icmp slt i32 %13, 64, !dbg !51
  br i1 %14, label %15, label %18, !dbg !52

15:                                               ; preds = %11
  %16 = load i32, ptr %3, align 4, !dbg !53, !tbaa !42
  %17 = add nsw i32 %16, 8, !dbg !54
  br label %20, !dbg !48

18:                                               ; preds = %11
  %19 = load i32, ptr %3, align 4, !dbg !55, !tbaa !42
  br label %20, !dbg !48

20:                                               ; preds = %18, %15
  %21 = phi i32 [ %17, %15 ], [ %19, %18 ], !dbg !48
  %22 = sext i32 %21 to i64, !dbg !56
  %23 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %22, !dbg !56
  call void @llvm.prefetch.p0(ptr %23, i32 0, i32 3, i32 1), !dbg !57
  %24 = load i32, ptr %3, align 4, !dbg !58, !tbaa !42
  %25 = sext i32 %24 to i64, !dbg !59
  %26 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %25, !dbg !59
  call void @llvm.prefetch.p0(ptr %26, i32 1, i32 1, i32 1), !dbg !60
  %27 = load i32, ptr %3, align 4, !dbg !61, !tbaa !42
  %28 = load i32, ptr %3, align 4, !dbg !62, !tbaa !42
  %29 = mul nsw i32 %27, %28, !dbg !63
  %30 = load i32, ptr %3, align 4, !dbg !64, !tbaa !42
  %31 = sext i32 %30 to i64, !dbg !65
  %32 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %31, !dbg !65
  store i32 %29, ptr %32, align 4, !dbg !66, !tbaa !42
  br label %33, !dbg !67

33:                                               ; preds = %20
  %34 = load i32, ptr %3, align 4, !dbg !68, !tbaa !42
  %35 = add nsw i32 %34, 1, !dbg !69
  store i32 %35, ptr %3, align 4, !dbg !70, !tbaa !42
  br label %7, !dbg !47, !llvm.loop !71

36:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !75
    #dbg_declare(ptr %4, !31, !DIExpression(), !76)
  store i64 0, ptr %4, align 8, !dbg !77, !tbaa !78
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !80
    #dbg_declare(ptr %5, !33, !DIExpression(), !81)
  store i32 0, ptr %5, align 4, !dbg !82, !tbaa !42
  br label %37, !dbg !80

37:                                               ; preds = %49, %36
  %38 = load i32, ptr %5, align 4, !dbg !83, !tbaa !42
  %39 = icmp slt i32 %38, 64, !dbg !85
  br i1 %39, label %41, label %40, !dbg !86

40:                                               ; preds = %37
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !87
  br label %52

41:                                               ; preds = %37
  %42 = load i32, ptr %5, align 4, !dbg !88, !tbaa !42
  %43 = sext i32 %42 to i64, !dbg !89
  %44 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %43, !dbg !89
  %45 = load i32, ptr %44, align 4, !dbg !89, !tbaa !42
  %46 = sext i32 %45 to i64, !dbg !89
  %47 = load i64, ptr %4, align 8, !dbg !90, !tbaa !78
  %48 = add nsw i64 %47, %46, !dbg !91
  store i64 %48, ptr %4, align 8, !dbg !92, !tbaa !78
  br label %49, !dbg !93

49:                                               ; preds = %41
  %50 = load i32, ptr %5, align 4, !dbg !94, !tbaa !42
  %51 = add nsw i32 %50, 1, !dbg !95
  store i32 %51, ptr %5, align 4, !dbg !96, !tbaa !42
  br label %37, !dbg !87, !llvm.loop !97

52:                                               ; preds = %40
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !100
    #dbg_declare(ptr %6, !35, !DIExpression(), !101)
  %53 = call i32 @inner(ptr noundef %6), !dbg !102
  %54 = load i64, ptr %4, align 8, !dbg !103, !tbaa !78
  %55 = call i64 @callee(), !dbg !104
  %56 = load ptr, ptr %6, align 8, !dbg !105, !tbaa !106
  %57 = icmp ne ptr %56, null, !dbg !108
  %58 = zext i1 %57 to i32, !dbg !108
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %54, i64 noundef %55, i32 noundef %58), !dbg !109
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !110
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !110
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !110
  ret i32 0, !dbg !111
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @llvm.prefetch.p0(ptr readonly captures(none), i32 immarg range(i32 0, 2), i32 immarg range(i32 0, 4), i32 immarg range(i32 0, 2)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @inner(ptr noundef %0) #3 !dbg !112 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !118
    #dbg_declare(ptr %2, !117, !DIExpression(), !120)
  %3 = call ptr @llvm.frameaddress.p0(i32 0), !dbg !121
  %4 = load ptr, ptr %2, align 8, !dbg !122, !tbaa !118
  store ptr %3, ptr %4, align 8, !dbg !123, !tbaa !106
  ret i32 1, !dbg !124
}

declare !dbg !125 i32 @printf(ptr noundef, ...) #4

; Function Attrs: noinline nounwind uwtable
define internal i64 @callee() #3 !dbg !132 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #6, !dbg !140
    #dbg_declare(ptr %1, !136, !DIExpression(), !141)
  %5 = call ptr @frame0(), !dbg !142
  store ptr %5, ptr %1, align 8, !dbg !143, !tbaa !106
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !144
    #dbg_declare(ptr %2, !137, !DIExpression(), !145)
  %6 = call ptr @llvm.frameaddress.p0(i32 0), !dbg !146
  store ptr %6, ptr %2, align 8, !dbg !147, !tbaa !106
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !148
    #dbg_declare(ptr %3, !138, !DIExpression(), !149)
  %7 = call ptr @frame1(), !dbg !150
  store ptr %7, ptr %3, align 8, !dbg !151, !tbaa !106
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !152
    #dbg_declare(ptr %4, !139, !DIExpression(), !153)
  %8 = call ptr @ret0(), !dbg !154
  store ptr %8, ptr %4, align 8, !dbg !155, !tbaa !106
  %9 = load ptr, ptr %1, align 8, !dbg !156, !tbaa !106
  %10 = load ptr, ptr %2, align 8, !dbg !157, !tbaa !106
  %11 = icmp ult ptr %9, %10, !dbg !158
  %12 = zext i1 %11 to i32, !dbg !158
  %13 = mul nsw i32 %12, 1, !dbg !159
  %14 = load ptr, ptr %3, align 8, !dbg !160, !tbaa !106
  %15 = load ptr, ptr %2, align 8, !dbg !161, !tbaa !106
  %16 = icmp eq ptr %14, %15, !dbg !162
  %17 = zext i1 %16 to i32, !dbg !162
  %18 = mul nsw i32 %17, 2, !dbg !163
  %19 = add nsw i32 %13, %18, !dbg !164
  %20 = load ptr, ptr %4, align 8, !dbg !165, !tbaa !106
  %21 = icmp ne ptr %20, null, !dbg !166
  %22 = zext i1 %21 to i32, !dbg !166
  %23 = mul nsw i32 %22, 4, !dbg !167
  %24 = add nsw i32 %19, %23, !dbg !168
  %25 = sext i32 %24 to i64, !dbg !169
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !170
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !170
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !170
  call void @llvm.lifetime.end.p0(ptr %1) #6, !dbg !170
  ret i64 %25, !dbg !171
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.frameaddress.p0(i32 immarg) #5

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame0() #3 !dbg !172 {
  %1 = call ptr @llvm.frameaddress.p0(i32 0), !dbg !175
  ret ptr %1, !dbg !176
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame1() #3 !dbg !177 {
  %1 = call ptr @llvm.frameaddress.p0(i32 1), !dbg !178
  ret ptr %1, !dbg !179
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @ret0() #3 !dbg !180 {
  %1 = call ptr @llvm.returnaddress.p0(i32 0), !dbg !181
  ret ptr %1, !dbg !182
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.returnaddress.p0(i32 immarg) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #3 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(none) }
attributes #6 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/frame_return_address.c", directory: ".", checksumkind: CSK_MD5, checksum: "e207f68c1ceaaad0b887ec1232c89068")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !21, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !29, !31, !33, !35}
!25 = !DILocalVariable(name: "a", scope: !20, file: !2, line: 16, type: !26)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 2048, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 64)
!29 = !DILocalVariable(name: "i", scope: !30, file: !2, line: 17, type: !23)
!30 = distinct !DILexicalBlock(scope: !20, file: !2, line: 17, column: 3)
!31 = !DILocalVariable(name: "s", scope: !20, file: !2, line: 18, type: !32)
!32 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!33 = !DILocalVariable(name: "i", scope: !34, file: !2, line: 19, type: !23)
!34 = distinct !DILexicalBlock(scope: !20, file: !2, line: 19, column: 3)
!35 = !DILocalVariable(name: "fp", scope: !20, file: !2, line: 20, type: !36)
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!37 = !DILocation(line: 16, column: 3, scope: !20)
!38 = !DILocation(line: 16, column: 7, scope: !20)
!39 = !DILocation(line: 17, column: 8, scope: !30)
!40 = !DILocation(line: 17, column: 12, scope: !30)
!41 = !DILocation(line: 17, column: 12, scope: !30, atomGroup: 1, atomRank: 1)
!42 = !{!17, !17, i64 0}
!43 = !DILocation(line: 17, column: 19, scope: !44)
!44 = distinct !DILexicalBlock(scope: !30, file: !2, line: 17, column: 3)
!45 = !DILocation(line: 17, column: 21, scope: !44, atomGroup: 2, atomRank: 1)
!46 = !DILocation(line: 17, column: 3, scope: !30, atomGroup: 3, atomRank: 1)
!47 = !DILocation(line: 17, column: 3, scope: !44)
!48 = !DILocation(line: 17, column: 56, scope: !49)
!49 = distinct !DILexicalBlock(scope: !44, file: !2, line: 17, column: 32)
!50 = !DILocation(line: 17, column: 58, scope: !49)
!51 = !DILocation(line: 17, column: 62, scope: !49, atomGroup: 4, atomRank: 2)
!52 = !DILocation(line: 17, column: 56, scope: !49, atomGroup: 4, atomRank: 1)
!53 = !DILocation(line: 17, column: 69, scope: !49)
!54 = !DILocation(line: 17, column: 71, scope: !49)
!55 = !DILocation(line: 17, column: 77, scope: !49)
!56 = !DILocation(line: 17, column: 54, scope: !49)
!57 = !DILocation(line: 17, column: 34, scope: !49)
!58 = !DILocation(line: 17, column: 110, scope: !49)
!59 = !DILocation(line: 17, column: 108, scope: !49)
!60 = !DILocation(line: 17, column: 88, scope: !49)
!61 = !DILocation(line: 17, column: 128, scope: !49)
!62 = !DILocation(line: 17, column: 132, scope: !49)
!63 = !DILocation(line: 17, column: 130, scope: !49, atomGroup: 5, atomRank: 2)
!64 = !DILocation(line: 17, column: 123, scope: !49)
!65 = !DILocation(line: 17, column: 121, scope: !49)
!66 = !DILocation(line: 17, column: 126, scope: !49, atomGroup: 5, atomRank: 1)
!67 = !DILocation(line: 17, column: 135, scope: !49, atomGroup: 7, atomRank: 1)
!68 = !DILocation(line: 17, column: 28, scope: !44)
!69 = !DILocation(line: 17, column: 28, scope: !44, atomGroup: 6, atomRank: 2)
!70 = !DILocation(line: 17, column: 28, scope: !44, atomGroup: 6, atomRank: 1)
!71 = distinct !{!71, !72, !73, !74}
!72 = !DILocation(line: 17, column: 3, scope: !30)
!73 = !DILocation(line: 17, column: 135, scope: !30)
!74 = !{!"llvm.loop.mustprogress"}
!75 = !DILocation(line: 18, column: 3, scope: !20)
!76 = !DILocation(line: 18, column: 8, scope: !20)
!77 = !DILocation(line: 18, column: 8, scope: !20, atomGroup: 8, atomRank: 1)
!78 = !{!79, !79, i64 0}
!79 = !{!"long", !18, i64 0}
!80 = !DILocation(line: 19, column: 8, scope: !34)
!81 = !DILocation(line: 19, column: 12, scope: !34)
!82 = !DILocation(line: 19, column: 12, scope: !34, atomGroup: 9, atomRank: 1)
!83 = !DILocation(line: 19, column: 19, scope: !84)
!84 = distinct !DILexicalBlock(scope: !34, file: !2, line: 19, column: 3)
!85 = !DILocation(line: 19, column: 21, scope: !84, atomGroup: 10, atomRank: 1)
!86 = !DILocation(line: 19, column: 3, scope: !34, atomGroup: 11, atomRank: 1)
!87 = !DILocation(line: 19, column: 3, scope: !84)
!88 = !DILocation(line: 19, column: 39, scope: !84)
!89 = !DILocation(line: 19, column: 37, scope: !84)
!90 = !DILocation(line: 19, column: 34, scope: !84)
!91 = !DILocation(line: 19, column: 34, scope: !84, atomGroup: 12, atomRank: 2)
!92 = !DILocation(line: 19, column: 34, scope: !84, atomGroup: 12, atomRank: 1)
!93 = !DILocation(line: 19, column: 32, scope: !84, atomGroup: 14, atomRank: 1)
!94 = !DILocation(line: 19, column: 28, scope: !84)
!95 = !DILocation(line: 19, column: 28, scope: !84, atomGroup: 13, atomRank: 2)
!96 = !DILocation(line: 19, column: 28, scope: !84, atomGroup: 13, atomRank: 1)
!97 = distinct !{!97, !98, !99, !74}
!98 = !DILocation(line: 19, column: 3, scope: !34)
!99 = !DILocation(line: 19, column: 40, scope: !34)
!100 = !DILocation(line: 20, column: 3, scope: !20)
!101 = !DILocation(line: 20, column: 9, scope: !20)
!102 = !DILocation(line: 21, column: 3, scope: !20)
!103 = !DILocation(line: 22, column: 26, scope: !20)
!104 = !DILocation(line: 22, column: 29, scope: !20)
!105 = !DILocation(line: 22, column: 39, scope: !20)
!106 = !{!107, !107, i64 0}
!107 = !{!"any pointer", !18, i64 0}
!108 = !DILocation(line: 22, column: 42, scope: !20)
!109 = !DILocation(line: 22, column: 3, scope: !20)
!110 = !DILocation(line: 24, column: 1, scope: !20)
!111 = !DILocation(line: 23, column: 3, scope: !20, atomGroup: 16, atomRank: 1)
!112 = distinct !DISubprogram(name: "inner", scope: !2, file: !2, line: 6, type: !113, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !116, keyInstructions: true)
!113 = !DISubroutineType(types: !114)
!114 = !{!23, !115}
!115 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!116 = !{!117}
!117 = !DILocalVariable(name: "fp", arg: 1, scope: !112, file: !2, line: 6, type: !115)
!118 = !{!119, !119, i64 0}
!119 = !{!"any p2 pointer", !107, i64 0}
!120 = !DILocation(line: 6, column: 51, scope: !112)
!121 = !DILocation(line: 6, column: 63, scope: !112, atomGroup: 1, atomRank: 2)
!122 = !DILocation(line: 6, column: 58, scope: !112)
!123 = !DILocation(line: 6, column: 61, scope: !112, atomGroup: 1, atomRank: 1)
!124 = !DILocation(line: 6, column: 91, scope: !112, atomGroup: 2, atomRank: 1)
!125 = !DISubprogram(name: "printf", scope: !126, file: !126, line: 370, type: !127, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!126 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!127 = !DISubroutineType(types: !128)
!128 = !{!23, !129, null}
!129 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !130)
!130 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !131, size: 64)
!131 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!132 = distinct !DISubprogram(name: "callee", scope: !2, file: !2, line: 7, type: !133, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !135, keyInstructions: true)
!133 = !DISubroutineType(types: !134)
!134 = !{!32}
!135 = !{!136, !137, !138, !139}
!136 = !DILocalVariable(name: "f0", scope: !132, file: !2, line: 8, type: !36)
!137 = !DILocalVariable(name: "mine", scope: !132, file: !2, line: 9, type: !36)
!138 = !DILocalVariable(name: "f1", scope: !132, file: !2, line: 10, type: !36)
!139 = !DILocalVariable(name: "r", scope: !132, file: !2, line: 11, type: !36)
!140 = !DILocation(line: 8, column: 3, scope: !132)
!141 = !DILocation(line: 8, column: 9, scope: !132)
!142 = !DILocation(line: 8, column: 14, scope: !132, atomGroup: 1, atomRank: 2)
!143 = !DILocation(line: 8, column: 9, scope: !132, atomGroup: 1, atomRank: 1)
!144 = !DILocation(line: 9, column: 3, scope: !132)
!145 = !DILocation(line: 9, column: 9, scope: !132)
!146 = !DILocation(line: 9, column: 16, scope: !132, atomGroup: 2, atomRank: 2)
!147 = !DILocation(line: 9, column: 9, scope: !132, atomGroup: 2, atomRank: 1)
!148 = !DILocation(line: 10, column: 3, scope: !132)
!149 = !DILocation(line: 10, column: 9, scope: !132)
!150 = !DILocation(line: 10, column: 14, scope: !132, atomGroup: 3, atomRank: 2)
!151 = !DILocation(line: 10, column: 9, scope: !132, atomGroup: 3, atomRank: 1)
!152 = !DILocation(line: 11, column: 3, scope: !132)
!153 = !DILocation(line: 11, column: 9, scope: !132)
!154 = !DILocation(line: 11, column: 13, scope: !132, atomGroup: 4, atomRank: 2)
!155 = !DILocation(line: 11, column: 9, scope: !132, atomGroup: 4, atomRank: 1)
!156 = !DILocation(line: 13, column: 11, scope: !132)
!157 = !DILocation(line: 13, column: 16, scope: !132)
!158 = !DILocation(line: 13, column: 14, scope: !132)
!159 = !DILocation(line: 13, column: 22, scope: !132)
!160 = !DILocation(line: 13, column: 29, scope: !132)
!161 = !DILocation(line: 13, column: 35, scope: !132)
!162 = !DILocation(line: 13, column: 32, scope: !132)
!163 = !DILocation(line: 13, column: 41, scope: !132)
!164 = !DILocation(line: 13, column: 26, scope: !132)
!165 = !DILocation(line: 13, column: 48, scope: !132)
!166 = !DILocation(line: 13, column: 50, scope: !132)
!167 = !DILocation(line: 13, column: 56, scope: !132)
!168 = !DILocation(line: 13, column: 45, scope: !132, atomGroup: 6, atomRank: 3)
!169 = !DILocation(line: 13, column: 10, scope: !132, atomGroup: 6, atomRank: 2)
!170 = !DILocation(line: 14, column: 1, scope: !132)
!171 = !DILocation(line: 13, column: 3, scope: !132, atomGroup: 6, atomRank: 1)
!172 = distinct !DISubprogram(name: "frame0", scope: !2, file: !2, line: 4, type: !173, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!173 = !DISubroutineType(types: !174)
!174 = !{!36}
!175 = !DILocation(line: 4, column: 62, scope: !172, atomGroup: 1, atomRank: 2)
!176 = !DILocation(line: 4, column: 55, scope: !172, atomGroup: 1, atomRank: 1)
!177 = distinct !DISubprogram(name: "frame1", scope: !2, file: !2, line: 5, type: !173, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!178 = !DILocation(line: 5, column: 62, scope: !177, atomGroup: 1, atomRank: 2)
!179 = !DILocation(line: 5, column: 55, scope: !177, atomGroup: 1, atomRank: 1)
!180 = distinct !DISubprogram(name: "ret0", scope: !2, file: !2, line: 3, type: !173, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!181 = !DILocation(line: 3, column: 60, scope: !180, atomGroup: 1, atomRank: 2)
!182 = !DILocation(line: 3, column: 53, scope: !180, atomGroup: 1, atomRank: 1)
