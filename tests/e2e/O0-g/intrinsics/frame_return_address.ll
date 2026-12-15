; @source: tests/e2e/src/intrinsics/frame_return_address.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/frame_return_address.c'
source_filename = "tests/e2e/src/intrinsics/frame_return_address.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%ld %ld %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca [64 x i32], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !25)
    #dbg_declare(ptr %3, !26, !DIExpression(), !28)
  store i32 0, ptr %3, align 4, !dbg !28
  br label %7, !dbg !29

7:                                                ; preds = %32, %0
  %8 = load i32, ptr %3, align 4, !dbg !30
  %9 = icmp slt i32 %8, 64, !dbg !32
  br i1 %9, label %10, label %35, !dbg !33

10:                                               ; preds = %7
  %11 = load i32, ptr %3, align 4, !dbg !34
  %12 = add nsw i32 %11, 8, !dbg !36
  %13 = icmp slt i32 %12, 64, !dbg !37
  br i1 %13, label %14, label %17, !dbg !34

14:                                               ; preds = %10
  %15 = load i32, ptr %3, align 4, !dbg !38
  %16 = add nsw i32 %15, 8, !dbg !39
  br label %19, !dbg !34

17:                                               ; preds = %10
  %18 = load i32, ptr %3, align 4, !dbg !40
  br label %19, !dbg !34

19:                                               ; preds = %17, %14
  %20 = phi i32 [ %16, %14 ], [ %18, %17 ], !dbg !34
  %21 = sext i32 %20 to i64, !dbg !41
  %22 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %21, !dbg !41
  call void @llvm.prefetch.p0(ptr %22, i32 0, i32 3, i32 1), !dbg !42
  %23 = load i32, ptr %3, align 4, !dbg !43
  %24 = sext i32 %23 to i64, !dbg !44
  %25 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %24, !dbg !44
  call void @llvm.prefetch.p0(ptr %25, i32 1, i32 1, i32 1), !dbg !45
  %26 = load i32, ptr %3, align 4, !dbg !46
  %27 = load i32, ptr %3, align 4, !dbg !47
  %28 = mul nsw i32 %26, %27, !dbg !48
  %29 = load i32, ptr %3, align 4, !dbg !49
  %30 = sext i32 %29 to i64, !dbg !50
  %31 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %30, !dbg !50
  store i32 %28, ptr %31, align 4, !dbg !51
  br label %32, !dbg !52

32:                                               ; preds = %19
  %33 = load i32, ptr %3, align 4, !dbg !53
  %34 = add nsw i32 %33, 1, !dbg !53
  store i32 %34, ptr %3, align 4, !dbg !53
  br label %7, !dbg !54, !llvm.loop !55

35:                                               ; preds = %7
    #dbg_declare(ptr %4, !58, !DIExpression(), !60)
  store i64 0, ptr %4, align 8, !dbg !60
    #dbg_declare(ptr %5, !61, !DIExpression(), !63)
  store i32 0, ptr %5, align 4, !dbg !63
  br label %36, !dbg !64

36:                                               ; preds = %47, %35
  %37 = load i32, ptr %5, align 4, !dbg !65
  %38 = icmp slt i32 %37, 64, !dbg !67
  br i1 %38, label %39, label %50, !dbg !68

39:                                               ; preds = %36
  %40 = load i32, ptr %5, align 4, !dbg !69
  %41 = sext i32 %40 to i64, !dbg !70
  %42 = getelementptr inbounds [64 x i32], ptr %2, i64 0, i64 %41, !dbg !70
  %43 = load i32, ptr %42, align 4, !dbg !70
  %44 = sext i32 %43 to i64, !dbg !70
  %45 = load i64, ptr %4, align 8, !dbg !71
  %46 = add nsw i64 %45, %44, !dbg !71
  store i64 %46, ptr %4, align 8, !dbg !71
  br label %47, !dbg !72

47:                                               ; preds = %39
  %48 = load i32, ptr %5, align 4, !dbg !73
  %49 = add nsw i32 %48, 1, !dbg !73
  store i32 %49, ptr %5, align 4, !dbg !73
  br label %36, !dbg !74, !llvm.loop !75

50:                                               ; preds = %36
    #dbg_declare(ptr %6, !77, !DIExpression(), !79)
  %51 = call i32 @inner(ptr noundef %6), !dbg !80
  %52 = load i64, ptr %4, align 8, !dbg !81
  %53 = call i64 @callee(), !dbg !82
  %54 = load ptr, ptr %6, align 8, !dbg !83
  %55 = icmp ne ptr %54, null, !dbg !84
  %56 = zext i1 %55 to i32, !dbg !84
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %52, i64 noundef %53, i32 noundef %56), !dbg !85
  ret i32 0, !dbg !86
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @llvm.prefetch.p0(ptr readonly captures(none), i32 immarg range(i32 0, 2), i32 immarg range(i32 0, 4), i32 immarg range(i32 0, 2)) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @inner(ptr noundef %0) #0 !dbg !87 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !91, !DIExpression(), !92)
  %3 = call ptr @llvm.frameaddress.p0(i32 0), !dbg !93
  %4 = load ptr, ptr %2, align 8, !dbg !94
  store ptr %3, ptr %4, align 8, !dbg !95
  ret i32 1, !dbg !96
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i64 @callee() #0 !dbg !97 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
    #dbg_declare(ptr %1, !100, !DIExpression(), !101)
  %5 = call ptr @frame0(), !dbg !102
  store ptr %5, ptr %1, align 8, !dbg !101
    #dbg_declare(ptr %2, !103, !DIExpression(), !104)
  %6 = call ptr @llvm.frameaddress.p0(i32 0), !dbg !105
  store ptr %6, ptr %2, align 8, !dbg !104
    #dbg_declare(ptr %3, !106, !DIExpression(), !107)
  %7 = call ptr @frame1(), !dbg !108
  store ptr %7, ptr %3, align 8, !dbg !107
    #dbg_declare(ptr %4, !109, !DIExpression(), !110)
  %8 = call ptr @ret0(), !dbg !111
  store ptr %8, ptr %4, align 8, !dbg !110
  %9 = load ptr, ptr %1, align 8, !dbg !112
  %10 = load ptr, ptr %2, align 8, !dbg !113
  %11 = icmp ult ptr %9, %10, !dbg !114
  %12 = zext i1 %11 to i32, !dbg !114
  %13 = mul nsw i32 %12, 1, !dbg !115
  %14 = load ptr, ptr %3, align 8, !dbg !116
  %15 = load ptr, ptr %2, align 8, !dbg !117
  %16 = icmp eq ptr %14, %15, !dbg !118
  %17 = zext i1 %16 to i32, !dbg !118
  %18 = mul nsw i32 %17, 2, !dbg !119
  %19 = add nsw i32 %13, %18, !dbg !120
  %20 = load ptr, ptr %4, align 8, !dbg !121
  %21 = icmp ne ptr %20, null, !dbg !122
  %22 = zext i1 %21 to i32, !dbg !122
  %23 = mul nsw i32 %22, 4, !dbg !123
  %24 = add nsw i32 %19, %23, !dbg !124
  %25 = sext i32 %24 to i64, !dbg !125
  ret i64 %25, !dbg !126
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.frameaddress.p0(i32 immarg) #3

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame0() #0 !dbg !127 {
  %1 = call ptr @llvm.frameaddress.p0(i32 0), !dbg !130
  ret ptr %1, !dbg !131
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @frame1() #0 !dbg !132 {
  %1 = call ptr @llvm.frameaddress.p0(i32 1), !dbg !133
  ret ptr %1, !dbg !134
}

; Function Attrs: noinline nounwind uwtable
define internal ptr @ret0() #0 !dbg !135 {
  %1 = call ptr @llvm.returnaddress.p0(i32 0), !dbg !136
  ret ptr %1, !dbg !137
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(none)
declare ptr @llvm.returnaddress.p0(i32 immarg) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(none) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/frame_return_address.c", directory: ".", checksumkind: CSK_MD5, checksum: "e207f68c1ceaaad0b887ec1232c89068")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !17, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "a", scope: !16, file: !2, line: 16, type: !22)
!22 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, size: 2048, elements: !23)
!23 = !{!24}
!24 = !DISubrange(count: 64)
!25 = !DILocation(line: 16, column: 7, scope: !16)
!26 = !DILocalVariable(name: "i", scope: !27, file: !2, line: 17, type: !19)
!27 = distinct !DILexicalBlock(scope: !16, file: !2, line: 17, column: 3)
!28 = !DILocation(line: 17, column: 12, scope: !27)
!29 = !DILocation(line: 17, column: 8, scope: !27)
!30 = !DILocation(line: 17, column: 19, scope: !31)
!31 = distinct !DILexicalBlock(scope: !27, file: !2, line: 17, column: 3)
!32 = !DILocation(line: 17, column: 21, scope: !31)
!33 = !DILocation(line: 17, column: 3, scope: !27)
!34 = !DILocation(line: 17, column: 56, scope: !35)
!35 = distinct !DILexicalBlock(scope: !31, file: !2, line: 17, column: 32)
!36 = !DILocation(line: 17, column: 58, scope: !35)
!37 = !DILocation(line: 17, column: 62, scope: !35)
!38 = !DILocation(line: 17, column: 69, scope: !35)
!39 = !DILocation(line: 17, column: 71, scope: !35)
!40 = !DILocation(line: 17, column: 77, scope: !35)
!41 = !DILocation(line: 17, column: 54, scope: !35)
!42 = !DILocation(line: 17, column: 34, scope: !35)
!43 = !DILocation(line: 17, column: 110, scope: !35)
!44 = !DILocation(line: 17, column: 108, scope: !35)
!45 = !DILocation(line: 17, column: 88, scope: !35)
!46 = !DILocation(line: 17, column: 128, scope: !35)
!47 = !DILocation(line: 17, column: 132, scope: !35)
!48 = !DILocation(line: 17, column: 130, scope: !35)
!49 = !DILocation(line: 17, column: 123, scope: !35)
!50 = !DILocation(line: 17, column: 121, scope: !35)
!51 = !DILocation(line: 17, column: 126, scope: !35)
!52 = !DILocation(line: 17, column: 135, scope: !35)
!53 = !DILocation(line: 17, column: 28, scope: !31)
!54 = !DILocation(line: 17, column: 3, scope: !31)
!55 = distinct !{!55, !33, !56, !57}
!56 = !DILocation(line: 17, column: 135, scope: !27)
!57 = !{!"llvm.loop.mustprogress"}
!58 = !DILocalVariable(name: "s", scope: !16, file: !2, line: 18, type: !59)
!59 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!60 = !DILocation(line: 18, column: 8, scope: !16)
!61 = !DILocalVariable(name: "i", scope: !62, file: !2, line: 19, type: !19)
!62 = distinct !DILexicalBlock(scope: !16, file: !2, line: 19, column: 3)
!63 = !DILocation(line: 19, column: 12, scope: !62)
!64 = !DILocation(line: 19, column: 8, scope: !62)
!65 = !DILocation(line: 19, column: 19, scope: !66)
!66 = distinct !DILexicalBlock(scope: !62, file: !2, line: 19, column: 3)
!67 = !DILocation(line: 19, column: 21, scope: !66)
!68 = !DILocation(line: 19, column: 3, scope: !62)
!69 = !DILocation(line: 19, column: 39, scope: !66)
!70 = !DILocation(line: 19, column: 37, scope: !66)
!71 = !DILocation(line: 19, column: 34, scope: !66)
!72 = !DILocation(line: 19, column: 32, scope: !66)
!73 = !DILocation(line: 19, column: 28, scope: !66)
!74 = !DILocation(line: 19, column: 3, scope: !66)
!75 = distinct !{!75, !68, !76, !57}
!76 = !DILocation(line: 19, column: 40, scope: !62)
!77 = !DILocalVariable(name: "fp", scope: !16, file: !2, line: 20, type: !78)
!78 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!79 = !DILocation(line: 20, column: 9, scope: !16)
!80 = !DILocation(line: 21, column: 3, scope: !16)
!81 = !DILocation(line: 22, column: 26, scope: !16)
!82 = !DILocation(line: 22, column: 29, scope: !16)
!83 = !DILocation(line: 22, column: 39, scope: !16)
!84 = !DILocation(line: 22, column: 42, scope: !16)
!85 = !DILocation(line: 22, column: 3, scope: !16)
!86 = !DILocation(line: 23, column: 3, scope: !16)
!87 = distinct !DISubprogram(name: "inner", scope: !2, file: !2, line: 6, type: !88, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!88 = !DISubroutineType(types: !89)
!89 = !{!19, !90}
!90 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !78, size: 64)
!91 = !DILocalVariable(name: "fp", arg: 1, scope: !87, file: !2, line: 6, type: !90)
!92 = !DILocation(line: 6, column: 51, scope: !87)
!93 = !DILocation(line: 6, column: 63, scope: !87)
!94 = !DILocation(line: 6, column: 58, scope: !87)
!95 = !DILocation(line: 6, column: 61, scope: !87)
!96 = !DILocation(line: 6, column: 91, scope: !87)
!97 = distinct !DISubprogram(name: "callee", scope: !2, file: !2, line: 7, type: !98, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!98 = !DISubroutineType(types: !99)
!99 = !{!59}
!100 = !DILocalVariable(name: "f0", scope: !97, file: !2, line: 8, type: !78)
!101 = !DILocation(line: 8, column: 9, scope: !97)
!102 = !DILocation(line: 8, column: 14, scope: !97)
!103 = !DILocalVariable(name: "mine", scope: !97, file: !2, line: 9, type: !78)
!104 = !DILocation(line: 9, column: 9, scope: !97)
!105 = !DILocation(line: 9, column: 16, scope: !97)
!106 = !DILocalVariable(name: "f1", scope: !97, file: !2, line: 10, type: !78)
!107 = !DILocation(line: 10, column: 9, scope: !97)
!108 = !DILocation(line: 10, column: 14, scope: !97)
!109 = !DILocalVariable(name: "r", scope: !97, file: !2, line: 11, type: !78)
!110 = !DILocation(line: 11, column: 9, scope: !97)
!111 = !DILocation(line: 11, column: 13, scope: !97)
!112 = !DILocation(line: 13, column: 11, scope: !97)
!113 = !DILocation(line: 13, column: 16, scope: !97)
!114 = !DILocation(line: 13, column: 14, scope: !97)
!115 = !DILocation(line: 13, column: 22, scope: !97)
!116 = !DILocation(line: 13, column: 29, scope: !97)
!117 = !DILocation(line: 13, column: 35, scope: !97)
!118 = !DILocation(line: 13, column: 32, scope: !97)
!119 = !DILocation(line: 13, column: 41, scope: !97)
!120 = !DILocation(line: 13, column: 26, scope: !97)
!121 = !DILocation(line: 13, column: 48, scope: !97)
!122 = !DILocation(line: 13, column: 50, scope: !97)
!123 = !DILocation(line: 13, column: 56, scope: !97)
!124 = !DILocation(line: 13, column: 45, scope: !97)
!125 = !DILocation(line: 13, column: 10, scope: !97)
!126 = !DILocation(line: 13, column: 3, scope: !97)
!127 = distinct !DISubprogram(name: "frame0", scope: !2, file: !2, line: 4, type: !128, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7)
!128 = !DISubroutineType(types: !129)
!129 = !{!78}
!130 = !DILocation(line: 4, column: 62, scope: !127)
!131 = !DILocation(line: 4, column: 55, scope: !127)
!132 = distinct !DISubprogram(name: "frame1", scope: !2, file: !2, line: 5, type: !128, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7)
!133 = !DILocation(line: 5, column: 62, scope: !132)
!134 = !DILocation(line: 5, column: 55, scope: !132)
!135 = distinct !DISubprogram(name: "ret0", scope: !2, file: !2, line: 3, type: !128, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7)
!136 = !DILocation(line: 3, column: 60, scope: !135)
!137 = !DILocation(line: 3, column: 53, scope: !135)
