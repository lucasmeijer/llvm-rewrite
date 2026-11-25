; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-002.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-002.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-002.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@x = dso_local global i32 0, align 4, !dbg !0
@a = dso_local global i32 0, align 4, !dbg !31
@d = dso_local global i16 0, align 2, !dbg !47
@e = dso_local global i32 0, align 4, !dbg !40
@c = dso_local global i32 0, align 4, !dbg !38
@b = dso_local global i8 0, align 1, !dbg !42
@y = dso_local global i64 0, align 8, !dbg !52
@z = dso_local global i64 0, align 8, !dbg !57
@.str = private unnamed_addr constant [8 x i8] c"a = %i\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [10 x i8] c"b = %hhi\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"c = %i\0A\00", align 1, !dbg !16
@.str.3 = private unnamed_addr constant [9 x i8] c"d = %hi\0A\00", align 1, !dbg !18
@.str.4 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !23
@.str.5 = private unnamed_addr constant [8 x i8] c"e = %i\0A\00", align 1, !dbg !25
@.str.6 = private unnamed_addr constant [9 x i8] c"z = %li\0A\00", align 1, !dbg !27
@.str.7 = private unnamed_addr constant [9 x i8] c"y = %li\0A\00", align 1, !dbg !29

; Function Attrs: nounwind uwtable
define dso_local i64 @f() #0 !dbg !70 {
  %1 = alloca i64, align 8
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !82
    #dbg_declare(ptr %2, !74, !DIExpression(), !83)
  store i32 0, ptr %2, align 4, !dbg !84, !tbaa !85
  %5 = load i32, ptr %2, align 4, !dbg !86, !tbaa !85
  store i32 %5, ptr @x, align 4, !dbg !87, !tbaa !85
  br label %6, !dbg !88

6:                                                ; preds = %10, %0
  %7 = load i32, ptr %2, align 4, !dbg !89, !tbaa !85
  %8 = icmp slt i32 %7, 5, !dbg !92
  br i1 %8, label %9, label %13, !dbg !93

9:                                                ; preds = %6
  br label %10, !dbg !94

10:                                               ; preds = %9
  %11 = load i32, ptr %2, align 4, !dbg !95, !tbaa !85
  %12 = add nsw i32 %11, 1, !dbg !96
  store i32 %12, ptr %2, align 4, !dbg !97, !tbaa !85
  br label %6, !dbg !98, !llvm.loop !99

13:                                               ; preds = %6
  br label %14, !dbg !103

14:                                               ; preds = %22, %13
  %15 = load i32, ptr %2, align 4, !dbg !104, !tbaa !85
  %16 = icmp slt i32 %15, 3, !dbg !105
  br i1 %16, label %17, label %24, !dbg !106

17:                                               ; preds = %14
  br label %18, !dbg !107

18:                                               ; preds = %42, %17
    #dbg_label(!75, !108)
  br label %19, !dbg !109

19:                                               ; preds = %20, %18
  br label %20, !dbg !110

20:                                               ; preds = %19
  %21 = load i32, ptr @a, align 4, !dbg !112, !tbaa !85
  br label %19, !dbg !114, !llvm.loop !115

22:                                               ; No predecessors!
  %23 = load i32, ptr %2, align 4, !dbg !118, !tbaa !85
  br label %14, !dbg !119, !llvm.loop !120

24:                                               ; preds = %14
  br label %25, !dbg !122

25:                                               ; preds = %45, %24
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !123
    #dbg_declare(ptr %3, !78, !DIExpression(), !124)
  %26 = load i32, ptr @a, align 4, !dbg !125, !tbaa !85
  %27 = icmp ne i32 %26, 0, !dbg !127
  br i1 %27, label %28, label %29, !dbg !128

28:                                               ; preds = %25
  store i32 8, ptr %4, align 4
  br label %42, !dbg !129

29:                                               ; preds = %25
  %30 = load i16, ptr @d, align 2, !dbg !130, !tbaa !132
  %31 = icmp ne i16 %30, 0, !dbg !134
  br i1 %31, label %32, label %37, !dbg !135

32:                                               ; preds = %29
  %33 = load i32, ptr @e, align 4, !dbg !136, !tbaa !85
  %34 = icmp ne i32 %33, 0, !dbg !139
  br i1 %34, label %35, label %36, !dbg !140

35:                                               ; preds = %32
  store i64 0, ptr %1, align 8, !dbg !141
  store i32 1, ptr %4, align 4
  br label %42, !dbg !141

36:                                               ; preds = %32
  store i32 12, ptr %4, align 4
  br label %42, !dbg !142

37:                                               ; preds = %29
  %38 = load i32, ptr @c, align 4, !dbg !143, !tbaa !85
  %39 = icmp ne i32 %38, 0, !dbg !145
  br i1 %39, label %40, label %41, !dbg !146

40:                                               ; preds = %37
  store i32 14, ptr %4, align 4
  br label %42, !dbg !147

41:                                               ; preds = %37
  store i32 0, ptr %4, align 4, !dbg !148
  br label %42, !dbg !148

42:                                               ; preds = %41, %40, %36, %35, %28
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !148
  %43 = load i32, ptr %4, align 4
  switch i32 %43, label %49 [
    i32 0, label %44
    i32 8, label %18
    i32 12, label %47
    i32 14, label %45
  ]

44:                                               ; preds = %42
  br label %45, !dbg !149

45:                                               ; preds = %44, %42
  %46 = load i8, ptr @b, align 1, !dbg !150, !tbaa !151
  br label %25, !dbg !152, !llvm.loop !153

47:                                               ; preds = %42
  store i64 0, ptr @y, align 8, !dbg !156, !tbaa !158
  %48 = load i64, ptr @y, align 8, !dbg !160, !tbaa !158
  store i64 %48, ptr %1, align 8, !dbg !161
  store i32 1, ptr %4, align 4
  br label %49, !dbg !161

49:                                               ; preds = %47, %42
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !162
  %50 = load i64, ptr %1, align 8, !dbg !163
  ret i64 %50, !dbg !164
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !165 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca i16, align 2
  %6 = alloca i8, align 1
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !177
    #dbg_declare(ptr %2, !169, !DIExpression(), !178)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !179
    #dbg_declare(ptr %3, !170, !DIExpression(), !180)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !181
    #dbg_declare(ptr %4, !171, !DIExpression(), !182)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !183
    #dbg_declare(ptr %5, !172, !DIExpression(), !184)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !185
    #dbg_declare(ptr %6, !173, !DIExpression(), !186)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !187
    #dbg_declare(ptr %7, !174, !DIExpression(), !188)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !189
    #dbg_declare(ptr %8, !175, !DIExpression(), !190)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !191
    #dbg_declare(ptr %9, !176, !DIExpression(), !192)
  store i32 0, ptr %9, align 4, !dbg !193, !tbaa !85
  store i32 -2, ptr %8, align 4, !dbg !194, !tbaa !85
  store i32 0, ptr %7, align 4, !dbg !195, !tbaa !85
  store i8 0, ptr %6, align 1, !dbg !196, !tbaa !151
  store i16 10, ptr %5, align 2, !dbg !197, !tbaa !132
  store i32 4, ptr %4, align 4, !dbg !198, !tbaa !85
  store i64 0, ptr %3, align 8, !dbg !199, !tbaa !158
  store i64 0, ptr %2, align 8, !dbg !200, !tbaa !158
  %10 = load i64, ptr %2, align 8, !dbg !201, !tbaa !158
  store i64 %10, ptr @z, align 8, !dbg !202, !tbaa !158
  %11 = load i64, ptr %3, align 8, !dbg !203, !tbaa !158
  store i64 %11, ptr @y, align 8, !dbg !204, !tbaa !158
  %12 = load i32, ptr %4, align 4, !dbg !205, !tbaa !85
  store i32 %12, ptr @x, align 4, !dbg !206, !tbaa !85
  %13 = load i16, ptr %5, align 2, !dbg !207, !tbaa !132
  store i16 %13, ptr @d, align 2, !dbg !208, !tbaa !132
  %14 = load i8, ptr %6, align 1, !dbg !209, !tbaa !151
  store i8 %14, ptr @b, align 1, !dbg !210, !tbaa !151
  %15 = load i32, ptr %7, align 4, !dbg !211, !tbaa !85
  store i32 %15, ptr @e, align 4, !dbg !212, !tbaa !85
  %16 = load i32, ptr %8, align 4, !dbg !213, !tbaa !85
  store i32 %16, ptr @c, align 4, !dbg !214, !tbaa !85
  %17 = load i32, ptr %9, align 4, !dbg !215, !tbaa !85
  store i32 %17, ptr @a, align 4, !dbg !216, !tbaa !85
  %18 = call i64 @f(), !dbg !217
  store i64 %18, ptr @z, align 8, !dbg !218, !tbaa !158
  %19 = load i32, ptr @a, align 4, !dbg !219, !tbaa !85
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %19), !dbg !220
  %21 = load i8, ptr @b, align 1, !dbg !221, !tbaa !151
  %22 = sext i8 %21 to i32, !dbg !221
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %22), !dbg !222
  %24 = load i32, ptr @c, align 4, !dbg !223, !tbaa !85
  %25 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %24), !dbg !224
  %26 = load i16, ptr @d, align 2, !dbg !225, !tbaa !132
  %27 = sext i16 %26 to i32, !dbg !225
  %28 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %27), !dbg !226
  %29 = load i32, ptr @x, align 4, !dbg !227, !tbaa !85
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %29), !dbg !228
  %31 = load i32, ptr @e, align 4, !dbg !229, !tbaa !85
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %31), !dbg !230
  %33 = load i64, ptr @z, align 8, !dbg !231, !tbaa !158
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i64 noundef %33), !dbg !232
  %35 = load i64, ptr @y, align 8, !dbg !233, !tbaa !158
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i64 noundef %35), !dbg !234
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !235
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !235
  ret i32 0, !dbg !236
}

declare !dbg !237 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!59, !60, !61, !62, !63}
!llvm.ident = !{!64}
!llvm.errno.tbaa = !{!65}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 8, type: !33, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-002.c", directory: ".", checksumkind: CSK_MD5, checksum: "370c299c5dd5e23546ed8887b1a470a4")
!4 = !{!5, !11, !16, !18, !23, !25, !27, !29, !31, !38, !40, !42, !47, !0, !52, !57}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 69, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 70, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 10)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 71, type: !7, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 72, type: !20, isLocal: true, isDefinition: true)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !21)
!21 = !{!22}
!22 = !DISubrange(count: 9)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 73, type: !7, isLocal: true, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(scope: null, file: !3, line: 74, type: !7, isLocal: true, isDefinition: true)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !3, line: 75, type: !20, isLocal: true, isDefinition: true)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !3, line: 76, type: !20, isLocal: true, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !33, isLocal: false, isDefinition: true)
!33 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !34, line: 26, baseType: !35)
!34 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!35 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !36, line: 41, baseType: !37)
!36 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!37 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 5, type: !33, isLocal: false, isDefinition: true)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 5, type: !33, isLocal: false, isDefinition: true)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !44, isLocal: false, isDefinition: true)
!44 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !34, line: 24, baseType: !45)
!45 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !36, line: 37, baseType: !46)
!46 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 7, type: !49, isLocal: false, isDefinition: true)
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !34, line: 25, baseType: !50)
!50 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !36, line: 39, baseType: !51)
!51 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "y", scope: !2, file: !3, line: 9, type: !54, isLocal: false, isDefinition: true)
!54 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !34, line: 27, baseType: !55)
!55 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !36, line: 44, baseType: !56)
!56 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 38, type: !54, isLocal: false, isDefinition: true)
!59 = !{i32 7, !"Dwarf Version", i32 5}
!60 = !{i32 2, !"Debug Info Version", i32 3}
!61 = !{i32 8, !"PIC Level", i32 2}
!62 = !{i32 7, !"PIE Level", i32 2}
!63 = !{i32 7, !"uwtable", i32 2}
!64 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!65 = !{!66, !67, i64 0}
!66 = !{!"__libc_errno", !67, i64 0}
!67 = !{!"int", !68, i64 0}
!68 = !{!"omnipotent char", !69, i64 0}
!69 = !{!"Simple C/C++ TBAA"}
!70 = distinct !DISubprogram(name: "f", scope: !3, file: !3, line: 11, type: !71, scopeLine: 11, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !73, keyInstructions: true)
!71 = !DISubroutineType(types: !72)
!72 = !{!54}
!73 = !{!74, !75, !78}
!74 = !DILocalVariable(name: "g", scope: !70, file: !3, line: 12, type: !33)
!75 = !DILabel(scope: !76, name: "h", file: !3, line: 17, column: 3)
!76 = distinct !DILexicalBlock(scope: !77, file: !3, line: 16, column: 3)
!77 = distinct !DILexicalBlock(scope: !70, file: !3, line: 16, column: 3)
!78 = !DILocalVariable(name: "i", scope: !79, file: !3, line: 21, type: !33)
!79 = distinct !DILexicalBlock(scope: !80, file: !3, line: 20, column: 20)
!80 = distinct !DILexicalBlock(scope: !81, file: !3, line: 20, column: 3)
!81 = distinct !DILexicalBlock(scope: !70, file: !3, line: 20, column: 3)
!82 = !DILocation(line: 12, column: 3, scope: !70)
!83 = !DILocation(line: 12, column: 11, scope: !70)
!84 = !DILocation(line: 12, column: 11, scope: !70, atomGroup: 1, atomRank: 1)
!85 = !{!67, !67, i64 0}
!86 = !DILocation(line: 13, column: 7, scope: !70, atomGroup: 2, atomRank: 2)
!87 = !DILocation(line: 13, column: 5, scope: !70, atomGroup: 2, atomRank: 1)
!88 = !DILocation(line: 14, column: 3, scope: !70)
!89 = !DILocation(line: 14, column: 10, scope: !90)
!90 = distinct !DILexicalBlock(scope: !91, file: !3, line: 14, column: 3)
!91 = distinct !DILexicalBlock(scope: !70, file: !3, line: 14, column: 3)
!92 = !DILocation(line: 14, column: 12, scope: !90, atomGroup: 3, atomRank: 1)
!93 = !DILocation(line: 14, column: 3, scope: !91, atomGroup: 4, atomRank: 1)
!94 = !DILocation(line: 14, column: 3, scope: !91, atomGroup: 6, atomRank: 1)
!95 = !DILocation(line: 14, column: 18, scope: !90)
!96 = !DILocation(line: 14, column: 18, scope: !90, atomGroup: 5, atomRank: 2)
!97 = !DILocation(line: 14, column: 18, scope: !90, atomGroup: 5, atomRank: 1)
!98 = !DILocation(line: 14, column: 3, scope: !90)
!99 = distinct !{!99, !100, !101, !102}
!100 = !DILocation(line: 14, column: 3, scope: !91)
!101 = !DILocation(line: 15, column: 5, scope: !91)
!102 = !{!"llvm.loop.mustprogress"}
!103 = !DILocation(line: 16, column: 3, scope: !70)
!104 = !DILocation(line: 16, column: 10, scope: !76)
!105 = !DILocation(line: 16, column: 12, scope: !76, atomGroup: 7, atomRank: 1)
!106 = !DILocation(line: 16, column: 3, scope: !77, atomGroup: 8, atomRank: 1)
!107 = !DILocation(line: 16, column: 3, scope: !77)
!108 = !DILocation(line: 17, column: 3, scope: !76)
!109 = !DILocation(line: 18, column: 5, scope: !76)
!110 = !DILocation(line: 18, column: 5, scope: !111, atomGroup: 9, atomRank: 1)
!111 = distinct !DILexicalBlock(scope: !76, file: !3, line: 18, column: 5)
!112 = !DILocation(line: 18, column: 19, scope: !113)
!113 = distinct !DILexicalBlock(scope: !111, file: !3, line: 18, column: 5)
!114 = !DILocation(line: 18, column: 5, scope: !113)
!115 = distinct !{!115, !116, !117}
!116 = !DILocation(line: 18, column: 5, scope: !111)
!117 = !DILocation(line: 19, column: 7, scope: !111)
!118 = !DILocation(line: 16, column: 23, scope: !76)
!119 = !DILocation(line: 16, column: 3, scope: !76)
!120 = distinct !{!120, !107, !121, !102}
!121 = !DILocation(line: 19, column: 7, scope: !77)
!122 = !DILocation(line: 20, column: 3, scope: !70)
!123 = !DILocation(line: 21, column: 5, scope: !79)
!124 = !DILocation(line: 21, column: 13, scope: !79)
!125 = !DILocation(line: 22, column: 9, scope: !126)
!126 = distinct !DILexicalBlock(scope: !79, file: !3, line: 22, column: 9)
!127 = !DILocation(line: 22, column: 9, scope: !126, atomGroup: 10, atomRank: 2)
!128 = !DILocation(line: 22, column: 9, scope: !126, atomGroup: 10, atomRank: 1)
!129 = !DILocation(line: 23, column: 7, scope: !126, atomGroup: 11, atomRank: 1)
!130 = !DILocation(line: 24, column: 9, scope: !131)
!131 = distinct !DILexicalBlock(scope: !79, file: !3, line: 24, column: 9)
!132 = !{!133, !133, i64 0}
!133 = !{!"short", !68, i64 0}
!134 = !DILocation(line: 24, column: 9, scope: !131, atomGroup: 12, atomRank: 2)
!135 = !DILocation(line: 24, column: 9, scope: !131, atomGroup: 12, atomRank: 1)
!136 = !DILocation(line: 25, column: 11, scope: !137)
!137 = distinct !DILexicalBlock(scope: !138, file: !3, line: 25, column: 11)
!138 = distinct !DILexicalBlock(scope: !131, file: !3, line: 24, column: 12)
!139 = !DILocation(line: 25, column: 11, scope: !137, atomGroup: 13, atomRank: 2)
!140 = !DILocation(line: 25, column: 11, scope: !137, atomGroup: 13, atomRank: 1)
!141 = !DILocation(line: 26, column: 9, scope: !137, atomGroup: 14, atomRank: 1)
!142 = !DILocation(line: 27, column: 7, scope: !138, atomGroup: 15, atomRank: 1)
!143 = !DILocation(line: 29, column: 9, scope: !144)
!144 = distinct !DILexicalBlock(scope: !79, file: !3, line: 29, column: 9)
!145 = !DILocation(line: 29, column: 9, scope: !144, atomGroup: 16, atomRank: 2)
!146 = !DILocation(line: 29, column: 9, scope: !144, atomGroup: 16, atomRank: 1)
!147 = !DILocation(line: 30, column: 7, scope: !144, atomGroup: 17, atomRank: 1)
!148 = !DILocation(line: 31, column: 3, scope: !80)
!149 = !DILocation(line: 31, column: 3, scope: !79, atomGroup: 18, atomRank: 1)
!150 = !DILocation(line: 20, column: 17, scope: !80)
!151 = !{!68, !68, i64 0}
!152 = !DILocation(line: 20, column: 3, scope: !80)
!153 = distinct !{!153, !154, !155}
!154 = !DILocation(line: 20, column: 3, scope: !81)
!155 = !DILocation(line: 31, column: 3, scope: !81)
!156 = !DILocation(line: 33, column: 7, scope: !157, atomGroup: 19, atomRank: 1)
!157 = distinct !DILexicalBlock(scope: !70, file: !3, line: 32, column: 3)
!158 = !{!159, !159, i64 0}
!159 = !{!"long", !68, i64 0}
!160 = !DILocation(line: 34, column: 12, scope: !157, atomGroup: 20, atomRank: 2)
!161 = !DILocation(line: 34, column: 5, scope: !157, atomGroup: 20, atomRank: 1)
!162 = !DILocation(line: 36, column: 1, scope: !70)
!163 = !DILocation(line: 36, column: 1, scope: !70, atomGroup: 21, atomRank: 2)
!164 = !DILocation(line: 36, column: 1, scope: !70, atomGroup: 21, atomRank: 1)
!165 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 40, type: !166, scopeLine: 40, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !168, keyInstructions: true)
!166 = !DISubroutineType(types: !167)
!167 = !{!33}
!168 = !{!169, !170, !171, !172, !173, !174, !175, !176}
!169 = !DILocalVariable(name: "val_8", scope: !165, file: !3, line: 41, type: !54)
!170 = !DILocalVariable(name: "val_7", scope: !165, file: !3, line: 42, type: !54)
!171 = !DILocalVariable(name: "val_6", scope: !165, file: !3, line: 43, type: !33)
!172 = !DILocalVariable(name: "val_5", scope: !165, file: !3, line: 44, type: !49)
!173 = !DILocalVariable(name: "val_4", scope: !165, file: !3, line: 45, type: !44)
!174 = !DILocalVariable(name: "val_3", scope: !165, file: !3, line: 46, type: !33)
!175 = !DILocalVariable(name: "val_2", scope: !165, file: !3, line: 47, type: !33)
!176 = !DILocalVariable(name: "val_1", scope: !165, file: !3, line: 48, type: !33)
!177 = !DILocation(line: 41, column: 3, scope: !165)
!178 = !DILocation(line: 41, column: 11, scope: !165)
!179 = !DILocation(line: 42, column: 3, scope: !165)
!180 = !DILocation(line: 42, column: 11, scope: !165)
!181 = !DILocation(line: 43, column: 3, scope: !165)
!182 = !DILocation(line: 43, column: 11, scope: !165)
!183 = !DILocation(line: 44, column: 3, scope: !165)
!184 = !DILocation(line: 44, column: 11, scope: !165)
!185 = !DILocation(line: 45, column: 3, scope: !165)
!186 = !DILocation(line: 45, column: 10, scope: !165)
!187 = !DILocation(line: 46, column: 3, scope: !165)
!188 = !DILocation(line: 46, column: 11, scope: !165)
!189 = !DILocation(line: 47, column: 3, scope: !165)
!190 = !DILocation(line: 47, column: 11, scope: !165)
!191 = !DILocation(line: 48, column: 3, scope: !165)
!192 = !DILocation(line: 48, column: 11, scope: !165)
!193 = !DILocation(line: 50, column: 9, scope: !165, atomGroup: 1, atomRank: 1)
!194 = !DILocation(line: 51, column: 9, scope: !165, atomGroup: 2, atomRank: 1)
!195 = !DILocation(line: 52, column: 9, scope: !165, atomGroup: 3, atomRank: 1)
!196 = !DILocation(line: 53, column: 9, scope: !165, atomGroup: 4, atomRank: 1)
!197 = !DILocation(line: 54, column: 9, scope: !165, atomGroup: 5, atomRank: 1)
!198 = !DILocation(line: 55, column: 9, scope: !165, atomGroup: 6, atomRank: 1)
!199 = !DILocation(line: 56, column: 9, scope: !165, atomGroup: 7, atomRank: 1)
!200 = !DILocation(line: 57, column: 9, scope: !165, atomGroup: 8, atomRank: 1)
!201 = !DILocation(line: 59, column: 7, scope: !165, atomGroup: 9, atomRank: 2)
!202 = !DILocation(line: 59, column: 5, scope: !165, atomGroup: 9, atomRank: 1)
!203 = !DILocation(line: 60, column: 7, scope: !165, atomGroup: 10, atomRank: 2)
!204 = !DILocation(line: 60, column: 5, scope: !165, atomGroup: 10, atomRank: 1)
!205 = !DILocation(line: 61, column: 7, scope: !165, atomGroup: 11, atomRank: 2)
!206 = !DILocation(line: 61, column: 5, scope: !165, atomGroup: 11, atomRank: 1)
!207 = !DILocation(line: 62, column: 7, scope: !165, atomGroup: 12, atomRank: 2)
!208 = !DILocation(line: 62, column: 5, scope: !165, atomGroup: 12, atomRank: 1)
!209 = !DILocation(line: 63, column: 7, scope: !165, atomGroup: 13, atomRank: 2)
!210 = !DILocation(line: 63, column: 5, scope: !165, atomGroup: 13, atomRank: 1)
!211 = !DILocation(line: 64, column: 7, scope: !165, atomGroup: 14, atomRank: 2)
!212 = !DILocation(line: 64, column: 5, scope: !165, atomGroup: 14, atomRank: 1)
!213 = !DILocation(line: 65, column: 7, scope: !165, atomGroup: 15, atomRank: 2)
!214 = !DILocation(line: 65, column: 5, scope: !165, atomGroup: 15, atomRank: 1)
!215 = !DILocation(line: 66, column: 7, scope: !165, atomGroup: 16, atomRank: 2)
!216 = !DILocation(line: 66, column: 5, scope: !165, atomGroup: 16, atomRank: 1)
!217 = !DILocation(line: 67, column: 7, scope: !165, atomGroup: 17, atomRank: 2)
!218 = !DILocation(line: 67, column: 5, scope: !165, atomGroup: 17, atomRank: 1)
!219 = !DILocation(line: 69, column: 31, scope: !165)
!220 = !DILocation(line: 69, column: 3, scope: !165)
!221 = !DILocation(line: 70, column: 30, scope: !165)
!222 = !DILocation(line: 70, column: 3, scope: !165)
!223 = !DILocation(line: 71, column: 31, scope: !165)
!224 = !DILocation(line: 71, column: 3, scope: !165)
!225 = !DILocation(line: 72, column: 31, scope: !165)
!226 = !DILocation(line: 72, column: 3, scope: !165)
!227 = !DILocation(line: 73, column: 31, scope: !165)
!228 = !DILocation(line: 73, column: 3, scope: !165)
!229 = !DILocation(line: 74, column: 31, scope: !165)
!230 = !DILocation(line: 74, column: 3, scope: !165)
!231 = !DILocation(line: 75, column: 31, scope: !165)
!232 = !DILocation(line: 75, column: 3, scope: !165)
!233 = !DILocation(line: 76, column: 31, scope: !165)
!234 = !DILocation(line: 76, column: 3, scope: !165)
!235 = !DILocation(line: 79, column: 1, scope: !165)
!236 = !DILocation(line: 78, column: 3, scope: !165, atomGroup: 19, atomRank: 1)
!237 = !DISubprogram(name: "printf", scope: !238, file: !238, line: 370, type: !239, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!238 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!239 = !DISubroutineType(types: !240)
!240 = !{!37, !241, null}
!241 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !242)
!242 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !243, size: 64)
!243 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
