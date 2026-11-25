; @source: tests/e2e/src/structs/union_bitfields.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/union_bitfields.c'
source_filename = "tests/e2e/src/structs/union_bitfields.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.u = type { i32 }
%struct.flags = type { i32 }

@.str = private unnamed_addr constant [12 x i8] c"%08x %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"%u %u %d %u %zu\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
  %1 = alloca i32, align 4
  %2 = alloca %union.u, align 4
  %3 = alloca %struct.flags, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !38)
  store float 1.000000e+00, ptr %2, align 4, !dbg !39
  %4 = load i32, ptr %2, align 4, !dbg !40
  %5 = getelementptr inbounds [4 x i8], ptr %2, i64 0, i64 0, !dbg !41
  %6 = load i8, ptr %5, align 4, !dbg !41
  %7 = zext i8 %6 to i32, !dbg !41
  %8 = getelementptr inbounds [4 x i8], ptr %2, i64 0, i64 3, !dbg !42
  %9 = load i8, ptr %8, align 1, !dbg !42
  %10 = zext i8 %9 to i32, !dbg !42
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4, i32 noundef %7, i32 noundef %10), !dbg !43
    #dbg_declare(ptr %3, !44, !DIExpression(), !51)
  call void @llvm.memset.p0.i64(ptr align 4 %3, i8 0, i64 4, i1 false), !dbg !52
  %12 = load i32, ptr %3, align 4, !dbg !53
  %13 = and i32 %12, -8, !dbg !53
  %14 = or i32 %13, 5, !dbg !53
  store i32 %14, ptr %3, align 4, !dbg !53
  %15 = load i32, ptr %3, align 4, !dbg !54
  %16 = and i32 %15, -249, !dbg !54
  %17 = or i32 %16, 248, !dbg !54
  store i32 %17, ptr %3, align 4, !dbg !54
  %18 = load i32, ptr %3, align 4, !dbg !55
  %19 = and i32 %18, -3841, !dbg !55
  %20 = or i32 %19, 3328, !dbg !55
  store i32 %20, ptr %3, align 4, !dbg !55
  %21 = load i32, ptr %3, align 4, !dbg !56
  %22 = and i32 %21, 4095, !dbg !56
  %23 = or i32 %22, -198967296, !dbg !56
  store i32 %23, ptr %3, align 4, !dbg !56
  %24 = load i32, ptr %3, align 4, !dbg !57
  %25 = and i32 %24, 7, !dbg !57
  %26 = add nsw i32 %25, 4, !dbg !57
  %27 = load i32, ptr %3, align 4, !dbg !57
  %28 = and i32 %26, 7, !dbg !57
  %29 = and i32 %27, -8, !dbg !57
  %30 = or i32 %29, %28, !dbg !57
  store i32 %30, ptr %3, align 4, !dbg !57
  %31 = load i32, ptr %3, align 4, !dbg !58
  %32 = and i32 %31, 7, !dbg !58
  %33 = load i32, ptr %3, align 4, !dbg !59
  %34 = lshr i32 %33, 3, !dbg !59
  %35 = and i32 %34, 31, !dbg !59
  %36 = load i32, ptr %3, align 4, !dbg !60
  %37 = shl i32 %36, 20, !dbg !60
  %38 = ashr i32 %37, 28, !dbg !60
  %39 = load i32, ptr %3, align 4, !dbg !61
  %40 = lshr i32 %39, 12, !dbg !61
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, i32 noundef %35, i32 noundef %38, i32 noundef %40, i64 noundef 4), !dbg !62
  ret i32 0, !dbg !63
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/union_bitfields.c", directory: ".", checksumkind: CSK_MD5, checksum: "531d30796298d8b0969aa10b0b830cb4")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !22, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "x", scope: !21, file: !2, line: 6, type: !27)
!27 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "u", file: !2, line: 3, size: 32, elements: !28)
!28 = !{!29, !31, !33}
!29 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !27, file: !2, line: 3, baseType: !30, size: 32)
!30 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "f", scope: !27, file: !2, line: 3, baseType: !32, size: 32)
!32 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !27, file: !2, line: 3, baseType: !34, size: 32)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 32, elements: !36)
!35 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!36 = !{!37}
!37 = !DISubrange(count: 4)
!38 = !DILocation(line: 6, column: 11, scope: !21)
!39 = !DILocation(line: 7, column: 7, scope: !21)
!40 = !DILocation(line: 8, column: 28, scope: !21)
!41 = !DILocation(line: 8, column: 31, scope: !21)
!42 = !DILocation(line: 8, column: 39, scope: !21)
!43 = !DILocation(line: 8, column: 3, scope: !21)
!44 = !DILocalVariable(name: "f", scope: !21, file: !2, line: 9, type: !45)
!45 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "flags", file: !2, line: 4, size: 32, elements: !46)
!46 = !{!47, !48, !49, !50}
!47 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !45, file: !2, line: 4, baseType: !30, size: 3, flags: DIFlagBitField, extraData: i64 0)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !45, file: !2, line: 4, baseType: !30, size: 5, offset: 3, flags: DIFlagBitField, extraData: i64 0)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !45, file: !2, line: 4, baseType: !24, size: 4, offset: 8, flags: DIFlagBitField, extraData: i64 0)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !45, file: !2, line: 4, baseType: !30, size: 20, offset: 12, flags: DIFlagBitField, extraData: i64 0)
!51 = !DILocation(line: 9, column: 16, scope: !21)
!52 = !DILocation(line: 10, column: 3, scope: !21)
!53 = !DILocation(line: 11, column: 7, scope: !21)
!54 = !DILocation(line: 11, column: 16, scope: !21)
!55 = !DILocation(line: 11, column: 26, scope: !21)
!56 = !DILocation(line: 11, column: 36, scope: !21)
!57 = !DILocation(line: 12, column: 7, scope: !21)
!58 = !DILocation(line: 13, column: 33, scope: !21)
!59 = !DILocation(line: 13, column: 38, scope: !21)
!60 = !DILocation(line: 13, column: 43, scope: !21)
!61 = !DILocation(line: 13, column: 48, scope: !21)
!62 = !DILocation(line: 13, column: 3, scope: !21)
!63 = !DILocation(line: 14, column: 3, scope: !21)
