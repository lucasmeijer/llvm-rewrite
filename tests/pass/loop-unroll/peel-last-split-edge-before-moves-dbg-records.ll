; Peeling the last iteration splits the latch -> exit edge with SplitEdge, which (the exit has a single predecessor)
; is SplitBlock(Exit, &Exit->front(), Before = true): splitBasicBlockBefore splices [begin(), I) into the new block,
; and since I's iterator has no tail bit the range takes the #dbg_value in front of the exit's `ret` along; the new
; branch adopts it. We left it in the exit block. Found by scripts/fuzz (gen c2, pipeline-g, -O3; llvm-reduce'd).
; @opt: -passes='loop-unroll<O3>'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@g_arr0 = external global [10 x i16]

define i16 @func_2() {
  br label %1

.peel.begin:                                      ; preds = %31
    #dbg_value(i32 4, !4, !DIExpression(), !13)
  ret i16 0

1:                                                ; preds = %31, %0
  %.03 = phi i32 [ 0, %0 ], [ %34, %31 ]
  store i64 0, ptr null, align 8
  %2 = mul i32 0, 0
  %3 = getelementptr [2 x i8], ptr @g_arr0, i64 0
  %4 = load i16, ptr null, align 2
  %5 = tail call i16 null(i8 0, i8 0, i8 0, i8 0, ptr null)
  %.not = icmp eq i16 0, 0
  br i1 false, label %13, label %6

6:                                                ; preds = %1
  %7 = tail call i8 null(i8 0, i8 0)
  %8 = load i16, ptr null, align 8
  %9 = icmp ne i16 0, 0
  %10 = zext i1 false to i8
  %11 = tail call i8 null(i8 0)
  %12 = load i64, ptr null, align 4294967296
  store i8 0, ptr null, align 8
  br label %31

13:                                               ; preds = %1
  %14 = xor i32 0, 0
  %15 = add i32 0, 0
  store i32 0, ptr null, align 8
  %16 = tail call i32 null(i32 0, i32 0)
  %17 = load i64, ptr null, align 8
  %18 = tail call i16 null(i16 0, i16 0)
  store i16 0, ptr null, align 8
  store i64 0, ptr null, align 8
  %.urem1 = add i32 0, 0
  %.cmp2 = icmp ult i32 %.03, 3
  %19 = select i1 %.cmp2, i32 0, i32 0
  %20 = load i64, ptr null, align 8
  %21 = tail call i16 null(i8 0, i8 0, i8 0, i8 0, ptr null)
  store i16 0, ptr null, align 8
  %22 = load i32, ptr null, align 8
  %sext = shl i32 0, 0
  %23 = ashr i32 0, 0
  %24 = sub i32 0, 0
  %25 = and i32 0, 0
  %26 = lshr i32 0, 0
  %27 = tail call i16 null(i16 0, i16 0)
  %28 = load i16, ptr null, align 4294967296
  %29 = tail call i16 null(i16 0, i16 0)
  %30 = tail call i16 null(i16 0, i16 0)
  store i16 0, ptr null, align 8
  %.pre = load i8, ptr null, align 8
  br label %31

31:                                               ; preds = %13, %6
  %32 = tail call i8 null(i8 0, i8 0)
  %33 = tail call i16 null(i8 0, i8 0, i8 0, i8 0, ptr null)
  %34 = add i32 %.03, 1
  %exitcond.not = icmp eq i32 %34, 4
  br i1 %exitcond.not, label %.peel.begin, label %1
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, globals: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "prog.c", directory: ".", checksumkind: CSK_MD5, checksum: "f5d3459472473ad3c55e1f9ffc752c94")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "i15", scope: !5, file: !1, line: 228, type: !8)
!5 = distinct !DILexicalBlock(scope: !6, file: !1, line: 228, column: 5)
!6 = distinct !DISubprogram(name: "func_2", scope: !1, file: !1, line: 227, type: !7, scopeLine: 227, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !2, keyInstructions: true)
!7 = !DISubroutineType(types: !2)
!8 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !9, line: 26, baseType: !10)
!9 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !11, line: 42, baseType: !12)
!11 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!12 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!13 = !DILocation(line: 0, scope: !5)
