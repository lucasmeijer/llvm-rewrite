; @source: tests/function/src/arith/int_ops.c
; @llc: -O0
; @driver: tests/function/src/arith/int_ops.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/arith/int_ops.c'
source_filename = "tests/function/src/arith/int_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local signext i8 @add8(i8 noundef signext %0, i8 noundef signext %1) #0 !dbg !31 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %3, !35, !DIExpression(), !36)
  store i8 %1, ptr %4, align 1
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
  %5 = load i8, ptr %3, align 1, !dbg !39
  %6 = sext i8 %5 to i32, !dbg !39
  %7 = load i8, ptr %4, align 1, !dbg !40
  %8 = sext i8 %7 to i32, !dbg !40
  %9 = add nsw i32 %6, %8, !dbg !41
  %10 = trunc i32 %9 to i8, !dbg !42
  ret i8 %10, !dbg !43
}

; Function Attrs: noinline nounwind uwtable
define dso_local zeroext i8 @mul8(i8 noundef zeroext %0, i8 noundef zeroext %1) #0 !dbg !44 {
  %3 = alloca i8, align 1
  %4 = alloca i8, align 1
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %3, !47, !DIExpression(), !48)
  store i8 %1, ptr %4, align 1
    #dbg_declare(ptr %4, !49, !DIExpression(), !50)
  %5 = load i8, ptr %3, align 1, !dbg !51
  %6 = zext i8 %5 to i32, !dbg !51
  %7 = load i8, ptr %4, align 1, !dbg !52
  %8 = zext i8 %7 to i32, !dbg !52
  %9 = mul nsw i32 %6, %8, !dbg !53
  %10 = trunc i32 %9 to i8, !dbg !54
  ret i8 %10, !dbg !55
}

; Function Attrs: noinline nounwind uwtable
define dso_local signext i16 @sub16(i16 noundef signext %0, i16 noundef signext %1) #0 !dbg !56 {
  %3 = alloca i16, align 2
  %4 = alloca i16, align 2
  store i16 %0, ptr %3, align 2
    #dbg_declare(ptr %3, !59, !DIExpression(), !60)
  store i16 %1, ptr %4, align 2
    #dbg_declare(ptr %4, !61, !DIExpression(), !62)
  %5 = load i16, ptr %3, align 2, !dbg !63
  %6 = sext i16 %5 to i32, !dbg !63
  %7 = load i16, ptr %4, align 2, !dbg !64
  %8 = sext i16 %7 to i32, !dbg !64
  %9 = sub nsw i32 %6, %8, !dbg !65
  %10 = trunc i32 %9 to i16, !dbg !66
  ret i16 %10, !dbg !67
}

; Function Attrs: noinline nounwind uwtable
define dso_local zeroext i16 @shl16(i16 noundef zeroext %0, i32 noundef %1) #0 !dbg !68 {
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  store i16 %0, ptr %3, align 2
    #dbg_declare(ptr %3, !72, !DIExpression(), !73)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !74, !DIExpression(), !75)
  %5 = load i16, ptr %3, align 2, !dbg !76
  %6 = zext i16 %5 to i32, !dbg !76
  %7 = load i32, ptr %4, align 4, !dbg !77
  %8 = shl i32 %6, %7, !dbg !78
  %9 = trunc i32 %8 to i16, !dbg !79
  ret i16 %9, !dbg !80
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @div32(i32 noundef %0, i32 noundef %1) #0 !dbg !81 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !86, !DIExpression(), !87)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !88, !DIExpression(), !89)
  %5 = load i32, ptr %3, align 4, !dbg !90
  %6 = load i32, ptr %4, align 4, !dbg !91
  %7 = sdiv i32 %5, %6, !dbg !92
  ret i32 %7, !dbg !93
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @rem32(i32 noundef %0, i32 noundef %1) #0 !dbg !94 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !95, !DIExpression(), !96)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !97, !DIExpression(), !98)
  %5 = load i32, ptr %3, align 4, !dbg !99
  %6 = load i32, ptr %4, align 4, !dbg !100
  %7 = srem i32 %5, %6, !dbg !101
  ret i32 %7, !dbg !102
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @udiv32(i32 noundef %0, i32 noundef %1) #0 !dbg !103 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !109, !DIExpression(), !110)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !111, !DIExpression(), !112)
  %5 = load i32, ptr %3, align 4, !dbg !113
  %6 = load i32, ptr %4, align 4, !dbg !114
  %7 = udiv i32 %5, %6, !dbg !115
  ret i32 %7, !dbg !116
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @urem32(i32 noundef %0, i32 noundef %1) #0 !dbg !117 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !118, !DIExpression(), !119)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !120, !DIExpression(), !121)
  %5 = load i32, ptr %3, align 4, !dbg !122
  %6 = load i32, ptr %4, align 4, !dbg !123
  %7 = urem i32 %5, %6, !dbg !124
  ret i32 %7, !dbg !125
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @ashr32(i32 noundef %0, i32 noundef %1) #0 !dbg !126 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !129, !DIExpression(), !130)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !131, !DIExpression(), !132)
  %5 = load i32, ptr %3, align 4, !dbg !133
  %6 = load i32, ptr %4, align 4, !dbg !134
  %7 = ashr i32 %5, %6, !dbg !135
  ret i32 %7, !dbg !136
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @lshr32(i32 noundef %0, i32 noundef %1) #0 !dbg !137 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !140, !DIExpression(), !141)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !142, !DIExpression(), !143)
  %5 = load i32, ptr %3, align 4, !dbg !144
  %6 = load i32, ptr %4, align 4, !dbg !145
  %7 = lshr i32 %5, %6, !dbg !146
  ret i32 %7, !dbg !147
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @mul64(i64 noundef %0, i64 noundef %1) #0 !dbg !148 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !151, !DIExpression(), !152)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !153, !DIExpression(), !154)
  %5 = load i64, ptr %3, align 8, !dbg !155
  %6 = load i64, ptr %4, align 8, !dbg !156
  %7 = mul i64 %5, %6, !dbg !157
  ret i64 %7, !dbg !158
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @div64(i64 noundef %0, i64 noundef %1) #0 !dbg !159 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !160, !DIExpression(), !161)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !162, !DIExpression(), !163)
  %5 = load i64, ptr %3, align 8, !dbg !164
  %6 = load i64, ptr %4, align 8, !dbg !165
  %7 = sdiv i64 %5, %6, !dbg !166
  ret i64 %7, !dbg !167
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @udiv64(i64 noundef %0, i64 noundef %1) #0 !dbg !168 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !171, !DIExpression(), !172)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !173, !DIExpression(), !174)
  %5 = load i64, ptr %3, align 8, !dbg !175
  %6 = load i64, ptr %4, align 8, !dbg !176
  %7 = udiv i64 %5, %6, !dbg !177
  ret i64 %7, !dbg !178
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @mix64(i64 noundef %0, i64 noundef %1) #0 !dbg !179 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !180, !DIExpression(), !181)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !182, !DIExpression(), !183)
  %5 = load i64, ptr %3, align 8, !dbg !184
  %6 = load i64, ptr %4, align 8, !dbg !185
  %7 = shl i64 %6, 13, !dbg !186
  %8 = xor i64 %5, %7, !dbg !187
  %9 = load i64, ptr %3, align 8, !dbg !188
  %10 = lshr i64 %9, 7, !dbg !189
  %11 = add i64 %8, %10, !dbg !190
  %12 = load i64, ptr %4, align 8, !dbg !191
  %13 = or i64 %12, 4660, !dbg !192
  %14 = sub i64 %11, %13, !dbg !193
  ret i64 %14, !dbg !194
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @cmp_signed(i64 noundef %0, i64 noundef %1) #0 !dbg !195 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !198, !DIExpression(), !199)
  store i64 %1, ptr %4, align 8
    #dbg_declare(ptr %4, !200, !DIExpression(), !201)
  %5 = load i64, ptr %3, align 8, !dbg !202
  %6 = load i64, ptr %4, align 8, !dbg !203
  %7 = icmp slt i64 %5, %6, !dbg !204
  %8 = zext i1 %7 to i32, !dbg !204
  %9 = mul nsw i32 %8, 4, !dbg !205
  %10 = load i64, ptr %3, align 8, !dbg !206
  %11 = load i64, ptr %4, align 8, !dbg !207
  %12 = icmp eq i64 %10, %11, !dbg !208
  %13 = zext i1 %12 to i32, !dbg !208
  %14 = mul nsw i32 %13, 2, !dbg !209
  %15 = add nsw i32 %9, %14, !dbg !210
  %16 = load i64, ptr %3, align 8, !dbg !211
  %17 = load i64, ptr %4, align 8, !dbg !212
  %18 = icmp sgt i64 %16, %17, !dbg !213
  %19 = zext i1 %18 to i32, !dbg !213
  %20 = add nsw i32 %15, %19, !dbg !214
  ret i32 %20, !dbg !215
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @cmp_unsigned(i32 noundef %0, i32 noundef %1) #0 !dbg !216 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !219, !DIExpression(), !220)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !221, !DIExpression(), !222)
  %5 = load i32, ptr %3, align 4, !dbg !223
  %6 = load i32, ptr %4, align 4, !dbg !224
  %7 = icmp ult i32 %5, %6, !dbg !225
  %8 = zext i1 %7 to i32, !dbg !225
  %9 = mul nsw i32 %8, 4, !dbg !226
  %10 = load i32, ptr %3, align 4, !dbg !227
  %11 = load i32, ptr %4, align 4, !dbg !228
  %12 = icmp eq i32 %10, %11, !dbg !229
  %13 = zext i1 %12 to i32, !dbg !229
  %14 = mul nsw i32 %13, 2, !dbg !230
  %15 = add nsw i32 %9, %14, !dbg !231
  %16 = load i32, ptr %3, align 4, !dbg !232
  %17 = load i32, ptr %4, align 4, !dbg !233
  %18 = icmp ugt i32 %16, %17, !dbg !234
  %19 = zext i1 %18 to i32, !dbg !234
  %20 = add nsw i32 %15, %19, !dbg !235
  ret i32 %20, !dbg !236
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!24, !25, !26, !27, !28, !29}
!llvm.ident = !{!30}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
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
!29 = !{i32 7, !"frame-pointer", i32 2}
!30 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!31 = distinct !DISubprogram(name: "add8", scope: !1, file: !1, line: 2, type: !32, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!32 = !DISubroutineType(types: !33)
!33 = !{!3, !3, !3}
!34 = !{}
!35 = !DILocalVariable(name: "a", arg: 1, scope: !31, file: !1, line: 2, type: !3)
!36 = !DILocation(line: 2, column: 20, scope: !31)
!37 = !DILocalVariable(name: "b", arg: 2, scope: !31, file: !1, line: 2, type: !3)
!38 = !DILocation(line: 2, column: 30, scope: !31)
!39 = !DILocation(line: 2, column: 51, scope: !31)
!40 = !DILocation(line: 2, column: 55, scope: !31)
!41 = !DILocation(line: 2, column: 53, scope: !31)
!42 = !DILocation(line: 2, column: 42, scope: !31)
!43 = !DILocation(line: 2, column: 35, scope: !31)
!44 = distinct !DISubprogram(name: "mul8", scope: !1, file: !1, line: 3, type: !45, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!45 = !DISubroutineType(types: !46)
!46 = !{!8, !8, !8}
!47 = !DILocalVariable(name: "a", arg: 1, scope: !44, file: !1, line: 3, type: !8)
!48 = !DILocation(line: 3, column: 22, scope: !44)
!49 = !DILocalVariable(name: "b", arg: 2, scope: !44, file: !1, line: 3, type: !8)
!50 = !DILocation(line: 3, column: 33, scope: !44)
!51 = !DILocation(line: 3, column: 55, scope: !44)
!52 = !DILocation(line: 3, column: 59, scope: !44)
!53 = !DILocation(line: 3, column: 57, scope: !44)
!54 = !DILocation(line: 3, column: 45, scope: !44)
!55 = !DILocation(line: 3, column: 38, scope: !44)
!56 = distinct !DISubprogram(name: "sub16", scope: !1, file: !1, line: 4, type: !57, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!57 = !DISubroutineType(types: !58)
!58 = !{!12, !12, !12}
!59 = !DILocalVariable(name: "a", arg: 1, scope: !56, file: !1, line: 4, type: !12)
!60 = !DILocation(line: 4, column: 23, scope: !56)
!61 = !DILocalVariable(name: "b", arg: 2, scope: !56, file: !1, line: 4, type: !12)
!62 = !DILocation(line: 4, column: 34, scope: !56)
!63 = !DILocation(line: 4, column: 56, scope: !56)
!64 = !DILocation(line: 4, column: 60, scope: !56)
!65 = !DILocation(line: 4, column: 58, scope: !56)
!66 = !DILocation(line: 4, column: 46, scope: !56)
!67 = !DILocation(line: 4, column: 39, scope: !56)
!68 = distinct !DISubprogram(name: "shl16", scope: !1, file: !1, line: 5, type: !69, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!69 = !DISubroutineType(types: !70)
!70 = !{!15, !15, !71}
!71 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!72 = !DILocalVariable(name: "a", arg: 1, scope: !68, file: !1, line: 5, type: !15)
!73 = !DILocation(line: 5, column: 25, scope: !68)
!74 = !DILocalVariable(name: "k", arg: 2, scope: !68, file: !1, line: 5, type: !71)
!75 = !DILocation(line: 5, column: 32, scope: !68)
!76 = !DILocation(line: 5, column: 55, scope: !68)
!77 = !DILocation(line: 5, column: 60, scope: !68)
!78 = !DILocation(line: 5, column: 57, scope: !68)
!79 = !DILocation(line: 5, column: 44, scope: !68)
!80 = !DILocation(line: 5, column: 37, scope: !68)
!81 = distinct !DISubprogram(name: "div32", scope: !1, file: !1, line: 6, type: !82, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!82 = !DISubroutineType(types: !83)
!83 = !{!84, !84, !84}
!84 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !4, line: 26, baseType: !85)
!85 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !6, line: 41, baseType: !71)
!86 = !DILocalVariable(name: "a", arg: 1, scope: !81, file: !1, line: 6, type: !84)
!87 = !DILocation(line: 6, column: 23, scope: !81)
!88 = !DILocalVariable(name: "b", arg: 2, scope: !81, file: !1, line: 6, type: !84)
!89 = !DILocation(line: 6, column: 34, scope: !81)
!90 = !DILocation(line: 6, column: 46, scope: !81)
!91 = !DILocation(line: 6, column: 50, scope: !81)
!92 = !DILocation(line: 6, column: 48, scope: !81)
!93 = !DILocation(line: 6, column: 39, scope: !81)
!94 = distinct !DISubprogram(name: "rem32", scope: !1, file: !1, line: 7, type: !82, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!95 = !DILocalVariable(name: "a", arg: 1, scope: !94, file: !1, line: 7, type: !84)
!96 = !DILocation(line: 7, column: 23, scope: !94)
!97 = !DILocalVariable(name: "b", arg: 2, scope: !94, file: !1, line: 7, type: !84)
!98 = !DILocation(line: 7, column: 34, scope: !94)
!99 = !DILocation(line: 7, column: 46, scope: !94)
!100 = !DILocation(line: 7, column: 50, scope: !94)
!101 = !DILocation(line: 7, column: 48, scope: !94)
!102 = !DILocation(line: 7, column: 39, scope: !94)
!103 = distinct !DISubprogram(name: "udiv32", scope: !1, file: !1, line: 8, type: !104, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!104 = !DISubroutineType(types: !105)
!105 = !{!106, !106, !106}
!106 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !9, line: 26, baseType: !107)
!107 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !6, line: 42, baseType: !108)
!108 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!109 = !DILocalVariable(name: "a", arg: 1, scope: !103, file: !1, line: 8, type: !106)
!110 = !DILocation(line: 8, column: 26, scope: !103)
!111 = !DILocalVariable(name: "b", arg: 2, scope: !103, file: !1, line: 8, type: !106)
!112 = !DILocation(line: 8, column: 38, scope: !103)
!113 = !DILocation(line: 8, column: 50, scope: !103)
!114 = !DILocation(line: 8, column: 54, scope: !103)
!115 = !DILocation(line: 8, column: 52, scope: !103)
!116 = !DILocation(line: 8, column: 43, scope: !103)
!117 = distinct !DISubprogram(name: "urem32", scope: !1, file: !1, line: 9, type: !104, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!118 = !DILocalVariable(name: "a", arg: 1, scope: !117, file: !1, line: 9, type: !106)
!119 = !DILocation(line: 9, column: 26, scope: !117)
!120 = !DILocalVariable(name: "b", arg: 2, scope: !117, file: !1, line: 9, type: !106)
!121 = !DILocation(line: 9, column: 38, scope: !117)
!122 = !DILocation(line: 9, column: 50, scope: !117)
!123 = !DILocation(line: 9, column: 54, scope: !117)
!124 = !DILocation(line: 9, column: 52, scope: !117)
!125 = !DILocation(line: 9, column: 43, scope: !117)
!126 = distinct !DISubprogram(name: "ashr32", scope: !1, file: !1, line: 10, type: !127, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!127 = !DISubroutineType(types: !128)
!128 = !{!84, !84, !71}
!129 = !DILocalVariable(name: "a", arg: 1, scope: !126, file: !1, line: 10, type: !84)
!130 = !DILocation(line: 10, column: 24, scope: !126)
!131 = !DILocalVariable(name: "k", arg: 2, scope: !126, file: !1, line: 10, type: !71)
!132 = !DILocation(line: 10, column: 31, scope: !126)
!133 = !DILocation(line: 10, column: 43, scope: !126)
!134 = !DILocation(line: 10, column: 48, scope: !126)
!135 = !DILocation(line: 10, column: 45, scope: !126)
!136 = !DILocation(line: 10, column: 36, scope: !126)
!137 = distinct !DISubprogram(name: "lshr32", scope: !1, file: !1, line: 11, type: !138, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!138 = !DISubroutineType(types: !139)
!139 = !{!106, !106, !71}
!140 = !DILocalVariable(name: "a", arg: 1, scope: !137, file: !1, line: 11, type: !106)
!141 = !DILocation(line: 11, column: 26, scope: !137)
!142 = !DILocalVariable(name: "k", arg: 2, scope: !137, file: !1, line: 11, type: !71)
!143 = !DILocation(line: 11, column: 33, scope: !137)
!144 = !DILocation(line: 11, column: 45, scope: !137)
!145 = !DILocation(line: 11, column: 50, scope: !137)
!146 = !DILocation(line: 11, column: 47, scope: !137)
!147 = !DILocation(line: 11, column: 38, scope: !137)
!148 = distinct !DISubprogram(name: "mul64", scope: !1, file: !1, line: 12, type: !149, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!149 = !DISubroutineType(types: !150)
!150 = !{!18, !18, !18}
!151 = !DILocalVariable(name: "a", arg: 1, scope: !148, file: !1, line: 12, type: !18)
!152 = !DILocation(line: 12, column: 23, scope: !148)
!153 = !DILocalVariable(name: "b", arg: 2, scope: !148, file: !1, line: 12, type: !18)
!154 = !DILocation(line: 12, column: 34, scope: !148)
!155 = !DILocation(line: 12, column: 66, scope: !148)
!156 = !DILocation(line: 12, column: 80, scope: !148)
!157 = !DILocation(line: 12, column: 68, scope: !148)
!158 = !DILocation(line: 12, column: 39, scope: !148)
!159 = distinct !DISubprogram(name: "div64", scope: !1, file: !1, line: 13, type: !149, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!160 = !DILocalVariable(name: "a", arg: 1, scope: !159, file: !1, line: 13, type: !18)
!161 = !DILocation(line: 13, column: 23, scope: !159)
!162 = !DILocalVariable(name: "b", arg: 2, scope: !159, file: !1, line: 13, type: !18)
!163 = !DILocation(line: 13, column: 34, scope: !159)
!164 = !DILocation(line: 13, column: 46, scope: !159)
!165 = !DILocation(line: 13, column: 50, scope: !159)
!166 = !DILocation(line: 13, column: 48, scope: !159)
!167 = !DILocation(line: 13, column: 39, scope: !159)
!168 = distinct !DISubprogram(name: "udiv64", scope: !1, file: !1, line: 14, type: !169, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!169 = !DISubroutineType(types: !170)
!170 = !{!21, !21, !21}
!171 = !DILocalVariable(name: "a", arg: 1, scope: !168, file: !1, line: 14, type: !21)
!172 = !DILocation(line: 14, column: 26, scope: !168)
!173 = !DILocalVariable(name: "b", arg: 2, scope: !168, file: !1, line: 14, type: !21)
!174 = !DILocation(line: 14, column: 38, scope: !168)
!175 = !DILocation(line: 14, column: 50, scope: !168)
!176 = !DILocation(line: 14, column: 54, scope: !168)
!177 = !DILocation(line: 14, column: 52, scope: !168)
!178 = !DILocation(line: 14, column: 43, scope: !168)
!179 = distinct !DISubprogram(name: "mix64", scope: !1, file: !1, line: 15, type: !169, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!180 = !DILocalVariable(name: "a", arg: 1, scope: !179, file: !1, line: 15, type: !21)
!181 = !DILocation(line: 15, column: 25, scope: !179)
!182 = !DILocalVariable(name: "b", arg: 2, scope: !179, file: !1, line: 15, type: !21)
!183 = !DILocation(line: 15, column: 37, scope: !179)
!184 = !DILocation(line: 15, column: 50, scope: !179)
!185 = !DILocation(line: 15, column: 55, scope: !179)
!186 = !DILocation(line: 15, column: 57, scope: !179)
!187 = !DILocation(line: 15, column: 52, scope: !179)
!188 = !DILocation(line: 15, column: 68, scope: !179)
!189 = !DILocation(line: 15, column: 70, scope: !179)
!190 = !DILocation(line: 15, column: 65, scope: !179)
!191 = !DILocation(line: 15, column: 79, scope: !179)
!192 = !DILocation(line: 15, column: 81, scope: !179)
!193 = !DILocation(line: 15, column: 76, scope: !179)
!194 = !DILocation(line: 15, column: 42, scope: !179)
!195 = distinct !DISubprogram(name: "cmp_signed", scope: !1, file: !1, line: 16, type: !196, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!196 = !DISubroutineType(types: !197)
!197 = !{!71, !18, !18}
!198 = !DILocalVariable(name: "a", arg: 1, scope: !195, file: !1, line: 16, type: !18)
!199 = !DILocation(line: 16, column: 24, scope: !195)
!200 = !DILocalVariable(name: "b", arg: 2, scope: !195, file: !1, line: 16, type: !18)
!201 = !DILocation(line: 16, column: 35, scope: !195)
!202 = !DILocation(line: 16, column: 48, scope: !195)
!203 = !DILocation(line: 16, column: 52, scope: !195)
!204 = !DILocation(line: 16, column: 50, scope: !195)
!205 = !DILocation(line: 16, column: 55, scope: !195)
!206 = !DILocation(line: 16, column: 62, scope: !195)
!207 = !DILocation(line: 16, column: 67, scope: !195)
!208 = !DILocation(line: 16, column: 64, scope: !195)
!209 = !DILocation(line: 16, column: 70, scope: !195)
!210 = !DILocation(line: 16, column: 59, scope: !195)
!211 = !DILocation(line: 16, column: 77, scope: !195)
!212 = !DILocation(line: 16, column: 81, scope: !195)
!213 = !DILocation(line: 16, column: 79, scope: !195)
!214 = !DILocation(line: 16, column: 74, scope: !195)
!215 = !DILocation(line: 16, column: 40, scope: !195)
!216 = distinct !DISubprogram(name: "cmp_unsigned", scope: !1, file: !1, line: 17, type: !217, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!217 = !DISubroutineType(types: !218)
!218 = !{!71, !106, !106}
!219 = !DILocalVariable(name: "a", arg: 1, scope: !216, file: !1, line: 17, type: !106)
!220 = !DILocation(line: 17, column: 27, scope: !216)
!221 = !DILocalVariable(name: "b", arg: 2, scope: !216, file: !1, line: 17, type: !106)
!222 = !DILocation(line: 17, column: 39, scope: !216)
!223 = !DILocation(line: 17, column: 52, scope: !216)
!224 = !DILocation(line: 17, column: 56, scope: !216)
!225 = !DILocation(line: 17, column: 54, scope: !216)
!226 = !DILocation(line: 17, column: 59, scope: !216)
!227 = !DILocation(line: 17, column: 66, scope: !216)
!228 = !DILocation(line: 17, column: 71, scope: !216)
!229 = !DILocation(line: 17, column: 68, scope: !216)
!230 = !DILocation(line: 17, column: 74, scope: !216)
!231 = !DILocation(line: 17, column: 63, scope: !216)
!232 = !DILocation(line: 17, column: 81, scope: !216)
!233 = !DILocation(line: 17, column: 85, scope: !216)
!234 = !DILocation(line: 17, column: 83, scope: !216)
!235 = !DILocation(line: 17, column: 78, scope: !216)
!236 = !DILocation(line: 17, column: 44, scope: !216)
