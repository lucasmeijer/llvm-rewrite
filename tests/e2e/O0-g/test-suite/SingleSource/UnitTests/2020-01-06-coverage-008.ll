; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-008.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local void @f(ptr noundef %0) #0 !dbg !42 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !47, !DIExpression(), !48)
  %3 = load ptr, ptr %2, align 8, !dbg !49
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 @d, ptr align 8 %3, i64 16, i1 false), !dbg !50
  ret void, !dbg !51
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !52 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca %struct.a, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !56, !DIExpression(), !57)
    #dbg_declare(ptr %3, !58, !DIExpression(), !59)
    #dbg_declare(ptr %4, !60, !DIExpression(), !61)
    #dbg_declare(ptr %5, !62, !DIExpression(), !63)
    #dbg_declare(ptr %6, !64, !DIExpression(), !65)
  store i64 -7988785259004943837, ptr %6, align 8, !dbg !66
  store i64 -7, ptr %5, align 8, !dbg !67
  store i64 -7, ptr %4, align 8, !dbg !68
  store i64 -7988785259004943837, ptr %3, align 8, !dbg !69
  store i64 -6, ptr %2, align 8, !dbg !70
  %8 = load i64, ptr %3, align 8, !dbg !71
  store i64 %8, ptr @s, align 8, !dbg !72
  %9 = load i64, ptr %2, align 8, !dbg !73
  store i64 %9, ptr getelementptr inbounds nuw (i8, ptr @s, i64 8), align 8, !dbg !74
  %10 = load i64, ptr %4, align 8, !dbg !75
  store i64 %10, ptr @e, align 8, !dbg !76
  %11 = load i64, ptr %6, align 8, !dbg !77
  store i64 %11, ptr @d, align 8, !dbg !78
  %12 = load i64, ptr %5, align 8, !dbg !79
  store i64 %12, ptr getelementptr inbounds nuw (i8, ptr @d, i64 8), align 8, !dbg !80
    #dbg_declare(ptr %7, !81, !DIExpression(), !82)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %7, ptr align 8 @__const.main.h, i64 16, i1 false), !dbg !82
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 @s, ptr align 8 %7, i64 16, i1 false), !dbg !83
  %13 = getelementptr inbounds nuw %struct.a, ptr %7, i32 0, i32 1, !dbg !84
  %14 = load i64, ptr %13, align 8, !dbg !84
  store i64 %14, ptr @e, align 8, !dbg !85
  call void @f(ptr noundef %7), !dbg !86
  %15 = load i64, ptr @d, align 8, !dbg !87
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %15), !dbg !88
  %17 = load i64, ptr getelementptr inbounds nuw (i8, ptr @d, i64 8), align 8, !dbg !89
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %17), !dbg !90
  %19 = load i64, ptr @s, align 8, !dbg !91
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %19), !dbg !92
  %21 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s, i64 8), align 8, !dbg !93
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %21), !dbg !94
  %23 = load i64, ptr @e, align 8, !dbg !95
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %23), !dbg !96
  ret i32 0, !dbg !97
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!35, !36, !37, !38, !39, !40}
!llvm.ident = !{!41}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 8, type: !31, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!40 = !{i32 7, !"frame-pointer", i32 2}
!41 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!42 = distinct !DISubprogram(name: "f", scope: !3, file: !3, line: 12, type: !43, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!43 = !DISubroutineType(types: !44)
!44 = !{null, !45}
!45 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!46 = !{}
!47 = !DILocalVariable(name: "g", arg: 1, scope: !42, file: !3, line: 12, type: !45)
!48 = !DILocation(line: 12, column: 18, scope: !42)
!49 = !DILocation(line: 12, column: 28, scope: !42)
!50 = !DILocation(line: 12, column: 27, scope: !42)
!51 = !DILocation(line: 12, column: 31, scope: !42)
!52 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !53, scopeLine: 16, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !46)
!53 = !DISubroutineType(types: !54)
!54 = !{!55}
!55 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!56 = !DILocalVariable(name: "val_5", scope: !52, file: !3, line: 17, type: !24)
!57 = !DILocation(line: 17, column: 11, scope: !52)
!58 = !DILocalVariable(name: "val_4", scope: !52, file: !3, line: 18, type: !24)
!59 = !DILocation(line: 18, column: 11, scope: !52)
!60 = !DILocalVariable(name: "val_3", scope: !52, file: !3, line: 19, type: !24)
!61 = !DILocation(line: 19, column: 11, scope: !52)
!62 = !DILocalVariable(name: "val_2", scope: !52, file: !3, line: 20, type: !24)
!63 = !DILocation(line: 20, column: 11, scope: !52)
!64 = !DILocalVariable(name: "val_1", scope: !52, file: !3, line: 21, type: !24)
!65 = !DILocation(line: 21, column: 11, scope: !52)
!66 = !DILocation(line: 23, column: 9, scope: !52)
!67 = !DILocation(line: 24, column: 9, scope: !52)
!68 = !DILocation(line: 25, column: 9, scope: !52)
!69 = !DILocation(line: 26, column: 9, scope: !52)
!70 = !DILocation(line: 27, column: 9, scope: !52)
!71 = !DILocation(line: 29, column: 9, scope: !52)
!72 = !DILocation(line: 29, column: 7, scope: !52)
!73 = !DILocation(line: 30, column: 9, scope: !52)
!74 = !DILocation(line: 30, column: 7, scope: !52)
!75 = !DILocation(line: 31, column: 7, scope: !52)
!76 = !DILocation(line: 31, column: 5, scope: !52)
!77 = !DILocation(line: 32, column: 9, scope: !52)
!78 = !DILocation(line: 32, column: 7, scope: !52)
!79 = !DILocation(line: 33, column: 9, scope: !52)
!80 = !DILocation(line: 33, column: 7, scope: !52)
!81 = !DILocalVariable(name: "h", scope: !52, file: !3, line: 34, type: !31)
!82 = !DILocation(line: 34, column: 12, scope: !52)
!83 = !DILocation(line: 35, column: 7, scope: !52)
!84 = !DILocation(line: 36, column: 9, scope: !52)
!85 = !DILocation(line: 36, column: 5, scope: !52)
!86 = !DILocation(line: 37, column: 3, scope: !52)
!87 = !DILocation(line: 39, column: 35, scope: !52)
!88 = !DILocation(line: 39, column: 3, scope: !52)
!89 = !DILocation(line: 40, column: 35, scope: !52)
!90 = !DILocation(line: 40, column: 3, scope: !52)
!91 = !DILocation(line: 41, column: 35, scope: !52)
!92 = !DILocation(line: 41, column: 3, scope: !52)
!93 = !DILocation(line: 42, column: 35, scope: !52)
!94 = !DILocation(line: 42, column: 3, scope: !52)
!95 = !DILocation(line: 43, column: 31, scope: !52)
!96 = !DILocation(line: 43, column: 3, scope: !52)
!97 = !DILocation(line: 45, column: 3, scope: !52)
