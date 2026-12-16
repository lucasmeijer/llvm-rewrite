; @source: tests/e2e/src/misc/inline_asm.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/inline_asm.c'
source_filename = "tests/e2e/src/misc/inline_asm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [20 x i8] c"%d %d %ld %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !29
    #dbg_declare(ptr %2, !25, !DIExpression(), !30)
  store i32 0, ptr %2, align 4, !dbg !31, !tbaa !32
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !29
    #dbg_declare(ptr %3, !26, !DIExpression(), !33)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !34
    #dbg_declare(ptr %4, !27, !DIExpression(), !35)
  store i32 0, ptr %4, align 4, !dbg !36, !tbaa !32
  br label %5, !dbg !34

5:                                                ; preds = %17, %0
  %6 = load i32, ptr %4, align 4, !dbg !37, !tbaa !32
  %7 = icmp slt i32 %6, 10, !dbg !39
  br i1 %7, label %9, label %8, !dbg !40

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !41
  br label %20

9:                                                ; preds = %5
  %10 = load i32, ptr %4, align 4, !dbg !42, !tbaa !32
  %11 = mul nsw i32 %10, 3, !dbg !44
  %12 = call i32 @opaque(i32 noundef %11), !dbg !45
  %13 = load i32, ptr %2, align 4, !dbg !46, !tbaa !32
  %14 = add nsw i32 %13, %12, !dbg !47
  store i32 %14, ptr %2, align 4, !dbg !48, !tbaa !32
  call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !dbg !49, !srcloc !50
  %15 = load i32, ptr %2, align 4, !dbg !51, !tbaa !32
  %16 = load i32, ptr %4, align 4, !dbg !52, !tbaa !32
  call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %15, i32 %16) #3, !dbg !53, !srcloc !54
  br label %17, !dbg !55

17:                                               ; preds = %9
  %18 = load i32, ptr %4, align 4, !dbg !56, !tbaa !32
  %19 = add nsw i32 %18, 1, !dbg !57
  store i32 %19, ptr %4, align 4, !dbg !58, !tbaa !32
  br label %5, !dbg !41, !llvm.loop !59

20:                                               ; preds = %8
  %21 = load i32, ptr %2, align 4, !dbg !63, !tbaa !32
  call void @store_asm(ptr noundef %3, i32 noundef %21), !dbg !64
  %22 = load i32, ptr %2, align 4, !dbg !65, !tbaa !32
  %23 = load i32, ptr %3, align 4, !dbg !66, !tbaa !32
  %24 = call i64 @add_asm(i64 noundef 40000000000, i64 noundef 2), !dbg !67
  %25 = call i32 @sub_imm(i32 noundef 10), !dbg !68
  %26 = call i32 @mul_mem(i32 noundef 6, i32 noundef 7), !dbg !69
  %27 = call i32 @shl_n(i32 noundef 5), !dbg !70
  %28 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %22, i32 noundef %23, i64 noundef %24, i32 noundef %25, i32 noundef %26, i32 noundef %27), !dbg !71
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !72
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !72
  ret i32 0, !dbg !73
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @opaque(i32 noundef %0) #0 !dbg !74 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !32
    #dbg_declare(ptr %2, !78, !DIExpression(), !79)
  %3 = load i32, ptr %2, align 4, !dbg !80, !tbaa !32
  %4 = call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 %3) #3, !dbg !81, !srcloc !82
  store i32 %4, ptr %2, align 4, !dbg !83, !tbaa !32
  %5 = load i32, ptr %2, align 4, !dbg !84, !tbaa !32
  ret i32 %5, !dbg !85
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @store_asm(ptr noundef %0, i32 noundef %1) #0 !dbg !86 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !93
    #dbg_declare(ptr %3, !91, !DIExpression(), !96)
  store i32 %1, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !92, !DIExpression(), !97)
  %5 = load ptr, ptr %3, align 8, !dbg !98, !tbaa !93
  %6 = load i32, ptr %4, align 4, !dbg !99, !tbaa !32
  call void asm "movl $1, $0", "=*m,r,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %5, i32 %6) #3, !dbg !100, !srcloc !101
  ret void, !dbg !102
}

declare !dbg !103 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i64 @add_asm(i64 noundef %0, i64 noundef %1) #0 !dbg !110 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !117
    #dbg_declare(ptr %3, !115, !DIExpression(), !119)
  store i64 %1, ptr %4, align 8, !tbaa !117
    #dbg_declare(ptr %4, !116, !DIExpression(), !120)
  %5 = load i64, ptr %3, align 8, !dbg !121, !tbaa !117
  %6 = load i64, ptr %4, align 8, !dbg !122, !tbaa !117
  %7 = call i64 asm "addq $1, $0", "=r,r,0,~{dirflag},~{fpsr},~{flags}"(i64 %6, i64 %5) #4, !dbg !123, !srcloc !124
  store i64 %7, ptr %3, align 8, !dbg !125, !tbaa !117
  %8 = load i64, ptr %3, align 8, !dbg !126, !tbaa !117
  ret i64 %8, !dbg !127
}

; Function Attrs: nounwind uwtable
define internal i32 @sub_imm(i32 noundef %0) #0 !dbg !128 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !32
    #dbg_declare(ptr %2, !130, !DIExpression(), !131)
  %3 = load i32, ptr %2, align 4, !dbg !132, !tbaa !32
  %4 = call i32 asm "subl $$7, $0", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 %3) #4, !dbg !133, !srcloc !134
  store i32 %4, ptr %2, align 4, !dbg !135, !tbaa !32
  %5 = load i32, ptr %2, align 4, !dbg !136, !tbaa !32
  ret i32 %5, !dbg !137
}

; Function Attrs: nounwind uwtable
define internal i32 @mul_mem(i32 noundef %0, i32 noundef %1) #0 !dbg !138 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !32
    #dbg_declare(ptr %3, !142, !DIExpression(), !144)
  store i32 %1, ptr %4, align 4, !tbaa !32
    #dbg_declare(ptr %4, !143, !DIExpression(), !145)
  %5 = load i32, ptr %3, align 4, !dbg !146, !tbaa !32
  %6 = call i32 asm "imull $1, $0", "=r,*m,0,~{dirflag},~{fpsr},~{flags}"(ptr elementtype(i32) %4, i32 %5) #5, !dbg !147, !srcloc !148
  store i32 %6, ptr %3, align 4, !dbg !149, !tbaa !32
  %7 = load i32, ptr %3, align 4, !dbg !150, !tbaa !32
  ret i32 %7, !dbg !151
}

; Function Attrs: nounwind uwtable
define internal i32 @shl_n(i32 noundef %0) #0 !dbg !152 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !32
    #dbg_declare(ptr %2, !154, !DIExpression(), !155)
  %3 = load i32, ptr %2, align 4, !dbg !156, !tbaa !32
  %4 = call i32 asm "shll $1, $0", "=r,i,0,~{dirflag},~{fpsr},~{flags}"(i32 3, i32 %3) #4, !dbg !157, !srcloc !158
  store i32 %4, ptr %2, align 4, !dbg !159, !tbaa !32
  %5 = load i32, ptr %2, align 4, !dbg !160, !tbaa !32
  ret i32 %5, !dbg !161
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }
attributes #4 = { nounwind memory(none) }
attributes #5 = { nounwind memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 19, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/inline_asm.c", directory: ".", checksumkind: CSK_MD5, checksum: "3d595d1c7bf676a0ed7e66f1b8cc6060")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 20)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !21, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26, !27}
!25 = !DILocalVariable(name: "s", scope: !20, file: !2, line: 12, type: !23)
!26 = !DILocalVariable(name: "t", scope: !20, file: !2, line: 12, type: !23)
!27 = !DILocalVariable(name: "i", scope: !28, file: !2, line: 13, type: !23)
!28 = distinct !DILexicalBlock(scope: !20, file: !2, line: 13, column: 3)
!29 = !DILocation(line: 12, column: 3, scope: !20)
!30 = !DILocation(line: 12, column: 7, scope: !20)
!31 = !DILocation(line: 12, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!32 = !{!17, !17, i64 0}
!33 = !DILocation(line: 12, column: 14, scope: !20)
!34 = !DILocation(line: 13, column: 8, scope: !28)
!35 = !DILocation(line: 13, column: 12, scope: !28)
!36 = !DILocation(line: 13, column: 12, scope: !28, atomGroup: 2, atomRank: 1)
!37 = !DILocation(line: 13, column: 19, scope: !38)
!38 = distinct !DILexicalBlock(scope: !28, file: !2, line: 13, column: 3)
!39 = !DILocation(line: 13, column: 21, scope: !38, atomGroup: 3, atomRank: 1)
!40 = !DILocation(line: 13, column: 3, scope: !28, atomGroup: 4, atomRank: 1)
!41 = !DILocation(line: 13, column: 3, scope: !38)
!42 = !DILocation(line: 14, column: 17, scope: !43)
!43 = distinct !DILexicalBlock(scope: !38, file: !2, line: 13, column: 32)
!44 = !DILocation(line: 14, column: 19, scope: !43)
!45 = !DILocation(line: 14, column: 10, scope: !43)
!46 = !DILocation(line: 14, column: 7, scope: !43)
!47 = !DILocation(line: 14, column: 7, scope: !43, atomGroup: 5, atomRank: 2)
!48 = !DILocation(line: 14, column: 7, scope: !43, atomGroup: 5, atomRank: 1)
!49 = !DILocation(line: 15, column: 5, scope: !43, atomGroup: 6, atomRank: 1)
!50 = !{i64 934}
!51 = !DILocation(line: 16, column: 33, scope: !43)
!52 = !DILocation(line: 16, column: 43, scope: !43)
!53 = !DILocation(line: 16, column: 5, scope: !43, atomGroup: 7, atomRank: 1)
!54 = !{i64 973}
!55 = !DILocation(line: 17, column: 3, scope: !43, atomGroup: 9, atomRank: 1)
!56 = !DILocation(line: 13, column: 28, scope: !38)
!57 = !DILocation(line: 13, column: 28, scope: !38, atomGroup: 8, atomRank: 2)
!58 = !DILocation(line: 13, column: 28, scope: !38, atomGroup: 8, atomRank: 1)
!59 = distinct !{!59, !60, !61, !62}
!60 = !DILocation(line: 13, column: 3, scope: !28)
!61 = !DILocation(line: 17, column: 3, scope: !28)
!62 = !{!"llvm.loop.mustprogress"}
!63 = !DILocation(line: 18, column: 17, scope: !20)
!64 = !DILocation(line: 18, column: 3, scope: !20)
!65 = !DILocation(line: 19, column: 34, scope: !20)
!66 = !DILocation(line: 19, column: 37, scope: !20)
!67 = !DILocation(line: 19, column: 40, scope: !20)
!68 = !DILocation(line: 19, column: 66, scope: !20)
!69 = !DILocation(line: 19, column: 79, scope: !20)
!70 = !DILocation(line: 19, column: 94, scope: !20)
!71 = !DILocation(line: 19, column: 3, scope: !20)
!72 = !DILocation(line: 21, column: 1, scope: !20)
!73 = !DILocation(line: 20, column: 3, scope: !20, atomGroup: 11, atomRank: 1)
!74 = distinct !DISubprogram(name: "opaque", scope: !2, file: !2, line: 4, type: !75, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !77, keyInstructions: true)
!75 = !DISubroutineType(types: !76)
!76 = !{!23, !23}
!77 = !{!78}
!78 = !DILocalVariable(name: "x", arg: 1, scope: !74, file: !2, line: 4, type: !23)
!79 = !DILocation(line: 4, column: 23, scope: !74)
!80 = !DILocation(line: 4, column: 28, scope: !74)
!81 = !DILocation(line: 4, column: 28, scope: !74, atomGroup: 1, atomRank: 1)
!82 = !{i64 260}
!83 = !DILocation(line: 4, column: 28, scope: !74, atomGroup: 2, atomRank: 1)
!84 = !DILocation(line: 4, column: 67, scope: !74, atomGroup: 3, atomRank: 2)
!85 = !DILocation(line: 4, column: 60, scope: !74, atomGroup: 3, atomRank: 1)
!86 = distinct !DISubprogram(name: "store_asm", scope: !2, file: !2, line: 8, type: !87, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !90, keyInstructions: true)
!87 = !DISubroutineType(types: !88)
!88 = !{null, !89, !23}
!89 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!90 = !{!91, !92}
!91 = !DILocalVariable(name: "p", arg: 1, scope: !86, file: !2, line: 8, type: !89)
!92 = !DILocalVariable(name: "v", arg: 2, scope: !86, file: !2, line: 8, type: !23)
!93 = !{!94, !94, i64 0}
!94 = !{!"p1 int", !95, i64 0}
!95 = !{!"any pointer", !18, i64 0}
!96 = !DILocation(line: 8, column: 28, scope: !86)
!97 = !DILocation(line: 8, column: 35, scope: !86)
!98 = !DILocation(line: 8, column: 70, scope: !86)
!99 = !DILocation(line: 8, column: 79, scope: !86)
!100 = !DILocation(line: 8, column: 40, scope: !86, atomGroup: 1, atomRank: 1)
!101 = !{i64 592}
!102 = !DILocation(line: 8, column: 84, scope: !86, atomGroup: 2, atomRank: 1)
!103 = !DISubprogram(name: "printf", scope: !104, file: !104, line: 370, type: !105, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!104 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!105 = !DISubroutineType(types: !106)
!106 = !{!23, !107, null}
!107 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !108)
!108 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !109, size: 64)
!109 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!110 = distinct !DISubprogram(name: "add_asm", scope: !2, file: !2, line: 5, type: !111, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !114, keyInstructions: true)
!111 = !DISubroutineType(types: !112)
!112 = !{!113, !113, !113}
!113 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!114 = !{!115, !116}
!115 = !DILocalVariable(name: "a", arg: 1, scope: !110, file: !2, line: 5, type: !113)
!116 = !DILocalVariable(name: "b", arg: 2, scope: !110, file: !2, line: 5, type: !113)
!117 = !{!118, !118, i64 0}
!118 = !{!"long", !18, i64 0}
!119 = !DILocation(line: 5, column: 26, scope: !110)
!120 = !DILocation(line: 5, column: 34, scope: !110)
!121 = !DILocation(line: 5, column: 39, scope: !110)
!122 = !DILocation(line: 5, column: 77, scope: !110)
!123 = !DILocation(line: 5, column: 39, scope: !110, atomGroup: 1, atomRank: 1)
!124 = !{i64 333}
!125 = !DILocation(line: 5, column: 39, scope: !110, atomGroup: 2, atomRank: 1)
!126 = !DILocation(line: 5, column: 89, scope: !110, atomGroup: 3, atomRank: 2)
!127 = !DILocation(line: 5, column: 82, scope: !110, atomGroup: 3, atomRank: 1)
!128 = distinct !DISubprogram(name: "sub_imm", scope: !2, file: !2, line: 6, type: !75, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !129, keyInstructions: true)
!129 = !{!130}
!130 = !DILocalVariable(name: "a", arg: 1, scope: !128, file: !2, line: 6, type: !23)
!131 = !DILocation(line: 6, column: 24, scope: !128)
!132 = !DILocation(line: 6, column: 29, scope: !128)
!133 = !DILocation(line: 6, column: 29, scope: !128, atomGroup: 1, atomRank: 1)
!134 = !{i64 416}
!135 = !DILocation(line: 6, column: 29, scope: !128, atomGroup: 2, atomRank: 1)
!136 = !DILocation(line: 6, column: 70, scope: !128, atomGroup: 3, atomRank: 2)
!137 = !DILocation(line: 6, column: 63, scope: !128, atomGroup: 3, atomRank: 1)
!138 = distinct !DISubprogram(name: "mul_mem", scope: !2, file: !2, line: 7, type: !139, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !141, keyInstructions: true)
!139 = !DISubroutineType(types: !140)
!140 = !{!23, !23, !23}
!141 = !{!142, !143}
!142 = !DILocalVariable(name: "a", arg: 1, scope: !138, file: !2, line: 7, type: !23)
!143 = !DILocalVariable(name: "m", arg: 2, scope: !138, file: !2, line: 7, type: !23)
!144 = !DILocation(line: 7, column: 24, scope: !138)
!145 = !DILocation(line: 7, column: 31, scope: !138)
!146 = !DILocation(line: 7, column: 36, scope: !138)
!147 = !DILocation(line: 7, column: 36, scope: !138, atomGroup: 1, atomRank: 1)
!148 = !{i64 497}
!149 = !DILocation(line: 7, column: 36, scope: !138, atomGroup: 2, atomRank: 1)
!150 = !DILocation(line: 7, column: 87, scope: !138, atomGroup: 3, atomRank: 2)
!151 = !DILocation(line: 7, column: 80, scope: !138, atomGroup: 3, atomRank: 1)
!152 = distinct !DISubprogram(name: "shl_n", scope: !2, file: !2, line: 9, type: !75, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !153, keyInstructions: true)
!153 = !{!154}
!154 = !DILocalVariable(name: "a", arg: 1, scope: !152, file: !2, line: 9, type: !23)
!155 = !DILocation(line: 9, column: 22, scope: !152)
!156 = !DILocation(line: 9, column: 27, scope: !152)
!157 = !DILocation(line: 9, column: 27, scope: !152, atomGroup: 1, atomRank: 1)
!158 = !{i64 664}
!159 = !DILocation(line: 9, column: 27, scope: !152, atomGroup: 2, atomRank: 1)
!160 = !DILocation(line: 9, column: 77, scope: !152, atomGroup: 3, atomRank: 2)
!161 = !DILocation(line: 9, column: 70, scope: !152, atomGroup: 3, atomRank: 1)
