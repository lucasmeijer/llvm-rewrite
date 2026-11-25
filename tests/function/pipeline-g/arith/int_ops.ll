; @source: tests/function/src/arith/int_ops.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/arith/int_ops.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/arith/int_ops.c'
source_filename = "tests/function/src/arith/int_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local signext i8 @add8(i8 noundef signext %0, i8 noundef signext %1) #0 !dbg !35 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !41
    #dbg_declare(ptr %3, !39, !DIExpression(), !42)
  store i8 %1, ptr %4, align 1, !tbaa !41
    #dbg_declare(ptr %4, !40, !DIExpression(), !43)
  %5 = load i8, ptr %3, align 1, !dbg !44, !tbaa !41
  %6 = sext i8 %5 to i32, !dbg !44
  %7 = load i8, ptr %4, align 1, !dbg !45, !tbaa !41
  %8 = sext i8 %7 to i32, !dbg !45
  %9 = add nsw i32 %6, %8, !dbg !46
  %10 = trunc i32 %9 to i8, !dbg !47
  ret i8 %10, !dbg !48
}

; Function Attrs: nounwind uwtable
define dso_local zeroext i8 @mul8(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 !dbg !49 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1, !tbaa !41
    #dbg_declare(ptr %3, !53, !DIExpression(), !55)
  store i8 %1, ptr %4, align 1, !tbaa !41
    #dbg_declare(ptr %4, !54, !DIExpression(), !56)
  %5 = load i8, ptr %3, align 1, !dbg !57, !tbaa !41
  %6 = zext i8 %5 to i32, !dbg !57
  %7 = load i8, ptr %4, align 1, !dbg !58, !tbaa !41
  %8 = zext i8 %7 to i32, !dbg !58
  %9 = mul nsw i32 %6, %8, !dbg !59
  %10 = trunc i32 %9 to i8, !dbg !60
  ret i8 %10, !dbg !61
}

; Function Attrs: nounwind uwtable
define dso_local signext i16 @sub16(i16 noundef signext %0, i16 noundef signext %1) #0 !dbg !62 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2, !tbaa !68
    #dbg_declare(ptr %3, !66, !DIExpression(), !70)
  store i16 %1, ptr %4, align 2, !tbaa !68
    #dbg_declare(ptr %4, !67, !DIExpression(), !71)
  %5 = load i16, ptr %3, align 2, !dbg !72, !tbaa !68
  %6 = sext i16 %5 to i32, !dbg !72
  %7 = load i16, ptr %4, align 2, !dbg !73, !tbaa !68
  %8 = sext i16 %7 to i32, !dbg !73
  %9 = sub nsw i32 %6, %8, !dbg !74
  %10 = trunc i32 %9 to i16, !dbg !75
  ret i16 %10, !dbg !76
}

; Function Attrs: nounwind uwtable
define dso_local zeroext i16 @shl16(i16 noundef zeroext %0, i32 noundef %1) #0 !dbg !77 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2, !tbaa !68
    #dbg_declare(ptr %3, !82, !DIExpression(), !84)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !83, !DIExpression(), !86)
  %5 = load i16, ptr %3, align 2, !dbg !87, !tbaa !68
  %6 = zext i16 %5 to i32, !dbg !87
  %7 = load i32, ptr %4, align 4, !dbg !88, !tbaa !85
  %8 = shl i32 %6, %7, !dbg !89
  %9 = trunc i32 %8 to i16, !dbg !90
  ret i16 %9, !dbg !91
}

; Function Attrs: nounwind uwtable
define dso_local i32 @div32(i32 noundef %0, i32 noundef %1) #0 !dbg !92 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !98, !DIExpression(), !100)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !99, !DIExpression(), !101)
  %5 = load i32, ptr %3, align 4, !dbg !102, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !103, !tbaa !85
  %7 = sdiv i32 %5, %6, !dbg !104
  ret i32 %7, !dbg !105
}

; Function Attrs: nounwind uwtable
define dso_local i32 @rem32(i32 noundef %0, i32 noundef %1) #0 !dbg !106 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !108, !DIExpression(), !110)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !109, !DIExpression(), !111)
  %5 = load i32, ptr %3, align 4, !dbg !112, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !113, !tbaa !85
  %7 = srem i32 %5, %6, !dbg !114
  ret i32 %7, !dbg !115
}

; Function Attrs: nounwind uwtable
define dso_local i32 @udiv32(i32 noundef %0, i32 noundef %1) #0 !dbg !116 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !123, !DIExpression(), !125)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !124, !DIExpression(), !126)
  %5 = load i32, ptr %3, align 4, !dbg !127, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !128, !tbaa !85
  %7 = udiv i32 %5, %6, !dbg !129
  ret i32 %7, !dbg !130
}

; Function Attrs: nounwind uwtable
define dso_local i32 @urem32(i32 noundef %0, i32 noundef %1) #0 !dbg !131 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !133, !DIExpression(), !135)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !134, !DIExpression(), !136)
  %5 = load i32, ptr %3, align 4, !dbg !137, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !138, !tbaa !85
  %7 = urem i32 %5, %6, !dbg !139
  ret i32 %7, !dbg !140
}

; Function Attrs: nounwind uwtable
define dso_local i32 @ashr32(i32 noundef %0, i32 noundef %1) #0 !dbg !141 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !145, !DIExpression(), !147)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !146, !DIExpression(), !148)
  %5 = load i32, ptr %3, align 4, !dbg !149, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !150, !tbaa !85
  %7 = ashr i32 %5, %6, !dbg !151
  ret i32 %7, !dbg !152
}

; Function Attrs: nounwind uwtable
define dso_local i32 @lshr32(i32 noundef %0, i32 noundef %1) #0 !dbg !153 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !157, !DIExpression(), !159)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !158, !DIExpression(), !160)
  %5 = load i32, ptr %3, align 4, !dbg !161, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !162, !tbaa !85
  %7 = lshr i32 %5, %6, !dbg !163
  ret i32 %7, !dbg !164
}

; Function Attrs: nounwind uwtable
define dso_local i64 @mul64(i64 noundef %0, i64 noundef %1) #0 !dbg !165 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !171
    #dbg_declare(ptr %3, !169, !DIExpression(), !173)
  store i64 %1, ptr %4, align 8, !tbaa !171
    #dbg_declare(ptr %4, !170, !DIExpression(), !174)
  %5 = load i64, ptr %3, align 8, !dbg !175, !tbaa !171
  %6 = load i64, ptr %4, align 8, !dbg !176, !tbaa !171
  %7 = mul i64 %5, %6, !dbg !177
  ret i64 %7, !dbg !178
}

; Function Attrs: nounwind uwtable
define dso_local i64 @div64(i64 noundef %0, i64 noundef %1) #0 !dbg !179 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !171
    #dbg_declare(ptr %3, !181, !DIExpression(), !183)
  store i64 %1, ptr %4, align 8, !tbaa !171
    #dbg_declare(ptr %4, !182, !DIExpression(), !184)
  %5 = load i64, ptr %3, align 8, !dbg !185, !tbaa !171
  %6 = load i64, ptr %4, align 8, !dbg !186, !tbaa !171
  %7 = sdiv i64 %5, %6, !dbg !187
  ret i64 %7, !dbg !188
}

; Function Attrs: nounwind uwtable
define dso_local i64 @udiv64(i64 noundef %0, i64 noundef %1) #0 !dbg !189 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !171
    #dbg_declare(ptr %3, !193, !DIExpression(), !195)
  store i64 %1, ptr %4, align 8, !tbaa !171
    #dbg_declare(ptr %4, !194, !DIExpression(), !196)
  %5 = load i64, ptr %3, align 8, !dbg !197, !tbaa !171
  %6 = load i64, ptr %4, align 8, !dbg !198, !tbaa !171
  %7 = udiv i64 %5, %6, !dbg !199
  ret i64 %7, !dbg !200
}

; Function Attrs: nounwind uwtable
define dso_local i64 @mix64(i64 noundef %0, i64 noundef %1) #0 !dbg !201 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !171
    #dbg_declare(ptr %3, !203, !DIExpression(), !205)
  store i64 %1, ptr %4, align 8, !tbaa !171
    #dbg_declare(ptr %4, !204, !DIExpression(), !206)
  %5 = load i64, ptr %3, align 8, !dbg !207, !tbaa !171
  %6 = load i64, ptr %4, align 8, !dbg !208, !tbaa !171
  %7 = shl i64 %6, 13, !dbg !209
  %8 = xor i64 %5, %7, !dbg !210
  %9 = load i64, ptr %3, align 8, !dbg !211, !tbaa !171
  %10 = lshr i64 %9, 7, !dbg !212
  %11 = add i64 %8, %10, !dbg !213
  %12 = load i64, ptr %4, align 8, !dbg !214, !tbaa !171
  %13 = or i64 %12, 4660, !dbg !215
  %14 = sub i64 %11, %13, !dbg !216
  ret i64 %14, !dbg !217
}

; Function Attrs: nounwind uwtable
define dso_local i32 @cmp_signed(i64 noundef %0, i64 noundef %1) #0 !dbg !218 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !171
    #dbg_declare(ptr %3, !222, !DIExpression(), !224)
  store i64 %1, ptr %4, align 8, !tbaa !171
    #dbg_declare(ptr %4, !223, !DIExpression(), !225)
  %5 = load i64, ptr %3, align 8, !dbg !226, !tbaa !171
  %6 = load i64, ptr %4, align 8, !dbg !227, !tbaa !171
  %7 = icmp slt i64 %5, %6, !dbg !228
  %8 = zext i1 %7 to i32, !dbg !228
  %9 = mul nsw i32 %8, 4, !dbg !229
  %10 = load i64, ptr %3, align 8, !dbg !230, !tbaa !171
  %11 = load i64, ptr %4, align 8, !dbg !231, !tbaa !171
  %12 = icmp eq i64 %10, %11, !dbg !232
  %13 = zext i1 %12 to i32, !dbg !232
  %14 = mul nsw i32 %13, 2, !dbg !233
  %15 = add nsw i32 %9, %14, !dbg !234
  %16 = load i64, ptr %3, align 8, !dbg !235, !tbaa !171
  %17 = load i64, ptr %4, align 8, !dbg !236, !tbaa !171
  %18 = icmp sgt i64 %16, %17, !dbg !237
  %19 = zext i1 %18 to i32, !dbg !237
  %20 = add nsw i32 %15, %19, !dbg !238
  ret i32 %20, !dbg !239
}

; Function Attrs: nounwind uwtable
define dso_local i32 @cmp_unsigned(i32 noundef %0, i32 noundef %1) #0 !dbg !240 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !85
    #dbg_declare(ptr %3, !244, !DIExpression(), !246)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !245, !DIExpression(), !247)
  %5 = load i32, ptr %3, align 4, !dbg !248, !tbaa !85
  %6 = load i32, ptr %4, align 4, !dbg !249, !tbaa !85
  %7 = icmp ult i32 %5, %6, !dbg !250
  %8 = zext i1 %7 to i32, !dbg !250
  %9 = mul nsw i32 %8, 4, !dbg !251
  %10 = load i32, ptr %3, align 4, !dbg !252, !tbaa !85
  %11 = load i32, ptr %4, align 4, !dbg !253, !tbaa !85
  %12 = icmp eq i32 %10, %11, !dbg !254
  %13 = zext i1 %12 to i32, !dbg !254
  %14 = mul nsw i32 %13, 2, !dbg !255
  %15 = add nsw i32 %9, %14, !dbg !256
  %16 = load i32, ptr %3, align 4, !dbg !257, !tbaa !85
  %17 = load i32, ptr %4, align 4, !dbg !258, !tbaa !85
  %18 = icmp ugt i32 %16, %17, !dbg !259
  %19 = zext i1 %18 to i32, !dbg !259
  %20 = add nsw i32 %15, %19, !dbg !260
  ret i32 %20, !dbg !261
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!24, !25, !26, !27, !28}
!llvm.ident = !{!29}
!llvm.errno.tbaa = !{!30}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/arith/int_ops.c", directory: ".", checksumkind: CSK_MD5, checksum: "87738abc35be1c708e157343736d9d0a")
!2 = !{!3, !8, !12, !15, !18, !21}
!3 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !4, line: 24, baseType: !5)
!4 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!5 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !6, line: 37, baseType: !7)
!6 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!7 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!8 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint8_t", file: !9, line: 24, baseType: !10)
!9 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint8_t", file: !6, line: 38, baseType: !11)
!11 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !4, line: 25, baseType: !13)
!13 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !6, line: 39, baseType: !14)
!14 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!15 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint16_t", file: !9, line: 25, baseType: !16)
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint16_t", file: !6, line: 40, baseType: !17)
!17 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !4, line: 27, baseType: !19)
!19 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !6, line: 44, baseType: !20)
!20 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !9, line: 27, baseType: !22)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !6, line: 45, baseType: !23)
!23 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"__libc_errno", !32, i64 0}
!32 = !{!"int", !33, i64 0}
!33 = !{!"omnipotent char", !34, i64 0}
!34 = !{!"Simple C/C++ TBAA"}
!35 = distinct !DISubprogram(name: "add8", scope: !1, file: !1, line: 2, type: !36, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !38, keyInstructions: true)
!36 = !DISubroutineType(types: !37)
!37 = !{!3, !3, !3}
!38 = !{!39, !40}
!39 = !DILocalVariable(name: "a", arg: 1, scope: !35, file: !1, line: 2, type: !3)
!40 = !DILocalVariable(name: "b", arg: 2, scope: !35, file: !1, line: 2, type: !3)
!41 = !{!33, !33, i64 0}
!42 = !DILocation(line: 2, column: 20, scope: !35)
!43 = !DILocation(line: 2, column: 30, scope: !35)
!44 = !DILocation(line: 2, column: 51, scope: !35)
!45 = !DILocation(line: 2, column: 55, scope: !35)
!46 = !DILocation(line: 2, column: 53, scope: !35, atomGroup: 1, atomRank: 3)
!47 = !DILocation(line: 2, column: 42, scope: !35, atomGroup: 1, atomRank: 2)
!48 = !DILocation(line: 2, column: 35, scope: !35, atomGroup: 1, atomRank: 1)
!49 = distinct !DISubprogram(name: "mul8", scope: !1, file: !1, line: 3, type: !50, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !52, keyInstructions: true)
!50 = !DISubroutineType(types: !51)
!51 = !{!8, !8, !8}
!52 = !{!53, !54}
!53 = !DILocalVariable(name: "a", arg: 1, scope: !49, file: !1, line: 3, type: !8)
!54 = !DILocalVariable(name: "b", arg: 2, scope: !49, file: !1, line: 3, type: !8)
!55 = !DILocation(line: 3, column: 22, scope: !49)
!56 = !DILocation(line: 3, column: 33, scope: !49)
!57 = !DILocation(line: 3, column: 55, scope: !49)
!58 = !DILocation(line: 3, column: 59, scope: !49)
!59 = !DILocation(line: 3, column: 57, scope: !49, atomGroup: 1, atomRank: 3)
!60 = !DILocation(line: 3, column: 45, scope: !49, atomGroup: 1, atomRank: 2)
!61 = !DILocation(line: 3, column: 38, scope: !49, atomGroup: 1, atomRank: 1)
!62 = distinct !DISubprogram(name: "sub16", scope: !1, file: !1, line: 4, type: !63, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !65, keyInstructions: true)
!63 = !DISubroutineType(types: !64)
!64 = !{!12, !12, !12}
!65 = !{!66, !67}
!66 = !DILocalVariable(name: "a", arg: 1, scope: !62, file: !1, line: 4, type: !12)
!67 = !DILocalVariable(name: "b", arg: 2, scope: !62, file: !1, line: 4, type: !12)
!68 = !{!69, !69, i64 0}
!69 = !{!"short", !33, i64 0}
!70 = !DILocation(line: 4, column: 23, scope: !62)
!71 = !DILocation(line: 4, column: 34, scope: !62)
!72 = !DILocation(line: 4, column: 56, scope: !62)
!73 = !DILocation(line: 4, column: 60, scope: !62)
!74 = !DILocation(line: 4, column: 58, scope: !62, atomGroup: 1, atomRank: 3)
!75 = !DILocation(line: 4, column: 46, scope: !62, atomGroup: 1, atomRank: 2)
!76 = !DILocation(line: 4, column: 39, scope: !62, atomGroup: 1, atomRank: 1)
!77 = distinct !DISubprogram(name: "shl16", scope: !1, file: !1, line: 5, type: !78, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !81, keyInstructions: true)
!78 = !DISubroutineType(types: !79)
!79 = !{!15, !15, !80}
!80 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!81 = !{!82, !83}
!82 = !DILocalVariable(name: "a", arg: 1, scope: !77, file: !1, line: 5, type: !15)
!83 = !DILocalVariable(name: "k", arg: 2, scope: !77, file: !1, line: 5, type: !80)
!84 = !DILocation(line: 5, column: 25, scope: !77)
!85 = !{!32, !32, i64 0}
!86 = !DILocation(line: 5, column: 32, scope: !77)
!87 = !DILocation(line: 5, column: 55, scope: !77)
!88 = !DILocation(line: 5, column: 60, scope: !77)
!89 = !DILocation(line: 5, column: 57, scope: !77, atomGroup: 1, atomRank: 3)
!90 = !DILocation(line: 5, column: 44, scope: !77, atomGroup: 1, atomRank: 2)
!91 = !DILocation(line: 5, column: 37, scope: !77, atomGroup: 1, atomRank: 1)
!92 = distinct !DISubprogram(name: "div32", scope: !1, file: !1, line: 6, type: !93, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !97, keyInstructions: true)
!93 = !DISubroutineType(types: !94)
!94 = !{!95, !95, !95}
!95 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !4, line: 26, baseType: !96)
!96 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !6, line: 41, baseType: !80)
!97 = !{!98, !99}
!98 = !DILocalVariable(name: "a", arg: 1, scope: !92, file: !1, line: 6, type: !95)
!99 = !DILocalVariable(name: "b", arg: 2, scope: !92, file: !1, line: 6, type: !95)
!100 = !DILocation(line: 6, column: 23, scope: !92)
!101 = !DILocation(line: 6, column: 34, scope: !92)
!102 = !DILocation(line: 6, column: 46, scope: !92)
!103 = !DILocation(line: 6, column: 50, scope: !92)
!104 = !DILocation(line: 6, column: 48, scope: !92, atomGroup: 1, atomRank: 2)
!105 = !DILocation(line: 6, column: 39, scope: !92, atomGroup: 1, atomRank: 1)
!106 = distinct !DISubprogram(name: "rem32", scope: !1, file: !1, line: 7, type: !93, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !107, keyInstructions: true)
!107 = !{!108, !109}
!108 = !DILocalVariable(name: "a", arg: 1, scope: !106, file: !1, line: 7, type: !95)
!109 = !DILocalVariable(name: "b", arg: 2, scope: !106, file: !1, line: 7, type: !95)
!110 = !DILocation(line: 7, column: 23, scope: !106)
!111 = !DILocation(line: 7, column: 34, scope: !106)
!112 = !DILocation(line: 7, column: 46, scope: !106)
!113 = !DILocation(line: 7, column: 50, scope: !106)
!114 = !DILocation(line: 7, column: 48, scope: !106, atomGroup: 1, atomRank: 2)
!115 = !DILocation(line: 7, column: 39, scope: !106, atomGroup: 1, atomRank: 1)
!116 = distinct !DISubprogram(name: "udiv32", scope: !1, file: !1, line: 8, type: !117, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !122, keyInstructions: true)
!117 = !DISubroutineType(types: !118)
!118 = !{!119, !119, !119}
!119 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !9, line: 26, baseType: !120)
!120 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !6, line: 42, baseType: !121)
!121 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!122 = !{!123, !124}
!123 = !DILocalVariable(name: "a", arg: 1, scope: !116, file: !1, line: 8, type: !119)
!124 = !DILocalVariable(name: "b", arg: 2, scope: !116, file: !1, line: 8, type: !119)
!125 = !DILocation(line: 8, column: 26, scope: !116)
!126 = !DILocation(line: 8, column: 38, scope: !116)
!127 = !DILocation(line: 8, column: 50, scope: !116)
!128 = !DILocation(line: 8, column: 54, scope: !116)
!129 = !DILocation(line: 8, column: 52, scope: !116, atomGroup: 1, atomRank: 2)
!130 = !DILocation(line: 8, column: 43, scope: !116, atomGroup: 1, atomRank: 1)
!131 = distinct !DISubprogram(name: "urem32", scope: !1, file: !1, line: 9, type: !117, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !132, keyInstructions: true)
!132 = !{!133, !134}
!133 = !DILocalVariable(name: "a", arg: 1, scope: !131, file: !1, line: 9, type: !119)
!134 = !DILocalVariable(name: "b", arg: 2, scope: !131, file: !1, line: 9, type: !119)
!135 = !DILocation(line: 9, column: 26, scope: !131)
!136 = !DILocation(line: 9, column: 38, scope: !131)
!137 = !DILocation(line: 9, column: 50, scope: !131)
!138 = !DILocation(line: 9, column: 54, scope: !131)
!139 = !DILocation(line: 9, column: 52, scope: !131, atomGroup: 1, atomRank: 2)
!140 = !DILocation(line: 9, column: 43, scope: !131, atomGroup: 1, atomRank: 1)
!141 = distinct !DISubprogram(name: "ashr32", scope: !1, file: !1, line: 10, type: !142, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !144, keyInstructions: true)
!142 = !DISubroutineType(types: !143)
!143 = !{!95, !95, !80}
!144 = !{!145, !146}
!145 = !DILocalVariable(name: "a", arg: 1, scope: !141, file: !1, line: 10, type: !95)
!146 = !DILocalVariable(name: "k", arg: 2, scope: !141, file: !1, line: 10, type: !80)
!147 = !DILocation(line: 10, column: 24, scope: !141)
!148 = !DILocation(line: 10, column: 31, scope: !141)
!149 = !DILocation(line: 10, column: 43, scope: !141)
!150 = !DILocation(line: 10, column: 48, scope: !141)
!151 = !DILocation(line: 10, column: 45, scope: !141, atomGroup: 1, atomRank: 2)
!152 = !DILocation(line: 10, column: 36, scope: !141, atomGroup: 1, atomRank: 1)
!153 = distinct !DISubprogram(name: "lshr32", scope: !1, file: !1, line: 11, type: !154, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !156, keyInstructions: true)
!154 = !DISubroutineType(types: !155)
!155 = !{!119, !119, !80}
!156 = !{!157, !158}
!157 = !DILocalVariable(name: "a", arg: 1, scope: !153, file: !1, line: 11, type: !119)
!158 = !DILocalVariable(name: "k", arg: 2, scope: !153, file: !1, line: 11, type: !80)
!159 = !DILocation(line: 11, column: 26, scope: !153)
!160 = !DILocation(line: 11, column: 33, scope: !153)
!161 = !DILocation(line: 11, column: 45, scope: !153)
!162 = !DILocation(line: 11, column: 50, scope: !153)
!163 = !DILocation(line: 11, column: 47, scope: !153, atomGroup: 1, atomRank: 2)
!164 = !DILocation(line: 11, column: 38, scope: !153, atomGroup: 1, atomRank: 1)
!165 = distinct !DISubprogram(name: "mul64", scope: !1, file: !1, line: 12, type: !166, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !168, keyInstructions: true)
!166 = !DISubroutineType(types: !167)
!167 = !{!18, !18, !18}
!168 = !{!169, !170}
!169 = !DILocalVariable(name: "a", arg: 1, scope: !165, file: !1, line: 12, type: !18)
!170 = !DILocalVariable(name: "b", arg: 2, scope: !165, file: !1, line: 12, type: !18)
!171 = !{!172, !172, i64 0}
!172 = !{!"long", !33, i64 0}
!173 = !DILocation(line: 12, column: 23, scope: !165)
!174 = !DILocation(line: 12, column: 34, scope: !165)
!175 = !DILocation(line: 12, column: 66, scope: !165)
!176 = !DILocation(line: 12, column: 80, scope: !165)
!177 = !DILocation(line: 12, column: 68, scope: !165, atomGroup: 1, atomRank: 2)
!178 = !DILocation(line: 12, column: 39, scope: !165, atomGroup: 1, atomRank: 1)
!179 = distinct !DISubprogram(name: "div64", scope: !1, file: !1, line: 13, type: !166, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !180, keyInstructions: true)
!180 = !{!181, !182}
!181 = !DILocalVariable(name: "a", arg: 1, scope: !179, file: !1, line: 13, type: !18)
!182 = !DILocalVariable(name: "b", arg: 2, scope: !179, file: !1, line: 13, type: !18)
!183 = !DILocation(line: 13, column: 23, scope: !179)
!184 = !DILocation(line: 13, column: 34, scope: !179)
!185 = !DILocation(line: 13, column: 46, scope: !179)
!186 = !DILocation(line: 13, column: 50, scope: !179)
!187 = !DILocation(line: 13, column: 48, scope: !179, atomGroup: 1, atomRank: 2)
!188 = !DILocation(line: 13, column: 39, scope: !179, atomGroup: 1, atomRank: 1)
!189 = distinct !DISubprogram(name: "udiv64", scope: !1, file: !1, line: 14, type: !190, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !192, keyInstructions: true)
!190 = !DISubroutineType(types: !191)
!191 = !{!21, !21, !21}
!192 = !{!193, !194}
!193 = !DILocalVariable(name: "a", arg: 1, scope: !189, file: !1, line: 14, type: !21)
!194 = !DILocalVariable(name: "b", arg: 2, scope: !189, file: !1, line: 14, type: !21)
!195 = !DILocation(line: 14, column: 26, scope: !189)
!196 = !DILocation(line: 14, column: 38, scope: !189)
!197 = !DILocation(line: 14, column: 50, scope: !189)
!198 = !DILocation(line: 14, column: 54, scope: !189)
!199 = !DILocation(line: 14, column: 52, scope: !189, atomGroup: 1, atomRank: 2)
!200 = !DILocation(line: 14, column: 43, scope: !189, atomGroup: 1, atomRank: 1)
!201 = distinct !DISubprogram(name: "mix64", scope: !1, file: !1, line: 15, type: !190, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !202, keyInstructions: true)
!202 = !{!203, !204}
!203 = !DILocalVariable(name: "a", arg: 1, scope: !201, file: !1, line: 15, type: !21)
!204 = !DILocalVariable(name: "b", arg: 2, scope: !201, file: !1, line: 15, type: !21)
!205 = !DILocation(line: 15, column: 25, scope: !201)
!206 = !DILocation(line: 15, column: 37, scope: !201)
!207 = !DILocation(line: 15, column: 50, scope: !201)
!208 = !DILocation(line: 15, column: 55, scope: !201)
!209 = !DILocation(line: 15, column: 57, scope: !201)
!210 = !DILocation(line: 15, column: 52, scope: !201)
!211 = !DILocation(line: 15, column: 68, scope: !201)
!212 = !DILocation(line: 15, column: 70, scope: !201)
!213 = !DILocation(line: 15, column: 65, scope: !201)
!214 = !DILocation(line: 15, column: 79, scope: !201)
!215 = !DILocation(line: 15, column: 81, scope: !201)
!216 = !DILocation(line: 15, column: 76, scope: !201, atomGroup: 1, atomRank: 2)
!217 = !DILocation(line: 15, column: 42, scope: !201, atomGroup: 1, atomRank: 1)
!218 = distinct !DISubprogram(name: "cmp_signed", scope: !1, file: !1, line: 16, type: !219, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !221, keyInstructions: true)
!219 = !DISubroutineType(types: !220)
!220 = !{!80, !18, !18}
!221 = !{!222, !223}
!222 = !DILocalVariable(name: "a", arg: 1, scope: !218, file: !1, line: 16, type: !18)
!223 = !DILocalVariable(name: "b", arg: 2, scope: !218, file: !1, line: 16, type: !18)
!224 = !DILocation(line: 16, column: 24, scope: !218)
!225 = !DILocation(line: 16, column: 35, scope: !218)
!226 = !DILocation(line: 16, column: 48, scope: !218)
!227 = !DILocation(line: 16, column: 52, scope: !218)
!228 = !DILocation(line: 16, column: 50, scope: !218)
!229 = !DILocation(line: 16, column: 55, scope: !218)
!230 = !DILocation(line: 16, column: 62, scope: !218)
!231 = !DILocation(line: 16, column: 67, scope: !218)
!232 = !DILocation(line: 16, column: 64, scope: !218)
!233 = !DILocation(line: 16, column: 70, scope: !218)
!234 = !DILocation(line: 16, column: 59, scope: !218)
!235 = !DILocation(line: 16, column: 77, scope: !218)
!236 = !DILocation(line: 16, column: 81, scope: !218)
!237 = !DILocation(line: 16, column: 79, scope: !218)
!238 = !DILocation(line: 16, column: 74, scope: !218, atomGroup: 1, atomRank: 2)
!239 = !DILocation(line: 16, column: 40, scope: !218, atomGroup: 1, atomRank: 1)
!240 = distinct !DISubprogram(name: "cmp_unsigned", scope: !1, file: !1, line: 17, type: !241, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !243, keyInstructions: true)
!241 = !DISubroutineType(types: !242)
!242 = !{!80, !119, !119}
!243 = !{!244, !245}
!244 = !DILocalVariable(name: "a", arg: 1, scope: !240, file: !1, line: 17, type: !119)
!245 = !DILocalVariable(name: "b", arg: 2, scope: !240, file: !1, line: 17, type: !119)
!246 = !DILocation(line: 17, column: 27, scope: !240)
!247 = !DILocation(line: 17, column: 39, scope: !240)
!248 = !DILocation(line: 17, column: 52, scope: !240)
!249 = !DILocation(line: 17, column: 56, scope: !240)
!250 = !DILocation(line: 17, column: 54, scope: !240)
!251 = !DILocation(line: 17, column: 59, scope: !240)
!252 = !DILocation(line: 17, column: 66, scope: !240)
!253 = !DILocation(line: 17, column: 71, scope: !240)
!254 = !DILocation(line: 17, column: 68, scope: !240)
!255 = !DILocation(line: 17, column: 74, scope: !240)
!256 = !DILocation(line: 17, column: 63, scope: !240)
!257 = !DILocation(line: 17, column: 81, scope: !240)
!258 = !DILocation(line: 17, column: 85, scope: !240)
!259 = !DILocation(line: 17, column: 83, scope: !240)
!260 = !DILocation(line: 17, column: 78, scope: !240, atomGroup: 1, atomRank: 2)
!261 = !DILocation(line: 17, column: 44, scope: !240, atomGroup: 1, atomRank: 1)
