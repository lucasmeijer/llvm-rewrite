; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { i64 }

@.str = private unnamed_addr constant [11 x i8] c"u.l == 128\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [8 x i8] c"u.l < 0\00", align 1, !dbg !7
@stderr = external global ptr, align 8
@.str.2 = private unnamed_addr constant [35 x i8] c"assertion failed in line %u: '%s'\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @test(i32 noundef %0) #0 !dbg !30 {
  %2 = alloca i32, align 4
  %3 = alloca %union.anon, align 8
  store i32 %0, ptr %2, align 4, !tbaa !44
    #dbg_declare(ptr %2, !35, !DIExpression(), !45)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !46
    #dbg_declare(ptr %3, !43, !DIExpression(), !47)
  store i64 0, ptr %3, align 8, !dbg !48, !tbaa !49
  %4 = getelementptr inbounds [8 x i8], ptr %3, i64 0, i64 0, !dbg !50
  store i8 -128, ptr %4, align 8, !dbg !51, !tbaa !49
  %5 = load i64, ptr %3, align 8, !dbg !52, !tbaa !49
  %6 = icmp eq i64 %5, 128, !dbg !53
  br i1 %6, label %7, label %8, !dbg !54

7:                                                ; preds = %1
  br label %10, !dbg !55

8:                                                ; preds = %1
  %9 = call i32 @assert_fail(ptr noundef @.str, i32 noundef 22), !dbg !55
  br label %10, !dbg !55

10:                                               ; preds = %8, %7
  %11 = phi i32 [ 1, %7 ], [ %9, %8 ], !dbg !55
  %12 = load i32, ptr %2, align 4, !dbg !56, !tbaa !44
  %13 = and i32 %12, %11, !dbg !57
  store i32 %13, ptr %2, align 4, !dbg !58, !tbaa !44
  store i64 0, ptr %3, align 8, !dbg !59, !tbaa !49
  %14 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 0, i64 7, !dbg !60
  store i8 -128, ptr %14, align 1, !dbg !61, !tbaa !49
  %15 = load i64, ptr %3, align 8, !dbg !62, !tbaa !49
  %16 = icmp slt i64 %15, 0, !dbg !63
  br i1 %16, label %17, label %18, !dbg !64

17:                                               ; preds = %10
  br label %20, !dbg !65

18:                                               ; preds = %10
  %19 = call i32 @assert_fail(ptr noundef @.str.1, i32 noundef 24), !dbg !65
  br label %20, !dbg !65

20:                                               ; preds = %18, %17
  %21 = phi i32 [ 1, %17 ], [ %19, %18 ], !dbg !65
  %22 = load i32, ptr %2, align 4, !dbg !66, !tbaa !44
  %23 = and i32 %22, %21, !dbg !67
  store i32 %23, ptr %2, align 4, !dbg !68, !tbaa !44
  %24 = load i32, ptr %2, align 4, !dbg !69, !tbaa !44
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !70
  ret i32 %24, !dbg !71
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @assert_fail(ptr noundef %0, i32 noundef %1) #0 !dbg !72 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !81
    #dbg_declare(ptr %3, !79, !DIExpression(), !84)
  store i32 %1, ptr %4, align 4, !tbaa !44
    #dbg_declare(ptr %4, !80, !DIExpression(), !85)
  %5 = load ptr, ptr @stderr, align 8, !dbg !86, !tbaa !87
  %6 = load i32, ptr %4, align 4, !dbg !89, !tbaa !44
  %7 = load ptr, ptr %3, align 8, !dbg !90, !tbaa !81
  %8 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %5, ptr noundef @.str.2, i32 noundef %6, ptr noundef %7) #3, !dbg !91
  ret i32 0, !dbg !92
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !93 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @test(i32 noundef 1), !dbg !96
  %3 = icmp ne i32 %2, 1, !dbg !97
  %4 = zext i1 %3 to i32, !dbg !98
  ret i32 %4, !dbg !99
}

; Function Attrs: nounwind
declare !dbg !100 i32 @fprintf(ptr noundef, ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/PR491.c", directory: ".", checksumkind: CSK_MD5, checksum: "f4ec53bff0b2913d6b8e5095fddd5b87")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 8)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 280, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 35)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 10, type: !31, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!33, !33}
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !{!35, !36, !43}
!35 = !DILocalVariable(name: "r", arg: 1, scope: !30, file: !2, line: 10, type: !33)
!36 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !30, file: !2, line: 20, size: 64, elements: !37)
!37 = !{!38, !40}
!38 = !DIDerivedType(tag: DW_TAG_member, name: "l", scope: !36, file: !2, line: 20, baseType: !39, size: 64)
!39 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !36, file: !2, line: 20, baseType: !41, size: 64)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !42, size: 64, elements: !10)
!42 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!43 = !DILocalVariable(name: "u", scope: !30, file: !2, line: 20, type: !36)
!44 = !{!27, !27, i64 0}
!45 = !DILocation(line: 10, column: 14, scope: !30)
!46 = !DILocation(line: 20, column: 5, scope: !30)
!47 = !DILocation(line: 20, column: 54, scope: !30)
!48 = !DILocation(line: 21, column: 9, scope: !30, atomGroup: 1, atomRank: 1)
!49 = !{!28, !28, i64 0}
!50 = !DILocation(line: 21, column: 14, scope: !30)
!51 = !DILocation(line: 21, column: 21, scope: !30, atomGroup: 2, atomRank: 1)
!52 = !DILocation(line: 22, column: 19, scope: !30)
!53 = !DILocation(line: 22, column: 21, scope: !30, atomGroup: 4, atomRank: 2)
!54 = !DILocation(line: 22, column: 10, scope: !30, atomGroup: 4, atomRank: 1)
!55 = !DILocation(line: 22, column: 10, scope: !30)
!56 = !DILocation(line: 22, column: 7, scope: !30)
!57 = !DILocation(line: 22, column: 7, scope: !30, atomGroup: 3, atomRank: 2)
!58 = !DILocation(line: 22, column: 7, scope: !30, atomGroup: 3, atomRank: 1)
!59 = !DILocation(line: 23, column: 9, scope: !30, atomGroup: 5, atomRank: 1)
!60 = !DILocation(line: 23, column: 14, scope: !30)
!61 = !DILocation(line: 23, column: 34, scope: !30, atomGroup: 6, atomRank: 1)
!62 = !DILocation(line: 24, column: 19, scope: !30)
!63 = !DILocation(line: 24, column: 21, scope: !30, atomGroup: 8, atomRank: 2)
!64 = !DILocation(line: 24, column: 10, scope: !30, atomGroup: 8, atomRank: 1)
!65 = !DILocation(line: 24, column: 10, scope: !30)
!66 = !DILocation(line: 24, column: 7, scope: !30)
!67 = !DILocation(line: 24, column: 7, scope: !30, atomGroup: 7, atomRank: 2)
!68 = !DILocation(line: 24, column: 7, scope: !30, atomGroup: 7, atomRank: 1)
!69 = !DILocation(line: 25, column: 12, scope: !30, atomGroup: 10, atomRank: 2)
!70 = !DILocation(line: 26, column: 1, scope: !30)
!71 = !DILocation(line: 25, column: 5, scope: !30, atomGroup: 10, atomRank: 1)
!72 = distinct !DISubprogram(name: "assert_fail", scope: !2, file: !2, line: 3, type: !73, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !78, keyInstructions: true)
!73 = !DISubroutineType(types: !74)
!74 = !{!33, !75, !77}
!75 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !76, size: 64)
!76 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!77 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!78 = !{!79, !80}
!79 = !DILocalVariable(name: "s", arg: 1, scope: !72, file: !2, line: 3, type: !75)
!80 = !DILocalVariable(name: "l", arg: 2, scope: !72, file: !2, line: 3, type: !77)
!81 = !{!82, !82, i64 0}
!82 = !{!"p1 omnipotent char", !83, i64 0}
!83 = !{!"any pointer", !28, i64 0}
!84 = !DILocation(line: 3, column: 36, scope: !72)
!85 = !DILocation(line: 3, column: 48, scope: !72)
!86 = !DILocation(line: 5, column: 13, scope: !72)
!87 = !{!88, !88, i64 0}
!88 = !{!"p1 _ZTS8_IO_FILE", !83, i64 0}
!89 = !DILocation(line: 5, column: 60, scope: !72)
!90 = !DILocation(line: 5, column: 63, scope: !72)
!91 = !DILocation(line: 5, column: 5, scope: !72)
!92 = !DILocation(line: 6, column: 5, scope: !72, atomGroup: 1, atomRank: 1)
!93 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 28, type: !94, scopeLine: 28, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, keyInstructions: true)
!94 = !DISubroutineType(types: !95)
!95 = !{!33}
!96 = !DILocation(line: 29, column: 12, scope: !93)
!97 = !DILocation(line: 29, column: 20, scope: !93, atomGroup: 1, atomRank: 3)
!98 = !DILocation(line: 29, column: 20, scope: !93, atomGroup: 1, atomRank: 2)
!99 = !DILocation(line: 29, column: 5, scope: !93, atomGroup: 1, atomRank: 1)
!100 = !DISubprogram(name: "fprintf", scope: !101, file: !101, line: 364, type: !102, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!101 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!102 = !DISubroutineType(types: !103)
!103 = !{!33, !104, !165, null}
!104 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !105)
!105 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !106, size: 64)
!106 = !DIDerivedType(tag: DW_TAG_typedef, name: "FILE", file: !107, line: 7, baseType: !108)
!107 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/FILE.h", directory: "", checksumkind: CSK_MD5, checksum: "571f9fb6223c42439075fdde11a0de5d")
!108 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_FILE", file: !109, line: 51, size: 1728, elements: !110)
!109 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types/struct_FILE.h", directory: "", checksumkind: CSK_MD5, checksum: "fb9728f37a625f64c00e558d69e0dbad")
!110 = !{!111, !112, !114, !115, !116, !117, !118, !119, !120, !121, !122, !123, !124, !127, !129, !130, !131, !135, !138, !140, !142, !143, !146, !148, !151, !154, !155, !157, !159, !160, !161, !164}
!111 = !DIDerivedType(tag: DW_TAG_member, name: "_flags", scope: !108, file: !109, line: 53, baseType: !33, size: 32)
!112 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_ptr", scope: !108, file: !109, line: 56, baseType: !113, size: 64, offset: 64)
!113 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!114 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_end", scope: !108, file: !109, line: 57, baseType: !113, size: 64, offset: 128)
!115 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_read_base", scope: !108, file: !109, line: 58, baseType: !113, size: 64, offset: 192)
!116 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_base", scope: !108, file: !109, line: 59, baseType: !113, size: 64, offset: 256)
!117 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_ptr", scope: !108, file: !109, line: 60, baseType: !113, size: 64, offset: 320)
!118 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_write_end", scope: !108, file: !109, line: 61, baseType: !113, size: 64, offset: 384)
!119 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_buf_base", scope: !108, file: !109, line: 62, baseType: !113, size: 64, offset: 448)
!120 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_buf_end", scope: !108, file: !109, line: 63, baseType: !113, size: 64, offset: 512)
!121 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_save_base", scope: !108, file: !109, line: 66, baseType: !113, size: 64, offset: 576)
!122 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_backup_base", scope: !108, file: !109, line: 67, baseType: !113, size: 64, offset: 640)
!123 = !DIDerivedType(tag: DW_TAG_member, name: "_IO_save_end", scope: !108, file: !109, line: 68, baseType: !113, size: 64, offset: 704)
!124 = !DIDerivedType(tag: DW_TAG_member, name: "_markers", scope: !108, file: !109, line: 70, baseType: !125, size: 64, offset: 768)
!125 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !126, size: 64)
!126 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_marker", file: !109, line: 38, flags: DIFlagFwdDecl)
!127 = !DIDerivedType(tag: DW_TAG_member, name: "_chain", scope: !108, file: !109, line: 72, baseType: !128, size: 64, offset: 832)
!128 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !108, size: 64)
!129 = !DIDerivedType(tag: DW_TAG_member, name: "_fileno", scope: !108, file: !109, line: 74, baseType: !33, size: 32, offset: 896)
!130 = !DIDerivedType(tag: DW_TAG_member, name: "_flags2", scope: !108, file: !109, line: 75, baseType: !33, size: 24, offset: 928, flags: DIFlagBitField, extraData: i64 928)
!131 = !DIDerivedType(tag: DW_TAG_member, name: "_short_backupbuf", scope: !108, file: !109, line: 77, baseType: !132, size: 8, offset: 952)
!132 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 8, elements: !133)
!133 = !{!134}
!134 = !DISubrange(count: 1)
!135 = !DIDerivedType(tag: DW_TAG_member, name: "_old_offset", scope: !108, file: !109, line: 78, baseType: !136, size: 64, offset: 960)
!136 = !DIDerivedType(tag: DW_TAG_typedef, name: "__off_t", file: !137, line: 152, baseType: !39)
!137 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!138 = !DIDerivedType(tag: DW_TAG_member, name: "_cur_column", scope: !108, file: !109, line: 81, baseType: !139, size: 16, offset: 1024)
!139 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!140 = !DIDerivedType(tag: DW_TAG_member, name: "_vtable_offset", scope: !108, file: !109, line: 82, baseType: !141, size: 8, offset: 1040)
!141 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!142 = !DIDerivedType(tag: DW_TAG_member, name: "_shortbuf", scope: !108, file: !109, line: 83, baseType: !132, size: 8, offset: 1048)
!143 = !DIDerivedType(tag: DW_TAG_member, name: "_lock", scope: !108, file: !109, line: 85, baseType: !144, size: 64, offset: 1088)
!144 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !145, size: 64)
!145 = !DIDerivedType(tag: DW_TAG_typedef, name: "_IO_lock_t", file: !109, line: 45, baseType: null)
!146 = !DIDerivedType(tag: DW_TAG_member, name: "_offset", scope: !108, file: !109, line: 93, baseType: !147, size: 64, offset: 1152)
!147 = !DIDerivedType(tag: DW_TAG_typedef, name: "__off64_t", file: !137, line: 153, baseType: !39)
!148 = !DIDerivedType(tag: DW_TAG_member, name: "_codecvt", scope: !108, file: !109, line: 95, baseType: !149, size: 64, offset: 1216)
!149 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !150, size: 64)
!150 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_codecvt", file: !109, line: 39, flags: DIFlagFwdDecl)
!151 = !DIDerivedType(tag: DW_TAG_member, name: "_wide_data", scope: !108, file: !109, line: 96, baseType: !152, size: 64, offset: 1280)
!152 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !153, size: 64)
!153 = !DICompositeType(tag: DW_TAG_structure_type, name: "_IO_wide_data", file: !109, line: 40, flags: DIFlagFwdDecl)
!154 = !DIDerivedType(tag: DW_TAG_member, name: "_freeres_list", scope: !108, file: !109, line: 97, baseType: !128, size: 64, offset: 1344)
!155 = !DIDerivedType(tag: DW_TAG_member, name: "_freeres_buf", scope: !108, file: !109, line: 98, baseType: !156, size: 64, offset: 1408)
!156 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!157 = !DIDerivedType(tag: DW_TAG_member, name: "_prevchain", scope: !108, file: !109, line: 99, baseType: !158, size: 64, offset: 1472)
!158 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !128, size: 64)
!159 = !DIDerivedType(tag: DW_TAG_member, name: "_mode", scope: !108, file: !109, line: 100, baseType: !33, size: 32, offset: 1536)
!160 = !DIDerivedType(tag: DW_TAG_member, name: "_unused3", scope: !108, file: !109, line: 102, baseType: !33, size: 32, offset: 1568)
!161 = !DIDerivedType(tag: DW_TAG_member, name: "_total_written", scope: !108, file: !109, line: 104, baseType: !162, size: 64, offset: 1600)
!162 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !137, line: 45, baseType: !163)
!163 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!164 = !DIDerivedType(tag: DW_TAG_member, name: "_unused2", scope: !108, file: !109, line: 109, baseType: !9, size: 64, offset: 1664)
!165 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !75)
