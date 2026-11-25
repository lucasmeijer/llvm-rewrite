; @source: tests/e2e/src/arith/int_widths.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/int_widths.c'
source_filename = "tests/e2e/src/arith/int_widths.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [12 x i8] c"%lld %d %u\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [11 x i8] c"%lld %llu\0A\00", align 1, !dbg !17

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !44 {
  %1 = alloca i32, align 4
  %2 = alloca i8, align 1
  %3 = alloca i8, align 1
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !54
    #dbg_declare(ptr %2, !48, !DIExpression(), !55)
  store i8 -100, ptr %2, align 1, !dbg !56, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !58
    #dbg_declare(ptr %3, !49, !DIExpression(), !59)
  store i8 -56, ptr %3, align 1, !dbg !60, !tbaa !57
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !61
    #dbg_declare(ptr %4, !50, !DIExpression(), !62)
  store i16 -30000, ptr %4, align 2, !dbg !63, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !66
    #dbg_declare(ptr %5, !51, !DIExpression(), !67)
  store i16 -5536, ptr %5, align 2, !dbg !68, !tbaa !64
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !69
    #dbg_declare(ptr %6, !52, !DIExpression(), !70)
  store i64 -5000000000, ptr %6, align 8, !dbg !71, !tbaa !72
  %8 = load i8, ptr %2, align 1, !dbg !74, !tbaa !57
  %9 = sext i8 %8 to i32, !dbg !74
  %10 = load i8, ptr %3, align 1, !dbg !75, !tbaa !57
  %11 = zext i8 %10 to i32, !dbg !75
  %12 = load i16, ptr %4, align 2, !dbg !76, !tbaa !64
  %13 = sext i16 %12 to i32, !dbg !76
  %14 = load i16, ptr %5, align 2, !dbg !77, !tbaa !64
  %15 = zext i16 %14 to i32, !dbg !77
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9, i32 noundef %11, i32 noundef %13, i32 noundef %15), !dbg !78
  %17 = load i8, ptr %2, align 1, !dbg !79, !tbaa !57
  %18 = sext i8 %17 to i32, !dbg !79
  %19 = sub nsw i32 %18, 100, !dbg !80
  %20 = trunc i32 %19 to i8, !dbg !81
  %21 = sext i8 %20 to i32, !dbg !81
  %22 = load i8, ptr %3, align 1, !dbg !82, !tbaa !57
  %23 = zext i8 %22 to i32, !dbg !82
  %24 = add nsw i32 %23, 100, !dbg !83
  %25 = trunc i32 %24 to i8, !dbg !84
  %26 = zext i8 %25 to i32, !dbg !84
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21, i32 noundef %26), !dbg !85
  %28 = load i16, ptr %4, align 2, !dbg !86, !tbaa !64
  %29 = sext i16 %28 to i32, !dbg !86
  %30 = mul nsw i32 %29, 2, !dbg !87
  %31 = trunc i32 %30 to i16, !dbg !88
  %32 = sext i16 %31 to i32, !dbg !88
  %33 = load i16, ptr %5, align 2, !dbg !89, !tbaa !64
  %34 = zext i16 %33 to i32, !dbg !89
  %35 = mul nsw i32 %34, 3, !dbg !90
  %36 = trunc i32 %35 to i16, !dbg !91
  %37 = zext i16 %36 to i32, !dbg !91
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, i32 noundef %37), !dbg !92
  %39 = load i64, ptr %6, align 8, !dbg !93, !tbaa !72
  %40 = load i64, ptr %6, align 8, !dbg !94, !tbaa !72
  %41 = trunc i64 %40 to i32, !dbg !95
  %42 = load i64, ptr %6, align 8, !dbg !96, !tbaa !72
  %43 = trunc i64 %42 to i32, !dbg !97
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %39, i32 noundef %41, i32 noundef %43), !dbg !98
  %45 = load i8, ptr %2, align 1, !dbg !99, !tbaa !57
  %46 = sext i8 %45 to i64, !dbg !100
  %47 = load i8, ptr %3, align 1, !dbg !101, !tbaa !57
  %48 = zext i8 %47 to i64, !dbg !102
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %46, i64 noundef %48), !dbg !103
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !104
    #dbg_declare(ptr %7, !53, !DIExpression(), !105)
  %50 = load i8, ptr %2, align 1, !dbg !106, !tbaa !57
  %51 = sext i8 %50 to i32, !dbg !106
  %52 = load i8, ptr %3, align 1, !dbg !107, !tbaa !57
  %53 = zext i8 %52 to i32, !dbg !107
  %54 = add nsw i32 %51, %53, !dbg !108
  %55 = load i16, ptr %4, align 2, !dbg !109, !tbaa !64
  %56 = sext i16 %55 to i32, !dbg !109
  %57 = add nsw i32 %54, %56, !dbg !110
  %58 = load i16, ptr %5, align 2, !dbg !111, !tbaa !64
  %59 = zext i16 %58 to i32, !dbg !111
  %60 = add nsw i32 %57, %59, !dbg !112
  store i32 %60, ptr %7, align 4, !dbg !113, !tbaa !114
  %61 = load i32, ptr %7, align 4, !dbg !115, !tbaa !114
  %62 = and i32 %61, 255, !dbg !116
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !117
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !117
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !117
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !117
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !117
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !117
  ret i32 %62, !dbg !118
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !119 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!33, !34, !35, !36, !37}
!llvm.ident = !{!38}
!llvm.errno.tbaa = !{!39}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/int_widths.c", directory: ".", checksumkind: CSK_MD5, checksum: "c8c61a78ec9319063e375f866a5bb3fa")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 7)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 12)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 11)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !23, globals: !32, splitDebugInlining: false, nameTableKind: None)
!23 = !{!24, !25, !26, !27, !28, !29, !30, !31}
!24 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!25 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!26 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!27 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!30 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!31 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!32 = !{!0, !7, !12, !17}
!33 = !{i32 7, !"Dwarf Version", i32 5}
!34 = !{i32 2, !"Debug Info Version", i32 3}
!35 = !{i32 8, !"PIC Level", i32 2}
!36 = !{i32 7, !"PIE Level", i32 2}
!37 = !{i32 7, !"uwtable", i32 2}
!38 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!39 = !{!40, !41, i64 0}
!40 = !{!"__libc_errno", !41, i64 0}
!41 = !{!"int", !42, i64 0}
!42 = !{!"omnipotent char", !43, i64 0}
!43 = !{!"Simple C/C++ TBAA"}
!44 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !45, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !22, retainedNodes: !47, keyInstructions: true)
!45 = !DISubroutineType(types: !46)
!46 = !{!28}
!47 = !{!48, !49, !50, !51, !52, !53}
!48 = !DILocalVariable(name: "sc", scope: !44, file: !2, line: 3, type: !24)
!49 = !DILocalVariable(name: "uc", scope: !44, file: !2, line: 4, type: !25)
!50 = !DILocalVariable(name: "ss", scope: !44, file: !2, line: 5, type: !26)
!51 = !DILocalVariable(name: "us", scope: !44, file: !2, line: 6, type: !27)
!52 = !DILocalVariable(name: "ll", scope: !44, file: !2, line: 7, type: !30)
!53 = !DILocalVariable(name: "sum", scope: !44, file: !2, line: 13, type: !28)
!54 = !DILocation(line: 3, column: 3, scope: !44)
!55 = !DILocation(line: 3, column: 15, scope: !44)
!56 = !DILocation(line: 3, column: 15, scope: !44, atomGroup: 1, atomRank: 1)
!57 = !{!42, !42, i64 0}
!58 = !DILocation(line: 4, column: 3, scope: !44)
!59 = !DILocation(line: 4, column: 17, scope: !44)
!60 = !DILocation(line: 4, column: 17, scope: !44, atomGroup: 2, atomRank: 1)
!61 = !DILocation(line: 5, column: 3, scope: !44)
!62 = !DILocation(line: 5, column: 9, scope: !44)
!63 = !DILocation(line: 5, column: 9, scope: !44, atomGroup: 3, atomRank: 1)
!64 = !{!65, !65, i64 0}
!65 = !{!"short", !42, i64 0}
!66 = !DILocation(line: 6, column: 3, scope: !44)
!67 = !DILocation(line: 6, column: 18, scope: !44)
!68 = !DILocation(line: 6, column: 18, scope: !44, atomGroup: 4, atomRank: 1)
!69 = !DILocation(line: 7, column: 3, scope: !44)
!70 = !DILocation(line: 7, column: 13, scope: !44)
!71 = !DILocation(line: 7, column: 13, scope: !44, atomGroup: 5, atomRank: 1)
!72 = !{!73, !73, i64 0}
!73 = !{!"long long", !42, i64 0}
!74 = !DILocation(line: 8, column: 27, scope: !44)
!75 = !DILocation(line: 8, column: 31, scope: !44)
!76 = !DILocation(line: 8, column: 35, scope: !44)
!77 = !DILocation(line: 8, column: 39, scope: !44)
!78 = !DILocation(line: 8, column: 3, scope: !44)
!79 = !DILocation(line: 9, column: 35, scope: !44)
!80 = !DILocation(line: 9, column: 38, scope: !44)
!81 = !DILocation(line: 9, column: 21, scope: !44)
!82 = !DILocation(line: 9, column: 62, scope: !44)
!83 = !DILocation(line: 9, column: 65, scope: !44)
!84 = !DILocation(line: 9, column: 46, scope: !44)
!85 = !DILocation(line: 9, column: 3, scope: !44)
!86 = !DILocation(line: 10, column: 29, scope: !44)
!87 = !DILocation(line: 10, column: 32, scope: !44)
!88 = !DILocation(line: 10, column: 21, scope: !44)
!89 = !DILocation(line: 10, column: 55, scope: !44)
!90 = !DILocation(line: 10, column: 58, scope: !44)
!91 = !DILocation(line: 10, column: 38, scope: !44)
!92 = !DILocation(line: 10, column: 3, scope: !44)
!93 = !DILocation(line: 11, column: 26, scope: !44)
!94 = !DILocation(line: 11, column: 35, scope: !44)
!95 = !DILocation(line: 11, column: 30, scope: !44)
!96 = !DILocation(line: 11, column: 49, scope: !44)
!97 = !DILocation(line: 11, column: 39, scope: !44)
!98 = !DILocation(line: 11, column: 3, scope: !44)
!99 = !DILocation(line: 12, column: 36, scope: !44)
!100 = !DILocation(line: 12, column: 25, scope: !44)
!101 = !DILocation(line: 12, column: 60, scope: !44)
!102 = !DILocation(line: 12, column: 40, scope: !44)
!103 = !DILocation(line: 12, column: 3, scope: !44)
!104 = !DILocation(line: 13, column: 3, scope: !44)
!105 = !DILocation(line: 13, column: 7, scope: !44)
!106 = !DILocation(line: 13, column: 13, scope: !44)
!107 = !DILocation(line: 13, column: 18, scope: !44)
!108 = !DILocation(line: 13, column: 16, scope: !44)
!109 = !DILocation(line: 13, column: 23, scope: !44)
!110 = !DILocation(line: 13, column: 21, scope: !44)
!111 = !DILocation(line: 13, column: 28, scope: !44)
!112 = !DILocation(line: 13, column: 26, scope: !44, atomGroup: 6, atomRank: 2)
!113 = !DILocation(line: 13, column: 7, scope: !44, atomGroup: 6, atomRank: 1)
!114 = !{!41, !41, i64 0}
!115 = !DILocation(line: 14, column: 10, scope: !44)
!116 = !DILocation(line: 14, column: 14, scope: !44, atomGroup: 8, atomRank: 2)
!117 = !DILocation(line: 15, column: 1, scope: !44)
!118 = !DILocation(line: 14, column: 3, scope: !44, atomGroup: 8, atomRank: 1)
!119 = !DISubprogram(name: "printf", scope: !120, file: !120, line: 370, type: !121, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!120 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!121 = !DISubroutineType(types: !122)
!122 = !{!28, !123, null}
!123 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !124)
!124 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !125, size: 64)
!125 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
