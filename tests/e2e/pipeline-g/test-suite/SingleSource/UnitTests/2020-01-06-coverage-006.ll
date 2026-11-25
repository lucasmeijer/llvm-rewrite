; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.s = type { [9 x i8] }

@b = dso_local global %struct.s zeroinitializer, align 1, !dbg !0
@c = dso_local global i32 0, align 4, !dbg !18
@x = dso_local global i32 0, align 4, !dbg !26
@.str = private unnamed_addr constant [10 x i8] c"b.a = %u\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [8 x i8] c"c = %i\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !16

; Function Attrs: nounwind uwtable
define dso_local void @d() #0 !dbg !43 {
  %1 = load i72, ptr @b, align 1, !dbg !46
  %2 = lshr i72 %1, 45, !dbg !46
  %3 = and i72 %2, 33554431, !dbg !46
  %4 = trunc i72 %3 to i32, !dbg !46
  %5 = icmp slt i32 8, %4, !dbg !48
  br i1 %5, label %6, label %8, !dbg !49

6:                                                ; preds = %0
  %7 = load volatile i32, ptr @c, align 4, !dbg !50, !tbaa !51
  store i32 %7, ptr @x, align 4, !dbg !52, !tbaa !51
  br label %8, !dbg !53

8:                                                ; preds = %6, %0
  ret void, !dbg !54
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !55 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !65
    #dbg_declare(ptr %2, !59, !DIExpression(), !66)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !67
    #dbg_declare(ptr %3, !60, !DIExpression(), !68)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !69
    #dbg_declare(ptr %4, !61, !DIExpression(), !70)
  store i32 2097152, ptr %4, align 4, !dbg !71, !tbaa !51
  store i32 0, ptr %3, align 4, !dbg !72, !tbaa !51
  store i32 0, ptr %2, align 4, !dbg !73, !tbaa !51
  %5 = load i32, ptr %2, align 4, !dbg !74, !tbaa !51
  store i32 %5, ptr @x, align 4, !dbg !75, !tbaa !51
  %6 = load i32, ptr %3, align 4, !dbg !76, !tbaa !51
  store volatile i32 %6, ptr @c, align 4, !dbg !77, !tbaa !51
  %7 = load i32, ptr %4, align 4, !dbg !78, !tbaa !51
  %8 = zext i32 %7 to i72, !dbg !79
  %9 = load i72, ptr @b, align 1, !dbg !79
  %10 = and i72 %8, 33554431, !dbg !79
  %11 = shl i72 %10, 45, !dbg !79
  %12 = and i72 %9, -1180591585533039214593, !dbg !79
  %13 = or i72 %12, %11, !dbg !80
  store i72 %13, ptr @b, align 1, !dbg !81
  %14 = trunc i72 %10 to i32, !dbg !79
  call void @d(), !dbg !82
  %15 = load i72, ptr @b, align 1, !dbg !83
  %16 = lshr i72 %15, 45, !dbg !83
  %17 = and i72 %16, 33554431, !dbg !83
  %18 = trunc i72 %17 to i32, !dbg !83
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18), !dbg !84
  %20 = load volatile i32, ptr @c, align 4, !dbg !85, !tbaa !51
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %20), !dbg !86
  %22 = load i32, ptr @x, align 4, !dbg !87, !tbaa !51
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %22), !dbg !88
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !89
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !89
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !89
  ret i32 0, !dbg !90
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !91 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!32, !33, !34, !35, !36}
!llvm.ident = !{!37}
!llvm.errno.tbaa = !{!38}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 11, type: !28, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-006.c", directory: ".", checksumkind: CSK_MD5, checksum: "5375ccb464f18a9b73bac4b01d7c61ac")
!4 = !{!5, !11, !16, !0, !18, !26}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 35, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 10)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 8)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 37, type: !13, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 13, type: !20, isLocal: false, isDefinition: true)
!20 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !21)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !22, line: 26, baseType: !23)
!22 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!23 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !24, line: 41, baseType: !25)
!24 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 14, type: !21, isLocal: false, isDefinition: true)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s", file: !3, line: 7, size: 72, align: 8, elements: !29)
!29 = !{!30}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !28, file: !3, line: 10, baseType: !31, size: 25, offset: 45, flags: DIFlagBitField, extraData: i64 0)
!31 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!32 = !{i32 7, !"Dwarf Version", i32 5}
!33 = !{i32 2, !"Debug Info Version", i32 3}
!34 = !{i32 8, !"PIC Level", i32 2}
!35 = !{i32 7, !"PIE Level", i32 2}
!36 = !{i32 7, !"uwtable", i32 2}
!37 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!38 = !{!39, !40, i64 0}
!39 = !{!"__libc_errno", !40, i64 0}
!40 = !{!"int", !41, i64 0}
!41 = !{!"omnipotent char", !42, i64 0}
!42 = !{!"Simple C/C++ TBAA"}
!43 = distinct !DISubprogram(name: "d", scope: !3, file: !3, line: 16, type: !44, scopeLine: 16, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!44 = !DISubroutineType(types: !45)
!45 = !{null}
!46 = !DILocation(line: 17, column: 13, scope: !47)
!47 = distinct !DILexicalBlock(scope: !43, file: !3, line: 17, column: 7)
!48 = !DILocation(line: 17, column: 9, scope: !47, atomGroup: 1, atomRank: 2)
!49 = !DILocation(line: 17, column: 9, scope: !47, atomGroup: 1, atomRank: 1)
!50 = !DILocation(line: 18, column: 9, scope: !47, atomGroup: 2, atomRank: 2)
!51 = !{!40, !40, i64 0}
!52 = !DILocation(line: 18, column: 7, scope: !47, atomGroup: 2, atomRank: 1)
!53 = !DILocation(line: 18, column: 5, scope: !47)
!54 = !DILocation(line: 19, column: 1, scope: !43, atomGroup: 3, atomRank: 1)
!55 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 21, type: !56, scopeLine: 21, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !58, keyInstructions: true)
!56 = !DISubroutineType(types: !57)
!57 = !{!25}
!58 = !{!59, !60, !61}
!59 = !DILocalVariable(name: "val_3", scope: !55, file: !3, line: 22, type: !21)
!60 = !DILocalVariable(name: "val_2", scope: !55, file: !3, line: 23, type: !21)
!61 = !DILocalVariable(name: "val_1", scope: !55, file: !3, line: 24, type: !62)
!62 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !63, line: 26, baseType: !64)
!63 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!64 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !24, line: 42, baseType: !31)
!65 = !DILocation(line: 22, column: 3, scope: !55)
!66 = !DILocation(line: 22, column: 11, scope: !55)
!67 = !DILocation(line: 23, column: 3, scope: !55)
!68 = !DILocation(line: 23, column: 11, scope: !55)
!69 = !DILocation(line: 24, column: 3, scope: !55)
!70 = !DILocation(line: 24, column: 12, scope: !55)
!71 = !DILocation(line: 26, column: 9, scope: !55, atomGroup: 1, atomRank: 1)
!72 = !DILocation(line: 27, column: 9, scope: !55, atomGroup: 2, atomRank: 1)
!73 = !DILocation(line: 28, column: 9, scope: !55, atomGroup: 3, atomRank: 1)
!74 = !DILocation(line: 30, column: 7, scope: !55, atomGroup: 4, atomRank: 2)
!75 = !DILocation(line: 30, column: 5, scope: !55, atomGroup: 4, atomRank: 1)
!76 = !DILocation(line: 31, column: 7, scope: !55, atomGroup: 5, atomRank: 2)
!77 = !DILocation(line: 31, column: 5, scope: !55, atomGroup: 5, atomRank: 1)
!78 = !DILocation(line: 32, column: 9, scope: !55)
!79 = !DILocation(line: 32, column: 7, scope: !55)
!80 = !DILocation(line: 32, column: 7, scope: !55, atomGroup: 6, atomRank: 2)
!81 = !DILocation(line: 32, column: 7, scope: !55, atomGroup: 6, atomRank: 1)
!82 = !DILocation(line: 33, column: 3, scope: !55)
!83 = !DILocation(line: 35, column: 26, scope: !55)
!84 = !DILocation(line: 35, column: 3, scope: !55)
!85 = !DILocation(line: 36, column: 31, scope: !55)
!86 = !DILocation(line: 36, column: 3, scope: !55)
!87 = !DILocation(line: 37, column: 31, scope: !55)
!88 = !DILocation(line: 37, column: 3, scope: !55)
!89 = !DILocation(line: 40, column: 1, scope: !55)
!90 = !DILocation(line: 39, column: 3, scope: !55, atomGroup: 8, atomRank: 1)
!91 = !DISubprogram(name: "printf", scope: !92, file: !92, line: 370, type: !93, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!92 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!93 = !DISubroutineType(types: !94)
!94 = !{!25, !95, null}
!95 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !96)
!96 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !97, size: 64)
!97 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
