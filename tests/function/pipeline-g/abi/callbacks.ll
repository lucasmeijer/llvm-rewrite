; @source: tests/function/src/abi/callbacks.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/callbacks.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/callbacks.c'
source_filename = "tests/function/src/abi/callbacks.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i64 @fold(ptr noundef %0, i32 noundef %1, i64 noundef %2, ptr noundef %3) #0 !dbg !13 {
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i32, align 4
  store ptr %0, ptr %5, align 8, !tbaa !32
    #dbg_declare(ptr %5, !25, !DIExpression(), !35)
  store i32 %1, ptr %6, align 4, !tbaa !36
    #dbg_declare(ptr %6, !26, !DIExpression(), !37)
  store i64 %2, ptr %7, align 8, !tbaa !38
    #dbg_declare(ptr %7, !27, !DIExpression(), !40)
  store ptr %3, ptr %8, align 8, !tbaa !41
    #dbg_declare(ptr %8, !28, !DIExpression(), !42)
  call void @llvm.lifetime.start.p0(ptr %9) #2, !dbg !43
    #dbg_declare(ptr %9, !29, !DIExpression(), !44)
  %11 = load i64, ptr %7, align 8, !dbg !45, !tbaa !38
  store i64 %11, ptr %9, align 8, !dbg !46, !tbaa !38
  call void @llvm.lifetime.start.p0(ptr %10) #2, !dbg !47
    #dbg_declare(ptr %10, !30, !DIExpression(), !48)
  store i32 0, ptr %10, align 4, !dbg !49, !tbaa !36
  br label %12, !dbg !47

12:                                               ; preds = %26, %4
  %13 = load i32, ptr %10, align 4, !dbg !50, !tbaa !36
  %14 = load i32, ptr %6, align 4, !dbg !52, !tbaa !36
  %15 = icmp slt i32 %13, %14, !dbg !53
  br i1 %15, label %17, label %16, !dbg !54

16:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %10) #2, !dbg !55
  br label %29

17:                                               ; preds = %12
  %18 = load ptr, ptr %8, align 8, !dbg !56, !tbaa !41
  %19 = load i64, ptr %9, align 8, !dbg !57, !tbaa !38
  %20 = load ptr, ptr %5, align 8, !dbg !58, !tbaa !32
  %21 = load i32, ptr %10, align 4, !dbg !59, !tbaa !36
  %22 = sext i32 %21 to i64, !dbg !58
  %23 = getelementptr inbounds i64, ptr %20, i64 %22, !dbg !58
  %24 = load i64, ptr %23, align 8, !dbg !58, !tbaa !38
  %25 = call i64 %18(i64 noundef %19, i64 noundef %24), !dbg !60
  store i64 %25, ptr %9, align 8, !dbg !61, !tbaa !38
  br label %26, !dbg !62

26:                                               ; preds = %17
  %27 = load i32, ptr %10, align 4, !dbg !63, !tbaa !36
  %28 = add nsw i32 %27, 1, !dbg !64
  store i32 %28, ptr %10, align 4, !dbg !65, !tbaa !36
  br label %12, !dbg !55, !llvm.loop !66

29:                                               ; preds = %16
  %30 = load i64, ptr %9, align 8, !dbg !70, !tbaa !38
  call void @llvm.lifetime.end.p0(ptr %9) #2, !dbg !71
  ret i64 %30, !dbg !72
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local double @map_sum(ptr noundef %0, i32 noundef %1, ptr noundef %2) #0 !dbg !73 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca double, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !90
    #dbg_declare(ptr %4, !84, !DIExpression(), !92)
  store i32 %1, ptr %5, align 4, !tbaa !36
    #dbg_declare(ptr %5, !85, !DIExpression(), !93)
  store ptr %2, ptr %6, align 8, !tbaa !41
    #dbg_declare(ptr %6, !86, !DIExpression(), !94)
  call void @llvm.lifetime.start.p0(ptr %7) #2, !dbg !95
    #dbg_declare(ptr %7, !87, !DIExpression(), !96)
  store double 0.000000e+00, ptr %7, align 8, !dbg !97, !tbaa !98
  call void @llvm.lifetime.start.p0(ptr %8) #2, !dbg !100
    #dbg_declare(ptr %8, !88, !DIExpression(), !101)
  store i32 0, ptr %8, align 4, !dbg !102, !tbaa !36
  br label %9, !dbg !100

9:                                                ; preds = %24, %3
  %10 = load i32, ptr %8, align 4, !dbg !103, !tbaa !36
  %11 = load i32, ptr %5, align 4, !dbg !105, !tbaa !36
  %12 = icmp slt i32 %10, %11, !dbg !106
  br i1 %12, label %14, label %13, !dbg !107

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #2, !dbg !108
  br label %27

14:                                               ; preds = %9
  %15 = load ptr, ptr %6, align 8, !dbg !109, !tbaa !41
  %16 = load ptr, ptr %4, align 8, !dbg !110, !tbaa !90
  %17 = load i32, ptr %8, align 4, !dbg !111, !tbaa !36
  %18 = sext i32 %17 to i64, !dbg !110
  %19 = getelementptr inbounds double, ptr %16, i64 %18, !dbg !110
  %20 = load double, ptr %19, align 8, !dbg !110, !tbaa !98
  %21 = call double %15(double noundef %20), !dbg !109
  %22 = load double, ptr %7, align 8, !dbg !112, !tbaa !98
  %23 = fadd double %22, %21, !dbg !113
  store double %23, ptr %7, align 8, !dbg !114, !tbaa !98
  br label %24, !dbg !115

24:                                               ; preds = %14
  %25 = load i32, ptr %8, align 4, !dbg !116, !tbaa !36
  %26 = add nsw i32 %25, 1, !dbg !117
  store i32 %26, ptr %8, align 4, !dbg !118, !tbaa !36
  br label %9, !dbg !108, !llvm.loop !119

27:                                               ; preds = %13
  %28 = load double, ptr %7, align 8, !dbg !122, !tbaa !98
  call void @llvm.lifetime.end.p0(ptr %7) #2, !dbg !123
  ret double %28, !dbg !124
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/callbacks.c", directory: ".", checksumkind: CSK_MD5, checksum: "4af356bc25ada8055043a40c4e577415")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "fold", scope: !1, file: !1, line: 3, type: !14, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !24, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !17, !19, !16, !20}
!16 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!18 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !16)
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "binop", file: !1, line: 1, baseType: !21)
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!22 = !DISubroutineType(types: !23)
!23 = !{!16, !16, !16}
!24 = !{!25, !26, !27, !28, !29, !30}
!25 = !DILocalVariable(name: "xs", arg: 1, scope: !13, file: !1, line: 3, type: !17)
!26 = !DILocalVariable(name: "n", arg: 2, scope: !13, file: !1, line: 3, type: !19)
!27 = !DILocalVariable(name: "init", arg: 3, scope: !13, file: !1, line: 3, type: !16)
!28 = !DILocalVariable(name: "f", arg: 4, scope: !13, file: !1, line: 3, type: !20)
!29 = !DILocalVariable(name: "acc", scope: !13, file: !1, line: 3, type: !16)
!30 = !DILocalVariable(name: "i", scope: !31, file: !1, line: 3, type: !19)
!31 = distinct !DILexicalBlock(scope: !13, file: !1, line: 3, column: 73)
!32 = !{!33, !33, i64 0}
!33 = !{!"p1 long", !34, i64 0}
!34 = !{!"any pointer", !11, i64 0}
!35 = !DILocation(line: 3, column: 23, scope: !13)
!36 = !{!10, !10, i64 0}
!37 = !DILocation(line: 3, column: 31, scope: !13)
!38 = !{!39, !39, i64 0}
!39 = !{!"long", !11, i64 0}
!40 = !DILocation(line: 3, column: 39, scope: !13)
!41 = !{!34, !34, i64 0}
!42 = !DILocation(line: 3, column: 51, scope: !13)
!43 = !DILocation(line: 3, column: 56, scope: !13)
!44 = !DILocation(line: 3, column: 61, scope: !13)
!45 = !DILocation(line: 3, column: 67, scope: !13, atomGroup: 1, atomRank: 2)
!46 = !DILocation(line: 3, column: 61, scope: !13, atomGroup: 1, atomRank: 1)
!47 = !DILocation(line: 3, column: 78, scope: !31)
!48 = !DILocation(line: 3, column: 82, scope: !31)
!49 = !DILocation(line: 3, column: 82, scope: !31, atomGroup: 2, atomRank: 1)
!50 = !DILocation(line: 3, column: 89, scope: !51)
!51 = distinct !DILexicalBlock(scope: !31, file: !1, line: 3, column: 73)
!52 = !DILocation(line: 3, column: 93, scope: !51)
!53 = !DILocation(line: 3, column: 91, scope: !51, atomGroup: 3, atomRank: 1)
!54 = !DILocation(line: 3, column: 73, scope: !31, atomGroup: 4, atomRank: 1)
!55 = !DILocation(line: 3, column: 73, scope: !51)
!56 = !DILocation(line: 3, column: 107, scope: !51)
!57 = !DILocation(line: 3, column: 109, scope: !51)
!58 = !DILocation(line: 3, column: 114, scope: !51)
!59 = !DILocation(line: 3, column: 117, scope: !51)
!60 = !DILocation(line: 3, column: 107, scope: !51, atomGroup: 5, atomRank: 2)
!61 = !DILocation(line: 3, column: 105, scope: !51, atomGroup: 5, atomRank: 1)
!62 = !DILocation(line: 3, column: 101, scope: !51, atomGroup: 7, atomRank: 1)
!63 = !DILocation(line: 3, column: 97, scope: !51)
!64 = !DILocation(line: 3, column: 97, scope: !51, atomGroup: 6, atomRank: 2)
!65 = !DILocation(line: 3, column: 97, scope: !51, atomGroup: 6, atomRank: 1)
!66 = distinct !{!66, !67, !68, !69}
!67 = !DILocation(line: 3, column: 73, scope: !31)
!68 = !DILocation(line: 3, column: 119, scope: !31)
!69 = !{!"llvm.loop.mustprogress"}
!70 = !DILocation(line: 3, column: 129, scope: !13, atomGroup: 9, atomRank: 2)
!71 = !DILocation(line: 3, column: 134, scope: !13)
!72 = !DILocation(line: 3, column: 122, scope: !13, atomGroup: 9, atomRank: 1)
!73 = distinct !DISubprogram(name: "map_sum", scope: !1, file: !1, line: 4, type: !74, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !83, keyInstructions: true)
!74 = !DISubroutineType(types: !75)
!75 = !{!76, !77, !19, !79}
!76 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!77 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !78, size: 64)
!78 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !76)
!79 = !DIDerivedType(tag: DW_TAG_typedef, name: "dmap", file: !1, line: 2, baseType: !80)
!80 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !81, size: 64)
!81 = !DISubroutineType(types: !82)
!82 = !{!76, !76}
!83 = !{!84, !85, !86, !87, !88}
!84 = !DILocalVariable(name: "xs", arg: 1, scope: !73, file: !1, line: 4, type: !77)
!85 = !DILocalVariable(name: "n", arg: 2, scope: !73, file: !1, line: 4, type: !19)
!86 = !DILocalVariable(name: "f", arg: 3, scope: !73, file: !1, line: 4, type: !79)
!87 = !DILocalVariable(name: "s", scope: !73, file: !1, line: 4, type: !76)
!88 = !DILocalVariable(name: "i", scope: !89, file: !1, line: 4, type: !19)
!89 = distinct !DILexicalBlock(scope: !73, file: !1, line: 4, column: 65)
!90 = !{!91, !91, i64 0}
!91 = !{!"p1 double", !34, i64 0}
!92 = !DILocation(line: 4, column: 30, scope: !73)
!93 = !DILocation(line: 4, column: 38, scope: !73)
!94 = !DILocation(line: 4, column: 46, scope: !73)
!95 = !DILocation(line: 4, column: 51, scope: !73)
!96 = !DILocation(line: 4, column: 58, scope: !73)
!97 = !DILocation(line: 4, column: 58, scope: !73, atomGroup: 1, atomRank: 1)
!98 = !{!99, !99, i64 0}
!99 = !{!"double", !11, i64 0}
!100 = !DILocation(line: 4, column: 70, scope: !89)
!101 = !DILocation(line: 4, column: 74, scope: !89)
!102 = !DILocation(line: 4, column: 74, scope: !89, atomGroup: 2, atomRank: 1)
!103 = !DILocation(line: 4, column: 81, scope: !104)
!104 = distinct !DILexicalBlock(scope: !89, file: !1, line: 4, column: 65)
!105 = !DILocation(line: 4, column: 85, scope: !104)
!106 = !DILocation(line: 4, column: 83, scope: !104, atomGroup: 3, atomRank: 1)
!107 = !DILocation(line: 4, column: 65, scope: !89, atomGroup: 4, atomRank: 1)
!108 = !DILocation(line: 4, column: 65, scope: !104)
!109 = !DILocation(line: 4, column: 98, scope: !104)
!110 = !DILocation(line: 4, column: 100, scope: !104)
!111 = !DILocation(line: 4, column: 103, scope: !104)
!112 = !DILocation(line: 4, column: 95, scope: !104)
!113 = !DILocation(line: 4, column: 95, scope: !104, atomGroup: 5, atomRank: 2)
!114 = !DILocation(line: 4, column: 95, scope: !104, atomGroup: 5, atomRank: 1)
!115 = !DILocation(line: 4, column: 93, scope: !104, atomGroup: 7, atomRank: 1)
!116 = !DILocation(line: 4, column: 89, scope: !104)
!117 = !DILocation(line: 4, column: 89, scope: !104, atomGroup: 6, atomRank: 2)
!118 = !DILocation(line: 4, column: 89, scope: !104, atomGroup: 6, atomRank: 1)
!119 = distinct !{!119, !120, !121, !69}
!120 = !DILocation(line: 4, column: 65, scope: !89)
!121 = !DILocation(line: 4, column: 105, scope: !89)
!122 = !DILocation(line: 4, column: 115, scope: !73, atomGroup: 9, atomRank: 2)
!123 = !DILocation(line: 4, column: 118, scope: !73)
!124 = !DILocation(line: 4, column: 108, scope: !73, atomGroup: 9, atomRank: 1)
