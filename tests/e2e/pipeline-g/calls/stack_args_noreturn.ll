; @source: tests/e2e/src/calls/stack_args_noreturn.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/stack_args_noreturn.c'
source_filename = "tests/e2e/src/calls/stack_args_noreturn.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [8 x i8] c"%d %lu\0A\00", align 1, !dbg !0
@seed = dso_local global i64 81985529216486895, align 8, !dbg !7
@stdout = external global ptr, align 8

; Function Attrs: noinline nounwind uwtable
define dso_local void @show(i32 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8) #0 !dbg !26 {
  %10 = alloca i32, align 4
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca [8 x i64], align 16
  %20 = alloca i64, align 8
  %21 = alloca i32, align 4
  store i32 %0, ptr %10, align 4, !tbaa !45
    #dbg_declare(ptr %10, !31, !DIExpression(), !46)
  store i64 %1, ptr %11, align 8, !tbaa !47
    #dbg_declare(ptr %11, !32, !DIExpression(), !49)
  store i64 %2, ptr %12, align 8, !tbaa !47
    #dbg_declare(ptr %12, !33, !DIExpression(), !50)
  store i64 %3, ptr %13, align 8, !tbaa !47
    #dbg_declare(ptr %13, !34, !DIExpression(), !51)
  store i64 %4, ptr %14, align 8, !tbaa !47
    #dbg_declare(ptr %14, !35, !DIExpression(), !52)
  store i64 %5, ptr %15, align 8, !tbaa !47
    #dbg_declare(ptr %15, !36, !DIExpression(), !53)
  store i64 %6, ptr %16, align 8, !tbaa !47
    #dbg_declare(ptr %16, !37, !DIExpression(), !54)
  store i64 %7, ptr %17, align 8, !tbaa !47
    #dbg_declare(ptr %17, !38, !DIExpression(), !55)
  store i64 %8, ptr %18, align 8, !tbaa !47
    #dbg_declare(ptr %18, !39, !DIExpression(), !56)
  call void @llvm.lifetime.start.p0(ptr %19) #5, !dbg !57
    #dbg_declare(ptr %19, !40, !DIExpression(), !58)
  %22 = load i64, ptr %11, align 8, !dbg !59, !tbaa !47
  store i64 %22, ptr %19, align 8, !dbg !60, !tbaa !47
  %23 = getelementptr inbounds i64, ptr %19, i64 1, !dbg !61
  %24 = load i64, ptr %12, align 8, !dbg !62, !tbaa !47
  store i64 %24, ptr %23, align 8, !dbg !60, !tbaa !47
  %25 = getelementptr inbounds i64, ptr %19, i64 2, !dbg !61
  %26 = load i64, ptr %13, align 8, !dbg !63, !tbaa !47
  store i64 %26, ptr %25, align 8, !dbg !60, !tbaa !47
  %27 = getelementptr inbounds i64, ptr %19, i64 3, !dbg !61
  %28 = load i64, ptr %14, align 8, !dbg !64, !tbaa !47
  store i64 %28, ptr %27, align 8, !dbg !60, !tbaa !47
  %29 = getelementptr inbounds i64, ptr %19, i64 4, !dbg !61
  %30 = load i64, ptr %15, align 8, !dbg !65, !tbaa !47
  store i64 %30, ptr %29, align 8, !dbg !60, !tbaa !47
  %31 = getelementptr inbounds i64, ptr %19, i64 5, !dbg !61
  %32 = load i64, ptr %16, align 8, !dbg !66, !tbaa !47
  store i64 %32, ptr %31, align 8, !dbg !60, !tbaa !47
  %33 = getelementptr inbounds i64, ptr %19, i64 6, !dbg !61
  %34 = load i64, ptr %17, align 8, !dbg !67, !tbaa !47
  store i64 %34, ptr %33, align 8, !dbg !60, !tbaa !47
  %35 = getelementptr inbounds i64, ptr %19, i64 7, !dbg !61
  %36 = load i64, ptr %18, align 8, !dbg !68, !tbaa !47
  store i64 %36, ptr %35, align 8, !dbg !60, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %20) #5, !dbg !69
    #dbg_declare(ptr %20, !42, !DIExpression(), !70)
  store i64 0, ptr %20, align 8, !dbg !71, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %21) #5, !dbg !72
    #dbg_declare(ptr %21, !43, !DIExpression(), !73)
  store i32 0, ptr %21, align 4, !dbg !74, !tbaa !45
  br label %37, !dbg !72

37:                                               ; preds = %55, %9
  %38 = load i32, ptr %21, align 4, !dbg !75, !tbaa !45
  %39 = load i32, ptr %10, align 4, !dbg !77, !tbaa !45
  %40 = icmp slt i32 %38, %39, !dbg !78
  br i1 %40, label %41, label %44, !dbg !79

41:                                               ; preds = %37
  %42 = load i32, ptr %21, align 4, !dbg !80, !tbaa !45
  %43 = icmp slt i32 %42, 8, !dbg !81
  br label %44

44:                                               ; preds = %41, %37
  %45 = phi i1 [ false, %37 ], [ %43, %41 ], !dbg !82
  br i1 %45, label %47, label %46, !dbg !83

46:                                               ; preds = %44
  call void @llvm.lifetime.end.p0(ptr %21) #5, !dbg !84
  br label %58

47:                                               ; preds = %44
  %48 = load i64, ptr %20, align 8, !dbg !85, !tbaa !47
  %49 = mul i64 %48, 31, !dbg !86
  %50 = load i32, ptr %21, align 4, !dbg !87, !tbaa !45
  %51 = sext i32 %50 to i64, !dbg !88
  %52 = getelementptr inbounds [8 x i64], ptr %19, i64 0, i64 %51, !dbg !88
  %53 = load i64, ptr %52, align 8, !dbg !88, !tbaa !47
  %54 = add i64 %49, %53, !dbg !89
  store i64 %54, ptr %20, align 8, !dbg !90, !tbaa !47
  br label %55, !dbg !91

55:                                               ; preds = %47
  %56 = load i32, ptr %21, align 4, !dbg !92, !tbaa !45
  %57 = add nsw i32 %56, 1, !dbg !93
  store i32 %57, ptr %21, align 4, !dbg !94, !tbaa !45
  br label %37, !dbg !84, !llvm.loop !95

58:                                               ; preds = %46
  %59 = load i32, ptr %10, align 4, !dbg !99, !tbaa !45
  %60 = load i64, ptr %20, align 8, !dbg !100, !tbaa !47
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %59, i64 noundef %60), !dbg !101
  call void @llvm.lifetime.end.p0(ptr %20) #5, !dbg !102
  call void @llvm.lifetime.end.p0(ptr %19) #5, !dbg !102
  ret void, !dbg !103
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !104 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #3 !dbg !111 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !117
    #dbg_declare(ptr %2, !115, !DIExpression(), !118)
  %4 = load volatile i64, ptr @seed, align 8, !dbg !119, !tbaa !47
  store i64 %4, ptr %2, align 8, !dbg !120, !tbaa !47
  call void @show(i32 noundef 6, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 0, i64 noundef 0), !dbg !121
  %5 = load i64, ptr %2, align 8, !dbg !122, !tbaa !47
  call void @show(i32 noundef 7, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %5, i64 noundef 0), !dbg !123
  %6 = load i64, ptr %2, align 8, !dbg !124, !tbaa !47
  call void @show(i32 noundef 8, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %6), !dbg !125
  %7 = load i64, ptr %2, align 8, !dbg !126, !tbaa !47
  %8 = load i64, ptr %2, align 8, !dbg !127, !tbaa !47
  %9 = load i64, ptr %2, align 8, !dbg !128, !tbaa !47
  %10 = load i64, ptr %2, align 8, !dbg !129, !tbaa !47
  %11 = load i64, ptr %2, align 8, !dbg !130, !tbaa !47
  %12 = load i64, ptr %2, align 8, !dbg !131, !tbaa !47
  %13 = load i64, ptr %2, align 8, !dbg !132, !tbaa !47
  %14 = load i64, ptr %2, align 8, !dbg !133, !tbaa !47
  call void @show(i32 noundef 8, i64 noundef %7, i64 noundef %8, i64 noundef %9, i64 noundef %10, i64 noundef %11, i64 noundef %12, i64 noundef %13, i64 noundef %14), !dbg !134
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !135
    #dbg_declare(ptr %3, !116, !DIExpression(), !136)
  %15 = load volatile i64, ptr @seed, align 8, !dbg !137, !tbaa !47
  %16 = add nsw i64 %15, 42, !dbg !138
  store i64 %16, ptr %3, align 8, !dbg !139, !tbaa !47
  %17 = load i64, ptr %3, align 8, !dbg !140, !tbaa !47
  %18 = load i64, ptr %3, align 8, !dbg !141, !tbaa !47
  %19 = add nsw i64 %18, 1, !dbg !142
  %20 = load i64, ptr %3, align 8, !dbg !143, !tbaa !47
  %21 = add nsw i64 %20, 2, !dbg !144
  call void @show(i32 noundef 8, i64 noundef %17, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef %19, i64 noundef %21), !dbg !145
  %22 = load ptr, ptr @stdout, align 8, !dbg !146, !tbaa !147
  %23 = call i32 @fflush(ptr noundef %22), !dbg !150
  call void @exit(i32 noundef 0) #6, !dbg !151
  unreachable, !dbg !151
}

declare !dbg !152 i32 @fflush(ptr noundef) #2

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #4

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { noreturn nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/stack_args_noreturn.c", directory: ".", checksumkind: CSK_MD5, checksum: "702632e6cf7281bdc60584dbf35f46c6")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 8)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "seed", scope: !9, file: !2, line: 13, type: !13, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11}
!11 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!12 = !{!0, !7}
!13 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !14)
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = !{!22, !23, i64 0}
!22 = !{!"__libc_errno", !23, i64 0}
!23 = !{!"int", !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C/C++ TBAA"}
!26 = distinct !DISubprogram(name: "show", scope: !2, file: !2, line: 6, type: !27, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !30, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{null, !29, !14, !14, !14, !14, !14, !14, !14, !14}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{!31, !32, !33, !34, !35, !36, !37, !38, !39, !40, !42, !43}
!31 = !DILocalVariable(name: "n", arg: 1, scope: !26, file: !2, line: 6, type: !29)
!32 = !DILocalVariable(name: "a", arg: 2, scope: !26, file: !2, line: 6, type: !14)
!33 = !DILocalVariable(name: "b", arg: 3, scope: !26, file: !2, line: 6, type: !14)
!34 = !DILocalVariable(name: "c", arg: 4, scope: !26, file: !2, line: 6, type: !14)
!35 = !DILocalVariable(name: "d", arg: 5, scope: !26, file: !2, line: 6, type: !14)
!36 = !DILocalVariable(name: "e", arg: 6, scope: !26, file: !2, line: 6, type: !14)
!37 = !DILocalVariable(name: "f", arg: 7, scope: !26, file: !2, line: 6, type: !14)
!38 = !DILocalVariable(name: "g", arg: 8, scope: !26, file: !2, line: 6, type: !14)
!39 = !DILocalVariable(name: "h", arg: 9, scope: !26, file: !2, line: 6, type: !14)
!40 = !DILocalVariable(name: "v", scope: !26, file: !2, line: 7, type: !41)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 512, elements: !5)
!42 = !DILocalVariable(name: "s", scope: !26, file: !2, line: 8, type: !11)
!43 = !DILocalVariable(name: "i", scope: !44, file: !2, line: 9, type: !29)
!44 = distinct !DILexicalBlock(scope: !26, file: !2, line: 9, column: 5)
!45 = !{!23, !23, i64 0}
!46 = !DILocation(line: 6, column: 41, scope: !26)
!47 = !{!48, !48, i64 0}
!48 = !{!"long", !24, i64 0}
!49 = !DILocation(line: 6, column: 49, scope: !26)
!50 = !DILocation(line: 6, column: 57, scope: !26)
!51 = !DILocation(line: 6, column: 65, scope: !26)
!52 = !DILocation(line: 6, column: 73, scope: !26)
!53 = !DILocation(line: 6, column: 81, scope: !26)
!54 = !DILocation(line: 6, column: 89, scope: !26)
!55 = !DILocation(line: 6, column: 97, scope: !26)
!56 = !DILocation(line: 6, column: 105, scope: !26)
!57 = !DILocation(line: 7, column: 5, scope: !26)
!58 = !DILocation(line: 7, column: 10, scope: !26)
!59 = !DILocation(line: 7, column: 18, scope: !26, atomGroup: 1, atomRank: 2)
!60 = !DILocation(line: 7, column: 17, scope: !26, atomGroup: 1, atomRank: 1)
!61 = !DILocation(line: 7, column: 17, scope: !26)
!62 = !DILocation(line: 7, column: 21, scope: !26, atomGroup: 1, atomRank: 2)
!63 = !DILocation(line: 7, column: 24, scope: !26, atomGroup: 1, atomRank: 2)
!64 = !DILocation(line: 7, column: 27, scope: !26, atomGroup: 1, atomRank: 2)
!65 = !DILocation(line: 7, column: 30, scope: !26, atomGroup: 1, atomRank: 2)
!66 = !DILocation(line: 7, column: 33, scope: !26, atomGroup: 1, atomRank: 2)
!67 = !DILocation(line: 7, column: 36, scope: !26, atomGroup: 1, atomRank: 2)
!68 = !DILocation(line: 7, column: 39, scope: !26, atomGroup: 1, atomRank: 2)
!69 = !DILocation(line: 8, column: 5, scope: !26)
!70 = !DILocation(line: 8, column: 19, scope: !26)
!71 = !DILocation(line: 8, column: 19, scope: !26, atomGroup: 2, atomRank: 1)
!72 = !DILocation(line: 9, column: 10, scope: !44)
!73 = !DILocation(line: 9, column: 14, scope: !44)
!74 = !DILocation(line: 9, column: 14, scope: !44, atomGroup: 3, atomRank: 1)
!75 = !DILocation(line: 9, column: 21, scope: !76)
!76 = distinct !DILexicalBlock(scope: !44, file: !2, line: 9, column: 5)
!77 = !DILocation(line: 9, column: 25, scope: !76)
!78 = !DILocation(line: 9, column: 23, scope: !76, atomGroup: 4, atomRank: 2)
!79 = !DILocation(line: 9, column: 27, scope: !76, atomGroup: 4, atomRank: 1)
!80 = !DILocation(line: 9, column: 30, scope: !76)
!81 = !DILocation(line: 9, column: 32, scope: !76)
!82 = !DILocation(line: 0, scope: !76)
!83 = !DILocation(line: 9, column: 5, scope: !44, atomGroup: 5, atomRank: 1)
!84 = !DILocation(line: 9, column: 5, scope: !76)
!85 = !DILocation(line: 9, column: 46, scope: !76)
!86 = !DILocation(line: 9, column: 48, scope: !76)
!87 = !DILocation(line: 9, column: 74, scope: !76)
!88 = !DILocation(line: 9, column: 72, scope: !76)
!89 = !DILocation(line: 9, column: 54, scope: !76, atomGroup: 6, atomRank: 2)
!90 = !DILocation(line: 9, column: 44, scope: !76, atomGroup: 6, atomRank: 1)
!91 = !DILocation(line: 9, column: 42, scope: !76, atomGroup: 8, atomRank: 1)
!92 = !DILocation(line: 9, column: 38, scope: !76)
!93 = !DILocation(line: 9, column: 38, scope: !76, atomGroup: 7, atomRank: 2)
!94 = !DILocation(line: 9, column: 38, scope: !76, atomGroup: 7, atomRank: 1)
!95 = distinct !{!95, !96, !97, !98}
!96 = !DILocation(line: 9, column: 5, scope: !44)
!97 = !DILocation(line: 9, column: 75, scope: !44)
!98 = !{!"llvm.loop.mustprogress"}
!99 = !DILocation(line: 10, column: 24, scope: !26)
!100 = !DILocation(line: 10, column: 27, scope: !26)
!101 = !DILocation(line: 10, column: 5, scope: !26)
!102 = !DILocation(line: 11, column: 1, scope: !26)
!103 = !DILocation(line: 11, column: 1, scope: !26, atomGroup: 9, atomRank: 1)
!104 = !DISubprogram(name: "printf", scope: !105, file: !105, line: 370, type: !106, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!105 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!106 = !DISubroutineType(types: !107)
!107 = !{!29, !108, null}
!108 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !109)
!109 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !110, size: 64)
!110 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!111 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !112, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !114, keyInstructions: true)
!112 = !DISubroutineType(types: !113)
!113 = !{!29}
!114 = !{!115, !116}
!115 = !DILocalVariable(name: "k", scope: !111, file: !2, line: 16, type: !14)
!116 = !DILocalVariable(name: "local", scope: !111, file: !2, line: 21, type: !14)
!117 = !DILocation(line: 16, column: 5, scope: !111)
!118 = !DILocation(line: 16, column: 10, scope: !111)
!119 = !DILocation(line: 16, column: 14, scope: !111, atomGroup: 1, atomRank: 2)
!120 = !DILocation(line: 16, column: 10, scope: !111, atomGroup: 1, atomRank: 1)
!121 = !DILocation(line: 17, column: 5, scope: !111)
!122 = !DILocation(line: 18, column: 31, scope: !111)
!123 = !DILocation(line: 18, column: 5, scope: !111)
!124 = !DILocation(line: 19, column: 34, scope: !111)
!125 = !DILocation(line: 19, column: 5, scope: !111)
!126 = !DILocation(line: 20, column: 13, scope: !111)
!127 = !DILocation(line: 20, column: 16, scope: !111)
!128 = !DILocation(line: 20, column: 19, scope: !111)
!129 = !DILocation(line: 20, column: 22, scope: !111)
!130 = !DILocation(line: 20, column: 25, scope: !111)
!131 = !DILocation(line: 20, column: 28, scope: !111)
!132 = !DILocation(line: 20, column: 31, scope: !111)
!133 = !DILocation(line: 20, column: 34, scope: !111)
!134 = !DILocation(line: 20, column: 5, scope: !111)
!135 = !DILocation(line: 21, column: 5, scope: !111)
!136 = !DILocation(line: 21, column: 10, scope: !111)
!137 = !DILocation(line: 21, column: 18, scope: !111)
!138 = !DILocation(line: 21, column: 23, scope: !111, atomGroup: 2, atomRank: 2)
!139 = !DILocation(line: 21, column: 10, scope: !111, atomGroup: 2, atomRank: 1)
!140 = !DILocation(line: 22, column: 13, scope: !111)
!141 = !DILocation(line: 22, column: 35, scope: !111)
!142 = !DILocation(line: 22, column: 41, scope: !111)
!143 = !DILocation(line: 22, column: 46, scope: !111)
!144 = !DILocation(line: 22, column: 52, scope: !111)
!145 = !DILocation(line: 22, column: 5, scope: !111)
!146 = !DILocation(line: 23, column: 12, scope: !111)
!147 = !{!148, !148, i64 0}
!148 = !{!"p1 _ZTS8_IO_FILE", !149, i64 0}
!149 = !{!"any pointer", !24, i64 0}
!150 = !DILocation(line: 23, column: 5, scope: !111)
!151 = !DILocation(line: 24, column: 5, scope: !111)
!152 = !DISubprogram(name: "fflush", scope: !105, file: !105, line: 243, type: !153, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!153 = !DISubroutineType(types: !154)
!154 = !{!29, !155}
!155 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !156, size: 64)
!156 = !DIDerivedType(tag: DW_TAG_typedef, name: "FILE", file: !157, line: 7, baseType: !158)
!157 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/FILE.h", directory: "", checksumkind: CSK_MD5, checksum: "571f9fb6223c42439075fdde11a0de5d")
!158 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_FILE", file: !159, line: 51, size: 1728, elements: !160)
!159 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/struct_FILE.h", directory: "", checksumkind: CSK_MD5, checksum: "fb9728f37a625f64c00e558d69e0dbad")
!160 = !{!161, !162, !164, !165, !166, !167, !168, !169, !170, !171, !172, !173, !174, !177, !179, !180, !181, !185, !188, !190, !192, !193, !196, !198, !201, !204, !205, !207, !209, !210, !211, !213}
!161 = !DIDerivedType(tag: DW_TAG_member, name: "_flags", scope: !158, file: !159, line: 53, baseType: !29, size: 32)
!162 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_ptr", scope: !158, file: !159, line: 56, baseType: !163, size: 64, offset: 64)
!163 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!164 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_end", scope: !158, file: !159, line: 57, baseType: !163, size: 64, offset: 128)
!165 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_base", scope: !158, file: !159, line: 58, baseType: !163, size: 64, offset: 192)
!166 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_base", scope: !158, file: !159, line: 59, baseType: !163, size: 64, offset: 256)
!167 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_ptr", scope: !158, file: !159, line: 60, baseType: !163, size: 64, offset: 320)
!168 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_end", scope: !158, file: !159, line: 61, baseType: !163, size: 64, offset: 384)
!169 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_buf_base", scope: !158, file: !159, line: 62, baseType: !163, size: 64, offset: 448)
!170 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_buf_end", scope: !158, file: !159, line: 63, baseType: !163, size: 64, offset: 512)
!171 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_save_base", scope: !158, file: !159, line: 66, baseType: !163, size: 64, offset: 576)
!172 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_backup_base", scope: !158, file: !159, line: 67, baseType: !163, size: 64, offset: 640)
!173 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_save_end", scope: !158, file: !159, line: 68, baseType: !163, size: 64, offset: 704)
!174 = !DIDerivedType(tag: DW_TAG_member, name: "_markers", scope: !158, file: !159, line: 70, baseType: !175, size: 64, offset: 768)
!175 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !176, size: 64)
!176 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_marker", file: !159, line: 38, flags: DIFlagFwdDecl)
!177 = !DIDerivedType(tag: DW_TAG_member, name: "_chain", scope: !158, file: !159, line: 72, baseType: !178, size: 64, offset: 832)
!178 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !158, size: 64)
!179 = !DIDerivedType(tag: DW_TAG_member, name: "_fileno", scope: !158, file: !159, line: 74, baseType: !29, size: 32, offset: 896)
!180 = !DIDerivedType(tag: DW_TAG_member, name: "_flags2", scope: !158, file: !159, line: 75, baseType: !29, size: 24, offset: 928, flags: DIFlagBitField, extraData: i64 928)
!181 = !DIDerivedType(tag: DW_TAG_member, name: "_short_backupbuf", scope: !158, file: !159, line: 77, baseType: !182, size: 8, offset: 952)
!182 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 8, elements: !183)
!183 = !{!184}
!184 = !DISubrange(count: 1)
!185 = !DIDerivedType(tag: DW_TAG_member, name: "_old_offset", scope: !158, file: !159, line: 78, baseType: !186, size: 64, offset: 960)
!186 = !DIDerivedType(tag: DW_TAG_typedef, name: "__off_t", file: !187, line: 152, baseType: !14)
!187 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!188 = !DIDerivedType(tag: DW_TAG_member, name: "_cur_column", scope: !158, file: !159, line: 81, baseType: !189, size: 16, offset: 1024)
!189 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!190 = !DIDerivedType(tag: DW_TAG_member, name: "_vtable_offset", scope: !158, file: !159, line: 82, baseType: !191, size: 8, offset: 1040)
!191 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!192 = !DIDerivedType(tag: DW_TAG_member, name: "_shortbuf", scope: !158, file: !159, line: 83, baseType: !182, size: 8, offset: 1048)
!193 = !DIDerivedType(tag: DW_TAG_member, name: "_lock", scope: !158, file: !159, line: 85, baseType: !194, size: 64, offset: 1088)
!194 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !195, size: 64)
!195 = !DIDerivedType(tag: DW_TAG_typedef, name: "_IO_lock_t", file: !159, line: 45, baseType: null)
!196 = !DIDerivedType(tag: DW_TAG_member, name: "_offset", scope: !158, file: !159, line: 93, baseType: !197, size: 64, offset: 1152)
!197 = !DIDerivedType(tag: DW_TAG_typedef, name: "__off64_t", file: !187, line: 153, baseType: !14)
!198 = !DIDerivedType(tag: DW_TAG_member, name: "_codecvt", scope: !158, file: !159, line: 95, baseType: !199, size: 64, offset: 1216)
!199 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !200, size: 64)
!200 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_codecvt", file: !159, line: 39, flags: DIFlagFwdDecl)
!201 = !DIDerivedType(tag: DW_TAG_member, name: "_wide_data", scope: !158, file: !159, line: 96, baseType: !202, size: 64, offset: 1280)
!202 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !203, size: 64)
!203 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_wide_data", file: !159, line: 40, flags: DIFlagFwdDecl)
!204 = !DIDerivedType(tag: DW_TAG_member, name: "_freeres_list", scope: !158, file: !159, line: 97, baseType: !178, size: 64, offset: 1344)
!205 = !DIDerivedType(tag: DW_TAG_member, name: "_freeres_buf", scope: !158, file: !159, line: 98, baseType: !206, size: 64, offset: 1408)
!206 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!207 = !DIDerivedType(tag: DW_TAG_member, name: "_prevchain", scope: !158, file: !159, line: 99, baseType: !208, size: 64, offset: 1472)
!208 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !178, size: 64)
!209 = !DIDerivedType(tag: DW_TAG_member, name: "_mode", scope: !158, file: !159, line: 100, baseType: !29, size: 32, offset: 1536)
!210 = !DIDerivedType(tag: DW_TAG_member, name: "_unused3", scope: !158, file: !159, line: 102, baseType: !29, size: 32, offset: 1568)
!211 = !DIDerivedType(tag: DW_TAG_member, name: "_total_written", scope: !158, file: !159, line: 104, baseType: !212, size: 64, offset: 1600)
!212 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !187, line: 45, baseType: !11)
!213 = !DIDerivedType(tag: DW_TAG_member, name: "_unused2", scope: !158, file: !159, line: 109, baseType: !3, size: 64, offset: 1664)
