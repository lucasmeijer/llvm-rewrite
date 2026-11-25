; @source: tests/e2e/src/memory/heap.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/heap.c'
source_filename = "tests/e2e/src/memory/heap.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.node = type { i32, ptr }

@.str = private unnamed_addr constant [6 x i8] c"-tail\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [12 x i8] c"%ld %s %zu\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #8, !dbg !50
    #dbg_declare(ptr %2, !30, !DIExpression(), !51)
  store ptr null, ptr %2, align 8, !dbg !52, !tbaa !53
  call void @llvm.lifetime.start.p0(ptr %3) #8, !dbg !56
    #dbg_declare(ptr %3, !36, !DIExpression(), !57)
  store i32 0, ptr %3, align 4, !dbg !58, !tbaa !59
  br label %10, !dbg !56

10:                                               ; preds = %25, %0
  %11 = load i32, ptr %3, align 4, !dbg !60, !tbaa !59
  %12 = icmp slt i32 %11, 50, !dbg !61
  br i1 %12, label %14, label %13, !dbg !62

13:                                               ; preds = %10
  call void @llvm.lifetime.end.p0(ptr %3) #8, !dbg !63
  br label %28

14:                                               ; preds = %10
  call void @llvm.lifetime.start.p0(ptr %4) #8, !dbg !64
    #dbg_declare(ptr %4, !38, !DIExpression(), !65)
  %15 = call noalias ptr @malloc(i64 noundef 16) #9, !dbg !66
  store ptr %15, ptr %4, align 8, !dbg !67, !tbaa !53
  %16 = load i32, ptr %3, align 4, !dbg !68, !tbaa !59
  %17 = mul nsw i32 %16, 7, !dbg !69
  %18 = srem i32 %17, 13, !dbg !70
  %19 = load ptr, ptr %4, align 8, !dbg !71, !tbaa !53
  %20 = getelementptr inbounds nuw %struct.node, ptr %19, i32 0, i32 0, !dbg !72
  store i32 %18, ptr %20, align 8, !dbg !73, !tbaa !74
  %21 = load ptr, ptr %2, align 8, !dbg !76, !tbaa !53
  %22 = load ptr, ptr %4, align 8, !dbg !77, !tbaa !53
  %23 = getelementptr inbounds nuw %struct.node, ptr %22, i32 0, i32 1, !dbg !78
  store ptr %21, ptr %23, align 8, !dbg !79, !tbaa !80
  %24 = load ptr, ptr %4, align 8, !dbg !81, !tbaa !53
  store ptr %24, ptr %2, align 8, !dbg !82, !tbaa !53
  call void @llvm.lifetime.end.p0(ptr %4) #8, !dbg !83
  br label %25, !dbg !84

25:                                               ; preds = %14
  %26 = load i32, ptr %3, align 4, !dbg !85, !tbaa !59
  %27 = add nsw i32 %26, 1, !dbg !86
  store i32 %27, ptr %3, align 4, !dbg !87, !tbaa !59
  br label %10, !dbg !63, !llvm.loop !88

28:                                               ; preds = %13
  call void @llvm.lifetime.start.p0(ptr %5) #8, !dbg !92
    #dbg_declare(ptr %5, !41, !DIExpression(), !93)
  store i64 0, ptr %5, align 8, !dbg !94, !tbaa !95
  call void @llvm.lifetime.start.p0(ptr %6) #8, !dbg !97
    #dbg_declare(ptr %6, !43, !DIExpression(), !98)
  store i32 0, ptr %6, align 4, !dbg !99, !tbaa !59
  call void @llvm.lifetime.start.p0(ptr %7) #8, !dbg !100
    #dbg_declare(ptr %7, !44, !DIExpression(), !101)
  %29 = load ptr, ptr %2, align 8, !dbg !102, !tbaa !53
  store ptr %29, ptr %7, align 8, !dbg !103, !tbaa !53
  br label %30, !dbg !100

30:                                               ; preds = %44, %28
  %31 = load ptr, ptr %7, align 8, !dbg !104, !tbaa !53
  %32 = icmp ne ptr %31, null, !dbg !106
  br i1 %32, label %34, label %33, !dbg !107

33:                                               ; preds = %30
  call void @llvm.lifetime.end.p0(ptr %7) #8, !dbg !108
  br label %48

34:                                               ; preds = %30
  %35 = load ptr, ptr %7, align 8, !dbg !109, !tbaa !53
  %36 = getelementptr inbounds nuw %struct.node, ptr %35, i32 0, i32 0, !dbg !111
  %37 = load i32, ptr %36, align 8, !dbg !111, !tbaa !74
  %38 = load i32, ptr %6, align 4, !dbg !112, !tbaa !59
  %39 = add nsw i32 %38, 1, !dbg !113
  store i32 %39, ptr %6, align 4, !dbg !114, !tbaa !59
  %40 = mul nsw i32 %37, %39, !dbg !115
  %41 = sext i32 %40 to i64, !dbg !109
  %42 = load i64, ptr %5, align 8, !dbg !116, !tbaa !95
  %43 = add nsw i64 %42, %41, !dbg !117
  store i64 %43, ptr %5, align 8, !dbg !118, !tbaa !95
  br label %44, !dbg !119

44:                                               ; preds = %34
  %45 = load ptr, ptr %7, align 8, !dbg !120, !tbaa !53
  %46 = getelementptr inbounds nuw %struct.node, ptr %45, i32 0, i32 1, !dbg !121
  %47 = load ptr, ptr %46, align 8, !dbg !122, !tbaa !80
  store ptr %47, ptr %7, align 8, !dbg !123, !tbaa !53
  br label %30, !dbg !108, !llvm.loop !124

48:                                               ; preds = %33
  br label %49, !dbg !127

49:                                               ; preds = %52, %48
  %50 = load ptr, ptr %2, align 8, !dbg !128, !tbaa !53
  %51 = icmp ne ptr %50, null, !dbg !129
  br i1 %51, label %52, label %58, !dbg !130

52:                                               ; preds = %49
  call void @llvm.lifetime.start.p0(ptr %8) #8, !dbg !131
    #dbg_declare(ptr %8, !46, !DIExpression(), !132)
  %53 = load ptr, ptr %2, align 8, !dbg !133, !tbaa !53
  %54 = getelementptr inbounds nuw %struct.node, ptr %53, i32 0, i32 1, !dbg !134
  %55 = load ptr, ptr %54, align 8, !dbg !135, !tbaa !80
  store ptr %55, ptr %8, align 8, !dbg !136, !tbaa !53
  %56 = load ptr, ptr %2, align 8, !dbg !137, !tbaa !53
  call void @free(ptr noundef %56) #8, !dbg !138
  %57 = load ptr, ptr %8, align 8, !dbg !139, !tbaa !53
  store ptr %57, ptr %2, align 8, !dbg !140, !tbaa !53
  call void @llvm.lifetime.end.p0(ptr %8) #8, !dbg !141
  br label %49, !dbg !127, !llvm.loop !142

58:                                               ; preds = %49
  call void @llvm.lifetime.start.p0(ptr %9) #8, !dbg !143
    #dbg_declare(ptr %9, !48, !DIExpression(), !144)
  %59 = call noalias ptr @calloc(i64 noundef 64, i64 noundef 1) #10, !dbg !145
  store ptr %59, ptr %9, align 8, !dbg !146, !tbaa !147
  %60 = load ptr, ptr %9, align 8, !dbg !149, !tbaa !147
  call void @llvm.memset.p0.i64(ptr align 1 %60, i8 120, i64 10, i1 false), !dbg !150
  %61 = load ptr, ptr %9, align 8, !dbg !151, !tbaa !147
  %62 = getelementptr inbounds i8, ptr %61, i64 10, !dbg !152
  %63 = call ptr @strcpy(ptr noundef %62, ptr noundef @.str) #8, !dbg !153
  %64 = load i64, ptr %5, align 8, !dbg !154, !tbaa !95
  %65 = load ptr, ptr %9, align 8, !dbg !155, !tbaa !147
  %66 = load ptr, ptr %9, align 8, !dbg !156, !tbaa !147
  %67 = call i64 @strlen(ptr noundef %66) #11, !dbg !157
  %68 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %64, ptr noundef %65, i64 noundef %67), !dbg !158
  %69 = load ptr, ptr %9, align 8, !dbg !159, !tbaa !147
  call void @free(ptr noundef %69) #8, !dbg !160
  call void @llvm.lifetime.end.p0(ptr %9) #8, !dbg !161
  call void @llvm.lifetime.end.p0(ptr %6) #8, !dbg !161
  call void @llvm.lifetime.end.p0(ptr %5) #8, !dbg !161
  call void @llvm.lifetime.end.p0(ptr %2) #8, !dbg !161
  ret i32 0, !dbg !162
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind allocsize(0)
declare !dbg !163 noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !171 void @free(ptr noundef) #3

; Function Attrs: nounwind allocsize(0,1)
declare !dbg !174 noalias ptr @calloc(i64 noundef, i64 noundef) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nounwind
declare !dbg !177 ptr @strcpy(ptr noundef, ptr noundef) #3

declare !dbg !185 i32 @printf(ptr noundef, ...) #6

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !189 i64 @strlen(ptr noundef) #7

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind allocsize(0,1) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nounwind }
attributes #9 = { nounwind allocsize(0) }
attributes #10 = { nounwind allocsize(0,1) }
attributes #11 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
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
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !26, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !36, !38, !41, !43, !44, !46, !48}
!30 = !DILocalVariable(name: "head", scope: !25, file: !2, line: 6, type: !31)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!32 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !2, line: 4, size: 128, elements: !33)
!33 = !{!34, !35}
!34 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !32, file: !2, line: 4, baseType: !28, size: 32)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !32, file: !2, line: 4, baseType: !31, size: 64, offset: 64)
!36 = !DILocalVariable(name: "i", scope: !37, file: !2, line: 7, type: !28)
!37 = distinct !DILexicalBlock(scope: !25, file: !2, line: 7, column: 3)
!38 = !DILocalVariable(name: "n", scope: !39, file: !2, line: 8, type: !31)
!39 = distinct !DILexicalBlock(scope: !40, file: !2, line: 7, column: 32)
!40 = distinct !DILexicalBlock(scope: !37, file: !2, line: 7, column: 3)
!41 = !DILocalVariable(name: "s", scope: !25, file: !2, line: 13, type: !42)
!42 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!43 = !DILocalVariable(name: "cnt", scope: !25, file: !2, line: 13, type: !28)
!44 = !DILocalVariable(name: "n", scope: !45, file: !2, line: 14, type: !31)
!45 = distinct !DILexicalBlock(scope: !25, file: !2, line: 14, column: 3)
!46 = !DILocalVariable(name: "n", scope: !47, file: !2, line: 15, type: !31)
!47 = distinct !DILexicalBlock(scope: !25, file: !2, line: 15, column: 16)
!48 = !DILocalVariable(name: "buf", scope: !25, file: !2, line: 16, type: !49)
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!50 = !DILocation(line: 6, column: 3, scope: !25)
!51 = !DILocation(line: 6, column: 16, scope: !25)
!52 = !DILocation(line: 6, column: 16, scope: !25, atomGroup: 1, atomRank: 1)
!53 = !{!54, !54, i64 0}
!54 = !{!"p1 _ZTS4node", !55, i64 0}
!55 = !{!"any pointer", !23, i64 0}
!56 = !DILocation(line: 7, column: 8, scope: !37)
!57 = !DILocation(line: 7, column: 12, scope: !37)
!58 = !DILocation(line: 7, column: 12, scope: !37, atomGroup: 2, atomRank: 1)
!59 = !{!22, !22, i64 0}
!60 = !DILocation(line: 7, column: 19, scope: !40)
!61 = !DILocation(line: 7, column: 21, scope: !40, atomGroup: 3, atomRank: 1)
!62 = !DILocation(line: 7, column: 3, scope: !37, atomGroup: 4, atomRank: 1)
!63 = !DILocation(line: 7, column: 3, scope: !40)
!64 = !DILocation(line: 8, column: 5, scope: !39)
!65 = !DILocation(line: 8, column: 18, scope: !39)
!66 = !DILocation(line: 8, column: 22, scope: !39, atomGroup: 5, atomRank: 2)
!67 = !DILocation(line: 8, column: 18, scope: !39, atomGroup: 5, atomRank: 1)
!68 = !DILocation(line: 9, column: 12, scope: !39)
!69 = !DILocation(line: 9, column: 14, scope: !39)
!70 = !DILocation(line: 9, column: 18, scope: !39, atomGroup: 6, atomRank: 2)
!71 = !DILocation(line: 9, column: 5, scope: !39)
!72 = !DILocation(line: 9, column: 8, scope: !39)
!73 = !DILocation(line: 9, column: 10, scope: !39, atomGroup: 6, atomRank: 1)
!74 = !{!75, !22, i64 0}
!75 = !{!"node", !22, i64 0, !54, i64 8}
!76 = !DILocation(line: 10, column: 15, scope: !39, atomGroup: 7, atomRank: 2)
!77 = !DILocation(line: 10, column: 5, scope: !39)
!78 = !DILocation(line: 10, column: 8, scope: !39)
!79 = !DILocation(line: 10, column: 13, scope: !39, atomGroup: 7, atomRank: 1)
!80 = !{!75, !54, i64 8}
!81 = !DILocation(line: 11, column: 12, scope: !39, atomGroup: 8, atomRank: 2)
!82 = !DILocation(line: 11, column: 10, scope: !39, atomGroup: 8, atomRank: 1)
!83 = !DILocation(line: 12, column: 3, scope: !40)
!84 = !DILocation(line: 12, column: 3, scope: !39, atomGroup: 10, atomRank: 1)
!85 = !DILocation(line: 7, column: 28, scope: !40)
!86 = !DILocation(line: 7, column: 28, scope: !40, atomGroup: 9, atomRank: 2)
!87 = !DILocation(line: 7, column: 28, scope: !40, atomGroup: 9, atomRank: 1)
!88 = distinct !{!88, !89, !90, !91}
!89 = !DILocation(line: 7, column: 3, scope: !37)
!90 = !DILocation(line: 12, column: 3, scope: !37)
!91 = !{!"llvm.loop.mustprogress"}
!92 = !DILocation(line: 13, column: 3, scope: !25)
!93 = !DILocation(line: 13, column: 8, scope: !25)
!94 = !DILocation(line: 13, column: 8, scope: !25, atomGroup: 11, atomRank: 1)
!95 = !{!96, !96, i64 0}
!96 = !{!"long", !23, i64 0}
!97 = !DILocation(line: 13, column: 15, scope: !25)
!98 = !DILocation(line: 13, column: 19, scope: !25)
!99 = !DILocation(line: 13, column: 19, scope: !25, atomGroup: 12, atomRank: 1)
!100 = !DILocation(line: 14, column: 8, scope: !45)
!101 = !DILocation(line: 14, column: 21, scope: !45)
!102 = !DILocation(line: 14, column: 25, scope: !45, atomGroup: 13, atomRank: 2)
!103 = !DILocation(line: 14, column: 21, scope: !45, atomGroup: 13, atomRank: 1)
!104 = !DILocation(line: 14, column: 31, scope: !105)
!105 = distinct !DILexicalBlock(scope: !45, file: !2, line: 14, column: 3)
!106 = !DILocation(line: 14, column: 3, scope: !45, atomGroup: 14, atomRank: 1)
!107 = !DILocation(line: 14, column: 3, scope: !45, atomGroup: 15, atomRank: 1)
!108 = !DILocation(line: 14, column: 3, scope: !105)
!109 = !DILocation(line: 14, column: 54, scope: !110)
!110 = distinct !DILexicalBlock(scope: !105, file: !2, line: 14, column: 47)
!111 = !DILocation(line: 14, column: 57, scope: !110)
!112 = !DILocation(line: 14, column: 61, scope: !110)
!113 = !DILocation(line: 14, column: 61, scope: !110, atomGroup: 17, atomRank: 2)
!114 = !DILocation(line: 14, column: 61, scope: !110, atomGroup: 17, atomRank: 1)
!115 = !DILocation(line: 14, column: 59, scope: !110)
!116 = !DILocation(line: 14, column: 51, scope: !110)
!117 = !DILocation(line: 14, column: 51, scope: !110, atomGroup: 16, atomRank: 2)
!118 = !DILocation(line: 14, column: 51, scope: !110, atomGroup: 16, atomRank: 1)
!119 = !DILocation(line: 14, column: 68, scope: !110, atomGroup: 19, atomRank: 1)
!120 = !DILocation(line: 14, column: 38, scope: !105)
!121 = !DILocation(line: 14, column: 41, scope: !105)
!122 = !DILocation(line: 14, column: 41, scope: !105, atomGroup: 18, atomRank: 2)
!123 = !DILocation(line: 14, column: 36, scope: !105, atomGroup: 18, atomRank: 1)
!124 = distinct !{!124, !125, !126, !91}
!125 = !DILocation(line: 14, column: 3, scope: !45)
!126 = !DILocation(line: 14, column: 68, scope: !45)
!127 = !DILocation(line: 15, column: 3, scope: !25)
!128 = !DILocation(line: 15, column: 10, scope: !25)
!129 = !DILocation(line: 15, column: 3, scope: !25, atomGroup: 20, atomRank: 1)
!130 = !DILocation(line: 15, column: 3, scope: !25, atomGroup: 21, atomRank: 1)
!131 = !DILocation(line: 15, column: 18, scope: !47)
!132 = !DILocation(line: 15, column: 31, scope: !47)
!133 = !DILocation(line: 15, column: 35, scope: !47)
!134 = !DILocation(line: 15, column: 41, scope: !47)
!135 = !DILocation(line: 15, column: 41, scope: !47, atomGroup: 22, atomRank: 2)
!136 = !DILocation(line: 15, column: 31, scope: !47, atomGroup: 22, atomRank: 1)
!137 = !DILocation(line: 15, column: 52, scope: !47)
!138 = !DILocation(line: 15, column: 47, scope: !47)
!139 = !DILocation(line: 15, column: 66, scope: !47, atomGroup: 23, atomRank: 2)
!140 = !DILocation(line: 15, column: 64, scope: !47, atomGroup: 23, atomRank: 1)
!141 = !DILocation(line: 15, column: 69, scope: !25)
!142 = distinct !{!142, !127, !141, !91}
!143 = !DILocation(line: 16, column: 3, scope: !25)
!144 = !DILocation(line: 16, column: 9, scope: !25)
!145 = !DILocation(line: 16, column: 15, scope: !25, atomGroup: 24, atomRank: 2)
!146 = !DILocation(line: 16, column: 9, scope: !25, atomGroup: 24, atomRank: 1)
!147 = !{!148, !148, i64 0}
!148 = !{!"p1 omnipotent char", !55, i64 0}
!149 = !DILocation(line: 17, column: 10, scope: !25)
!150 = !DILocation(line: 17, column: 3, scope: !25, atomGroup: 25, atomRank: 1)
!151 = !DILocation(line: 18, column: 10, scope: !25)
!152 = !DILocation(line: 18, column: 14, scope: !25)
!153 = !DILocation(line: 18, column: 3, scope: !25)
!154 = !DILocation(line: 19, column: 26, scope: !25)
!155 = !DILocation(line: 19, column: 29, scope: !25)
!156 = !DILocation(line: 19, column: 41, scope: !25)
!157 = !DILocation(line: 19, column: 34, scope: !25)
!158 = !DILocation(line: 19, column: 3, scope: !25)
!159 = !DILocation(line: 20, column: 8, scope: !25)
!160 = !DILocation(line: 20, column: 3, scope: !25)
!161 = !DILocation(line: 22, column: 1, scope: !25)
!162 = !DILocation(line: 21, column: 3, scope: !25, atomGroup: 27, atomRank: 1)
!163 = !DISubprogram(name: "malloc", scope: !164, file: !164, line: 676, type: !165, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!164 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!165 = !DISubroutineType(types: !166)
!166 = !{!167, !168}
!167 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!168 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !169, line: 18, baseType: !170)
!169 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!170 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!171 = !DISubprogram(name: "free", scope: !164, file: !164, line: 691, type: !172, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!172 = !DISubroutineType(types: !173)
!173 = !{null, !167}
!174 = !DISubprogram(name: "calloc", scope: !164, file: !164, line: 679, type: !175, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!175 = !DISubroutineType(types: !176)
!176 = !{!167, !168, !168}
!177 = !DISubprogram(name: "strcpy", scope: !178, file: !178, line: 156, type: !179, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!178 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!179 = !DISubroutineType(types: !180)
!180 = !{!49, !181, !182}
!181 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !49)
!182 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !183)
!183 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !184, size: 64)
!184 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!185 = !DISubprogram(name: "printf", scope: !186, file: !186, line: 370, type: !187, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!186 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!187 = !DISubroutineType(types: !188)
!188 = !{!28, !182, null}
!189 = !DISubprogram(name: "strlen", scope: !178, file: !178, line: 439, type: !190, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!190 = !DISubroutineType(types: !191)
!191 = !{!170, !183}
