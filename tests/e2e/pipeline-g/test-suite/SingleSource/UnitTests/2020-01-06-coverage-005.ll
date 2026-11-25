; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-005.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-005.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-005.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@b = dso_local global i64 0, align 8, !dbg !0
@r = dso_local global ptr null, align 8, !dbg !48
@s = dso_local global ptr null, align 8, !dbg !50
@p = dso_local global ptr null, align 8, !dbg !39
@e = dso_local global i16 0, align 2, !dbg !33
@t = dso_local global ptr null, align 8, !dbg !52
@q = dso_local global ptr null, align 8, !dbg !45
@c = dso_local global i32 0, align 4, !dbg !29
@d = dso_local global i32 0, align 4, !dbg !31
@a = dso_local global i32 0, align 4, !dbg !22
@.str = private unnamed_addr constant [8 x i8] c"a = %u\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [9 x i8] c"b = %lu\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"c = %u\0A\00", align 1, !dbg !16
@.str.3 = private unnamed_addr constant [8 x i8] c"d = %u\0A\00", align 1, !dbg !18
@.str.4 = private unnamed_addr constant [9 x i8] c"e = %hi\0A\00", align 1, !dbg !20

; Function Attrs: nounwind uwtable
define dso_local void @h() #0 !dbg !65 {
  %1 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !70
    #dbg_declare(ptr %1, !69, !DIExpression(), !71)
  store ptr @b, ptr %1, align 8, !dbg !72, !tbaa !73
  %2 = load ptr, ptr %1, align 8, !dbg !76, !tbaa !73
  store ptr %2, ptr @r, align 8, !dbg !77, !tbaa !73
  %3 = load ptr, ptr %1, align 8, !dbg !78, !tbaa !73
  store i64 6, ptr %3, align 8, !dbg !79, !tbaa !80
  call void @g(), !dbg !82
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !83
  ret void, !dbg !84
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @g() #0 !dbg !85 {
  %1 = alloca ptr, align 8
  %2 = alloca ptr, align 8
  br label %3, !dbg !91

3:                                                ; preds = %22, %0
    #dbg_label(!87, !92)
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !93
    #dbg_declare(ptr %1, !88, !DIExpression(), !94)
  store ptr @b, ptr %1, align 8, !dbg !95, !tbaa !73
  %4 = load ptr, ptr %1, align 8, !dbg !96, !tbaa !73
  store ptr %4, ptr @s, align 8, !dbg !97, !tbaa !73
  %5 = load ptr, ptr %1, align 8, !dbg !98, !tbaa !73
  store ptr %5, ptr @p, align 8, !dbg !99, !tbaa !73
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !100
    #dbg_declare(ptr %2, !90, !DIExpression(), !101)
  store ptr @e, ptr %2, align 8, !dbg !102, !tbaa !103
  %6 = load ptr, ptr %2, align 8, !dbg !105, !tbaa !103
  store ptr %6, ptr @t, align 8, !dbg !106, !tbaa !103
  %7 = load ptr, ptr %2, align 8, !dbg !107, !tbaa !103
  store ptr %7, ptr @q, align 8, !dbg !108, !tbaa !103
  %8 = load ptr, ptr %2, align 8, !dbg !109, !tbaa !103
  %9 = load i16, ptr %8, align 2, !dbg !110, !tbaa !111
  %10 = add i16 %9, -1, !dbg !113
  store i16 %10, ptr %8, align 2, !dbg !114, !tbaa !111
  %11 = load i32, ptr @c, align 4, !dbg !115, !tbaa !116
  %12 = zext i32 %11 to i64, !dbg !115
  %13 = load ptr, ptr %1, align 8, !dbg !117, !tbaa !73
  %14 = load i64, ptr %13, align 8, !dbg !118, !tbaa !80
  %15 = and i64 %14, %12, !dbg !119
  store i64 %15, ptr %13, align 8, !dbg !120, !tbaa !80
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !121
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !121
  br label %16, !dbg !122

16:                                               ; preds = %24, %3
  %17 = load i32, ptr @d, align 4, !dbg !123, !tbaa !116
  %18 = icmp ne i32 %17, 0, !dbg !126
  br i1 %18, label %19, label %26, !dbg !127

19:                                               ; preds = %16
  %20 = load i16, ptr @e, align 2, !dbg !128, !tbaa !111
  %21 = icmp ne i16 %20, 0, !dbg !130
  br i1 %21, label %22, label %23, !dbg !131

22:                                               ; preds = %19
  br label %3, !dbg !132

23:                                               ; preds = %19
  br label %24, !dbg !133

24:                                               ; preds = %23
  %25 = load i32, ptr @d, align 4, !dbg !134, !tbaa !116
  store i32 %25, ptr @a, align 4, !dbg !135, !tbaa !116
  br label %16, !dbg !136, !llvm.loop !137

26:                                               ; preds = %16
  ret void, !dbg !141
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !142 {
  %1 = alloca i32, align 4
  %2 = alloca i16, align 2
  %3 = alloca i16, align 2
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i16, align 2
  %9 = alloca i16, align 2
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i16, align 2
  %13 = alloca i64, align 8
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !165
    #dbg_declare(ptr %2, !147, !DIExpression(), !166)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !167
    #dbg_declare(ptr %3, !148, !DIExpression(), !168)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !169
    #dbg_declare(ptr %4, !149, !DIExpression(), !170)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !171
    #dbg_declare(ptr %5, !153, !DIExpression(), !172)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !173
    #dbg_declare(ptr %6, !154, !DIExpression(), !174)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !175
    #dbg_declare(ptr %7, !155, !DIExpression(), !176)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !177
    #dbg_declare(ptr %8, !156, !DIExpression(), !178)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !179
    #dbg_declare(ptr %9, !157, !DIExpression(), !180)
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !181
    #dbg_declare(ptr %10, !158, !DIExpression(), !182)
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !183
    #dbg_declare(ptr %11, !159, !DIExpression(), !184)
  call void @llvm.lifetime.start.p0(ptr %12) #3, !dbg !185
    #dbg_declare(ptr %12, !160, !DIExpression(), !186)
  call void @llvm.lifetime.start.p0(ptr %13) #3, !dbg !187
    #dbg_declare(ptr %13, !161, !DIExpression(), !188)
  call void @llvm.lifetime.start.p0(ptr %14) #3, !dbg !189
    #dbg_declare(ptr %14, !162, !DIExpression(), !190)
  call void @llvm.lifetime.start.p0(ptr %15) #3, !dbg !191
    #dbg_declare(ptr %15, !163, !DIExpression(), !192)
  call void @llvm.lifetime.start.p0(ptr %16) #3, !dbg !193
    #dbg_declare(ptr %16, !164, !DIExpression(), !194)
  store i32 16777101, ptr %16, align 4, !dbg !195, !tbaa !116
  store i32 -6, ptr %15, align 4, !dbg !196, !tbaa !116
  store i32 0, ptr %14, align 4, !dbg !197, !tbaa !116
  store i64 256, ptr %13, align 8, !dbg !198, !tbaa !80
  store i16 -7, ptr %12, align 2, !dbg !199, !tbaa !111
  store i64 -9223372032559808512, ptr %10, align 8, !dbg !200, !tbaa !80
  store i16 0, ptr %8, align 2, !dbg !201, !tbaa !111
  store i64 -72318388763361280, ptr %6, align 8, !dbg !202, !tbaa !80
  store i64 0, ptr %4, align 8, !dbg !203, !tbaa !80
  store i16 0, ptr %2, align 2, !dbg !204, !tbaa !111
  %17 = load i64, ptr %10, align 8, !dbg !205, !tbaa !80
  store i64 %17, ptr %11, align 8, !dbg !206, !tbaa !80
  %18 = load i16, ptr %8, align 2, !dbg !207, !tbaa !111
  store i16 %18, ptr %9, align 2, !dbg !208, !tbaa !111
  %19 = load i64, ptr %6, align 8, !dbg !209, !tbaa !80
  store i64 %19, ptr %7, align 8, !dbg !210, !tbaa !80
  %20 = load i64, ptr %4, align 8, !dbg !211, !tbaa !80
  store i64 %20, ptr %5, align 8, !dbg !212, !tbaa !80
  %21 = load i16, ptr %2, align 2, !dbg !213, !tbaa !111
  store i16 %21, ptr %3, align 2, !dbg !214, !tbaa !111
  store ptr %3, ptr @t, align 8, !dbg !215, !tbaa !103
  store ptr %5, ptr @s, align 8, !dbg !216, !tbaa !73
  store ptr %7, ptr @r, align 8, !dbg !217, !tbaa !73
  store ptr %9, ptr @q, align 8, !dbg !218, !tbaa !103
  store ptr %11, ptr @p, align 8, !dbg !219, !tbaa !73
  %22 = load i16, ptr %12, align 2, !dbg !220, !tbaa !111
  store i16 %22, ptr @e, align 2, !dbg !221, !tbaa !111
  %23 = load i64, ptr %13, align 8, !dbg !222, !tbaa !80
  store i64 %23, ptr @b, align 8, !dbg !223, !tbaa !80
  %24 = load i32, ptr %14, align 4, !dbg !224, !tbaa !116
  store i32 %24, ptr @d, align 4, !dbg !225, !tbaa !116
  %25 = load i32, ptr %15, align 4, !dbg !226, !tbaa !116
  store i32 %25, ptr @c, align 4, !dbg !227, !tbaa !116
  %26 = load i32, ptr %16, align 4, !dbg !228, !tbaa !116
  store i32 %26, ptr @a, align 4, !dbg !229, !tbaa !116
  call void @h(), !dbg !230
  call void @g(), !dbg !231
  %27 = load i32, ptr @a, align 4, !dbg !232, !tbaa !116
  %28 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %27), !dbg !233
  %29 = load i64, ptr @b, align 8, !dbg !234, !tbaa !80
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %29), !dbg !235
  %31 = load i32, ptr @c, align 4, !dbg !236, !tbaa !116
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %31), !dbg !237
  %33 = load i32, ptr @d, align 4, !dbg !238, !tbaa !116
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %33), !dbg !239
  %35 = load i16, ptr @e, align 2, !dbg !240, !tbaa !111
  %36 = sext i16 %35 to i32, !dbg !240
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %36), !dbg !241
  call void @llvm.lifetime.end.p0(ptr %16) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %15) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %14) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %13) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %12) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !242
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !242
  ret i32 0, !dbg !243
}

declare !dbg !244 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!54, !55, !56, !57, !58}
!llvm.ident = !{!59}
!llvm.errno.tbaa = !{!60}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !42, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-005.c", directory: ".", checksumkind: CSK_MD5, checksum: "c179c114fe3da012a335e4cd5f635dd0")
!4 = !{!5, !11, !16, !18, !20, !22, !29, !31, !0, !33, !39, !45, !48, !50, !52}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 85, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 86, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 9)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 87, type: !7, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 88, type: !7, isLocal: true, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !3, line: 89, type: !13, isLocal: true, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !24, isLocal: false, isDefinition: true)
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !25, line: 26, baseType: !26)
!25 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!26 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !27, line: 42, baseType: !28)
!27 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!28 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 5, type: !24, isLocal: false, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 5, type: !24, isLocal: false, isDefinition: true)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 7, type: !35, isLocal: false, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !36, line: 25, baseType: !37)
!36 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!37 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !27, line: 39, baseType: !38)
!38 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 8, type: !41, isLocal: false, isDefinition: true)
!41 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !42, size: 64)
!42 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !25, line: 27, baseType: !43)
!43 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !27, line: 45, baseType: !44)
!44 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(name: "q", scope: !2, file: !3, line: 9, type: !47, isLocal: false, isDefinition: true)
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !35, size: 64)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(name: "r", scope: !2, file: !3, line: 11, type: !41, isLocal: false, isDefinition: true)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(name: "s", scope: !2, file: !3, line: 20, type: !41, isLocal: false, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "t", scope: !2, file: !3, line: 21, type: !47, isLocal: false, isDefinition: true)
!54 = !{i32 7, !"Dwarf Version", i32 5}
!55 = !{i32 2, !"Debug Info Version", i32 3}
!56 = !{i32 8, !"PIC Level", i32 2}
!57 = !{i32 7, !"PIE Level", i32 2}
!58 = !{i32 7, !"uwtable", i32 2}
!59 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!60 = !{!61, !62, i64 0}
!61 = !{!"__libc_errno", !62, i64 0}
!62 = !{!"int", !63, i64 0}
!63 = !{!"omnipotent char", !64, i64 0}
!64 = !{!"Simple C/C++ TBAA"}
!65 = distinct !DISubprogram(name: "h", scope: !3, file: !3, line: 13, type: !66, scopeLine: 13, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !68, keyInstructions: true)
!66 = !DISubroutineType(types: !67)
!67 = !{null}
!68 = !{!69}
!69 = !DILocalVariable(name: "f", scope: !65, file: !3, line: 14, type: !41)
!70 = !DILocation(line: 14, column: 3, scope: !65)
!71 = !DILocation(line: 14, column: 13, scope: !65)
!72 = !DILocation(line: 14, column: 13, scope: !65, atomGroup: 1, atomRank: 1)
!73 = !{!74, !74, i64 0}
!74 = !{!"p1 long", !75, i64 0}
!75 = !{!"any pointer", !63, i64 0}
!76 = !DILocation(line: 15, column: 7, scope: !65, atomGroup: 2, atomRank: 2)
!77 = !DILocation(line: 15, column: 5, scope: !65, atomGroup: 2, atomRank: 1)
!78 = !DILocation(line: 16, column: 4, scope: !65)
!79 = !DILocation(line: 16, column: 6, scope: !65, atomGroup: 3, atomRank: 1)
!80 = !{!81, !81, i64 0}
!81 = !{!"long", !63, i64 0}
!82 = !DILocation(line: 17, column: 3, scope: !65)
!83 = !DILocation(line: 18, column: 1, scope: !65)
!84 = !DILocation(line: 18, column: 1, scope: !65, atomGroup: 4, atomRank: 1)
!85 = distinct !DISubprogram(name: "g", scope: !3, file: !3, line: 23, type: !66, scopeLine: 23, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !86, keyInstructions: true)
!86 = !{!87, !88, !90}
!87 = !DILabel(scope: !85, name: "i", file: !3, line: 24, column: 1)
!88 = !DILocalVariable(name: "j", scope: !89, file: !3, line: 25, type: !41)
!89 = distinct !DILexicalBlock(scope: !85, file: !3, line: 24, column: 5)
!90 = !DILocalVariable(name: "k", scope: !89, file: !3, line: 28, type: !47)
!91 = !DILocation(line: 23, column: 10, scope: !85)
!92 = !DILocation(line: 24, column: 1, scope: !85)
!93 = !DILocation(line: 25, column: 3, scope: !89)
!94 = !DILocation(line: 25, column: 13, scope: !89)
!95 = !DILocation(line: 25, column: 13, scope: !89, atomGroup: 1, atomRank: 1)
!96 = !DILocation(line: 26, column: 7, scope: !89, atomGroup: 2, atomRank: 2)
!97 = !DILocation(line: 26, column: 5, scope: !89, atomGroup: 2, atomRank: 1)
!98 = !DILocation(line: 27, column: 7, scope: !89, atomGroup: 3, atomRank: 2)
!99 = !DILocation(line: 27, column: 5, scope: !89, atomGroup: 3, atomRank: 1)
!100 = !DILocation(line: 28, column: 3, scope: !89)
!101 = !DILocation(line: 28, column: 12, scope: !89)
!102 = !DILocation(line: 28, column: 12, scope: !89, atomGroup: 4, atomRank: 1)
!103 = !{!104, !104, i64 0}
!104 = !{!"p1 short", !75, i64 0}
!105 = !DILocation(line: 29, column: 7, scope: !89, atomGroup: 5, atomRank: 2)
!106 = !DILocation(line: 29, column: 5, scope: !89, atomGroup: 5, atomRank: 1)
!107 = !DILocation(line: 30, column: 7, scope: !89, atomGroup: 6, atomRank: 2)
!108 = !DILocation(line: 30, column: 5, scope: !89, atomGroup: 6, atomRank: 1)
!109 = !DILocation(line: 31, column: 6, scope: !89)
!110 = !DILocation(line: 31, column: 3, scope: !89)
!111 = !{!112, !112, i64 0}
!112 = !{!"short", !63, i64 0}
!113 = !DILocation(line: 31, column: 3, scope: !89, atomGroup: 7, atomRank: 2)
!114 = !DILocation(line: 31, column: 3, scope: !89, atomGroup: 7, atomRank: 1)
!115 = !DILocation(line: 32, column: 9, scope: !89)
!116 = !{!62, !62, i64 0}
!117 = !DILocation(line: 32, column: 4, scope: !89)
!118 = !DILocation(line: 32, column: 6, scope: !89)
!119 = !DILocation(line: 32, column: 6, scope: !89, atomGroup: 8, atomRank: 2)
!120 = !DILocation(line: 32, column: 6, scope: !89, atomGroup: 8, atomRank: 1)
!121 = !DILocation(line: 33, column: 1, scope: !85)
!122 = !DILocation(line: 34, column: 3, scope: !85)
!123 = !DILocation(line: 34, column: 10, scope: !124)
!124 = distinct !DILexicalBlock(scope: !125, file: !3, line: 34, column: 3)
!125 = distinct !DILexicalBlock(scope: !85, file: !3, line: 34, column: 3)
!126 = !DILocation(line: 34, column: 3, scope: !125, atomGroup: 9, atomRank: 1)
!127 = !DILocation(line: 34, column: 3, scope: !125, atomGroup: 10, atomRank: 1)
!128 = !DILocation(line: 35, column: 9, scope: !129)
!129 = distinct !DILexicalBlock(scope: !124, file: !3, line: 35, column: 9)
!130 = !DILocation(line: 35, column: 9, scope: !129, atomGroup: 11, atomRank: 2)
!131 = !DILocation(line: 35, column: 9, scope: !129, atomGroup: 11, atomRank: 1)
!132 = !DILocation(line: 36, column: 7, scope: !129, atomGroup: 12, atomRank: 1)
!133 = !DILocation(line: 35, column: 9, scope: !129, atomGroup: 14, atomRank: 1)
!134 = !DILocation(line: 34, column: 17, scope: !124, atomGroup: 13, atomRank: 2)
!135 = !DILocation(line: 34, column: 15, scope: !124, atomGroup: 13, atomRank: 1)
!136 = !DILocation(line: 34, column: 3, scope: !124)
!137 = distinct !{!137, !138, !139, !140}
!138 = !DILocation(line: 34, column: 3, scope: !125)
!139 = !DILocation(line: 36, column: 12, scope: !125)
!140 = !{!"llvm.loop.mustprogress"}
!141 = !DILocation(line: 37, column: 1, scope: !85, atomGroup: 15, atomRank: 1)
!142 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 39, type: !143, scopeLine: 39, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !146, keyInstructions: true)
!143 = !DISubroutineType(types: !144)
!144 = !{!145}
!145 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!146 = !{!147, !148, !149, !153, !154, !155, !156, !157, !158, !159, !160, !161, !162, !163, !164}
!147 = !DILocalVariable(name: "val_10", scope: !142, file: !3, line: 40, type: !35)
!148 = !DILocalVariable(name: "temp_5", scope: !142, file: !3, line: 41, type: !35)
!149 = !DILocalVariable(name: "val_9", scope: !142, file: !3, line: 42, type: !150)
!150 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !36, line: 27, baseType: !151)
!151 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !27, line: 44, baseType: !152)
!152 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!153 = !DILocalVariable(name: "temp_4", scope: !142, file: !3, line: 43, type: !42)
!154 = !DILocalVariable(name: "val_8", scope: !142, file: !3, line: 44, type: !150)
!155 = !DILocalVariable(name: "temp_3", scope: !142, file: !3, line: 45, type: !42)
!156 = !DILocalVariable(name: "val_7", scope: !142, file: !3, line: 46, type: !35)
!157 = !DILocalVariable(name: "temp_2", scope: !142, file: !3, line: 47, type: !35)
!158 = !DILocalVariable(name: "val_6", scope: !142, file: !3, line: 48, type: !150)
!159 = !DILocalVariable(name: "temp_1", scope: !142, file: !3, line: 49, type: !42)
!160 = !DILocalVariable(name: "val_5", scope: !142, file: !3, line: 50, type: !35)
!161 = !DILocalVariable(name: "val_4", scope: !142, file: !3, line: 51, type: !150)
!162 = !DILocalVariable(name: "val_3", scope: !142, file: !3, line: 52, type: !24)
!163 = !DILocalVariable(name: "val_2", scope: !142, file: !3, line: 53, type: !24)
!164 = !DILocalVariable(name: "val_1", scope: !142, file: !3, line: 54, type: !24)
!165 = !DILocation(line: 40, column: 3, scope: !142)
!166 = !DILocation(line: 40, column: 11, scope: !142)
!167 = !DILocation(line: 41, column: 3, scope: !142)
!168 = !DILocation(line: 41, column: 11, scope: !142)
!169 = !DILocation(line: 42, column: 3, scope: !142)
!170 = !DILocation(line: 42, column: 11, scope: !142)
!171 = !DILocation(line: 43, column: 3, scope: !142)
!172 = !DILocation(line: 43, column: 12, scope: !142)
!173 = !DILocation(line: 44, column: 3, scope: !142)
!174 = !DILocation(line: 44, column: 11, scope: !142)
!175 = !DILocation(line: 45, column: 3, scope: !142)
!176 = !DILocation(line: 45, column: 12, scope: !142)
!177 = !DILocation(line: 46, column: 3, scope: !142)
!178 = !DILocation(line: 46, column: 11, scope: !142)
!179 = !DILocation(line: 47, column: 3, scope: !142)
!180 = !DILocation(line: 47, column: 11, scope: !142)
!181 = !DILocation(line: 48, column: 3, scope: !142)
!182 = !DILocation(line: 48, column: 11, scope: !142)
!183 = !DILocation(line: 49, column: 3, scope: !142)
!184 = !DILocation(line: 49, column: 12, scope: !142)
!185 = !DILocation(line: 50, column: 3, scope: !142)
!186 = !DILocation(line: 50, column: 11, scope: !142)
!187 = !DILocation(line: 51, column: 3, scope: !142)
!188 = !DILocation(line: 51, column: 11, scope: !142)
!189 = !DILocation(line: 52, column: 3, scope: !142)
!190 = !DILocation(line: 52, column: 12, scope: !142)
!191 = !DILocation(line: 53, column: 3, scope: !142)
!192 = !DILocation(line: 53, column: 12, scope: !142)
!193 = !DILocation(line: 54, column: 3, scope: !142)
!194 = !DILocation(line: 54, column: 12, scope: !142)
!195 = !DILocation(line: 56, column: 9, scope: !142, atomGroup: 1, atomRank: 1)
!196 = !DILocation(line: 57, column: 9, scope: !142, atomGroup: 2, atomRank: 1)
!197 = !DILocation(line: 58, column: 9, scope: !142, atomGroup: 3, atomRank: 1)
!198 = !DILocation(line: 59, column: 9, scope: !142, atomGroup: 4, atomRank: 1)
!199 = !DILocation(line: 60, column: 9, scope: !142, atomGroup: 5, atomRank: 1)
!200 = !DILocation(line: 61, column: 9, scope: !142, atomGroup: 6, atomRank: 1)
!201 = !DILocation(line: 62, column: 9, scope: !142, atomGroup: 7, atomRank: 1)
!202 = !DILocation(line: 63, column: 9, scope: !142, atomGroup: 8, atomRank: 1)
!203 = !DILocation(line: 64, column: 9, scope: !142, atomGroup: 9, atomRank: 1)
!204 = !DILocation(line: 65, column: 10, scope: !142, atomGroup: 10, atomRank: 1)
!205 = !DILocation(line: 66, column: 12, scope: !142, atomGroup: 11, atomRank: 2)
!206 = !DILocation(line: 66, column: 10, scope: !142, atomGroup: 11, atomRank: 1)
!207 = !DILocation(line: 67, column: 12, scope: !142, atomGroup: 12, atomRank: 2)
!208 = !DILocation(line: 67, column: 10, scope: !142, atomGroup: 12, atomRank: 1)
!209 = !DILocation(line: 68, column: 12, scope: !142, atomGroup: 13, atomRank: 2)
!210 = !DILocation(line: 68, column: 10, scope: !142, atomGroup: 13, atomRank: 1)
!211 = !DILocation(line: 69, column: 12, scope: !142, atomGroup: 14, atomRank: 2)
!212 = !DILocation(line: 69, column: 10, scope: !142, atomGroup: 14, atomRank: 1)
!213 = !DILocation(line: 70, column: 12, scope: !142, atomGroup: 15, atomRank: 2)
!214 = !DILocation(line: 70, column: 10, scope: !142, atomGroup: 15, atomRank: 1)
!215 = !DILocation(line: 72, column: 5, scope: !142, atomGroup: 16, atomRank: 1)
!216 = !DILocation(line: 73, column: 5, scope: !142, atomGroup: 17, atomRank: 1)
!217 = !DILocation(line: 74, column: 5, scope: !142, atomGroup: 18, atomRank: 1)
!218 = !DILocation(line: 75, column: 5, scope: !142, atomGroup: 19, atomRank: 1)
!219 = !DILocation(line: 76, column: 5, scope: !142, atomGroup: 20, atomRank: 1)
!220 = !DILocation(line: 77, column: 7, scope: !142, atomGroup: 21, atomRank: 2)
!221 = !DILocation(line: 77, column: 5, scope: !142, atomGroup: 21, atomRank: 1)
!222 = !DILocation(line: 78, column: 7, scope: !142, atomGroup: 22, atomRank: 2)
!223 = !DILocation(line: 78, column: 5, scope: !142, atomGroup: 22, atomRank: 1)
!224 = !DILocation(line: 79, column: 7, scope: !142, atomGroup: 23, atomRank: 2)
!225 = !DILocation(line: 79, column: 5, scope: !142, atomGroup: 23, atomRank: 1)
!226 = !DILocation(line: 80, column: 7, scope: !142, atomGroup: 24, atomRank: 2)
!227 = !DILocation(line: 80, column: 5, scope: !142, atomGroup: 24, atomRank: 1)
!228 = !DILocation(line: 81, column: 7, scope: !142, atomGroup: 25, atomRank: 2)
!229 = !DILocation(line: 81, column: 5, scope: !142, atomGroup: 25, atomRank: 1)
!230 = !DILocation(line: 82, column: 3, scope: !142)
!231 = !DILocation(line: 83, column: 3, scope: !142)
!232 = !DILocation(line: 85, column: 31, scope: !142)
!233 = !DILocation(line: 85, column: 3, scope: !142)
!234 = !DILocation(line: 86, column: 31, scope: !142)
!235 = !DILocation(line: 86, column: 3, scope: !142)
!236 = !DILocation(line: 87, column: 31, scope: !142)
!237 = !DILocation(line: 87, column: 3, scope: !142)
!238 = !DILocation(line: 88, column: 31, scope: !142)
!239 = !DILocation(line: 88, column: 3, scope: !142)
!240 = !DILocation(line: 89, column: 31, scope: !142)
!241 = !DILocation(line: 89, column: 3, scope: !142)
!242 = !DILocation(line: 92, column: 1, scope: !142)
!243 = !DILocation(line: 91, column: 3, scope: !142, atomGroup: 27, atomRank: 1)
!244 = !DISubprogram(name: "printf", scope: !245, file: !245, line: 370, type: !246, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!245 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!246 = !DISubroutineType(types: !247)
!247 = !{!145, !248, null}
!248 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !249)
!249 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !250, size: 64)
!250 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
