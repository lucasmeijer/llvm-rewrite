; @source: tests/e2e/src/arith/shifts.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/shifts.c'
source_filename = "tests/e2e/src/arith/shifts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %u %u\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [16 x i8] c"%lld %llu %llu\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !41
    #dbg_declare(ptr %2, !30, !DIExpression(), !42)
  store i32 -12345, ptr %2, align 4, !dbg !43, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !45
    #dbg_declare(ptr %3, !31, !DIExpression(), !46)
  store i32 -559038737, ptr %3, align 4, !dbg !47, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !48
    #dbg_declare(ptr %4, !33, !DIExpression(), !49)
  store i64 -9876543210, ptr %4, align 8, !dbg !50, !tbaa !51
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !53
    #dbg_declare(ptr %5, !35, !DIExpression(), !54)
  store i64 -81985529216486896, ptr %5, align 8, !dbg !55, !tbaa !51
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !56
    #dbg_declare(ptr %6, !37, !DIExpression(), !57)
  store i32 0, ptr %6, align 4, !dbg !58, !tbaa !44
  br label %8, !dbg !56

8:                                                ; preds = %28, %0
  %9 = load i32, ptr %6, align 4, !dbg !59, !tbaa !44
  %10 = icmp slt i32 %9, 32, !dbg !61
  br i1 %10, label %12, label %11, !dbg !62

11:                                               ; preds = %8
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !63
  br label %31

12:                                               ; preds = %8
  %13 = load i32, ptr %2, align 4, !dbg !64, !tbaa !44
  %14 = load i32, ptr %6, align 4, !dbg !65, !tbaa !44
  %15 = ashr i32 %13, %14, !dbg !66
  %16 = load i32, ptr %2, align 4, !dbg !67, !tbaa !44
  %17 = and i32 %16, 65535, !dbg !68
  %18 = load i32, ptr %6, align 4, !dbg !69, !tbaa !44
  %19 = srem i32 %18, 15, !dbg !70
  %20 = shl i32 %17, %19, !dbg !71
  %21 = load i32, ptr %3, align 4, !dbg !72, !tbaa !44
  %22 = load i32, ptr %6, align 4, !dbg !73, !tbaa !44
  %23 = lshr i32 %21, %22, !dbg !74
  %24 = load i32, ptr %3, align 4, !dbg !75, !tbaa !44
  %25 = load i32, ptr %6, align 4, !dbg !76, !tbaa !44
  %26 = shl i32 %24, %25, !dbg !77
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15, i32 noundef %20, i32 noundef %23, i32 noundef %26), !dbg !78
  br label %28, !dbg !79

28:                                               ; preds = %12
  %29 = load i32, ptr %6, align 4, !dbg !80, !tbaa !44
  %30 = add nsw i32 %29, 3, !dbg !81
  store i32 %30, ptr %6, align 4, !dbg !82, !tbaa !44
  br label %8, !dbg !63, !llvm.loop !83

31:                                               ; preds = %11
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !87
    #dbg_declare(ptr %7, !39, !DIExpression(), !88)
  store i32 0, ptr %7, align 4, !dbg !89, !tbaa !44
  br label %32, !dbg !87

32:                                               ; preds = %50, %31
  %33 = load i32, ptr %7, align 4, !dbg !90, !tbaa !44
  %34 = icmp slt i32 %33, 64, !dbg !92
  br i1 %34, label %36, label %35, !dbg !93

35:                                               ; preds = %32
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !94
  br label %53

36:                                               ; preds = %32
  %37 = load i64, ptr %4, align 8, !dbg !95, !tbaa !51
  %38 = load i32, ptr %7, align 4, !dbg !96, !tbaa !44
  %39 = zext i32 %38 to i64, !dbg !97
  %40 = ashr i64 %37, %39, !dbg !97
  %41 = load i64, ptr %5, align 8, !dbg !98, !tbaa !51
  %42 = load i32, ptr %7, align 4, !dbg !99, !tbaa !44
  %43 = zext i32 %42 to i64, !dbg !100
  %44 = lshr i64 %41, %43, !dbg !100
  %45 = load i64, ptr %5, align 8, !dbg !101, !tbaa !51
  %46 = load i32, ptr %7, align 4, !dbg !102, !tbaa !44
  %47 = zext i32 %46 to i64, !dbg !103
  %48 = shl i64 %45, %47, !dbg !103
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %40, i64 noundef %44, i64 noundef %48), !dbg !104
  br label %50, !dbg !105

50:                                               ; preds = %36
  %51 = load i32, ptr %7, align 4, !dbg !106, !tbaa !44
  %52 = add nsw i32 %51, 7, !dbg !107
  store i32 %52, ptr %7, align 4, !dbg !108, !tbaa !44
  br label %32, !dbg !94, !llvm.loop !109

53:                                               ; preds = %35
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !112
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !112
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !112
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !112
  ret i32 0, !dbg !113
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !114 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/shifts.c", directory: ".", checksumkind: CSK_MD5, checksum: "dc51c2ed1eb6785cc238e962ff9395df")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 16)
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
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !26, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !31, !33, !35, !37, !39}
!30 = !DILocalVariable(name: "s", scope: !25, file: !2, line: 3, type: !28)
!31 = !DILocalVariable(name: "u", scope: !25, file: !2, line: 4, type: !32)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DILocalVariable(name: "l", scope: !25, file: !2, line: 5, type: !34)
!34 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!35 = !DILocalVariable(name: "ul", scope: !25, file: !2, line: 6, type: !36)
!36 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!37 = !DILocalVariable(name: "k", scope: !38, file: !2, line: 7, type: !28)
!38 = distinct !DILexicalBlock(scope: !25, file: !2, line: 7, column: 3)
!39 = !DILocalVariable(name: "k", scope: !40, file: !2, line: 9, type: !28)
!40 = distinct !DILexicalBlock(scope: !25, file: !2, line: 9, column: 3)
!41 = !DILocation(line: 3, column: 3, scope: !25)
!42 = !DILocation(line: 3, column: 7, scope: !25)
!43 = !DILocation(line: 3, column: 7, scope: !25, atomGroup: 1, atomRank: 1)
!44 = !{!22, !22, i64 0}
!45 = !DILocation(line: 4, column: 3, scope: !25)
!46 = !DILocation(line: 4, column: 12, scope: !25)
!47 = !DILocation(line: 4, column: 12, scope: !25, atomGroup: 2, atomRank: 1)
!48 = !DILocation(line: 5, column: 3, scope: !25)
!49 = !DILocation(line: 5, column: 13, scope: !25)
!50 = !DILocation(line: 5, column: 13, scope: !25, atomGroup: 3, atomRank: 1)
!51 = !{!52, !52, i64 0}
!52 = !{!"long long", !23, i64 0}
!53 = !DILocation(line: 6, column: 3, scope: !25)
!54 = !DILocation(line: 6, column: 22, scope: !25)
!55 = !DILocation(line: 6, column: 22, scope: !25, atomGroup: 4, atomRank: 1)
!56 = !DILocation(line: 7, column: 8, scope: !38)
!57 = !DILocation(line: 7, column: 12, scope: !38)
!58 = !DILocation(line: 7, column: 12, scope: !38, atomGroup: 5, atomRank: 1)
!59 = !DILocation(line: 7, column: 19, scope: !60)
!60 = distinct !DILexicalBlock(scope: !38, file: !2, line: 7, column: 3)
!61 = !DILocation(line: 7, column: 21, scope: !60, atomGroup: 6, atomRank: 1)
!62 = !DILocation(line: 7, column: 3, scope: !38, atomGroup: 7, atomRank: 1)
!63 = !DILocation(line: 7, column: 3, scope: !60)
!64 = !DILocation(line: 8, column: 29, scope: !60)
!65 = !DILocation(line: 8, column: 34, scope: !60)
!66 = !DILocation(line: 8, column: 31, scope: !60)
!67 = !DILocation(line: 8, column: 38, scope: !60)
!68 = !DILocation(line: 8, column: 40, scope: !60)
!69 = !DILocation(line: 8, column: 54, scope: !60)
!70 = !DILocation(line: 8, column: 56, scope: !60)
!71 = !DILocation(line: 8, column: 50, scope: !60)
!72 = !DILocation(line: 8, column: 63, scope: !60)
!73 = !DILocation(line: 8, column: 68, scope: !60)
!74 = !DILocation(line: 8, column: 65, scope: !60)
!75 = !DILocation(line: 8, column: 71, scope: !60)
!76 = !DILocation(line: 8, column: 76, scope: !60)
!77 = !DILocation(line: 8, column: 73, scope: !60)
!78 = !DILocation(line: 8, column: 5, scope: !60)
!79 = !DILocation(line: 8, column: 5, scope: !60, atomGroup: 9, atomRank: 1)
!80 = !DILocation(line: 7, column: 29, scope: !60)
!81 = !DILocation(line: 7, column: 29, scope: !60, atomGroup: 8, atomRank: 2)
!82 = !DILocation(line: 7, column: 29, scope: !60, atomGroup: 8, atomRank: 1)
!83 = distinct !{!83, !84, !85, !86}
!84 = !DILocation(line: 7, column: 3, scope: !38)
!85 = !DILocation(line: 8, column: 77, scope: !38)
!86 = !{!"llvm.loop.mustprogress"}
!87 = !DILocation(line: 9, column: 8, scope: !40)
!88 = !DILocation(line: 9, column: 12, scope: !40)
!89 = !DILocation(line: 9, column: 12, scope: !40, atomGroup: 10, atomRank: 1)
!90 = !DILocation(line: 9, column: 19, scope: !91)
!91 = distinct !DILexicalBlock(scope: !40, file: !2, line: 9, column: 3)
!92 = !DILocation(line: 9, column: 21, scope: !91, atomGroup: 11, atomRank: 1)
!93 = !DILocation(line: 9, column: 3, scope: !40, atomGroup: 12, atomRank: 1)
!94 = !DILocation(line: 9, column: 3, scope: !91)
!95 = !DILocation(line: 10, column: 32, scope: !91)
!96 = !DILocation(line: 10, column: 37, scope: !91)
!97 = !DILocation(line: 10, column: 34, scope: !91)
!98 = !DILocation(line: 10, column: 40, scope: !91)
!99 = !DILocation(line: 10, column: 46, scope: !91)
!100 = !DILocation(line: 10, column: 43, scope: !91)
!101 = !DILocation(line: 10, column: 49, scope: !91)
!102 = !DILocation(line: 10, column: 55, scope: !91)
!103 = !DILocation(line: 10, column: 52, scope: !91)
!104 = !DILocation(line: 10, column: 5, scope: !91)
!105 = !DILocation(line: 10, column: 5, scope: !91, atomGroup: 14, atomRank: 1)
!106 = !DILocation(line: 9, column: 29, scope: !91)
!107 = !DILocation(line: 9, column: 29, scope: !91, atomGroup: 13, atomRank: 2)
!108 = !DILocation(line: 9, column: 29, scope: !91, atomGroup: 13, atomRank: 1)
!109 = distinct !{!109, !110, !111, !86}
!110 = !DILocation(line: 9, column: 3, scope: !40)
!111 = !DILocation(line: 10, column: 56, scope: !40)
!112 = !DILocation(line: 12, column: 1, scope: !25)
!113 = !DILocation(line: 11, column: 3, scope: !25, atomGroup: 16, atomRank: 1)
!114 = !DISubprogram(name: "printf", scope: !115, file: !115, line: 370, type: !116, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!115 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!116 = !DISubroutineType(types: !117)
!117 = !{!28, !118, null}
!118 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !119)
!119 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !120, size: 64)
!120 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
