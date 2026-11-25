; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-008.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-008.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-008.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.a = type { i64, i64 }

@d = dso_local global %struct.a zeroinitializer, align 8, !dbg !0
@s = dso_local global %struct.a zeroinitializer, align 8, !dbg !29
@e = dso_local global i64 0, align 8, !dbg !22
@__const.main.h = private unnamed_addr constant %struct.a { i64 0, i64 9 }, align 8
@.str = private unnamed_addr constant [11 x i8] c"d.b = %li\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [11 x i8] c"d.c = %li\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [11 x i8] c"s.b = %li\0A\00", align 1, !dbg !13
@.str.3 = private unnamed_addr constant [11 x i8] c"s.c = %li\0A\00", align 1, !dbg !15
@.str.4 = private unnamed_addr constant [9 x i8] c"e = %li\0A\00", align 1, !dbg !17

; Function Attrs: nounwind uwtable
define dso_local void @f(ptr noundef %0) #0 !dbg !46 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !52
    #dbg_declare(ptr %2, !51, !DIExpression(), !55)
  %3 = load ptr, ptr %2, align 8, !dbg !56, !tbaa !52
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 @d, ptr align 8 %3, i64 16, i1 false), !dbg !57, !tbaa.struct !58
  ret void, !dbg !61
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !62 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca %struct.a, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !73
    #dbg_declare(ptr %2, !67, !DIExpression(), !74)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !75
    #dbg_declare(ptr %3, !68, !DIExpression(), !76)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !77
    #dbg_declare(ptr %4, !69, !DIExpression(), !78)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !79
    #dbg_declare(ptr %5, !70, !DIExpression(), !80)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !81
    #dbg_declare(ptr %6, !71, !DIExpression(), !82)
  store i64 -7988785259004943837, ptr %6, align 8, !dbg !83, !tbaa !59
  store i64 -7, ptr %5, align 8, !dbg !84, !tbaa !59
  store i64 -7, ptr %4, align 8, !dbg !85, !tbaa !59
  store i64 -7988785259004943837, ptr %3, align 8, !dbg !86, !tbaa !59
  store i64 -6, ptr %2, align 8, !dbg !87, !tbaa !59
  %8 = load i64, ptr %3, align 8, !dbg !88, !tbaa !59
  store i64 %8, ptr @s, align 8, !dbg !89, !tbaa !90
  %9 = load i64, ptr %2, align 8, !dbg !92, !tbaa !59
  store i64 %9, ptr getelementptr inbounds nuw (i8, ptr @s, i64 8), align 8, !dbg !93, !tbaa !94
  %10 = load i64, ptr %4, align 8, !dbg !95, !tbaa !59
  store i64 %10, ptr @e, align 8, !dbg !96, !tbaa !59
  %11 = load i64, ptr %6, align 8, !dbg !97, !tbaa !59
  store i64 %11, ptr @d, align 8, !dbg !98, !tbaa !90
  %12 = load i64, ptr %5, align 8, !dbg !99, !tbaa !59
  store i64 %12, ptr getelementptr inbounds nuw (i8, ptr @d, i64 8), align 8, !dbg !100, !tbaa !94
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !101
    #dbg_declare(ptr %7, !72, !DIExpression(), !102)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %7, ptr align 8 @__const.main.h, i64 16, i1 false), !dbg !103
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 @s, ptr align 8 %7, i64 16, i1 false), !dbg !104, !tbaa.struct !58
  %13 = getelementptr inbounds nuw %struct.a, ptr %7, i32 0, i32 1, !dbg !105
  %14 = load i64, ptr %13, align 8, !dbg !106, !tbaa !94
  store i64 %14, ptr @e, align 8, !dbg !107, !tbaa !59
  call void @f(ptr noundef %7), !dbg !108
  %15 = load i64, ptr @d, align 8, !dbg !109, !tbaa !90
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %15), !dbg !110
  %17 = load i64, ptr getelementptr inbounds nuw (i8, ptr @d, i64 8), align 8, !dbg !111, !tbaa !94
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %17), !dbg !112
  %19 = load i64, ptr @s, align 8, !dbg !113, !tbaa !90
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %19), !dbg !114
  %21 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s, i64 8), align 8, !dbg !115, !tbaa !94
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %21), !dbg !116
  %23 = load i64, ptr @e, align 8, !dbg !117, !tbaa !59
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %23), !dbg !118
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !119
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !119
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !119
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !119
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !119
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !119
  ret i32 0, !dbg !120
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !121 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!35, !36, !37, !38, !39}
!llvm.ident = !{!40}
!llvm.errno.tbaa = !{!41}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 8, type: !31, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-008.c", directory: ".", checksumkind: CSK_MD5, checksum: "abd636ba0d3fefc71e8abcae3cc2f8e3")
!4 = !{!5, !11, !13, !15, !17, !0, !22, !29}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 39, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 88, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 11)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 40, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 41, type: !7, isLocal: true, isDefinition: true)
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(scope: null, file: !3, line: 42, type: !7, isLocal: true, isDefinition: true)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !3, line: 43, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 9)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 10, type: !24, isLocal: false, isDefinition: true)
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !25, line: 27, baseType: !26)
!25 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!26 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !27, line: 44, baseType: !28)
!27 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!28 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(name: "s", scope: !2, file: !3, line: 14, type: !31, isLocal: false, isDefinition: true)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "a", file: !3, line: 5, size: 128, elements: !32)
!32 = !{!33, !34}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !31, file: !3, line: 6, baseType: !24, size: 64)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !31, file: !3, line: 7, baseType: !24, size: 64, offset: 64)
!35 = !{i32 7, !"Dwarf Version", i32 5}
!36 = !{i32 2, !"Debug Info Version", i32 3}
!37 = !{i32 8, !"PIC Level", i32 2}
!38 = !{i32 7, !"PIE Level", i32 2}
!39 = !{i32 7, !"uwtable", i32 2}
!40 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!41 = !{!42, !43, i64 0}
!42 = !{!"__libc_errno", !43, i64 0}
!43 = !{!"int", !44, i64 0}
!44 = !{!"omnipotent char", !45, i64 0}
!45 = !{!"Simple C/C++ TBAA"}
!46 = distinct !DISubprogram(name: "f", scope: !3, file: !3, line: 12, type: !47, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !50, keyInstructions: true)
!47 = !DISubroutineType(types: !48)
!48 = !{null, !49}
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!50 = !{!51}
!51 = !DILocalVariable(name: "g", arg: 1, scope: !46, file: !3, line: 12, type: !49)
!52 = !{!53, !53, i64 0}
!53 = !{!"p1 _ZTS1a", !54, i64 0}
!54 = !{!"any pointer", !44, i64 0}
!55 = !DILocation(line: 12, column: 18, scope: !46)
!56 = !DILocation(line: 12, column: 28, scope: !46)
!57 = !DILocation(line: 12, column: 27, scope: !46, atomGroup: 1, atomRank: 1)
!58 = !{i64 0, i64 8, !59, i64 8, i64 8, !59}
!59 = !{!60, !60, i64 0}
!60 = !{!"long", !44, i64 0}
!61 = !DILocation(line: 12, column: 31, scope: !46, atomGroup: 2, atomRank: 1)
!62 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !63, scopeLine: 16, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !66, keyInstructions: true)
!63 = !DISubroutineType(types: !64)
!64 = !{!65}
!65 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!66 = !{!67, !68, !69, !70, !71, !72}
!67 = !DILocalVariable(name: "val_5", scope: !62, file: !3, line: 17, type: !24)
!68 = !DILocalVariable(name: "val_4", scope: !62, file: !3, line: 18, type: !24)
!69 = !DILocalVariable(name: "val_3", scope: !62, file: !3, line: 19, type: !24)
!70 = !DILocalVariable(name: "val_2", scope: !62, file: !3, line: 20, type: !24)
!71 = !DILocalVariable(name: "val_1", scope: !62, file: !3, line: 21, type: !24)
!72 = !DILocalVariable(name: "h", scope: !62, file: !3, line: 34, type: !31)
!73 = !DILocation(line: 17, column: 3, scope: !62)
!74 = !DILocation(line: 17, column: 11, scope: !62)
!75 = !DILocation(line: 18, column: 3, scope: !62)
!76 = !DILocation(line: 18, column: 11, scope: !62)
!77 = !DILocation(line: 19, column: 3, scope: !62)
!78 = !DILocation(line: 19, column: 11, scope: !62)
!79 = !DILocation(line: 20, column: 3, scope: !62)
!80 = !DILocation(line: 20, column: 11, scope: !62)
!81 = !DILocation(line: 21, column: 3, scope: !62)
!82 = !DILocation(line: 21, column: 11, scope: !62)
!83 = !DILocation(line: 23, column: 9, scope: !62, atomGroup: 1, atomRank: 1)
!84 = !DILocation(line: 24, column: 9, scope: !62, atomGroup: 2, atomRank: 1)
!85 = !DILocation(line: 25, column: 9, scope: !62, atomGroup: 3, atomRank: 1)
!86 = !DILocation(line: 26, column: 9, scope: !62, atomGroup: 4, atomRank: 1)
!87 = !DILocation(line: 27, column: 9, scope: !62, atomGroup: 5, atomRank: 1)
!88 = !DILocation(line: 29, column: 9, scope: !62, atomGroup: 6, atomRank: 2)
!89 = !DILocation(line: 29, column: 7, scope: !62, atomGroup: 6, atomRank: 1)
!90 = !{!91, !60, i64 0}
!91 = !{!"a", !60, i64 0, !60, i64 8}
!92 = !DILocation(line: 30, column: 9, scope: !62, atomGroup: 7, atomRank: 2)
!93 = !DILocation(line: 30, column: 7, scope: !62, atomGroup: 7, atomRank: 1)
!94 = !{!91, !60, i64 8}
!95 = !DILocation(line: 31, column: 7, scope: !62, atomGroup: 8, atomRank: 2)
!96 = !DILocation(line: 31, column: 5, scope: !62, atomGroup: 8, atomRank: 1)
!97 = !DILocation(line: 32, column: 9, scope: !62, atomGroup: 9, atomRank: 2)
!98 = !DILocation(line: 32, column: 7, scope: !62, atomGroup: 9, atomRank: 1)
!99 = !DILocation(line: 33, column: 9, scope: !62, atomGroup: 10, atomRank: 2)
!100 = !DILocation(line: 33, column: 7, scope: !62, atomGroup: 10, atomRank: 1)
!101 = !DILocation(line: 34, column: 3, scope: !62)
!102 = !DILocation(line: 34, column: 12, scope: !62)
!103 = !DILocation(line: 34, column: 12, scope: !62, atomGroup: 11, atomRank: 1)
!104 = !DILocation(line: 35, column: 7, scope: !62, atomGroup: 12, atomRank: 1)
!105 = !DILocation(line: 36, column: 9, scope: !62)
!106 = !DILocation(line: 36, column: 9, scope: !62, atomGroup: 13, atomRank: 2)
!107 = !DILocation(line: 36, column: 5, scope: !62, atomGroup: 13, atomRank: 1)
!108 = !DILocation(line: 37, column: 3, scope: !62)
!109 = !DILocation(line: 39, column: 35, scope: !62)
!110 = !DILocation(line: 39, column: 3, scope: !62)
!111 = !DILocation(line: 40, column: 35, scope: !62)
!112 = !DILocation(line: 40, column: 3, scope: !62)
!113 = !DILocation(line: 41, column: 35, scope: !62)
!114 = !DILocation(line: 41, column: 3, scope: !62)
!115 = !DILocation(line: 42, column: 35, scope: !62)
!116 = !DILocation(line: 42, column: 3, scope: !62)
!117 = !DILocation(line: 43, column: 31, scope: !62)
!118 = !DILocation(line: 43, column: 3, scope: !62)
!119 = !DILocation(line: 46, column: 1, scope: !62)
!120 = !DILocation(line: 45, column: 3, scope: !62, atomGroup: 15, atomRank: 1)
!121 = !DISubprogram(name: "printf", scope: !122, file: !122, line: 370, type: !123, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!122 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!123 = !DISubroutineType(types: !124)
!124 = !{!65, !125, null}
!125 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !126)
!126 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !127, size: 64)
!127 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
