; @source: tests/e2e/src/arith/unsigned_wrap.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/unsigned_wrap.c'
source_filename = "tests/e2e/src/arith/unsigned_wrap.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [12 x i8] c"%u %llu %u\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"%u\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i8, align 1
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !40
    #dbg_declare(ptr %2, !32, !DIExpression(), !41)
  store i32 0, ptr %2, align 4, !dbg !42, !tbaa !43
  %7 = load i32, ptr %2, align 4, !dbg !44, !tbaa !43
  %8 = sub i32 %7, 1, !dbg !45
  store i32 %8, ptr %2, align 4, !dbg !46, !tbaa !43
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !47
    #dbg_declare(ptr %3, !33, !DIExpression(), !48)
  store i64 -1, ptr %3, align 8, !dbg !49, !tbaa !50
  %9 = load i64, ptr %3, align 8, !dbg !52, !tbaa !50
  %10 = add i64 %9, 2, !dbg !53
  store i64 %10, ptr %3, align 8, !dbg !54, !tbaa !50
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !55
    #dbg_declare(ptr %4, !35, !DIExpression(), !56)
  store i8 -6, ptr %4, align 1, !dbg !57, !tbaa !58
  %11 = load i8, ptr %4, align 1, !dbg !59, !tbaa !58
  %12 = zext i8 %11 to i32, !dbg !59
  %13 = add nsw i32 %12, 10, !dbg !60
  %14 = trunc i32 %13 to i8, !dbg !61
  store i8 %14, ptr %4, align 1, !dbg !62, !tbaa !58
  %15 = load i32, ptr %2, align 4, !dbg !63, !tbaa !43
  %16 = load i64, ptr %3, align 8, !dbg !64, !tbaa !50
  %17 = load i8, ptr %4, align 1, !dbg !65, !tbaa !58
  %18 = zext i8 %17 to i32, !dbg !65
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %15, i64 noundef %16, i32 noundef %18), !dbg !66
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !67
    #dbg_declare(ptr %5, !37, !DIExpression(), !68)
  store i32 -2128831035, ptr %5, align 4, !dbg !69, !tbaa !43
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !70
    #dbg_declare(ptr %6, !38, !DIExpression(), !71)
  store i32 0, ptr %6, align 4, !dbg !72, !tbaa !43
  br label %20, !dbg !70

20:                                               ; preds = %29, %0
  %21 = load i32, ptr %6, align 4, !dbg !73, !tbaa !43
  %22 = icmp slt i32 %21, 100, !dbg !75
  br i1 %22, label %24, label %23, !dbg !76

23:                                               ; preds = %20
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !77
  br label %32

24:                                               ; preds = %20
  %25 = load i32, ptr %5, align 4, !dbg !78, !tbaa !43
  %26 = load i32, ptr %6, align 4, !dbg !79, !tbaa !43
  %27 = xor i32 %25, %26, !dbg !80
  %28 = mul i32 %27, 16777619, !dbg !81
  store i32 %28, ptr %5, align 4, !dbg !82, !tbaa !43
  br label %29, !dbg !83

29:                                               ; preds = %24
  %30 = load i32, ptr %6, align 4, !dbg !84, !tbaa !43
  %31 = add nsw i32 %30, 1, !dbg !85
  store i32 %31, ptr %6, align 4, !dbg !86, !tbaa !43
  br label %20, !dbg !77, !llvm.loop !87

32:                                               ; preds = %23
  %33 = load i32, ptr %5, align 4, !dbg !91, !tbaa !43
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %33), !dbg !92
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !93
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !93
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !93
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !93
  ret i32 0, !dbg !94
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !95 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/unsigned_wrap.c", directory: ".", checksumkind: CSK_MD5, checksum: "db3f9973e16fe8b0f2176a5bf9c89ef0")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 4)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !28, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32, !33, !35, !37, !38}
!32 = !DILocalVariable(name: "x", scope: !27, file: !2, line: 3, type: !14)
!33 = !DILocalVariable(name: "y", scope: !27, file: !2, line: 5, type: !34)
!34 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!35 = !DILocalVariable(name: "c", scope: !27, file: !2, line: 7, type: !36)
!36 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!37 = !DILocalVariable(name: "h", scope: !27, file: !2, line: 10, type: !14)
!38 = !DILocalVariable(name: "i", scope: !39, file: !2, line: 11, type: !30)
!39 = distinct !DILexicalBlock(scope: !27, file: !2, line: 11, column: 3)
!40 = !DILocation(line: 3, column: 3, scope: !27)
!41 = !DILocation(line: 3, column: 12, scope: !27)
!42 = !DILocation(line: 3, column: 12, scope: !27, atomGroup: 1, atomRank: 1)
!43 = !{!24, !24, i64 0}
!44 = !DILocation(line: 4, column: 5, scope: !27)
!45 = !DILocation(line: 4, column: 5, scope: !27, atomGroup: 2, atomRank: 2)
!46 = !DILocation(line: 4, column: 5, scope: !27, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 5, column: 3, scope: !27)
!48 = !DILocation(line: 5, column: 22, scope: !27)
!49 = !DILocation(line: 5, column: 22, scope: !27, atomGroup: 3, atomRank: 1)
!50 = !{!51, !51, i64 0}
!51 = !{!"long long", !25, i64 0}
!52 = !DILocation(line: 6, column: 5, scope: !27)
!53 = !DILocation(line: 6, column: 5, scope: !27, atomGroup: 4, atomRank: 2)
!54 = !DILocation(line: 6, column: 5, scope: !27, atomGroup: 4, atomRank: 1)
!55 = !DILocation(line: 7, column: 3, scope: !27)
!56 = !DILocation(line: 7, column: 17, scope: !27)
!57 = !DILocation(line: 7, column: 17, scope: !27, atomGroup: 5, atomRank: 1)
!58 = !{!25, !25, i64 0}
!59 = !DILocation(line: 8, column: 5, scope: !27)
!60 = !DILocation(line: 8, column: 5, scope: !27, atomGroup: 6, atomRank: 3)
!61 = !DILocation(line: 8, column: 5, scope: !27, atomGroup: 6, atomRank: 2)
!62 = !DILocation(line: 8, column: 5, scope: !27, atomGroup: 6, atomRank: 1)
!63 = !DILocation(line: 9, column: 26, scope: !27)
!64 = !DILocation(line: 9, column: 29, scope: !27)
!65 = !DILocation(line: 9, column: 32, scope: !27)
!66 = !DILocation(line: 9, column: 3, scope: !27)
!67 = !DILocation(line: 10, column: 3, scope: !27)
!68 = !DILocation(line: 10, column: 12, scope: !27)
!69 = !DILocation(line: 10, column: 12, scope: !27, atomGroup: 7, atomRank: 1)
!70 = !DILocation(line: 11, column: 8, scope: !39)
!71 = !DILocation(line: 11, column: 12, scope: !39)
!72 = !DILocation(line: 11, column: 12, scope: !39, atomGroup: 8, atomRank: 1)
!73 = !DILocation(line: 11, column: 19, scope: !74)
!74 = distinct !DILexicalBlock(scope: !39, file: !2, line: 11, column: 3)
!75 = !DILocation(line: 11, column: 21, scope: !74, atomGroup: 9, atomRank: 1)
!76 = !DILocation(line: 11, column: 3, scope: !39, atomGroup: 10, atomRank: 1)
!77 = !DILocation(line: 11, column: 3, scope: !74)
!78 = !DILocation(line: 11, column: 38, scope: !74)
!79 = !DILocation(line: 11, column: 52, scope: !74)
!80 = !DILocation(line: 11, column: 40, scope: !74)
!81 = !DILocation(line: 11, column: 55, scope: !74, atomGroup: 11, atomRank: 2)
!82 = !DILocation(line: 11, column: 35, scope: !74, atomGroup: 11, atomRank: 1)
!83 = !DILocation(line: 11, column: 33, scope: !74, atomGroup: 13, atomRank: 1)
!84 = !DILocation(line: 11, column: 29, scope: !74)
!85 = !DILocation(line: 11, column: 29, scope: !74, atomGroup: 12, atomRank: 2)
!86 = !DILocation(line: 11, column: 29, scope: !74, atomGroup: 12, atomRank: 1)
!87 = distinct !{!87, !88, !89, !90}
!88 = !DILocation(line: 11, column: 3, scope: !39)
!89 = !DILocation(line: 11, column: 57, scope: !39)
!90 = !{!"llvm.loop.mustprogress"}
!91 = !DILocation(line: 12, column: 18, scope: !27)
!92 = !DILocation(line: 12, column: 3, scope: !27)
!93 = !DILocation(line: 14, column: 1, scope: !27)
!94 = !DILocation(line: 13, column: 3, scope: !27, atomGroup: 15, atomRank: 1)
!95 = !DISubprogram(name: "printf", scope: !96, file: !96, line: 370, type: !97, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!96 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!97 = !DISubroutineType(types: !98)
!98 = !{!30, !99, null}
!99 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !100)
!100 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !101, size: 64)
!101 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
