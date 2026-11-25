; @source: tests/e2e/src/misc/setjmp_longjmp.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/setjmp_longjmp.c'
source_filename = "tests/e2e/src/misc/setjmp_longjmp.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__jmp_buf_tag = type { [8 x i64], i32, %struct.__sigset_t }
%struct.__sigset_t = type { [16 x i64] }

@env = internal global [1 x %struct.__jmp_buf_tag] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !5
@depth = internal global i32 0, align 4, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !47 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !51, !DIExpression(), !52)
  %3 = call i32 @_setjmp(ptr noundef @env) #4, !dbg !53
  store i32 %3, ptr %2, align 4, !dbg !52
  %4 = load i32, ptr %2, align 4, !dbg !54
  %5 = icmp eq i32 %4, 0, !dbg !56
  br i1 %5, label %6, label %7, !dbg !56

6:                                                ; preds = %0
  call void @dive(i32 noundef 0), !dbg !57
  store i32 1, ptr %1, align 4, !dbg !59
  br label %11, !dbg !59

7:                                                ; preds = %0
  %8 = load i32, ptr %2, align 4, !dbg !60
  %9 = load i32, ptr @depth, align 4, !dbg !61
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %9), !dbg !62
  store i32 0, ptr %1, align 4, !dbg !63
  br label %11, !dbg !63

11:                                               ; preds = %7, %6
  %12 = load i32, ptr %1, align 4, !dbg !64
  ret i32 %12, !dbg !64
}

; Function Attrs: nounwind returns_twice
declare i32 @_setjmp(ptr noundef) #1

; Function Attrs: noinline nounwind uwtable
define internal void @dive(i32 noundef %0) #0 !dbg !65 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !68, !DIExpression(), !69)
  %3 = load i32, ptr %2, align 4, !dbg !70
  store i32 %3, ptr @depth, align 4, !dbg !71
  %4 = load i32, ptr %2, align 4, !dbg !72
  %5 = icmp eq i32 %4, 7, !dbg !74
  br i1 %5, label %6, label %9, !dbg !74

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !75
  %8 = mul nsw i32 %7, 6, !dbg !76
  call void @longjmp(ptr noundef @env, i32 noundef %8) #5, !dbg !77
  unreachable, !dbg !77

9:                                                ; preds = %1
  %10 = load i32, ptr %2, align 4, !dbg !78
  %11 = add nsw i32 %10, 1, !dbg !79
  call void @dive(i32 noundef %11), !dbg !80
  ret void, !dbg !81
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noreturn nounwind
declare void @longjmp(ptr noundef, i32 noundef) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind returns_twice "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind returns_twice }
attributes #5 = { noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!40, !41, !42, !43, !44, !45}
!llvm.ident = !{!46}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "env", scope: !2, file: !3, line: 3, type: !14, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/misc/setjmp_longjmp.c", directory: ".", checksumkind: CSK_MD5, checksum: "a170d0976b4a89e17653c8930dcb3d34")
!4 = !{!5, !0, !11}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 9, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 56, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 7)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "depth", scope: !2, file: !3, line: 4, type: !13, isLocal: true, isDefinition: true)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "jmp_buf", file: !15, line: 36, baseType: !16)
!15 = !DIFile(filename: "/usr/include/setjmp.h", directory: "", checksumkind: CSK_MD5, checksum: "7f83026bd642e8804a62cef39465179c")
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !17, size: 1600, elements: !38)
!17 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__jmp_buf_tag", file: !18, line: 26, size: 1600, elements: !19)
!18 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/struct___jmp_buf_tag.h", directory: "", checksumkind: CSK_MD5, checksum: "e1c8842520530f58e494cc4f39a8199c")
!19 = !{!20, !27, !28}
!20 = !DIDerivedType(tag: DW_TAG_member, name: "__jmpbuf", scope: !17, file: !18, line: 32, baseType: !21, size: 512)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "__jmp_buf", file: !22, line: 31, baseType: !23)
!22 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/setjmp.h", directory: "", checksumkind: CSK_MD5, checksum: "ba5990a414e7dd983cfcc5b7239803cd")
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !24, size: 512, elements: !25)
!24 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!25 = !{!26}
!26 = !DISubrange(count: 8)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "__mask_was_saved", scope: !17, file: !18, line: 33, baseType: !13, size: 32, offset: 512)
!28 = !DIDerivedType(tag: DW_TAG_member, name: "__saved_mask", scope: !17, file: !18, line: 34, baseType: !29, size: 1024, offset: 576)
!29 = !DIDerivedType(tag: DW_TAG_typedef, name: "__sigset_t", file: !30, line: 8, baseType: !31)
!30 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/__sigset_t.h", directory: "", checksumkind: CSK_MD5, checksum: "acc6b14c0967857fec362a8d433e1cf2")
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !30, line: 5, size: 1024, elements: !32)
!32 = !{!33}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "__val", scope: !31, file: !30, line: 7, baseType: !34, size: 1024)
!34 = !DICompositeType(tag: DW_TAG_array_type, baseType: !35, size: 1024, elements: !36)
!35 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!36 = !{!37}
!37 = !DISubrange(count: 16)
!38 = !{!39}
!39 = !DISubrange(count: 1)
!40 = !{i32 7, !"Dwarf Version", i32 5}
!41 = !{i32 2, !"Debug Info Version", i32 3}
!42 = !{i32 8, !"PIC Level", i32 2}
!43 = !{i32 7, !"PIE Level", i32 2}
!44 = !{i32 7, !"uwtable", i32 2}
!45 = !{i32 7, !"frame-pointer", i32 2}
!46 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!47 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 6, type: !48, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !50)
!48 = !DISubroutineType(types: !49)
!49 = !{!13}
!50 = !{}
!51 = !DILocalVariable(name: "r", scope: !47, file: !3, line: 7, type: !13)
!52 = !DILocation(line: 7, column: 7, scope: !47)
!53 = !DILocation(line: 7, column: 11, scope: !47)
!54 = !DILocation(line: 8, column: 7, scope: !55)
!55 = distinct !DILexicalBlock(scope: !47, file: !3, line: 8, column: 7)
!56 = !DILocation(line: 8, column: 9, scope: !55)
!57 = !DILocation(line: 8, column: 17, scope: !58)
!58 = distinct !DILexicalBlock(scope: !55, file: !3, line: 8, column: 15)
!59 = !DILocation(line: 8, column: 26, scope: !58)
!60 = !DILocation(line: 9, column: 21, scope: !47)
!61 = !DILocation(line: 9, column: 24, scope: !47)
!62 = !DILocation(line: 9, column: 3, scope: !47)
!63 = !DILocation(line: 10, column: 3, scope: !47)
!64 = !DILocation(line: 11, column: 1, scope: !47)
!65 = distinct !DISubprogram(name: "dive", scope: !3, file: !3, line: 5, type: !66, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !50)
!66 = !DISubroutineType(types: !67)
!67 = !{null, !13}
!68 = !DILocalVariable(name: "n", arg: 1, scope: !65, file: !3, line: 5, type: !13)
!69 = !DILocation(line: 5, column: 22, scope: !65)
!70 = !DILocation(line: 5, column: 35, scope: !65)
!71 = !DILocation(line: 5, column: 33, scope: !65)
!72 = !DILocation(line: 5, column: 42, scope: !73)
!73 = distinct !DILexicalBlock(scope: !65, file: !3, line: 5, column: 42)
!74 = !DILocation(line: 5, column: 44, scope: !73)
!75 = !DILocation(line: 5, column: 63, scope: !73)
!76 = !DILocation(line: 5, column: 65, scope: !73)
!77 = !DILocation(line: 5, column: 50, scope: !73)
!78 = !DILocation(line: 5, column: 76, scope: !65)
!79 = !DILocation(line: 5, column: 78, scope: !65)
!80 = !DILocation(line: 5, column: 71, scope: !65)
!81 = !DILocation(line: 5, column: 84, scope: !65)
