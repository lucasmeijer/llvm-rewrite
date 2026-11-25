; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"us2  = %u\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !18 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !25, !DIExpression(), !26)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !27, !DIExpression(), !28)
    #dbg_declare(ptr %6, !29, !DIExpression(), !31)
  %8 = load i32, ptr %4, align 4, !dbg !32
  %9 = icmp sgt i32 %8, 120, !dbg !33
  br i1 %9, label %10, label %15, !dbg !34

10:                                               ; preds = %2
  %11 = load ptr, ptr %5, align 8, !dbg !35
  %12 = getelementptr inbounds ptr, ptr %11, i64 1, !dbg !35
  %13 = load ptr, ptr %12, align 8, !dbg !35
  %14 = call i32 @atoi(ptr noundef %13) #3, !dbg !36
  br label %16, !dbg !34

15:                                               ; preds = %2
  br label %16, !dbg !34

16:                                               ; preds = %15, %10
  %17 = phi i32 [ %14, %10 ], [ -769, %15 ], !dbg !34
  %18 = trunc i32 %17 to i16, !dbg !34
  store i16 %18, ptr %6, align 2, !dbg !31
    #dbg_declare(ptr %7, !37, !DIExpression(), !38)
  %19 = load i16, ptr %6, align 2, !dbg !39
  store i16 %19, ptr %7, align 2, !dbg !38
  %20 = load i16, ptr %7, align 2, !dbg !40
  %21 = zext i16 %20 to i32, !dbg !40
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !41
  ret i32 0, !dbg !42
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15, !16}
!llvm.ident = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c", directory: ".", checksumkind: CSK_MD5, checksum: "18b77b6af2306e4a8ad08bfe82355281")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{i32 7, !"frame-pointer", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 6, type: !19, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!19 = !DISubroutineType(types: !20)
!20 = !{!21, !21, !22}
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!24 = !{}
!25 = !DILocalVariable(name: "argc", arg: 1, scope: !18, file: !2, line: 6, type: !21)
!26 = !DILocation(line: 6, column: 10, scope: !18)
!27 = !DILocalVariable(name: "argv", arg: 2, scope: !18, file: !2, line: 6, type: !22)
!28 = !DILocation(line: 6, column: 23, scope: !18)
!29 = !DILocalVariable(name: "s1", scope: !18, file: !2, line: 7, type: !30)
!30 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!31 = !DILocation(line: 7, column: 9, scope: !18)
!32 = !DILocation(line: 7, column: 15, scope: !18)
!33 = !DILocation(line: 7, column: 20, scope: !18)
!34 = !DILocation(line: 7, column: 14, scope: !18)
!35 = !DILocation(line: 7, column: 34, scope: !18)
!36 = !DILocation(line: 7, column: 29, scope: !18)
!37 = !DILocalVariable(name: "us2", scope: !18, file: !2, line: 9, type: !9)
!38 = !DILocation(line: 9, column: 18, scope: !18)
!39 = !DILocation(line: 9, column: 41, scope: !18)
!40 = !DILocation(line: 10, column: 27, scope: !18)
!41 = !DILocation(line: 10, column: 3, scope: !18)
!42 = !DILocation(line: 11, column: 3, scope: !18)
