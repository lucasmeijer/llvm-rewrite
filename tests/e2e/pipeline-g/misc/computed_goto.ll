; @source: tests/e2e/src/misc/computed_goto.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/computed_goto.c'
source_filename = "tests/e2e/src/misc/computed_goto.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.prog = private unnamed_addr constant [10 x i8] c"\00\00\01\01\00\02\01\00\01\03", align 1
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0
@run.ops = internal global [4 x ptr] [ptr blockaddress(@run, %14), ptr blockaddress(@run, %26), ptr blockaddress(@run, %38), ptr blockaddress(@run, %50)], align 16, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  %2 = alloca [10 x i8], align 1
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !47
    #dbg_declare(ptr %2, !43, !DIExpression(), !48)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %2, ptr align 1 @__const.main.prog, i64 10, i1 false), !dbg !49
  %3 = getelementptr inbounds [10 x i8], ptr %2, i64 0, i64 0, !dbg !50
  %4 = call i32 @run(ptr noundef %3), !dbg !51
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !52
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !53
  ret i32 0, !dbg !54
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !55 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @run(ptr noundef %0) #0 !dbg !9 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store ptr %0, ptr %2, align 8, !tbaa !62
    #dbg_declare(ptr %2, !19, !DIExpression(), !65)
    #dbg_declare(ptr %3, !20, !DIExpression(), !66)
  store i32 0, ptr %3, align 4, !dbg !67, !tbaa !68
    #dbg_declare(ptr %4, !21, !DIExpression(), !69)
  store i32 0, ptr %4, align 4, !dbg !70, !tbaa !68
  %5 = load ptr, ptr %2, align 8, !dbg !71, !tbaa !62
  %6 = load i32, ptr %4, align 4, !dbg !72, !tbaa !68
  %7 = add nsw i32 %6, 1, !dbg !73
  store i32 %7, ptr %4, align 4, !dbg !74, !tbaa !68
  %8 = sext i32 %6 to i64, !dbg !71
  %9 = getelementptr inbounds i8, ptr %5, i64 %8, !dbg !71
  %10 = load i8, ptr %9, align 1, !dbg !71, !tbaa !75
  %11 = zext i8 %10 to i64, !dbg !76
  %12 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %11, !dbg !76
  %13 = load ptr, ptr %12, align 8, !dbg !76, !tbaa !77
  br label %52, !dbg !78

14:                                               ; preds = %52
    #dbg_label(!22, !79)
  %15 = load i32, ptr %3, align 4, !dbg !80, !tbaa !68
  %16 = add nsw i32 %15, 1, !dbg !81
  store i32 %16, ptr %3, align 4, !dbg !82, !tbaa !68
  %17 = load ptr, ptr %2, align 8, !dbg !83, !tbaa !62
  %18 = load i32, ptr %4, align 4, !dbg !84, !tbaa !68
  %19 = add nsw i32 %18, 1, !dbg !85
  store i32 %19, ptr %4, align 4, !dbg !86, !tbaa !68
  %20 = sext i32 %18 to i64, !dbg !83
  %21 = getelementptr inbounds i8, ptr %17, i64 %20, !dbg !83
  %22 = load i8, ptr %21, align 1, !dbg !83, !tbaa !75
  %23 = zext i8 %22 to i64, !dbg !87
  %24 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %23, !dbg !87
  %25 = load ptr, ptr %24, align 8, !dbg !87, !tbaa !77
  br label %52, !dbg !88

26:                                               ; preds = %52
    #dbg_label(!23, !89)
  %27 = load i32, ptr %3, align 4, !dbg !90, !tbaa !68
  %28 = mul nsw i32 %27, 2, !dbg !91
  store i32 %28, ptr %3, align 4, !dbg !92, !tbaa !68
  %29 = load ptr, ptr %2, align 8, !dbg !93, !tbaa !62
  %30 = load i32, ptr %4, align 4, !dbg !94, !tbaa !68
  %31 = add nsw i32 %30, 1, !dbg !95
  store i32 %31, ptr %4, align 4, !dbg !96, !tbaa !68
  %32 = sext i32 %30 to i64, !dbg !93
  %33 = getelementptr inbounds i8, ptr %29, i64 %32, !dbg !93
  %34 = load i8, ptr %33, align 1, !dbg !93, !tbaa !75
  %35 = zext i8 %34 to i64, !dbg !97
  %36 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %35, !dbg !97
  %37 = load ptr, ptr %36, align 8, !dbg !97, !tbaa !77
  br label %52, !dbg !98

38:                                               ; preds = %52
    #dbg_label(!24, !99)
  %39 = load i32, ptr %3, align 4, !dbg !100, !tbaa !68
  %40 = sub nsw i32 %39, 3, !dbg !101
  store i32 %40, ptr %3, align 4, !dbg !102, !tbaa !68
  %41 = load ptr, ptr %2, align 8, !dbg !103, !tbaa !62
  %42 = load i32, ptr %4, align 4, !dbg !104, !tbaa !68
  %43 = add nsw i32 %42, 1, !dbg !105
  store i32 %43, ptr %4, align 4, !dbg !106, !tbaa !68
  %44 = sext i32 %42 to i64, !dbg !103
  %45 = getelementptr inbounds i8, ptr %41, i64 %44, !dbg !103
  %46 = load i8, ptr %45, align 1, !dbg !103, !tbaa !75
  %47 = zext i8 %46 to i64, !dbg !107
  %48 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %47, !dbg !107
  %49 = load ptr, ptr %48, align 8, !dbg !107, !tbaa !77
  br label %52, !dbg !108

50:                                               ; preds = %52
    #dbg_label(!25, !109)
  %51 = load i32, ptr %3, align 4, !dbg !110, !tbaa !68
  ret i32 %51, !dbg !111

52:                                               ; preds = %38, %26, %14, %1
  %53 = phi ptr [ %13, %1 ], [ %25, %14 ], [ %37, %26 ], [ %49, %38 ]
  indirectbr ptr %53, [label %14, label %26, label %38, label %50]
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!16}
!llvm.module.flags = !{!28, !29, !30, !31, !32}
!llvm.ident = !{!33}
!llvm.errno.tbaa = !{!34}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/computed_goto.c", directory: ".", checksumkind: CSK_MD5, checksum: "2e2819f2b0391d28a00b24812029f947")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "ops", scope: !9, file: !2, line: 3, type: !26, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "run", scope: !2, file: !2, line: 2, type: !10, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !16, retainedNodes: !18, keyInstructions: true)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !13}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !15)
!15 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!16 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !17, splitDebugInlining: false, nameTableKind: None)
!17 = !{!0}
!18 = !{!19, !7, !20, !21, !22, !23, !24, !25}
!19 = !DILocalVariable(name: "code", arg: 1, scope: !9, file: !2, line: 2, type: !13)
!20 = !DILocalVariable(name: "acc", scope: !9, file: !2, line: 4, type: !12)
!21 = !DILocalVariable(name: "pc", scope: !9, file: !2, line: 4, type: !12)
!22 = !DILabel(scope: !9, name: "op_inc", file: !2, line: 6, column: 1)
!23 = !DILabel(scope: !9, name: "op_dbl", file: !2, line: 7, column: 1)
!24 = !DILabel(scope: !9, name: "op_dec", file: !2, line: 8, column: 1)
!25 = !DILabel(scope: !9, name: "op_halt", file: !2, line: 9, column: 1)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, size: 256, elements: !5)
!27 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!28 = !{i32 7, !"Dwarf Version", i32 5}
!29 = !{i32 2, !"Debug Info Version", i32 3}
!30 = !{i32 8, !"PIC Level", i32 2}
!31 = !{i32 7, !"PIE Level", i32 2}
!32 = !{i32 7, !"uwtable", i32 2}
!33 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!34 = !{!35, !36, i64 0}
!35 = !{!"__libc_errno", !36, i64 0}
!36 = !{!"int", !37, i64 0}
!37 = !{!"omnipotent char", !38, i64 0}
!38 = !{!"Simple C/C++ TBAA"}
!39 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !40, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !16, retainedNodes: !42, keyInstructions: true)
!40 = !DISubroutineType(types: !41)
!41 = !{!12}
!42 = !{!43}
!43 = !DILocalVariable(name: "prog", scope: !39, file: !2, line: 12, type: !44)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 80, elements: !45)
!45 = !{!46}
!46 = !DISubrange(count: 10)
!47 = !DILocation(line: 12, column: 3, scope: !39)
!48 = !DILocation(line: 12, column: 23, scope: !39)
!49 = !DILocation(line: 12, column: 23, scope: !39, atomGroup: 1, atomRank: 1)
!50 = !DILocation(line: 13, column: 22, scope: !39)
!51 = !DILocation(line: 13, column: 18, scope: !39)
!52 = !DILocation(line: 13, column: 3, scope: !39)
!53 = !DILocation(line: 15, column: 1, scope: !39)
!54 = !DILocation(line: 14, column: 3, scope: !39, atomGroup: 3, atomRank: 1)
!55 = !DISubprogram(name: "printf", scope: !56, file: !56, line: 370, type: !57, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!56 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!57 = !DISubroutineType(types: !58)
!58 = !{!12, !59, null}
!59 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !60)
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !61, size: 64)
!61 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!62 = !{!63, !63, i64 0}
!63 = !{!"p1 omnipotent char", !64, i64 0}
!64 = !{!"any pointer", !37, i64 0}
!65 = !DILocation(line: 2, column: 37, scope: !9)
!66 = !DILocation(line: 4, column: 7, scope: !9)
!67 = !DILocation(line: 4, column: 7, scope: !9, atomGroup: 1, atomRank: 1)
!68 = !{!36, !36, i64 0}
!69 = !DILocation(line: 4, column: 16, scope: !9)
!70 = !DILocation(line: 4, column: 16, scope: !9, atomGroup: 2, atomRank: 1)
!71 = !DILocation(line: 5, column: 13, scope: !9)
!72 = !DILocation(line: 5, column: 20, scope: !9)
!73 = !DILocation(line: 5, column: 20, scope: !9, atomGroup: 4, atomRank: 2)
!74 = !DILocation(line: 5, column: 20, scope: !9, atomGroup: 4, atomRank: 1)
!75 = !{!37, !37, i64 0}
!76 = !DILocation(line: 5, column: 9, scope: !9)
!77 = !{!64, !64, i64 0}
!78 = !DILocation(line: 5, column: 3, scope: !9, atomGroup: 3, atomRank: 1)
!79 = !DILocation(line: 6, column: 1, scope: !9)
!80 = !DILocation(line: 6, column: 13, scope: !9)
!81 = !DILocation(line: 6, column: 13, scope: !9, atomGroup: 5, atomRank: 2)
!82 = !DILocation(line: 6, column: 13, scope: !9, atomGroup: 5, atomRank: 1)
!83 = !DILocation(line: 6, column: 29, scope: !9)
!84 = !DILocation(line: 6, column: 36, scope: !9)
!85 = !DILocation(line: 6, column: 36, scope: !9, atomGroup: 7, atomRank: 2)
!86 = !DILocation(line: 6, column: 36, scope: !9, atomGroup: 7, atomRank: 1)
!87 = !DILocation(line: 6, column: 25, scope: !9)
!88 = !DILocation(line: 6, column: 19, scope: !9, atomGroup: 6, atomRank: 1)
!89 = !DILocation(line: 7, column: 1, scope: !9)
!90 = !DILocation(line: 7, column: 13, scope: !9)
!91 = !DILocation(line: 7, column: 13, scope: !9, atomGroup: 8, atomRank: 2)
!92 = !DILocation(line: 7, column: 13, scope: !9, atomGroup: 8, atomRank: 1)
!93 = !DILocation(line: 7, column: 29, scope: !9)
!94 = !DILocation(line: 7, column: 36, scope: !9)
!95 = !DILocation(line: 7, column: 36, scope: !9, atomGroup: 10, atomRank: 2)
!96 = !DILocation(line: 7, column: 36, scope: !9, atomGroup: 10, atomRank: 1)
!97 = !DILocation(line: 7, column: 25, scope: !9)
!98 = !DILocation(line: 7, column: 19, scope: !9, atomGroup: 9, atomRank: 1)
!99 = !DILocation(line: 8, column: 1, scope: !9)
!100 = !DILocation(line: 8, column: 13, scope: !9)
!101 = !DILocation(line: 8, column: 13, scope: !9, atomGroup: 11, atomRank: 2)
!102 = !DILocation(line: 8, column: 13, scope: !9, atomGroup: 11, atomRank: 1)
!103 = !DILocation(line: 8, column: 29, scope: !9)
!104 = !DILocation(line: 8, column: 36, scope: !9)
!105 = !DILocation(line: 8, column: 36, scope: !9, atomGroup: 13, atomRank: 2)
!106 = !DILocation(line: 8, column: 36, scope: !9, atomGroup: 13, atomRank: 1)
!107 = !DILocation(line: 8, column: 25, scope: !9)
!108 = !DILocation(line: 8, column: 19, scope: !9, atomGroup: 12, atomRank: 1)
!109 = !DILocation(line: 9, column: 1, scope: !9)
!110 = !DILocation(line: 9, column: 17, scope: !9, atomGroup: 14, atomRank: 2)
!111 = !DILocation(line: 9, column: 10, scope: !9, atomGroup: 14, atomRank: 1)
