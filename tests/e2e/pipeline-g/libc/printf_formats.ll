; @source: tests/e2e/src/libc/printf_formats.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/libc/printf_formats.c'
source_filename = "tests/e2e/src/libc/printf_formats.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [48 x i8] c"[%5d] [%-5d] [%05d] [%+d] [%x] [%X] [%o] [%#x]\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [33 x i8] c"[%c] [%s] [%10s] [%-10s] [%.3s]\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"str\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [6 x i8] c"right\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [5 x i8] c"left\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [9 x i8] c"truncate\00", align 1, !dbg !27
@.str.6 = private unnamed_addr constant [28 x i8] c"[%f] [%.2f] [%e] [%g] [%g]\0A\00", align 1, !dbg !32
@.str.7 = private unnamed_addr constant [44 x i8] c"[%ld] [%lu] [%lld] [%hhd] [%hd] [%zu] [%%]\0A\00", align 1, !dbg !37
@.str.8 = private unnamed_addr constant [11 x i8] c"%d-%s-%.1f\00", align 1, !dbg !42
@.str.9 = private unnamed_addr constant [2 x i8] c"x\00", align 1, !dbg !47

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !67 {
  %1 = alloca i32, align 4
  %2 = alloca [64 x i8], align 16
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef 42, i32 noundef 42, i32 noundef 42, i32 noundef 42, i32 noundef 255, i32 noundef 255, i32 noundef 8, i32 noundef 255), !dbg !77
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef 122, ptr noundef @.str.2, ptr noundef @.str.3, ptr noundef @.str.4, ptr noundef @.str.5), !dbg !78
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, double noundef 3.141590e+00, double noundef 2.718280e+00, double noundef f0x40C81CD6C8B43958, double noundef 1.000000e-04, double noundef 1.000000e+20), !dbg !79
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i64 noundef -1, i64 noundef 1099511627776, i64 noundef -4611686018427387904, i32 noundef 44, i32 noundef 4464, i64 noundef 8), !dbg !80
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !81
    #dbg_declare(ptr %2, !72, !DIExpression(), !82)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !83
    #dbg_declare(ptr %3, !76, !DIExpression(), !84)
  %8 = getelementptr inbounds [64 x i8], ptr %2, i64 0, i64 0, !dbg !85
  %9 = call i32 (ptr, i64, ptr, ...) @snprintf(ptr noundef %8, i64 noundef 64, ptr noundef @.str.8, i32 noundef 7, ptr noundef @.str.9, double noundef 2.500000e-01) #4, !dbg !86
  store i32 %9, ptr %3, align 4, !dbg !87, !tbaa !88
  %10 = getelementptr inbounds [64 x i8], ptr %2, i64 0, i64 0, !dbg !89
  %11 = call i32 @puts(ptr noundef %10), !dbg !90
  %12 = load i32, ptr %3, align 4, !dbg !91, !tbaa !88
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !92
  ret i32 %12, !dbg !93
}

declare !dbg !94 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nounwind
declare !dbg !101 i32 @snprintf(ptr noundef, i64 noundef, ptr noundef, ...) #3

declare !dbg !109 i32 @puts(ptr noundef) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!52}
!llvm.module.flags = !{!56, !57, !58, !59, !60}
!llvm.ident = !{!61}
!llvm.errno.tbaa = !{!62}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/libc/printf_formats.c", directory: ".", checksumkind: CSK_MD5, checksum: "107f9007b6494361d12f8c53c4b52a05")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 384, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 48)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 264, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 33)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 4)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 6)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 5)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 9)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !34, isLocal: true, isDefinition: true)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !35)
!35 = !{!36}
!36 = !DISubrange(count: 28)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !39, isLocal: true, isDefinition: true)
!39 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 352, elements: !40)
!40 = !{!41}
!41 = !DISubrange(count: 44)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !44, isLocal: true, isDefinition: true)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !45)
!45 = !{!46}
!46 = !DISubrange(count: 11)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !49, isLocal: true, isDefinition: true)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !50)
!50 = !{!51}
!51 = !DISubrange(count: 2)
!52 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !53, globals: !55, splitDebugInlining: false, nameTableKind: None)
!53 = !{!4, !54}
!54 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!55 = !{!0, !7, !12, !17, !22, !27, !32, !37, !42, !47}
!56 = !{i32 7, !"Dwarf Version", i32 5}
!57 = !{i32 2, !"Debug Info Version", i32 3}
!58 = !{i32 8, !"PIC Level", i32 2}
!59 = !{i32 7, !"PIE Level", i32 2}
!60 = !{i32 7, !"uwtable", i32 2}
!61 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!62 = !{!63, !64, i64 0}
!63 = !{!"__libc_errno", !64, i64 0}
!64 = !{!"int", !65, i64 0}
!65 = !{!"omnipotent char", !66, i64 0}
!66 = !{!"Simple C/C++ TBAA"}
!67 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !68, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !52, retainedNodes: !71, keyInstructions: true)
!68 = !DISubroutineType(types: !69)
!69 = !{!70}
!70 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!71 = !{!72, !76}
!72 = !DILocalVariable(name: "buf", scope: !67, file: !2, line: 7, type: !73)
!73 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 512, elements: !74)
!74 = !{!75}
!75 = !DISubrange(count: 64)
!76 = !DILocalVariable(name: "n", scope: !67, file: !2, line: 8, type: !70)
!77 = !DILocation(line: 3, column: 3, scope: !67)
!78 = !DILocation(line: 4, column: 3, scope: !67)
!79 = !DILocation(line: 5, column: 3, scope: !67)
!80 = !DILocation(line: 6, column: 3, scope: !67)
!81 = !DILocation(line: 7, column: 3, scope: !67)
!82 = !DILocation(line: 7, column: 8, scope: !67)
!83 = !DILocation(line: 8, column: 3, scope: !67)
!84 = !DILocation(line: 8, column: 7, scope: !67)
!85 = !DILocation(line: 8, column: 20, scope: !67)
!86 = !DILocation(line: 8, column: 11, scope: !67, atomGroup: 1, atomRank: 2)
!87 = !DILocation(line: 8, column: 7, scope: !67, atomGroup: 1, atomRank: 1)
!88 = !{!64, !64, i64 0}
!89 = !DILocation(line: 9, column: 8, scope: !67)
!90 = !DILocation(line: 9, column: 3, scope: !67)
!91 = !DILocation(line: 10, column: 10, scope: !67, atomGroup: 3, atomRank: 2)
!92 = !DILocation(line: 11, column: 1, scope: !67)
!93 = !DILocation(line: 10, column: 3, scope: !67, atomGroup: 3, atomRank: 1)
!94 = !DISubprogram(name: "printf", scope: !95, file: !95, line: 370, type: !96, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!95 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!96 = !DISubroutineType(types: !97)
!97 = !{!70, !98, null}
!98 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !99)
!99 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !100, size: 64)
!100 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!101 = !DISubprogram(name: "snprintf", scope: !95, file: !95, line: 392, type: !102, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!102 = !DISubroutineType(types: !103)
!103 = !{!70, !104, !106, !98, null}
!104 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !105)
!105 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!106 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !107, line: 18, baseType: !108)
!107 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!108 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!109 = !DISubprogram(name: "puts", scope: !95, file: !95, line: 718, type: !110, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!110 = !DISubroutineType(types: !111)
!111 = !{!70, !99}
