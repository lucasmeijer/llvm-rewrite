; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [11 x i8] c"string %s\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [2 x i8] c"s\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"abc\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local void @testVaCopyArg(ptr noundef %0, ...) #0 !dbg !30 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  %5 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !53
    #dbg_declare(ptr %2, !35, !DIExpression(), !56)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !57
    #dbg_declare(ptr %3, !36, !DIExpression(), !58)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !57
    #dbg_declare(ptr %4, !51, !DIExpression(), !59)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !60
    #dbg_declare(ptr %5, !52, !DIExpression(), !61)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !62
  call void @llvm.va_start.p0(ptr %6), !dbg !62
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !63
  %8 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !63
  call void @llvm.va_copy.p0(ptr %7, ptr %8), !dbg !63
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !64
  %10 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 0, !dbg !64
  %11 = load i32, ptr %10, align 16, !dbg !64
  %12 = icmp ule i32 %11, 40, !dbg !64
  br i1 %12, label %13, label %18, !dbg !64

13:                                               ; preds = %1
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 3, !dbg !64
  %15 = load ptr, ptr %14, align 16, !dbg !64
  %16 = getelementptr i8, ptr %15, i32 %11, !dbg !64
  %17 = add i32 %11, 8, !dbg !64
  store i32 %17, ptr %10, align 16, !dbg !64
  br label %22, !dbg !64

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 2, !dbg !64
  %20 = load ptr, ptr %19, align 8, !dbg !64
  %21 = getelementptr i8, ptr %20, i32 8, !dbg !64
  store ptr %21, ptr %19, align 8, !dbg !64
  br label %22, !dbg !64

22:                                               ; preds = %18, %13
  %23 = phi ptr [ %16, %13 ], [ %20, %18 ], !dbg !64
  %24 = load ptr, ptr %23, align 8, !dbg !65, !tbaa !53
  store ptr %24, ptr %5, align 8, !dbg !66, !tbaa !53
  %25 = load ptr, ptr %5, align 8, !dbg !67, !tbaa !53
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %25), !dbg !68
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !69
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !69
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !69
  ret void, !dbg !70
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #2

declare !dbg !71 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !79 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.1, ptr noundef @.str.2), !dbg !82
  ret i32 0, !dbg !83
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-03-02-VaCopy.c", directory: ".", checksumkind: CSK_MD5, checksum: "6166d70c7b1d97d7253845dd7cbbd9d4")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 15, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 2)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 15, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 4)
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
!30 = distinct !DISubprogram(name: "testVaCopyArg", scope: !2, file: !2, line: 4, type: !31, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{null, !33, null}
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!34 = !{!35, !36, !51, !52}
!35 = !DILocalVariable(name: "fmt", arg: 1, scope: !30, file: !2, line: 4, type: !33)
!36 = !DILocalVariable(name: "ap", scope: !30, file: !2, line: 5, type: !37)
!37 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !38, line: 12, baseType: !39)
!38 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!39 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !40)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !41, size: 192, elements: !49)
!41 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !42)
!42 = !{!43, !45, !46, !48}
!43 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !41, file: !2, line: 5, baseType: !44, size: 32)
!44 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !41, file: !2, line: 5, baseType: !44, size: 32, offset: 32)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !41, file: !2, line: 5, baseType: !47, size: 64, offset: 64)
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !41, file: !2, line: 5, baseType: !47, size: 64, offset: 128)
!49 = !{!50}
!50 = !DISubrange(count: 1)
!51 = !DILocalVariable(name: "aq", scope: !30, file: !2, line: 5, type: !37)
!52 = !DILocalVariable(name: "s", scope: !30, file: !2, line: 6, type: !33)
!53 = !{!54, !54, i64 0}
!54 = !{!"p1 omnipotent char", !55, i64 0}
!55 = !{!"any pointer", !28, i64 0}
!56 = !DILocation(line: 4, column: 26, scope: !30)
!57 = !DILocation(line: 5, column: 3, scope: !30)
!58 = !DILocation(line: 5, column: 11, scope: !30)
!59 = !DILocation(line: 5, column: 15, scope: !30)
!60 = !DILocation(line: 6, column: 3, scope: !30)
!61 = !DILocation(line: 6, column: 9, scope: !30)
!62 = !DILocation(line: 7, column: 3, scope: !30)
!63 = !DILocation(line: 8, column: 3, scope: !30)
!64 = !DILocation(line: 10, column: 7, scope: !30)
!65 = !DILocation(line: 10, column: 7, scope: !30, atomGroup: 1, atomRank: 2)
!66 = !DILocation(line: 10, column: 5, scope: !30, atomGroup: 1, atomRank: 1)
!67 = !DILocation(line: 11, column: 25, scope: !30)
!68 = !DILocation(line: 11, column: 3, scope: !30)
!69 = !DILocation(line: 12, column: 1, scope: !30)
!70 = !DILocation(line: 12, column: 1, scope: !30, atomGroup: 2, atomRank: 1)
!71 = !DISubprogram(name: "printf", scope: !72, file: !72, line: 370, type: !73, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!72 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!73 = !DISubroutineType(types: !74)
!74 = !{!75, !76, null}
!75 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!76 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !77)
!77 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !78, size: 64)
!78 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!79 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 14, type: !80, scopeLine: 14, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, keyInstructions: true)
!80 = !DISubroutineType(types: !81)
!81 = !{!75}
!82 = !DILocation(line: 15, column: 3, scope: !79)
!83 = !DILocation(line: 16, column: 3, scope: !79, atomGroup: 1, atomRank: 1)
