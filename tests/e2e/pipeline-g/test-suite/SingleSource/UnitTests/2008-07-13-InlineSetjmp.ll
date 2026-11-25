; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__jmp_buf_tag = type { [8 x i64], i32, %struct.__sigset_t }
%struct.__sigset_t = type { [16 x i64] }

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0
@g = dso_local global [1 x %struct.__jmp_buf_tag] zeroinitializer, align 16, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !49 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !54
    #dbg_declare(ptr %2, !53, !DIExpression(), !55)
  store i32 1, ptr %2, align 4, !dbg !56, !tbaa !57
  call void @b(ptr noundef %2), !dbg !58
  %3 = load i32, ptr %2, align 4, !dbg !59, !tbaa !57
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %3), !dbg !60
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !61
  ret i32 0, !dbg !62
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @b(ptr noundef %0) #0 !dbg !63 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !69
    #dbg_declare(ptr %2, !68, !DIExpression(), !72)
  %3 = call i32 @_setjmp(ptr noundef @g) #6, !dbg !73
  %4 = icmp ne i32 %3, 0, !dbg !75
  br i1 %4, label %5, label %6, !dbg !76

5:                                                ; preds = %1
  br label %9, !dbg !77

6:                                                ; preds = %1
  %7 = load ptr, ptr %2, align 8, !dbg !78, !tbaa !69
  store i32 10, ptr %7, align 4, !dbg !79, !tbaa !57
  %8 = call i32 @a(), !dbg !80
  br label %9, !dbg !81

9:                                                ; preds = %6, %5
  ret void, !dbg !82
}

declare !dbg !83 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind returns_twice
declare !dbg !90 i32 @_setjmp(ptr noundef) #3

; Function Attrs: nounwind uwtable
define internal i32 @a() #0 !dbg !94 {
  call void @longjmp(ptr noundef @g, i32 noundef 1) #7, !dbg !95
  unreachable, !dbg !95
}

; Function Attrs: noreturn nounwind
declare void @longjmp(ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind returns_twice "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind returns_twice }
attributes #7 = { noreturn nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!38, !39, !40, !41, !42}
!llvm.ident = !{!43}
!llvm.errno.tbaa = !{!44}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2008-07-13-InlineSetjmp.c", directory: ".", checksumkind: CSK_MD5, checksum: "2fb904c0193301610f464df2e6ca0695")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "g", scope: !9, file: !2, line: 5, type: !11, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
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
!43 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!44 = !{!45, !46, i64 0}
!45 = !{!"__libc_errno", !46, i64 0}
!46 = !{!"int", !47, i64 0}
!47 = !{!"omnipotent char", !48, i64 0}
!48 = !{!"Simple C/C++ TBAA"}
!49 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !50, scopeLine: 8, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !52, keyInstructions: true)
!50 = !DISubroutineType(types: !51)
!51 = !{!25}
!52 = !{!53}
!53 = !DILocalVariable(name: "a", scope: !49, file: !2, line: 8, type: !25)
!54 = !DILocation(line: 8, column: 13, scope: !49)
!55 = !DILocation(line: 8, column: 17, scope: !49)
!56 = !DILocation(line: 8, column: 17, scope: !49, atomGroup: 1, atomRank: 1)
!57 = !{!46, !46, i64 0}
!58 = !DILocation(line: 8, column: 24, scope: !49)
!59 = !DILocation(line: 8, column: 46, scope: !49)
!60 = !DILocation(line: 8, column: 31, scope: !49)
!61 = !DILocation(line: 8, column: 59, scope: !49)
!62 = !DILocation(line: 8, column: 50, scope: !49, atomGroup: 3, atomRank: 1)
!63 = distinct !DISubprogram(name: "b", scope: !2, file: !2, line: 7, type: !64, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !67, keyInstructions: true)
!64 = !DISubroutineType(types: !65)
!65 = !{null, !66}
!66 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!67 = !{!68}
!68 = !DILocalVariable(name: "x", arg: 1, scope: !63, file: !2, line: 7, type: !66)
!69 = !{!70, !70, i64 0}
!70 = !{!"p1 int", !71, i64 0}
!71 = !{!"any pointer", !47, i64 0}
!72 = !DILocation(line: 7, column: 20, scope: !63)
!73 = !DILocation(line: 7, column: 28, scope: !74)
!74 = distinct !DILexicalBlock(scope: !63, file: !2, line: 7, column: 28)
!75 = !DILocation(line: 7, column: 28, scope: !74, atomGroup: 1, atomRank: 2)
!76 = !DILocation(line: 7, column: 28, scope: !74, atomGroup: 1, atomRank: 1)
!77 = !DILocation(line: 7, column: 38, scope: !74, atomGroup: 2, atomRank: 1)
!78 = !DILocation(line: 7, column: 46, scope: !63)
!79 = !DILocation(line: 7, column: 48, scope: !63, atomGroup: 3, atomRank: 1)
!80 = !DILocation(line: 7, column: 53, scope: !63)
!81 = !DILocation(line: 7, column: 57, scope: !63)
!82 = !DILocation(line: 7, column: 57, scope: !63, atomGroup: 4, atomRank: 1)
!83 = !DISubprogram(name: "printf", scope: !84, file: !84, line: 370, type: !85, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!84 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!85 = !DISubroutineType(types: !86)
!86 = !{!25, !87, null}
!87 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !88)
!88 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !89, size: 64)
!89 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!90 = !DISubprogram(name: "_setjmp", scope: !12, file: !12, line: 49, type: !91, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!91 = !DISubroutineType(types: !92)
!92 = !{!25, !93}
!93 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!94 = distinct !DISubprogram(name: "a", scope: !2, file: !2, line: 6, type: !50, scopeLine: 6, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, keyInstructions: true)
!95 = !DILocation(line: 6, column: 17, scope: !94)
