; @source: tests/e2e/src/misc/setjmp_longjmp.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/setjmp_longjmp.c'
source_filename = "tests/e2e/src/misc/setjmp_longjmp.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__jmp_buf_tag = type { [8 x i64], i32, %struct.__sigset_t }
%struct.__sigset_t = type { [16 x i64] }

@env = internal global [1 x %struct.__jmp_buf_tag] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !5
@depth = internal global i32 0, align 4, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !51 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !56
    #dbg_declare(ptr %2, !55, !DIExpression(), !57)
  %4 = call i32 @_setjmp(ptr noundef @env) #6, !dbg !58
  store i32 %4, ptr %2, align 4, !dbg !59, !tbaa !60
  %5 = load i32, ptr %2, align 4, !dbg !61, !tbaa !60
  %6 = icmp eq i32 %5, 0, !dbg !63
  br i1 %6, label %7, label %8, !dbg !64

7:                                                ; preds = %0
  call void @dive(i32 noundef 0), !dbg !65
  store i32 1, ptr %1, align 4, !dbg !67
  store i32 1, ptr %3, align 4
  br label %12, !dbg !67

8:                                                ; preds = %0
  %9 = load i32, ptr %2, align 4, !dbg !68, !tbaa !60
  %10 = load i32, ptr @depth, align 4, !dbg !69, !tbaa !60
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9, i32 noundef %10), !dbg !70
  store i32 0, ptr %1, align 4, !dbg !71
  store i32 1, ptr %3, align 4
  br label %12, !dbg !71

12:                                               ; preds = %8, %7
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !72
  %13 = load i32, ptr %1, align 4, !dbg !73
  ret i32 %13, !dbg !74
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind returns_twice
declare !dbg !75 i32 @_setjmp(ptr noundef) #2

; Function Attrs: nounwind uwtable
define internal void @dive(i32 noundef %0) #0 !dbg !79 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !60
    #dbg_declare(ptr %2, !83, !DIExpression(), !84)
  %3 = load i32, ptr %2, align 4, !dbg !85, !tbaa !60
  store i32 %3, ptr @depth, align 4, !dbg !86, !tbaa !60
  %4 = load i32, ptr %2, align 4, !dbg !87, !tbaa !60
  %5 = icmp eq i32 %4, 7, !dbg !89
  br i1 %5, label %6, label %9, !dbg !90

6:                                                ; preds = %1
  %7 = load i32, ptr %2, align 4, !dbg !91, !tbaa !60
  %8 = mul nsw i32 %7, 6, !dbg !92
  call void @longjmp(ptr noundef @env, i32 noundef %8) #7, !dbg !93
  unreachable, !dbg !93

9:                                                ; preds = %1
  %10 = load i32, ptr %2, align 4, !dbg !94, !tbaa !60
  %11 = add nsw i32 %10, 1, !dbg !95
  call void @dive(i32 noundef %11), !dbg !96
  ret void, !dbg !97
}

declare !dbg !98 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: noreturn nounwind
declare void @longjmp(ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind returns_twice "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind returns_twice }
attributes #7 = { noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!40, !41, !42, !43, !44}
!llvm.ident = !{!45}
!llvm.errno.tbaa = !{!46}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "env", scope: !2, file: !3, line: 3, type: !14, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!45 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!46 = !{!47, !48, i64 0}
!47 = !{!"__libc_errno", !48, i64 0}
!48 = !{!"int", !49, i64 0}
!49 = !{!"omnipotent char", !50, i64 0}
!50 = !{!"Simple C/C++ TBAA"}
!51 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 6, type: !52, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !54, keyInstructions: true)
!52 = !DISubroutineType(types: !53)
!53 = !{!13}
!54 = !{!55}
!55 = !DILocalVariable(name: "r", scope: !51, file: !3, line: 7, type: !13)
!56 = !DILocation(line: 7, column: 3, scope: !51)
!57 = !DILocation(line: 7, column: 7, scope: !51)
!58 = !DILocation(line: 7, column: 11, scope: !51, atomGroup: 1, atomRank: 2)
!59 = !DILocation(line: 7, column: 7, scope: !51, atomGroup: 1, atomRank: 1)
!60 = !{!48, !48, i64 0}
!61 = !DILocation(line: 8, column: 7, scope: !62)
!62 = distinct !DILexicalBlock(scope: !51, file: !3, line: 8, column: 7)
!63 = !DILocation(line: 8, column: 9, scope: !62, atomGroup: 2, atomRank: 2)
!64 = !DILocation(line: 8, column: 9, scope: !62, atomGroup: 2, atomRank: 1)
!65 = !DILocation(line: 8, column: 17, scope: !66)
!66 = distinct !DILexicalBlock(scope: !62, file: !3, line: 8, column: 15)
!67 = !DILocation(line: 8, column: 26, scope: !66, atomGroup: 3, atomRank: 1)
!68 = !DILocation(line: 9, column: 21, scope: !51)
!69 = !DILocation(line: 9, column: 24, scope: !51)
!70 = !DILocation(line: 9, column: 3, scope: !51)
!71 = !DILocation(line: 10, column: 3, scope: !51, atomGroup: 4, atomRank: 1)
!72 = !DILocation(line: 11, column: 1, scope: !51)
!73 = !DILocation(line: 11, column: 1, scope: !51, atomGroup: 5, atomRank: 2)
!74 = !DILocation(line: 11, column: 1, scope: !51, atomGroup: 5, atomRank: 1)
!75 = !DISubprogram(name: "_setjmp", scope: !15, file: !15, line: 49, type: !76, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!76 = !DISubroutineType(types: !77)
!77 = !{!13, !78}
!78 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!79 = distinct !DISubprogram(name: "dive", scope: !3, file: !3, line: 5, type: !80, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !82, keyInstructions: true)
!80 = !DISubroutineType(types: !81)
!81 = !{null, !13}
!82 = !{!83}
!83 = !DILocalVariable(name: "n", arg: 1, scope: !79, file: !3, line: 5, type: !13)
!84 = !DILocation(line: 5, column: 22, scope: !79)
!85 = !DILocation(line: 5, column: 35, scope: !79, atomGroup: 1, atomRank: 2)
!86 = !DILocation(line: 5, column: 33, scope: !79, atomGroup: 1, atomRank: 1)
!87 = !DILocation(line: 5, column: 42, scope: !88)
!88 = distinct !DILexicalBlock(scope: !79, file: !3, line: 5, column: 42)
!89 = !DILocation(line: 5, column: 44, scope: !88, atomGroup: 2, atomRank: 2)
!90 = !DILocation(line: 5, column: 44, scope: !88, atomGroup: 2, atomRank: 1)
!91 = !DILocation(line: 5, column: 63, scope: !88)
!92 = !DILocation(line: 5, column: 65, scope: !88)
!93 = !DILocation(line: 5, column: 50, scope: !88)
!94 = !DILocation(line: 5, column: 76, scope: !79)
!95 = !DILocation(line: 5, column: 78, scope: !79)
!96 = !DILocation(line: 5, column: 71, scope: !79)
!97 = !DILocation(line: 5, column: 84, scope: !79, atomGroup: 3, atomRank: 1)
!98 = !DISubprogram(name: "printf", scope: !99, file: !99, line: 370, type: !100, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!99 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!100 = !DISubroutineType(types: !101)
!101 = !{!13, !102, null}
!102 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !103)
!103 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !104, size: 64)
!104 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
