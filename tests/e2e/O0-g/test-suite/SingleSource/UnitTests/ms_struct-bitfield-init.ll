; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.anon = type { i8, i8 }
%struct.anon.0 = type { i8, i8, i8, i8, i8, i8, i8, i8, i8 }
%struct.anon.1 = type { i32, i32, i32, i32 }

@t1 = dso_local global %struct.anon { i8 97, i8 98 }, align 1, !dbg !0
@t2 = dso_local global %struct.anon.0 { i8 97, i8 98, i8 99, i8 100, i8 101, i8 102, i8 103, i8 104, i8 105 }, align 1, !dbg !5
@t3 = dso_local global %struct.anon.1 { i32 1, i32 2, i32 3, i32 4 }, align 4, !dbg !19

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i8, ptr @t1, align 1, !dbg !42
  %3 = sext i8 %2 to i32, !dbg !44
  %4 = icmp ne i32 %3, 97, !dbg !45
  br i1 %4, label %5, label %6, !dbg !45

5:                                                ; preds = %0
  call void @abort() #2, !dbg !46
  unreachable, !dbg !46

6:                                                ; preds = %0
  %7 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 1), align 1, !dbg !47
  %8 = sext i8 %7 to i32, !dbg !49
  %9 = icmp ne i32 %8, 98, !dbg !50
  br i1 %9, label %10, label %11, !dbg !50

10:                                               ; preds = %6
  call void @abort() #2, !dbg !51
  unreachable, !dbg !51

11:                                               ; preds = %6
  store i8 99, ptr @t1, align 1, !dbg !52
  store i8 100, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 1), align 1, !dbg !53
  %12 = load i8, ptr @t1, align 1, !dbg !54
  %13 = sext i8 %12 to i32, !dbg !56
  %14 = icmp ne i32 %13, 99, !dbg !57
  br i1 %14, label %15, label %16, !dbg !57

15:                                               ; preds = %11
  call void @abort() #2, !dbg !58
  unreachable, !dbg !58

16:                                               ; preds = %11
  %17 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t1, i64 1), align 1, !dbg !59
  %18 = sext i8 %17 to i32, !dbg !61
  %19 = icmp ne i32 %18, 100, !dbg !62
  br i1 %19, label %20, label %21, !dbg !62

20:                                               ; preds = %16
  call void @abort() #2, !dbg !63
  unreachable, !dbg !63

21:                                               ; preds = %16
  %22 = load i8, ptr @t2, align 1, !dbg !64
  %23 = sext i8 %22 to i32, !dbg !66
  %24 = icmp ne i32 %23, 97, !dbg !67
  br i1 %24, label %29, label %25, !dbg !68

25:                                               ; preds = %21
  %26 = load i8, ptr getelementptr inbounds nuw (i8, ptr @t2, i64 8), align 1, !dbg !69
  %27 = sext i8 %26 to i32, !dbg !70
  %28 = icmp ne i32 %27, 105, !dbg !71
  br i1 %28, label %29, label %30, !dbg !68

29:                                               ; preds = %25, %21
  call void @abort() #2, !dbg !72
  unreachable, !dbg !72

30:                                               ; preds = %25
  %31 = load i32, ptr @t3, align 4, !dbg !73
  %32 = icmp ne i32 %31, 1, !dbg !75
  br i1 %32, label %36, label %33, !dbg !76

33:                                               ; preds = %30
  %34 = load i32, ptr getelementptr inbounds nuw (i8, ptr @t3, i64 12), align 4, !dbg !77
  %35 = icmp ne i32 %34, 4, !dbg !78
  br i1 %35, label %36, label %37, !dbg !76

36:                                               ; preds = %33, %30
  call void @abort() #2, !dbg !79
  unreachable, !dbg !79

37:                                               ; preds = %33
  ret i32 0, !dbg !80
}

; Function Attrs: cold noreturn nounwind
declare void @abort() #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { cold noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { cold noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!32, !33, !34, !35, !36, !37}
!llvm.ident = !{!38}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "t1", scope: !2, file: !3, line: 12, type: !28, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-init.c", directory: ".", checksumkind: CSK_MD5, checksum: "23afff7faad2b9ee5c7b4f762a22fe39")
!4 = !{!0, !5, !19}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "t2", scope: !2, file: !3, line: 30, type: !7, isLocal: false, isDefinition: true)
!7 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 14, size: 72, elements: !8)
!8 = !{!9, !11, !12, !13, !14, !15, !16, !17, !18}
!9 = !DIDerivedType(tag: DW_TAG_member, name: "bar0", scope: !7, file: !3, line: 16, baseType: !10, size: 8)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !DIDerivedType(tag: DW_TAG_member, name: "bar1", scope: !7, file: !3, line: 19, baseType: !10, size: 8, offset: 8)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "bar2", scope: !7, file: !3, line: 20, baseType: !10, size: 8, offset: 16)
!13 = !DIDerivedType(tag: DW_TAG_member, name: "bar3", scope: !7, file: !3, line: 22, baseType: !10, size: 8, offset: 24)
!14 = !DIDerivedType(tag: DW_TAG_member, name: "bar4", scope: !7, file: !3, line: 23, baseType: !10, size: 8, offset: 32)
!15 = !DIDerivedType(tag: DW_TAG_member, name: "bar5", scope: !7, file: !3, line: 25, baseType: !10, size: 8, offset: 40)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "bar6", scope: !7, file: !3, line: 26, baseType: !10, size: 8, offset: 48)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "bar7", scope: !7, file: !3, line: 28, baseType: !10, size: 8, offset: 56)
!18 = !DIDerivedType(tag: DW_TAG_member, name: "bar8", scope: !7, file: !3, line: 29, baseType: !10, size: 8, offset: 64)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(name: "t3", scope: !2, file: !3, line: 41, type: !21, isLocal: false, isDefinition: true)
!21 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 32, size: 128, elements: !22)
!22 = !{!23, !25, !26, !27}
!23 = !DIDerivedType(tag: DW_TAG_member, name: "i1", scope: !21, file: !3, line: 34, baseType: !24, size: 32)
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "i2", scope: !21, file: !3, line: 36, baseType: !24, size: 32, offset: 32)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "i3", scope: !21, file: !3, line: 38, baseType: !24, size: 32, offset: 64)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "i4", scope: !21, file: !3, line: 40, baseType: !24, size: 32, offset: 96)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 5, size: 16, elements: !29)
!29 = !{!30, !31}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !28, file: !3, line: 7, baseType: !10, size: 8)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "bar", scope: !28, file: !3, line: 11, baseType: !10, size: 8, offset: 8)
!32 = !{i32 7, !"Dwarf Version", i32 5}
!33 = !{i32 2, !"Debug Info Version", i32 3}
!34 = !{i32 8, !"PIC Level", i32 2}
!35 = !{i32 7, !"PIE Level", i32 2}
!36 = !{i32 7, !"uwtable", i32 2}
!37 = !{i32 7, !"frame-pointer", i32 2}
!38 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!39 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 43, type: !40, scopeLine: 43, spFlags: DISPFlagDefinition, unit: !2)
!40 = !DISubroutineType(types: !41)
!41 = !{!24}
!42 = !DILocation(line: 46, column: 10, scope: !43)
!43 = distinct !DILexicalBlock(scope: !39, file: !3, line: 46, column: 7)
!44 = !DILocation(line: 46, column: 7, scope: !43)
!45 = !DILocation(line: 46, column: 14, scope: !43)
!46 = !DILocation(line: 47, column: 5, scope: !43)
!47 = !DILocation(line: 48, column: 10, scope: !48)
!48 = distinct !DILexicalBlock(scope: !39, file: !3, line: 48, column: 7)
!49 = !DILocation(line: 48, column: 7, scope: !48)
!50 = !DILocation(line: 48, column: 14, scope: !48)
!51 = !DILocation(line: 49, column: 5, scope: !48)
!52 = !DILocation(line: 50, column: 10, scope: !39)
!53 = !DILocation(line: 51, column: 10, scope: !39)
!54 = !DILocation(line: 52, column: 10, scope: !55)
!55 = distinct !DILexicalBlock(scope: !39, file: !3, line: 52, column: 7)
!56 = !DILocation(line: 52, column: 7, scope: !55)
!57 = !DILocation(line: 52, column: 14, scope: !55)
!58 = !DILocation(line: 53, column: 5, scope: !55)
!59 = !DILocation(line: 54, column: 10, scope: !60)
!60 = distinct !DILexicalBlock(scope: !39, file: !3, line: 54, column: 7)
!61 = !DILocation(line: 54, column: 7, scope: !60)
!62 = !DILocation(line: 54, column: 14, scope: !60)
!63 = !DILocation(line: 55, column: 5, scope: !60)
!64 = !DILocation(line: 58, column: 10, scope: !65)
!65 = distinct !DILexicalBlock(scope: !39, file: !3, line: 58, column: 7)
!66 = !DILocation(line: 58, column: 7, scope: !65)
!67 = !DILocation(line: 58, column: 15, scope: !65)
!68 = !DILocation(line: 58, column: 22, scope: !65)
!69 = !DILocation(line: 58, column: 28, scope: !65)
!70 = !DILocation(line: 58, column: 25, scope: !65)
!71 = !DILocation(line: 58, column: 33, scope: !65)
!72 = !DILocation(line: 59, column: 5, scope: !65)
!73 = !DILocation(line: 62, column: 10, scope: !74)
!74 = distinct !DILexicalBlock(scope: !39, file: !3, line: 62, column: 7)
!75 = !DILocation(line: 62, column: 13, scope: !74)
!76 = !DILocation(line: 62, column: 18, scope: !74)
!77 = !DILocation(line: 62, column: 24, scope: !74)
!78 = !DILocation(line: 62, column: 27, scope: !74)
!79 = !DILocation(line: 63, column: 5, scope: !74)
!80 = !DILocation(line: 64, column: 3, scope: !39)
