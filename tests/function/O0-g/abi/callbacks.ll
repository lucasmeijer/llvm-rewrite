; @source: tests/function/src/abi/callbacks.c
; @llc: -O0
; @driver: tests/function/src/abi/callbacks.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/callbacks.c'
source_filename = "tests/function/src/abi/callbacks.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @fold(ptr noundef %0, i32 noundef %1, i64 noundef %2, ptr noundef %3) #0 !dbg !9 {
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i32, align 4
  store ptr %0, ptr %5, align 8
    #dbg_declare(ptr %5, !21, !DIExpression(), !22)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !23, !DIExpression(), !24)
  store i64 %2, ptr %7, align 8
    #dbg_declare(ptr %7, !25, !DIExpression(), !26)
  store ptr %3, ptr %8, align 8
    #dbg_declare(ptr %8, !27, !DIExpression(), !28)
    #dbg_declare(ptr %9, !29, !DIExpression(), !30)
  %11 = load i64, ptr %7, align 8, !dbg !31
  store i64 %11, ptr %9, align 8, !dbg !30
    #dbg_declare(ptr %10, !32, !DIExpression(), !34)
  store i32 0, ptr %10, align 4, !dbg !34
  br label %12, !dbg !35

12:                                               ; preds = %25, %4
  %13 = load i32, ptr %10, align 4, !dbg !36
  %14 = load i32, ptr %6, align 4, !dbg !38
  %15 = icmp slt i32 %13, %14, !dbg !39
  br i1 %15, label %16, label %28, !dbg !40

16:                                               ; preds = %12
  %17 = load ptr, ptr %8, align 8, !dbg !41
  %18 = load i64, ptr %9, align 8, !dbg !42
  %19 = load ptr, ptr %5, align 8, !dbg !43
  %20 = load i32, ptr %10, align 4, !dbg !44
  %21 = sext i32 %20 to i64, !dbg !43
  %22 = getelementptr inbounds i64, ptr %19, i64 %21, !dbg !43
  %23 = load i64, ptr %22, align 8, !dbg !43
  %24 = call i64 %17(i64 noundef %18, i64 noundef %23), !dbg !41
  store i64 %24, ptr %9, align 8, !dbg !45
  br label %25, !dbg !46

25:                                               ; preds = %16
  %26 = load i32, ptr %10, align 4, !dbg !47
  %27 = add nsw i32 %26, 1, !dbg !47
  store i32 %27, ptr %10, align 4, !dbg !47
  br label %12, !dbg !48, !llvm.loop !49

28:                                               ; preds = %12
  %29 = load i64, ptr %9, align 8, !dbg !52
  ret i64 %29, !dbg !53
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @map_sum(ptr noundef %0, i32 noundef %1, ptr noundef %2) #0 !dbg !54 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca double, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !64, !DIExpression(), !65)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !66, !DIExpression(), !67)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !68, !DIExpression(), !69)
    #dbg_declare(ptr %7, !70, !DIExpression(), !71)
  store double 0.000000e+00, ptr %7, align 8, !dbg !71
    #dbg_declare(ptr %8, !72, !DIExpression(), !74)
  store i32 0, ptr %8, align 4, !dbg !74
  br label %9, !dbg !75

9:                                                ; preds = %23, %3
  %10 = load i32, ptr %8, align 4, !dbg !76
  %11 = load i32, ptr %5, align 4, !dbg !78
  %12 = icmp slt i32 %10, %11, !dbg !79
  br i1 %12, label %13, label %26, !dbg !80

13:                                               ; preds = %9
  %14 = load ptr, ptr %6, align 8, !dbg !81
  %15 = load ptr, ptr %4, align 8, !dbg !82
  %16 = load i32, ptr %8, align 4, !dbg !83
  %17 = sext i32 %16 to i64, !dbg !82
  %18 = getelementptr inbounds double, ptr %15, i64 %17, !dbg !82
  %19 = load double, ptr %18, align 8, !dbg !82
  %20 = call double %14(double noundef %19), !dbg !81
  %21 = load double, ptr %7, align 8, !dbg !84
  %22 = fadd double %21, %20, !dbg !84
  store double %22, ptr %7, align 8, !dbg !84
  br label %23, !dbg !85

23:                                               ; preds = %13
  %24 = load i32, ptr %8, align 4, !dbg !86
  %25 = add nsw i32 %24, 1, !dbg !86
  store i32 %25, ptr %8, align 4, !dbg !86
  br label %9, !dbg !87, !llvm.loop !88

26:                                               ; preds = %9
  %27 = load double, ptr %7, align 8, !dbg !90
  ret double %27, !dbg !91
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/callbacks.c", directory: ".", checksumkind: CSK_MD5, checksum: "4af356bc25ada8055043a40c4e577415")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "fold", scope: !1, file: !1, line: 3, type: !10, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !20)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !13, !15, !12, !16}
!12 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !12)
!15 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "binop", file: !1, line: 1, baseType: !17)
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!18 = !DISubroutineType(types: !19)
!19 = !{!12, !12, !12}
!20 = !{}
!21 = !DILocalVariable(name: "xs", arg: 1, scope: !9, file: !1, line: 3, type: !13)
!22 = !DILocation(line: 3, column: 23, scope: !9)
!23 = !DILocalVariable(name: "n", arg: 2, scope: !9, file: !1, line: 3, type: !15)
!24 = !DILocation(line: 3, column: 31, scope: !9)
!25 = !DILocalVariable(name: "init", arg: 3, scope: !9, file: !1, line: 3, type: !12)
!26 = !DILocation(line: 3, column: 39, scope: !9)
!27 = !DILocalVariable(name: "f", arg: 4, scope: !9, file: !1, line: 3, type: !16)
!28 = !DILocation(line: 3, column: 51, scope: !9)
!29 = !DILocalVariable(name: "acc", scope: !9, file: !1, line: 3, type: !12)
!30 = !DILocation(line: 3, column: 61, scope: !9)
!31 = !DILocation(line: 3, column: 67, scope: !9)
!32 = !DILocalVariable(name: "i", scope: !33, file: !1, line: 3, type: !15)
!33 = distinct !DILexicalBlock(scope: !9, file: !1, line: 3, column: 73)
!34 = !DILocation(line: 3, column: 82, scope: !33)
!35 = !DILocation(line: 3, column: 78, scope: !33)
!36 = !DILocation(line: 3, column: 89, scope: !37)
!37 = distinct !DILexicalBlock(scope: !33, file: !1, line: 3, column: 73)
!38 = !DILocation(line: 3, column: 93, scope: !37)
!39 = !DILocation(line: 3, column: 91, scope: !37)
!40 = !DILocation(line: 3, column: 73, scope: !33)
!41 = !DILocation(line: 3, column: 107, scope: !37)
!42 = !DILocation(line: 3, column: 109, scope: !37)
!43 = !DILocation(line: 3, column: 114, scope: !37)
!44 = !DILocation(line: 3, column: 117, scope: !37)
!45 = !DILocation(line: 3, column: 105, scope: !37)
!46 = !DILocation(line: 3, column: 101, scope: !37)
!47 = !DILocation(line: 3, column: 97, scope: !37)
!48 = !DILocation(line: 3, column: 73, scope: !37)
!49 = distinct !{!49, !40, !50, !51}
!50 = !DILocation(line: 3, column: 119, scope: !33)
!51 = !{!"llvm.loop.mustprogress"}
!52 = !DILocation(line: 3, column: 129, scope: !9)
!53 = !DILocation(line: 3, column: 122, scope: !9)
!54 = distinct !DISubprogram(name: "map_sum", scope: !1, file: !1, line: 4, type: !55, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !20)
!55 = !DISubroutineType(types: !56)
!56 = !{!57, !58, !15, !60}
!57 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!58 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !59, size: 64)
!59 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !57)
!60 = !DIDerivedType(tag: DW_TAG_typedef, name: "dmap", file: !1, line: 2, baseType: !61)
!61 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!62 = !DISubroutineType(types: !63)
!63 = !{!57, !57}
!64 = !DILocalVariable(name: "xs", arg: 1, scope: !54, file: !1, line: 4, type: !58)
!65 = !DILocation(line: 4, column: 30, scope: !54)
!66 = !DILocalVariable(name: "n", arg: 2, scope: !54, file: !1, line: 4, type: !15)
!67 = !DILocation(line: 4, column: 38, scope: !54)
!68 = !DILocalVariable(name: "f", arg: 3, scope: !54, file: !1, line: 4, type: !60)
!69 = !DILocation(line: 4, column: 46, scope: !54)
!70 = !DILocalVariable(name: "s", scope: !54, file: !1, line: 4, type: !57)
!71 = !DILocation(line: 4, column: 58, scope: !54)
!72 = !DILocalVariable(name: "i", scope: !73, file: !1, line: 4, type: !15)
!73 = distinct !DILexicalBlock(scope: !54, file: !1, line: 4, column: 65)
!74 = !DILocation(line: 4, column: 74, scope: !73)
!75 = !DILocation(line: 4, column: 70, scope: !73)
!76 = !DILocation(line: 4, column: 81, scope: !77)
!77 = distinct !DILexicalBlock(scope: !73, file: !1, line: 4, column: 65)
!78 = !DILocation(line: 4, column: 85, scope: !77)
!79 = !DILocation(line: 4, column: 83, scope: !77)
!80 = !DILocation(line: 4, column: 65, scope: !73)
!81 = !DILocation(line: 4, column: 98, scope: !77)
!82 = !DILocation(line: 4, column: 100, scope: !77)
!83 = !DILocation(line: 4, column: 103, scope: !77)
!84 = !DILocation(line: 4, column: 95, scope: !77)
!85 = !DILocation(line: 4, column: 93, scope: !77)
!86 = !DILocation(line: 4, column: 89, scope: !77)
!87 = !DILocation(line: 4, column: 65, scope: !77)
!88 = distinct !{!88, !80, !89, !51}
!89 = !DILocation(line: 4, column: 105, scope: !73)
!90 = !DILocation(line: 4, column: 115, scope: !54)
!91 = !DILocation(line: 4, column: 108, scope: !54)
