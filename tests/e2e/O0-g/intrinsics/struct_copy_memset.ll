; @source: tests/e2e/src/intrinsics/struct_copy_memset.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/struct_copy_memset.c'
source_filename = "tests/e2e/src/intrinsics/struct_copy_memset.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.big = type { [20 x i64], [13 x i8] }

@.str = private unnamed_addr constant [19 x i8] c"%ld %ld %s %zu %c\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [5 x i8] c"made\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.big, align 8
  %3 = alloca %struct.big, align 8
  %4 = alloca [100 x i8], align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !28, !DIExpression(), !39)
  call void @make(ptr dead_on_unwind writable sret(%struct.big) align 8 %2, i32 noundef 3), !dbg !40
    #dbg_declare(ptr %3, !41, !DIExpression(), !42)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 %2, i64 176, i1 false), !dbg !43
  %5 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !44
  %6 = getelementptr inbounds [20 x i64], ptr %5, i64 0, i64 5, !dbg !45
  store i64 -1, ptr %6, align 8, !dbg !46
    #dbg_declare(ptr %4, !47, !DIExpression(), !51)
  %7 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !52
  call void @llvm.memset.p0.i64(ptr align 16 %7, i8 97, i64 100, i1 false), !dbg !52
  %8 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !53
  %9 = getelementptr inbounds i8, ptr %8, i64 10, !dbg !53
  %10 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !53
  call void @llvm.memmove.p0.p0.i64(ptr align 2 %9, ptr align 16 %10, i64 50, i1 false), !dbg !53
  %11 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 99, !dbg !54
  store i8 0, ptr %11, align 1, !dbg !55
  %12 = getelementptr inbounds nuw %struct.big, ptr %2, i32 0, i32 0, !dbg !56
  %13 = getelementptr inbounds [20 x i64], ptr %12, i64 0, i64 5, !dbg !57
  %14 = load i64, ptr %13, align 8, !dbg !57
  %15 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !58
  %16 = getelementptr inbounds [20 x i64], ptr %15, i64 0, i64 5, !dbg !59
  %17 = load i64, ptr %16, align 8, !dbg !59
  %18 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !60
  %19 = getelementptr inbounds [20 x i64], ptr %18, i64 0, i64 19, !dbg !61
  %20 = load i64, ptr %19, align 8, !dbg !61
  %21 = add nsw i64 %17, %20, !dbg !62
  %22 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 1, !dbg !63
  %23 = getelementptr inbounds [13 x i8], ptr %22, i64 0, i64 0, !dbg !64
  %24 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 0, !dbg !65
  %25 = call i64 @strlen(ptr noundef %24) #6, !dbg !66
  %26 = getelementptr inbounds [100 x i8], ptr %4, i64 0, i64 60, !dbg !67
  %27 = load i8, ptr %26, align 4, !dbg !67
  %28 = sext i8 %27 to i32, !dbg !67
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %14, i64 noundef %21, ptr noundef %23, i64 noundef %25, i32 noundef %28), !dbg !68
  ret i32 0, !dbg !69
}

; Function Attrs: noinline nounwind uwtable
define internal void @make(ptr dead_on_unwind noalias writable sret(%struct.big) align 8 %0, i32 noundef %1) #0 !dbg !70 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4
    #dbg_declare(ptr %3, !73, !DIExpression(), !74)
    #dbg_declare(ptr %0, !75, !DIExpression(), !76)
  call void @llvm.memset.p0.i64(ptr align 8 %0, i8 0, i64 176, i1 false), !dbg !77
    #dbg_declare(ptr %4, !78, !DIExpression(), !80)
  store i32 0, ptr %4, align 4, !dbg !80
  br label %5, !dbg !81

5:                                                ; preds = %18, %2
  %6 = load i32, ptr %4, align 4, !dbg !82
  %7 = icmp slt i32 %6, 20, !dbg !84
  br i1 %7, label %8, label %21, !dbg !85

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !86
  %10 = sext i32 %9 to i64, !dbg !87
  %11 = load i32, ptr %3, align 4, !dbg !88
  %12 = sext i32 %11 to i64, !dbg !88
  %13 = mul nsw i64 %10, %12, !dbg !89
  %14 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !90
  %15 = load i32, ptr %4, align 4, !dbg !91
  %16 = sext i32 %15 to i64, !dbg !92
  %17 = getelementptr inbounds [20 x i64], ptr %14, i64 0, i64 %16, !dbg !92
  store i64 %13, ptr %17, align 8, !dbg !93
  br label %18, !dbg !92

18:                                               ; preds = %8
  %19 = load i32, ptr %4, align 4, !dbg !94
  %20 = add nsw i32 %19, 1, !dbg !94
  store i32 %20, ptr %4, align 4, !dbg !94
  br label %5, !dbg !95, !llvm.loop !96

21:                                               ; preds = %5
  %22 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1, !dbg !99
  %23 = getelementptr inbounds [13 x i8], ptr %22, i64 0, i64 0, !dbg !100
  %24 = call ptr @strcpy(ptr noundef %23, ptr noundef @.str.1) #7, !dbg !101
  ret void, !dbg !102
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i64(ptr writeonly captures(none), ptr readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #4

; Function Attrs: nounwind
declare ptr @strcpy(ptr noundef, ptr noundef) #5

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind willreturn memory(read) }
attributes #7 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/struct_copy_memset.c", directory: ".", checksumkind: CSK_MD5, checksum: "8cb4d1094c54847ab2a6eb90bdf9b392")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 5)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !24, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !27)
!24 = !DISubroutineType(types: !25)
!25 = !{!26}
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !{}
!28 = !DILocalVariable(name: "x", scope: !23, file: !2, line: 12, type: !29)
!29 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "big", file: !2, line: 3, size: 1408, elements: !30)
!30 = !{!31, !35}
!31 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !29, file: !2, line: 3, baseType: !32, size: 1280)
!32 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 1280, elements: !33)
!33 = !{!34}
!34 = !DISubrange(count: 20)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "tag", scope: !29, file: !2, line: 3, baseType: !36, size: 104, offset: 1280)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 13)
!39 = !DILocation(line: 12, column: 14, scope: !23)
!40 = !DILocation(line: 12, column: 18, scope: !23)
!41 = !DILocalVariable(name: "y", scope: !23, file: !2, line: 13, type: !29)
!42 = !DILocation(line: 13, column: 14, scope: !23)
!43 = !DILocation(line: 13, column: 18, scope: !23)
!44 = !DILocation(line: 14, column: 5, scope: !23)
!45 = !DILocation(line: 14, column: 3, scope: !23)
!46 = !DILocation(line: 14, column: 10, scope: !23)
!47 = !DILocalVariable(name: "buf", scope: !23, file: !2, line: 15, type: !48)
!48 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 800, elements: !49)
!49 = !{!50}
!50 = !DISubrange(count: 100)
!51 = !DILocation(line: 15, column: 8, scope: !23)
!52 = !DILocation(line: 16, column: 3, scope: !23)
!53 = !DILocation(line: 17, column: 3, scope: !23)
!54 = !DILocation(line: 18, column: 3, scope: !23)
!55 = !DILocation(line: 18, column: 11, scope: !23)
!56 = !DILocation(line: 19, column: 35, scope: !23)
!57 = !DILocation(line: 19, column: 33, scope: !23)
!58 = !DILocation(line: 19, column: 43, scope: !23)
!59 = !DILocation(line: 19, column: 41, scope: !23)
!60 = !DILocation(line: 19, column: 52, scope: !23)
!61 = !DILocation(line: 19, column: 50, scope: !23)
!62 = !DILocation(line: 19, column: 48, scope: !23)
!63 = !DILocation(line: 19, column: 61, scope: !23)
!64 = !DILocation(line: 19, column: 59, scope: !23)
!65 = !DILocation(line: 19, column: 73, scope: !23)
!66 = !DILocation(line: 19, column: 66, scope: !23)
!67 = !DILocation(line: 19, column: 79, scope: !23)
!68 = !DILocation(line: 19, column: 3, scope: !23)
!69 = !DILocation(line: 20, column: 3, scope: !23)
!70 = distinct !DISubprogram(name: "make", scope: !2, file: !2, line: 4, type: !71, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !27)
!71 = !DISubroutineType(types: !72)
!72 = !{!29, !26}
!73 = !DILocalVariable(name: "k", arg: 1, scope: !70, file: !2, line: 4, type: !26)
!74 = !DILocation(line: 4, column: 28, scope: !70)
!75 = !DILocalVariable(name: "b", scope: !70, file: !2, line: 5, type: !29)
!76 = !DILocation(line: 5, column: 14, scope: !70)
!77 = !DILocation(line: 6, column: 3, scope: !70)
!78 = !DILocalVariable(name: "i", scope: !79, file: !2, line: 7, type: !26)
!79 = distinct !DILexicalBlock(scope: !70, file: !2, line: 7, column: 3)
!80 = !DILocation(line: 7, column: 12, scope: !79)
!81 = !DILocation(line: 7, column: 8, scope: !79)
!82 = !DILocation(line: 7, column: 19, scope: !83)
!83 = distinct !DILexicalBlock(scope: !79, file: !2, line: 7, column: 3)
!84 = !DILocation(line: 7, column: 21, scope: !83)
!85 = !DILocation(line: 7, column: 3, scope: !79)
!86 = !DILocation(line: 7, column: 47, scope: !83)
!87 = !DILocation(line: 7, column: 41, scope: !83)
!88 = !DILocation(line: 7, column: 51, scope: !83)
!89 = !DILocation(line: 7, column: 49, scope: !83)
!90 = !DILocation(line: 7, column: 34, scope: !83)
!91 = !DILocation(line: 7, column: 36, scope: !83)
!92 = !DILocation(line: 7, column: 32, scope: !83)
!93 = !DILocation(line: 7, column: 39, scope: !83)
!94 = !DILocation(line: 7, column: 28, scope: !83)
!95 = !DILocation(line: 7, column: 3, scope: !83)
!96 = distinct !{!96, !85, !97, !98}
!97 = !DILocation(line: 7, column: 51, scope: !79)
!98 = !{!"llvm.loop.mustprogress"}
!99 = !DILocation(line: 8, column: 12, scope: !70)
!100 = !DILocation(line: 8, column: 10, scope: !70)
!101 = !DILocation(line: 8, column: 3, scope: !70)
!102 = !DILocation(line: 9, column: 3, scope: !70)
