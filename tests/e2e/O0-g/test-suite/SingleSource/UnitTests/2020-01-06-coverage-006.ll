; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.s = type { [9 x i8] }

@b = dso_local global %struct.s zeroinitializer, align 1, !dbg !0
@c = dso_local global i32 0, align 4, !dbg !18
@x = dso_local global i32 0, align 4, !dbg !26
@.str = private unnamed_addr constant [10 x i8] c"b.a = %u\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"c = %i\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !16

; Function Attrs: noinline nounwind uwtable
define dso_local void @d() #0 !dbg !39 {
  %1 = load i72, ptr @b, align 1, !dbg !42
  %2 = lshr i72 %1, 45, !dbg !42
  %3 = and i72 %2, 33554431, !dbg !42
  %4 = trunc i72 %3 to i32, !dbg !42
  %5 = icmp slt i32 8, %4, !dbg !44
  br i1 %5, label %6, label %8, !dbg !44

6:                                                ; preds = %0
  %7 = load volatile i32, ptr @c, align 4, !dbg !45
  store i32 %7, ptr @x, align 4, !dbg !46
  br label %8, !dbg !47

8:                                                ; preds = %6, %0
  ret void, !dbg !48
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !49 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !53, !DIExpression(), !54)
    #dbg_declare(ptr %3, !55, !DIExpression(), !56)
    #dbg_declare(ptr %4, !57, !DIExpression(), !61)
  store i32 2097152, ptr %4, align 4, !dbg !62
  store i32 0, ptr %3, align 4, !dbg !63
  store i32 0, ptr %2, align 4, !dbg !64
  %5 = load i32, ptr %2, align 4, !dbg !65
  store i32 %5, ptr @x, align 4, !dbg !66
  %6 = load i32, ptr %3, align 4, !dbg !67
  store volatile i32 %6, ptr @c, align 4, !dbg !68
  %7 = load i32, ptr %4, align 4, !dbg !69
  %8 = zext i32 %7 to i72, !dbg !70
  %9 = load i72, ptr @b, align 1, !dbg !70
  %10 = and i72 %8, 33554431, !dbg !70
  %11 = shl i72 %10, 45, !dbg !70
  %12 = and i72 %9, -1180591585533039214593, !dbg !70
  %13 = or i72 %12, %11, !dbg !70
  store i72 %13, ptr @b, align 1, !dbg !70
  %14 = trunc i72 %10 to i32, !dbg !70
  call void @d(), !dbg !71
  %15 = load i72, ptr @b, align 1, !dbg !72
  %16 = lshr i72 %15, 45, !dbg !72
  %17 = and i72 %16, 33554431, !dbg !72
  %18 = trunc i72 %17 to i32, !dbg !72
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18), !dbg !73
  %20 = load volatile i32, ptr @c, align 4, !dbg !74
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %20), !dbg !75
  %22 = load i32, ptr @x, align 4, !dbg !76
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %22), !dbg !77
  ret i32 0, !dbg !78
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!32, !33, !34, !35, !36, !37}
!llvm.ident = !{!38}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 11, type: !28, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c", directory: ".", checksumkind: CSK_MD5, checksum: "5375ccb464f18a9b73bac4b01d7c61ac")
!4 = !{!5, !11, !16, !0, !18, !26}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 35, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 10)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 8)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 37, type: !13, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 13, type: !20, isLocal: false, isDefinition: true)
!20 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !21)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !22, line: 26, baseType: !23)
!22 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!23 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !24, line: 41, baseType: !25)
!24 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 14, type: !21, isLocal: false, isDefinition: true)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s", file: !3, line: 7, size: 72, align: 8, elements: !29)
!29 = !{!30}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !28, file: !3, line: 10, baseType: !31, size: 25, offset: 45, flags: DIFlagBitField, extraData: i64 0)
!31 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!32 = !{i32 7, !"Dwarf Version", i32 5}
!33 = !{i32 2, !"Debug Info Version", i32 3}
!34 = !{i32 8, !"PIC Level", i32 2}
!35 = !{i32 7, !"PIE Level", i32 2}
!36 = !{i32 7, !"uwtable", i32 2}
!37 = !{i32 7, !"frame-pointer", i32 2}
!38 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!39 = distinct !DISubprogram(name: "d", scope: !3, file: !3, line: 16, type: !40, scopeLine: 16, spFlags: DISPFlagDefinition, unit: !2)
!40 = !DISubroutineType(types: !41)
!41 = !{null}
!42 = !DILocation(line: 17, column: 13, scope: !43)
!43 = distinct !DILexicalBlock(scope: !39, file: !3, line: 17, column: 7)
!44 = !DILocation(line: 17, column: 9, scope: !43)
!45 = !DILocation(line: 18, column: 9, scope: !43)
!46 = !DILocation(line: 18, column: 7, scope: !43)
!47 = !DILocation(line: 18, column: 5, scope: !43)
!48 = !DILocation(line: 19, column: 1, scope: !39)
!49 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 21, type: !50, scopeLine: 21, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !52)
!50 = !DISubroutineType(types: !51)
!51 = !{!25}
!52 = !{}
!53 = !DILocalVariable(name: "val_3", scope: !49, file: !3, line: 22, type: !21)
!54 = !DILocation(line: 22, column: 11, scope: !49)
!55 = !DILocalVariable(name: "val_2", scope: !49, file: !3, line: 23, type: !21)
!56 = !DILocation(line: 23, column: 11, scope: !49)
!57 = !DILocalVariable(name: "val_1", scope: !49, file: !3, line: 24, type: !58)
!58 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !59, line: 26, baseType: !60)
!59 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!60 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !24, line: 42, baseType: !31)
!61 = !DILocation(line: 24, column: 12, scope: !49)
!62 = !DILocation(line: 26, column: 9, scope: !49)
!63 = !DILocation(line: 27, column: 9, scope: !49)
!64 = !DILocation(line: 28, column: 9, scope: !49)
!65 = !DILocation(line: 30, column: 7, scope: !49)
!66 = !DILocation(line: 30, column: 5, scope: !49)
!67 = !DILocation(line: 31, column: 7, scope: !49)
!68 = !DILocation(line: 31, column: 5, scope: !49)
!69 = !DILocation(line: 32, column: 9, scope: !49)
!70 = !DILocation(line: 32, column: 7, scope: !49)
!71 = !DILocation(line: 33, column: 3, scope: !49)
!72 = !DILocation(line: 35, column: 26, scope: !49)
!73 = !DILocation(line: 35, column: 3, scope: !49)
!74 = !DILocation(line: 36, column: 31, scope: !49)
!75 = !DILocation(line: 36, column: 3, scope: !49)
!76 = !DILocation(line: 37, column: 31, scope: !49)
!77 = !DILocation(line: 37, column: 3, scope: !49)
!78 = !DILocation(line: 39, column: 3, scope: !49)
