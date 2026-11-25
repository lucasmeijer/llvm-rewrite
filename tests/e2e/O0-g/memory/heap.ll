; @source: tests/e2e/src/memory/heap.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/heap.c'
source_filename = "tests/e2e/src/memory/heap.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.node = type { i32, ptr }

@.str = private unnamed_addr constant [6 x i8] c"-tail\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [12 x i8] c"%ld %s %zu\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !32)
  store ptr null, ptr %2, align 8, !dbg !32
    #dbg_declare(ptr %3, !33, !DIExpression(), !35)
  store i32 0, ptr %3, align 4, !dbg !35
  br label %10, !dbg !36

10:                                               ; preds = %24, %0
  %11 = load i32, ptr %3, align 4, !dbg !37
  %12 = icmp slt i32 %11, 50, !dbg !39
  br i1 %12, label %13, label %27, !dbg !40

13:                                               ; preds = %10
    #dbg_declare(ptr %4, !41, !DIExpression(), !43)
  %14 = call noalias ptr @malloc(i64 noundef 16) #7, !dbg !44
  store ptr %14, ptr %4, align 8, !dbg !43
  %15 = load i32, ptr %3, align 4, !dbg !45
  %16 = mul nsw i32 %15, 7, !dbg !46
  %17 = srem i32 %16, 13, !dbg !47
  %18 = load ptr, ptr %4, align 8, !dbg !48
  %19 = getelementptr inbounds nuw %struct.node, ptr %18, i32 0, i32 0, !dbg !49
  store i32 %17, ptr %19, align 8, !dbg !50
  %20 = load ptr, ptr %2, align 8, !dbg !51
  %21 = load ptr, ptr %4, align 8, !dbg !52
  %22 = getelementptr inbounds nuw %struct.node, ptr %21, i32 0, i32 1, !dbg !53
  store ptr %20, ptr %22, align 8, !dbg !54
  %23 = load ptr, ptr %4, align 8, !dbg !55
  store ptr %23, ptr %2, align 8, !dbg !56
  br label %24, !dbg !57

24:                                               ; preds = %13
  %25 = load i32, ptr %3, align 4, !dbg !58
  %26 = add nsw i32 %25, 1, !dbg !58
  store i32 %26, ptr %3, align 4, !dbg !58
  br label %10, !dbg !59, !llvm.loop !60

27:                                               ; preds = %10
    #dbg_declare(ptr %5, !63, !DIExpression(), !65)
  store i64 0, ptr %5, align 8, !dbg !65
    #dbg_declare(ptr %6, !66, !DIExpression(), !67)
  store i32 0, ptr %6, align 4, !dbg !67
    #dbg_declare(ptr %7, !68, !DIExpression(), !70)
  %28 = load ptr, ptr %2, align 8, !dbg !71
  store ptr %28, ptr %7, align 8, !dbg !70
  br label %29, !dbg !72

29:                                               ; preds = %42, %27
  %30 = load ptr, ptr %7, align 8, !dbg !73
  %31 = icmp ne ptr %30, null, !dbg !75
  br i1 %31, label %32, label %46, !dbg !75

32:                                               ; preds = %29
  %33 = load ptr, ptr %7, align 8, !dbg !76
  %34 = getelementptr inbounds nuw %struct.node, ptr %33, i32 0, i32 0, !dbg !78
  %35 = load i32, ptr %34, align 8, !dbg !78
  %36 = load i32, ptr %6, align 4, !dbg !79
  %37 = add nsw i32 %36, 1, !dbg !79
  store i32 %37, ptr %6, align 4, !dbg !79
  %38 = mul nsw i32 %35, %37, !dbg !80
  %39 = sext i32 %38 to i64, !dbg !76
  %40 = load i64, ptr %5, align 8, !dbg !81
  %41 = add nsw i64 %40, %39, !dbg !81
  store i64 %41, ptr %5, align 8, !dbg !81
  br label %42, !dbg !82

42:                                               ; preds = %32
  %43 = load ptr, ptr %7, align 8, !dbg !83
  %44 = getelementptr inbounds nuw %struct.node, ptr %43, i32 0, i32 1, !dbg !84
  %45 = load ptr, ptr %44, align 8, !dbg !84
  store ptr %45, ptr %7, align 8, !dbg !85
  br label %29, !dbg !86, !llvm.loop !87

46:                                               ; preds = %29
  br label %47, !dbg !89

47:                                               ; preds = %50, %46
  %48 = load ptr, ptr %2, align 8, !dbg !90
  %49 = icmp ne ptr %48, null, !dbg !89
  br i1 %49, label %50, label %56, !dbg !89

50:                                               ; preds = %47
    #dbg_declare(ptr %8, !91, !DIExpression(), !93)
  %51 = load ptr, ptr %2, align 8, !dbg !94
  %52 = getelementptr inbounds nuw %struct.node, ptr %51, i32 0, i32 1, !dbg !95
  %53 = load ptr, ptr %52, align 8, !dbg !95
  store ptr %53, ptr %8, align 8, !dbg !93
  %54 = load ptr, ptr %2, align 8, !dbg !96
  call void @free(ptr noundef %54) #8, !dbg !97
  %55 = load ptr, ptr %8, align 8, !dbg !98
  store ptr %55, ptr %2, align 8, !dbg !99
  br label %47, !dbg !89, !llvm.loop !100

56:                                               ; preds = %47
    #dbg_declare(ptr %9, !102, !DIExpression(), !104)
  %57 = call noalias ptr @calloc(i64 noundef 64, i64 noundef 1) #9, !dbg !105
  store ptr %57, ptr %9, align 8, !dbg !104
  %58 = load ptr, ptr %9, align 8, !dbg !106
  call void @llvm.memset.p0.i64(ptr align 1 %58, i8 120, i64 10, i1 false), !dbg !107
  %59 = load ptr, ptr %9, align 8, !dbg !108
  %60 = getelementptr inbounds i8, ptr %59, i64 10, !dbg !109
  %61 = call ptr @strcpy(ptr noundef %60, ptr noundef @.str) #8, !dbg !110
  %62 = load i64, ptr %5, align 8, !dbg !111
  %63 = load ptr, ptr %9, align 8, !dbg !112
  %64 = load ptr, ptr %9, align 8, !dbg !113
  %65 = call i64 @strlen(ptr noundef %64) #10, !dbg !114
  %66 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %62, ptr noundef %63, i64 noundef %65), !dbg !115
  %67 = load ptr, ptr %9, align 8, !dbg !116
  call void @free(ptr noundef %67) #8, !dbg !117
  ret i32 0, !dbg !118
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #1

; Function Attrs: nounwind
declare void @free(ptr noundef) #2

; Function Attrs: nounwind allocsize(0,1)
declare noalias ptr @calloc(i64 noundef, i64 noundef) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nounwind
declare ptr @strcpy(ptr noundef, ptr noundef) #2

declare i32 @printf(ptr noundef, ...) #5

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #6

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0,1) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind allocsize(0) }
attributes #8 = { nounwind }
attributes #9 = { nounwind allocsize(0,1) }
attributes #10 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/heap.c", directory: ".", checksumkind: CSK_MD5, checksum: "2ac0cce9614aee6c7706b33a894d6063")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 12)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !22, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "head", scope: !21, file: !2, line: 6, type: !27)
!27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !28, size: 64)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !2, line: 4, size: 128, elements: !29)
!29 = !{!30, !31}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !28, file: !2, line: 4, baseType: !24, size: 32)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !28, file: !2, line: 4, baseType: !27, size: 64, offset: 64)
!32 = !DILocation(line: 6, column: 16, scope: !21)
!33 = !DILocalVariable(name: "i", scope: !34, file: !2, line: 7, type: !24)
!34 = distinct !DILexicalBlock(scope: !21, file: !2, line: 7, column: 3)
!35 = !DILocation(line: 7, column: 12, scope: !34)
!36 = !DILocation(line: 7, column: 8, scope: !34)
!37 = !DILocation(line: 7, column: 19, scope: !38)
!38 = distinct !DILexicalBlock(scope: !34, file: !2, line: 7, column: 3)
!39 = !DILocation(line: 7, column: 21, scope: !38)
!40 = !DILocation(line: 7, column: 3, scope: !34)
!41 = !DILocalVariable(name: "n", scope: !42, file: !2, line: 8, type: !27)
!42 = distinct !DILexicalBlock(scope: !38, file: !2, line: 7, column: 32)
!43 = !DILocation(line: 8, column: 18, scope: !42)
!44 = !DILocation(line: 8, column: 22, scope: !42)
!45 = !DILocation(line: 9, column: 12, scope: !42)
!46 = !DILocation(line: 9, column: 14, scope: !42)
!47 = !DILocation(line: 9, column: 18, scope: !42)
!48 = !DILocation(line: 9, column: 5, scope: !42)
!49 = !DILocation(line: 9, column: 8, scope: !42)
!50 = !DILocation(line: 9, column: 10, scope: !42)
!51 = !DILocation(line: 10, column: 15, scope: !42)
!52 = !DILocation(line: 10, column: 5, scope: !42)
!53 = !DILocation(line: 10, column: 8, scope: !42)
!54 = !DILocation(line: 10, column: 13, scope: !42)
!55 = !DILocation(line: 11, column: 12, scope: !42)
!56 = !DILocation(line: 11, column: 10, scope: !42)
!57 = !DILocation(line: 12, column: 3, scope: !42)
!58 = !DILocation(line: 7, column: 28, scope: !38)
!59 = !DILocation(line: 7, column: 3, scope: !38)
!60 = distinct !{!60, !40, !61, !62}
!61 = !DILocation(line: 12, column: 3, scope: !34)
!62 = !{!"llvm.loop.mustprogress"}
!63 = !DILocalVariable(name: "s", scope: !21, file: !2, line: 13, type: !64)
!64 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!65 = !DILocation(line: 13, column: 8, scope: !21)
!66 = !DILocalVariable(name: "cnt", scope: !21, file: !2, line: 13, type: !24)
!67 = !DILocation(line: 13, column: 19, scope: !21)
!68 = !DILocalVariable(name: "n", scope: !69, file: !2, line: 14, type: !27)
!69 = distinct !DILexicalBlock(scope: !21, file: !2, line: 14, column: 3)
!70 = !DILocation(line: 14, column: 21, scope: !69)
!71 = !DILocation(line: 14, column: 25, scope: !69)
!72 = !DILocation(line: 14, column: 8, scope: !69)
!73 = !DILocation(line: 14, column: 31, scope: !74)
!74 = distinct !DILexicalBlock(scope: !69, file: !2, line: 14, column: 3)
!75 = !DILocation(line: 14, column: 3, scope: !69)
!76 = !DILocation(line: 14, column: 54, scope: !77)
!77 = distinct !DILexicalBlock(scope: !74, file: !2, line: 14, column: 47)
!78 = !DILocation(line: 14, column: 57, scope: !77)
!79 = !DILocation(line: 14, column: 61, scope: !77)
!80 = !DILocation(line: 14, column: 59, scope: !77)
!81 = !DILocation(line: 14, column: 51, scope: !77)
!82 = !DILocation(line: 14, column: 68, scope: !77)
!83 = !DILocation(line: 14, column: 38, scope: !74)
!84 = !DILocation(line: 14, column: 41, scope: !74)
!85 = !DILocation(line: 14, column: 36, scope: !74)
!86 = !DILocation(line: 14, column: 3, scope: !74)
!87 = distinct !{!87, !75, !88, !62}
!88 = !DILocation(line: 14, column: 68, scope: !69)
!89 = !DILocation(line: 15, column: 3, scope: !21)
!90 = !DILocation(line: 15, column: 10, scope: !21)
!91 = !DILocalVariable(name: "n", scope: !92, file: !2, line: 15, type: !27)
!92 = distinct !DILexicalBlock(scope: !21, file: !2, line: 15, column: 16)
!93 = !DILocation(line: 15, column: 31, scope: !92)
!94 = !DILocation(line: 15, column: 35, scope: !92)
!95 = !DILocation(line: 15, column: 41, scope: !92)
!96 = !DILocation(line: 15, column: 52, scope: !92)
!97 = !DILocation(line: 15, column: 47, scope: !92)
!98 = !DILocation(line: 15, column: 66, scope: !92)
!99 = !DILocation(line: 15, column: 64, scope: !92)
!100 = distinct !{!100, !89, !101, !62}
!101 = !DILocation(line: 15, column: 69, scope: !21)
!102 = !DILocalVariable(name: "buf", scope: !21, file: !2, line: 16, type: !103)
!103 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!104 = !DILocation(line: 16, column: 9, scope: !21)
!105 = !DILocation(line: 16, column: 15, scope: !21)
!106 = !DILocation(line: 17, column: 10, scope: !21)
!107 = !DILocation(line: 17, column: 3, scope: !21)
!108 = !DILocation(line: 18, column: 10, scope: !21)
!109 = !DILocation(line: 18, column: 14, scope: !21)
!110 = !DILocation(line: 18, column: 3, scope: !21)
!111 = !DILocation(line: 19, column: 26, scope: !21)
!112 = !DILocation(line: 19, column: 29, scope: !21)
!113 = !DILocation(line: 19, column: 41, scope: !21)
!114 = !DILocation(line: 19, column: 34, scope: !21)
!115 = !DILocation(line: 19, column: 3, scope: !21)
!116 = !DILocation(line: 20, column: 8, scope: !21)
!117 = !DILocation(line: 20, column: 3, scope: !21)
!118 = !DILocation(line: 21, column: 3, scope: !21)
