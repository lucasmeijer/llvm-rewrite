; @source: tests/e2e/src/misc/inline_asm.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/inline_asm.c'
source_filename = "tests/e2e/src/misc/inline_asm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [20 x i8] c"%d %d %ld %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
  store i32 0, ptr %2, align 4, !dbg !22
    #dbg_declare(ptr %3, !23, !DIExpression(), !24)
    #dbg_declare(ptr %4, !25, !DIExpression(), !27)
  store i32 0, ptr %4, align 4, !dbg !27
  br label %5, !dbg !28

5:                                                ; preds = %16, %0
  %6 = load i32, ptr %4, align 4, !dbg !29
  %7 = icmp slt i32 %6, 10, !dbg !31
  br i1 %7, label %8, label %19, !dbg !32

8:                                                ; preds = %5
  %9 = load i32, ptr %4, align 4, !dbg !33
  %10 = mul nsw i32 %9, 3, !dbg !35
  %11 = call i32 @opaque(i32 noundef %10), !dbg !36
  %12 = load i32, ptr %2, align 4, !dbg !37
  %13 = add nsw i32 %12, %11, !dbg !37
  store i32 %13, ptr %2, align 4, !dbg !37
  call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #2, !dbg !38, !srcloc !39
  %14 = load i32, ptr %2, align 4, !dbg !40
  %15 = load i32, ptr %4, align 4, !dbg !41
  call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %14, i32 %15) #2, !dbg !42, !srcloc !43
  br label %16, !dbg !44

16:                                               ; preds = %8
  %17 = load i32, ptr %4, align 4, !dbg !45
  %18 = add nsw i32 %17, 1, !dbg !45
  store i32 %18, ptr %4, align 4, !dbg !45
  br label %5, !dbg !46, !llvm.loop !47

19:                                               ; preds = %5
  %20 = load i32, ptr %2, align 4, !dbg !50
  call void @store_asm(ptr noundef %3, i32 noundef %20), !dbg !51
  %21 = load i32, ptr %2, align 4, !dbg !52
  %22 = load i32, ptr %3, align 4, !dbg !53
  %23 = call i64 @add_asm(i64 noundef 40000000000, i64 noundef 2), !dbg !54
  %24 = call i32 @sub_imm(i32 noundef 10), !dbg !55
  %25 = call i32 @mul_mem(i32 noundef 6, i32 noundef 7), !dbg !56
  %26 = call i32 @shl_n(i32 noundef 5), !dbg !57
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %22, i64 noundef %23, i32 noundef %24, i32 noundef %25, i32 noundef %26), !dbg !58
  ret i32 0, !dbg !59
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @opaque(i32 noundef %0) #0 !dbg !60 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !63, !DIExpression(), !64)
  %3 = load i32, ptr %2, align 4, !dbg !65
  %4 = call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 %3) #2, !dbg !65, !srcloc !66
  store i32 %4, ptr %2, align 4, !dbg !65
  %5 = load i32, ptr %2, align 4, !dbg !67
  ret i32 %5, !dbg !68
}

; Function Attrs: noinline nounwind uwtable
define internal void @store_asm(ptr noundef %0, i32 noundef %1) #0 !dbg !69 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !73, !DIExpression(), !74)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !75, !DIExpression(), !76)
  %5 = load ptr, ptr %3, align 8, !dbg !77
  %6 = load i32, ptr %4, align 4, !dbg !78
  call void asm "movl $1, $0", "=*m,r,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %5, i32 %6) #2, !dbg !79, !srcloc !80
  ret void, !dbg !81
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i64 @add_asm(i64 noundef %0, i64 noundef %1) #0 !dbg !82 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !86, !DIExpression(), !87)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !88, !DIExpression(), !89)
  %5 = load i64, ptr %3, align 8, !dbg !90
  %6 = load i64, ptr %4, align 8, !dbg !91
  %7 = call i64 asm "addq $1, $0", "=r,r,0,~{dirflag},~{fpsr},~{flags}"(i64 %6, i64 %5) #3, !dbg !90, !srcloc !92
  store i64 %7, ptr %3, align 8, !dbg !90
  %8 = load i64, ptr %3, align 8, !dbg !93
  ret i64 %8, !dbg !94
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @sub_imm(i32 noundef %0) #0 !dbg !95 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !96, !DIExpression(), !97)
  %3 = load i32, ptr %2, align 4, !dbg !98
  %4 = call i32 asm "subl $$7, $0", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 %3) #3, !dbg !98, !srcloc !99
  store i32 %4, ptr %2, align 4, !dbg !98
  %5 = load i32, ptr %2, align 4, !dbg !100
  ret i32 %5, !dbg !101
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @mul_mem(i32 noundef %0, i32 noundef %1) #0 !dbg !102 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !105, !DIExpression(), !106)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !107, !DIExpression(), !108)
  %5 = load i32, ptr %3, align 4, !dbg !109
  %6 = call i32 asm "imull $1, $0", "=r,*m,0,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %4, i32 %5) #4, !dbg !109, !srcloc !110
  store i32 %6, ptr %3, align 4, !dbg !109
  %7 = load i32, ptr %3, align 4, !dbg !111
  ret i32 %7, !dbg !112
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @shl_n(i32 noundef %0) #0 !dbg !113 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !114, !DIExpression(), !115)
  %3 = load i32, ptr %2, align 4, !dbg !116
  %4 = call i32 asm "shll $1, $0", "=r,i,0,~{dirflag},~{fpsr},~{flags}"(i32 3, i32 %3) #3, !dbg !116, !srcloc !117
  store i32 %4, ptr %2, align 4, !dbg !116
  %5 = load i32, ptr %2, align 4, !dbg !118
  ret i32 %5, !dbg !119
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind }
attributes #3 = { nounwind memory(none) }
attributes #4 = { nounwind memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/inline_asm.c", directory: ".", checksumkind: CSK_MD5, checksum: "3d595d1c7bf676a0ed7e66f1b8cc6060")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 20)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !17, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "s", scope: !16, file: !2, line: 12, type: !19)
!22 = !DILocation(line: 12, column: 7, scope: !16)
!23 = !DILocalVariable(name: "t", scope: !16, file: !2, line: 12, type: !19)
!24 = !DILocation(line: 12, column: 14, scope: !16)
!25 = !DILocalVariable(name: "i", scope: !26, file: !2, line: 13, type: !19)
!26 = distinct !DILexicalBlock(scope: !16, file: !2, line: 13, column: 3)
!27 = !DILocation(line: 13, column: 12, scope: !26)
!28 = !DILocation(line: 13, column: 8, scope: !26)
!29 = !DILocation(line: 13, column: 19, scope: !30)
!30 = distinct !DILexicalBlock(scope: !26, file: !2, line: 13, column: 3)
!31 = !DILocation(line: 13, column: 21, scope: !30)
!32 = !DILocation(line: 13, column: 3, scope: !26)
!33 = !DILocation(line: 14, column: 17, scope: !34)
!34 = distinct !DILexicalBlock(scope: !30, file: !2, line: 13, column: 32)
!35 = !DILocation(line: 14, column: 19, scope: !34)
!36 = !DILocation(line: 14, column: 10, scope: !34)
!37 = !DILocation(line: 14, column: 7, scope: !34)
!38 = !DILocation(line: 15, column: 5, scope: !34)
!39 = !{i64 934}
!40 = !DILocation(line: 16, column: 33, scope: !34)
!41 = !DILocation(line: 16, column: 43, scope: !34)
!42 = !DILocation(line: 16, column: 5, scope: !34)
!43 = !{i64 973}
!44 = !DILocation(line: 17, column: 3, scope: !34)
!45 = !DILocation(line: 13, column: 28, scope: !30)
!46 = !DILocation(line: 13, column: 3, scope: !30)
!47 = distinct !{!47, !32, !48, !49}
!48 = !DILocation(line: 17, column: 3, scope: !26)
!49 = !{!"llvm.loop.mustprogress"}
!50 = !DILocation(line: 18, column: 17, scope: !16)
!51 = !DILocation(line: 18, column: 3, scope: !16)
!52 = !DILocation(line: 19, column: 34, scope: !16)
!53 = !DILocation(line: 19, column: 37, scope: !16)
!54 = !DILocation(line: 19, column: 40, scope: !16)
!55 = !DILocation(line: 19, column: 66, scope: !16)
!56 = !DILocation(line: 19, column: 79, scope: !16)
!57 = !DILocation(line: 19, column: 94, scope: !16)
!58 = !DILocation(line: 19, column: 3, scope: !16)
!59 = !DILocation(line: 20, column: 3, scope: !16)
!60 = distinct !DISubprogram(name: "opaque", scope: !2, file: !2, line: 4, type: !61, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!61 = !DISubroutineType(types: !62)
!62 = !{!19, !19}
!63 = !DILocalVariable(name: "x", arg: 1, scope: !60, file: !2, line: 4, type: !19)
!64 = !DILocation(line: 4, column: 23, scope: !60)
!65 = !DILocation(line: 4, column: 28, scope: !60)
!66 = !{i64 260}
!67 = !DILocation(line: 4, column: 67, scope: !60)
!68 = !DILocation(line: 4, column: 60, scope: !60)
!69 = distinct !DISubprogram(name: "store_asm", scope: !2, file: !2, line: 8, type: !70, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!70 = !DISubroutineType(types: !71)
!71 = !{null, !72, !19}
!72 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!73 = !DILocalVariable(name: "p", arg: 1, scope: !69, file: !2, line: 8, type: !72)
!74 = !DILocation(line: 8, column: 28, scope: !69)
!75 = !DILocalVariable(name: "v", arg: 2, scope: !69, file: !2, line: 8, type: !19)
!76 = !DILocation(line: 8, column: 35, scope: !69)
!77 = !DILocation(line: 8, column: 70, scope: !69)
!78 = !DILocation(line: 8, column: 79, scope: !69)
!79 = !DILocation(line: 8, column: 40, scope: !69)
!80 = !{i64 592}
!81 = !DILocation(line: 8, column: 84, scope: !69)
!82 = distinct !DISubprogram(name: "add_asm", scope: !2, file: !2, line: 5, type: !83, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!83 = !DISubroutineType(types: !84)
!84 = !{!85, !85, !85}
!85 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!86 = !DILocalVariable(name: "a", arg: 1, scope: !82, file: !2, line: 5, type: !85)
!87 = !DILocation(line: 5, column: 26, scope: !82)
!88 = !DILocalVariable(name: "b", arg: 2, scope: !82, file: !2, line: 5, type: !85)
!89 = !DILocation(line: 5, column: 34, scope: !82)
!90 = !DILocation(line: 5, column: 39, scope: !82)
!91 = !DILocation(line: 5, column: 77, scope: !82)
!92 = !{i64 333}
!93 = !DILocation(line: 5, column: 89, scope: !82)
!94 = !DILocation(line: 5, column: 82, scope: !82)
!95 = distinct !DISubprogram(name: "sub_imm", scope: !2, file: !2, line: 6, type: !61, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!96 = !DILocalVariable(name: "a", arg: 1, scope: !95, file: !2, line: 6, type: !19)
!97 = !DILocation(line: 6, column: 24, scope: !95)
!98 = !DILocation(line: 6, column: 29, scope: !95)
!99 = !{i64 416}
!100 = !DILocation(line: 6, column: 70, scope: !95)
!101 = !DILocation(line: 6, column: 63, scope: !95)
!102 = distinct !DISubprogram(name: "mul_mem", scope: !2, file: !2, line: 7, type: !103, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!103 = !DISubroutineType(types: !104)
!104 = !{!19, !19, !19}
!105 = !DILocalVariable(name: "a", arg: 1, scope: !102, file: !2, line: 7, type: !19)
!106 = !DILocation(line: 7, column: 24, scope: !102)
!107 = !DILocalVariable(name: "m", arg: 2, scope: !102, file: !2, line: 7, type: !19)
!108 = !DILocation(line: 7, column: 31, scope: !102)
!109 = !DILocation(line: 7, column: 36, scope: !102)
!110 = !{i64 497}
!111 = !DILocation(line: 7, column: 87, scope: !102)
!112 = !DILocation(line: 7, column: 80, scope: !102)
!113 = distinct !DISubprogram(name: "shl_n", scope: !2, file: !2, line: 9, type: !61, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!114 = !DILocalVariable(name: "a", arg: 1, scope: !113, file: !2, line: 9, type: !19)
!115 = !DILocation(line: 9, column: 22, scope: !113)
!116 = !DILocation(line: 9, column: 27, scope: !113)
!117 = !{i64 664}
!118 = !DILocation(line: 9, column: 77, scope: !113)
!119 = !DILocation(line: 9, column: 70, scope: !113)
