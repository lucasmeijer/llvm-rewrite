; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__jmp_buf_tag = type { [8 x i64], i32, %struct.__sigset_t }
%struct.__sigset_t = type { [16 x i64] }

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0
@g = dso_local global [1 x %struct.__jmp_buf_tag] zeroinitializer, align 16, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !45 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !49, !DIExpression(), !50)
  store i32 1, ptr %2, align 4, !dbg !50
  call void @b(ptr noundef %2), !dbg !51
  %3 = load i32, ptr %2, align 4, !dbg !52
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %3), !dbg !53
  ret i32 0, !dbg !54
}

; Function Attrs: noinline nounwind uwtable
define internal void @b(ptr noundef %0) #0 !dbg !55 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !59, !DIExpression(), !60)
  %3 = call i32 @_setjmp(ptr noundef @g) #4, !dbg !61
  %4 = icmp ne i32 %3, 0, !dbg !61
  br i1 %4, label %5, label %6, !dbg !61

5:                                                ; preds = %1
  br label %9, !dbg !63

6:                                                ; preds = %1
  %7 = load ptr, ptr %2, align 8, !dbg !64
  store i32 10, ptr %7, align 4, !dbg !65
  %8 = call i32 @a(), !dbg !66
  br label %9, !dbg !67

9:                                                ; preds = %6, %5
  ret void, !dbg !67
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind returns_twice
declare i32 @_setjmp(ptr noundef) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @a() #0 !dbg !68 {
  call void @longjmp(ptr noundef @g, i32 noundef 1) #5, !dbg !69
  unreachable, !dbg !69
}

; Function Attrs: noreturn nounwind
declare void @longjmp(ptr noundef, i32 noundef) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind returns_twice "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind returns_twice }
attributes #5 = { noreturn nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!38, !39, !40, !41, !42, !43}
!llvm.ident = !{!44}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c", directory: ".", checksumkind: CSK_MD5, checksum: "2fb904c0193301610f464df2e6ca0695")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "g", scope: !9, file: !2, line: 5, type: !11, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7}
!11 = !DIDerivedType(tag: DW_TAG_typedef, name: "jmp_buf", file: !12, line: 36, baseType: !13)
!12 = !DIFile(filename: "/usr/include/setjmp.h", directory: "", checksumkind: CSK_MD5, checksum: "7f83026bd642e8804a62cef39465179c")
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 1600, elements: !36)
!14 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__jmp_buf_tag", file: !15, line: 26, size: 1600, elements: !16)
!15 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/struct___jmp_buf_tag.h", directory: "", checksumkind: CSK_MD5, checksum: "e1c8842520530f58e494cc4f39a8199c")
!16 = !{!17, !24, !26}
!17 = !DIDerivedType(tag: DW_TAG_member, name: "__jmpbuf", scope: !14, file: !15, line: 32, baseType: !18, size: 512)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "__jmp_buf", file: !19, line: 31, baseType: !20)
!19 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/setjmp.h", directory: "", checksumkind: CSK_MD5, checksum: "ba5990a414e7dd983cfcc5b7239803cd")
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 512, elements: !22)
!21 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!22 = !{!23}
!23 = !DISubrange(count: 8)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "__mask_was_saved", scope: !14, file: !15, line: 33, baseType: !25, size: 32, offset: 512)
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "__saved_mask", scope: !14, file: !15, line: 34, baseType: !27, size: 1024, offset: 576)
!27 = !DIDerivedType(tag: DW_TAG_typedef, name: "__sigset_t", file: !28, line: 8, baseType: !29)
!28 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/__sigset_t.h", directory: "", checksumkind: CSK_MD5, checksum: "acc6b14c0967857fec362a8d433e1cf2")
!29 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !28, line: 5, size: 1024, elements: !30)
!30 = !{!31}
!31 = !DIDerivedType(tag: DW_TAG_member, name: "__val", scope: !29, file: !28, line: 7, baseType: !32, size: 1024)
!32 = !DICompositeType(tag: DW_TAG_array_type, baseType: !33, size: 1024, elements: !34)
!33 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!34 = !{!35}
!35 = !DISubrange(count: 16)
!36 = !{!37}
!37 = !DISubrange(count: 1)
!38 = !{i32 7, !"Dwarf Version", i32 5}
!39 = !{i32 2, !"Debug Info Version", i32 3}
!40 = !{i32 8, !"PIC Level", i32 2}
!41 = !{i32 7, !"PIE Level", i32 2}
!42 = !{i32 7, !"uwtable", i32 2}
!43 = !{i32 7, !"frame-pointer", i32 2}
!44 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!45 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !46, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !48)
!46 = !DISubroutineType(types: !47)
!47 = !{!25}
!48 = !{}
!49 = !DILocalVariable(name: "a", scope: !45, file: !2, line: 8, type: !25)
!50 = !DILocation(line: 8, column: 17, scope: !45)
!51 = !DILocation(line: 8, column: 24, scope: !45)
!52 = !DILocation(line: 8, column: 46, scope: !45)
!53 = !DILocation(line: 8, column: 31, scope: !45)
!54 = !DILocation(line: 8, column: 50, scope: !45)
!55 = distinct !DISubprogram(name: "b", scope: !2, file: !2, line: 7, type: !56, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !48)
!56 = !DISubroutineType(types: !57)
!57 = !{null, !58}
!58 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!59 = !DILocalVariable(name: "x", arg: 1, scope: !55, file: !2, line: 7, type: !58)
!60 = !DILocation(line: 7, column: 20, scope: !55)
!61 = !DILocation(line: 7, column: 28, scope: !62)
!62 = distinct !DILexicalBlock(scope: !55, file: !2, line: 7, column: 28)
!63 = !DILocation(line: 7, column: 38, scope: !62)
!64 = !DILocation(line: 7, column: 46, scope: !55)
!65 = !DILocation(line: 7, column: 48, scope: !55)
!66 = !DILocation(line: 7, column: 53, scope: !55)
!67 = !DILocation(line: 7, column: 57, scope: !55)
!68 = distinct !DISubprogram(name: "a", scope: !2, file: !2, line: 6, type: !46, scopeLine: 6, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9)
!69 = !DILocation(line: 6, column: 17, scope: !68)
