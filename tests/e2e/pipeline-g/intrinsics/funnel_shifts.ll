; @source: tests/e2e/src/intrinsics/funnel_shifts.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/funnel_shifts.c'
source_filename = "tests/e2e/src/intrinsics/funnel_shifts.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [44 x i8] c"%02x %02x %04x %04x %08x %016llx %02x %04x\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !27
    #dbg_declare(ptr %2, !25, !DIExpression(), !28)
  store i32 0, ptr %2, align 4, !dbg !29, !tbaa !30
  br label %3, !dbg !27

3:                                                ; preds = %34, %0
  %4 = load i32, ptr %2, align 4, !dbg !31, !tbaa !30
  %5 = icmp slt i32 %4, 70, !dbg !33
  br i1 %5, label %7, label %6, !dbg !34

6:                                                ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !35
  br label %37

7:                                                ; preds = %3
  %8 = load i32, ptr %2, align 4, !dbg !36, !tbaa !30
  %9 = trunc i32 %8 to i8, !dbg !36
  %10 = call zeroext i8 @f8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %9), !dbg !37
  %11 = zext i8 %10 to i32, !dbg !37
  %12 = load i32, ptr %2, align 4, !dbg !38, !tbaa !30
  %13 = trunc i32 %12 to i8, !dbg !38
  %14 = call zeroext i8 @r8(i8 noundef zeroext -91, i8 noundef zeroext 60, i8 noundef zeroext %13), !dbg !39
  %15 = zext i8 %14 to i32, !dbg !39
  %16 = load i32, ptr %2, align 4, !dbg !40, !tbaa !30
  %17 = trunc i32 %16 to i16, !dbg !40
  %18 = call zeroext i16 @f16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %17), !dbg !41
  %19 = zext i16 %18 to i32, !dbg !41
  %20 = load i32, ptr %2, align 4, !dbg !42, !tbaa !30
  %21 = trunc i32 %20 to i16, !dbg !42
  %22 = call zeroext i16 @r16(i16 noundef zeroext 4660, i16 noundef zeroext -292, i16 noundef zeroext %21), !dbg !43
  %23 = zext i16 %22 to i32, !dbg !43
  %24 = load i32, ptr %2, align 4, !dbg !44, !tbaa !30
  %25 = call i32 @f32(i32 noundef 305419896, i32 noundef -1698898192, i32 noundef %24), !dbg !45
  %26 = load i32, ptr %2, align 4, !dbg !46, !tbaa !30
  %27 = sext i32 %26 to i64, !dbg !46
  %28 = call i64 @r64(i64 noundef 81985529216486895, i64 noundef -81985529216486896, i64 noundef %27), !dbg !47
  %29 = call zeroext i8 @f8(i8 noundef zeroext -127, i8 noundef zeroext 126, i8 noundef zeroext 3), !dbg !48
  %30 = zext i8 %29 to i32, !dbg !48
  %31 = call zeroext i16 @r16(i16 noundef zeroext -32767, i16 noundef zeroext 32766, i16 noundef zeroext 5), !dbg !49
  %32 = zext i16 %31 to i32, !dbg !49
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %11, i32 noundef %15, i32 noundef %19, i32 noundef %23, i32 noundef %25, i64 noundef %28, i32 noundef %30, i32 noundef %32), !dbg !50
  br label %34, !dbg !51

34:                                               ; preds = %7
  %35 = load i32, ptr %2, align 4, !dbg !52, !tbaa !30
  %36 = add nsw i32 %35, 3, !dbg !53
  store i32 %36, ptr %2, align 4, !dbg !54, !tbaa !30
  br label %3, !dbg !35, !llvm.loop !55

37:                                               ; preds = %6
  ret i32 0, !dbg !59
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !60 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal zeroext i8 @f8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 !dbg !67 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1, !tbaa !75
    #dbg_declare(ptr %4, !72, !DIExpression(), !76)
  store i8 %1, ptr %5, align 1, !tbaa !75
    #dbg_declare(ptr %5, !73, !DIExpression(), !77)
  store i8 %2, ptr %6, align 1, !tbaa !75
    #dbg_declare(ptr %6, !74, !DIExpression(), !78)
  %7 = load i8, ptr %4, align 1, !dbg !79, !tbaa !75
  %8 = load i8, ptr %5, align 1, !dbg !80, !tbaa !75
  %9 = load i8, ptr %6, align 1, !dbg !81, !tbaa !75
  %10 = call i8 @llvm.fshl.i8(i8 %7, i8 %8, i8 %9), !dbg !82
  ret i8 %10, !dbg !83
}

; Function Attrs: nounwind uwtable
define internal zeroext i8 @r8(i8 noundef zeroext %0, i8 noundef zeroext %1, i8 noundef zeroext %2) #0 !dbg !84 {
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i8, align 1
  store i8 %0, ptr %4, align 1, !tbaa !75
    #dbg_declare(ptr %4, !86, !DIExpression(), !89)
  store i8 %1, ptr %5, align 1, !tbaa !75
    #dbg_declare(ptr %5, !87, !DIExpression(), !90)
  store i8 %2, ptr %6, align 1, !tbaa !75
    #dbg_declare(ptr %6, !88, !DIExpression(), !91)
  %7 = load i8, ptr %4, align 1, !dbg !92, !tbaa !75
  %8 = load i8, ptr %5, align 1, !dbg !93, !tbaa !75
  %9 = load i8, ptr %6, align 1, !dbg !94, !tbaa !75
  %10 = call i8 @llvm.fshr.i8(i8 %7, i8 %8, i8 %9), !dbg !95
  ret i8 %10, !dbg !96
}

; Function Attrs: nounwind uwtable
define internal zeroext i16 @f16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 !dbg !97 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2, !tbaa !105
    #dbg_declare(ptr %4, !102, !DIExpression(), !107)
  store i16 %1, ptr %5, align 2, !tbaa !105
    #dbg_declare(ptr %5, !103, !DIExpression(), !108)
  store i16 %2, ptr %6, align 2, !tbaa !105
    #dbg_declare(ptr %6, !104, !DIExpression(), !109)
  %7 = load i16, ptr %4, align 2, !dbg !110, !tbaa !105
  %8 = load i16, ptr %5, align 2, !dbg !111, !tbaa !105
  %9 = load i16, ptr %6, align 2, !dbg !112, !tbaa !105
  %10 = call i16 @llvm.fshl.i16(i16 %7, i16 %8, i16 %9), !dbg !113
  ret i16 %10, !dbg !114
}

; Function Attrs: nounwind uwtable
define internal zeroext i16 @r16(i16 noundef zeroext %0, i16 noundef zeroext %1, i16 noundef zeroext %2) #0 !dbg !115 {
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  store i16 %0, ptr %4, align 2, !tbaa !105
    #dbg_declare(ptr %4, !117, !DIExpression(), !120)
  store i16 %1, ptr %5, align 2, !tbaa !105
    #dbg_declare(ptr %5, !118, !DIExpression(), !121)
  store i16 %2, ptr %6, align 2, !tbaa !105
    #dbg_declare(ptr %6, !119, !DIExpression(), !122)
  %7 = load i16, ptr %4, align 2, !dbg !123, !tbaa !105
  %8 = load i16, ptr %5, align 2, !dbg !124, !tbaa !105
  %9 = load i16, ptr %6, align 2, !dbg !125, !tbaa !105
  %10 = call i16 @llvm.fshr.i16(i16 %7, i16 %8, i16 %9), !dbg !126
  ret i16 %10, !dbg !127
}

; Function Attrs: nounwind uwtable
define internal i32 @f32(i32 noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !128 {
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !30
    #dbg_declare(ptr %4, !133, !DIExpression(), !136)
  store i32 %1, ptr %5, align 4, !tbaa !30
    #dbg_declare(ptr %5, !134, !DIExpression(), !137)
  store i32 %2, ptr %6, align 4, !tbaa !30
    #dbg_declare(ptr %6, !135, !DIExpression(), !138)
  %7 = load i32, ptr %4, align 4, !dbg !139, !tbaa !30
  %8 = load i32, ptr %5, align 4, !dbg !140, !tbaa !30
  %9 = load i32, ptr %6, align 4, !dbg !141, !tbaa !30
  %10 = call i32 @llvm.fshl.i32(i32 %7, i32 %8, i32 %9), !dbg !142
  ret i32 %10, !dbg !143
}

; Function Attrs: nounwind uwtable
define internal i64 @r64(i64 noundef %0, i64 noundef %1, i64 noundef %2) #0 !dbg !144 {
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  store i64 %0, ptr %4, align 8, !tbaa !152
    #dbg_declare(ptr %4, !149, !DIExpression(), !154)
  store i64 %1, ptr %5, align 8, !tbaa !152
    #dbg_declare(ptr %5, !150, !DIExpression(), !155)
  store i64 %2, ptr %6, align 8, !tbaa !152
    #dbg_declare(ptr %6, !151, !DIExpression(), !156)
  %7 = load i64, ptr %4, align 8, !dbg !157, !tbaa !152
  %8 = load i64, ptr %5, align 8, !dbg !158, !tbaa !152
  %9 = load i64, ptr %6, align 8, !dbg !159, !tbaa !152
  %10 = call i64 @llvm.fshr.i64(i64 %7, i64 %8, i64 %9), !dbg !160
  ret i64 %10, !dbg !161
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshl.i8(i8, i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.fshr.i8(i8, i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshl.i16(i16, i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.fshr.i16(i16, i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshr.i64(i64, i64, i64) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/intrinsics/funnel_shifts.c", directory: ".", checksumkind: CSK_MD5, checksum: "a5336881f93645d813866da3942323ad")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 352, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 44)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !21, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25}
!25 = !DILocalVariable(name: "i", scope: !26, file: !2, line: 10, type: !23)
!26 = distinct !DILexicalBlock(scope: !20, file: !2, line: 10, column: 3)
!27 = !DILocation(line: 10, column: 8, scope: !26)
!28 = !DILocation(line: 10, column: 12, scope: !26)
!29 = !DILocation(line: 10, column: 12, scope: !26, atomGroup: 1, atomRank: 1)
!30 = !{!17, !17, i64 0}
!31 = !DILocation(line: 10, column: 19, scope: !32)
!32 = distinct !DILexicalBlock(scope: !26, file: !2, line: 10, column: 3)
!33 = !DILocation(line: 10, column: 21, scope: !32, atomGroup: 2, atomRank: 1)
!34 = !DILocation(line: 10, column: 3, scope: !26, atomGroup: 3, atomRank: 1)
!35 = !DILocation(line: 10, column: 3, scope: !32)
!36 = !DILocation(line: 11, column: 75, scope: !32)
!37 = !DILocation(line: 11, column: 60, scope: !32)
!38 = !DILocation(line: 11, column: 94, scope: !32)
!39 = !DILocation(line: 11, column: 79, scope: !32)
!40 = !DILocation(line: 11, column: 118, scope: !32)
!41 = !DILocation(line: 11, column: 98, scope: !32)
!42 = !DILocation(line: 11, column: 142, scope: !32)
!43 = !DILocation(line: 11, column: 122, scope: !32)
!44 = !DILocation(line: 12, column: 40, scope: !32)
!45 = !DILocation(line: 12, column: 12, scope: !32)
!46 = !DILocation(line: 12, column: 94, scope: !32)
!47 = !DILocation(line: 12, column: 44, scope: !32)
!48 = !DILocation(line: 12, column: 98, scope: !32)
!49 = !DILocation(line: 12, column: 117, scope: !32)
!50 = !DILocation(line: 11, column: 5, scope: !32)
!51 = !DILocation(line: 11, column: 5, scope: !32, atomGroup: 5, atomRank: 1)
!52 = !DILocation(line: 10, column: 29, scope: !32)
!53 = !DILocation(line: 10, column: 29, scope: !32, atomGroup: 4, atomRank: 2)
!54 = !DILocation(line: 10, column: 29, scope: !32, atomGroup: 4, atomRank: 1)
!55 = distinct !{!55, !56, !57, !58}
!56 = !DILocation(line: 10, column: 3, scope: !26)
!57 = !DILocation(line: 12, column: 139, scope: !26)
!58 = !{!"llvm.loop.mustprogress"}
!59 = !DILocation(line: 13, column: 3, scope: !20, atomGroup: 6, atomRank: 1)
!60 = !DISubprogram(name: "printf", scope: !61, file: !61, line: 370, type: !62, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!61 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!62 = !DISubroutineType(types: !63)
!63 = !{!23, !64, null}
!64 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !65)
!65 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !66, size: 64)
!66 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!67 = distinct !DISubprogram(name: "f8", scope: !2, file: !2, line: 3, type: !68, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !71, keyInstructions: true)
!68 = !DISubroutineType(types: !69)
!69 = !{!70, !70, !70, !70}
!70 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!71 = !{!72, !73, !74}
!72 = !DILocalVariable(name: "a", arg: 1, scope: !67, file: !2, line: 3, type: !70)
!73 = !DILocalVariable(name: "b", arg: 2, scope: !67, file: !2, line: 3, type: !70)
!74 = !DILocalVariable(name: "c", arg: 3, scope: !67, file: !2, line: 3, type: !70)
!75 = !{!18, !18, i64 0}
!76 = !DILocation(line: 3, column: 39, scope: !67)
!77 = !DILocation(line: 3, column: 56, scope: !67)
!78 = !DILocation(line: 3, column: 73, scope: !67)
!79 = !DILocation(line: 3, column: 112, scope: !67)
!80 = !DILocation(line: 3, column: 115, scope: !67)
!81 = !DILocation(line: 3, column: 118, scope: !67)
!82 = !DILocation(line: 3, column: 85, scope: !67, atomGroup: 1, atomRank: 2)
!83 = !DILocation(line: 3, column: 78, scope: !67, atomGroup: 1, atomRank: 1)
!84 = distinct !DISubprogram(name: "r8", scope: !2, file: !2, line: 4, type: !68, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !85, keyInstructions: true)
!85 = !{!86, !87, !88}
!86 = !DILocalVariable(name: "a", arg: 1, scope: !84, file: !2, line: 4, type: !70)
!87 = !DILocalVariable(name: "b", arg: 2, scope: !84, file: !2, line: 4, type: !70)
!88 = !DILocalVariable(name: "c", arg: 3, scope: !84, file: !2, line: 4, type: !70)
!89 = !DILocation(line: 4, column: 39, scope: !84)
!90 = !DILocation(line: 4, column: 56, scope: !84)
!91 = !DILocation(line: 4, column: 73, scope: !84)
!92 = !DILocation(line: 4, column: 112, scope: !84)
!93 = !DILocation(line: 4, column: 115, scope: !84)
!94 = !DILocation(line: 4, column: 118, scope: !84)
!95 = !DILocation(line: 4, column: 85, scope: !84, atomGroup: 1, atomRank: 2)
!96 = !DILocation(line: 4, column: 78, scope: !84, atomGroup: 1, atomRank: 1)
!97 = distinct !DISubprogram(name: "f16", scope: !2, file: !2, line: 5, type: !98, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !101, keyInstructions: true)
!98 = !DISubroutineType(types: !99)
!99 = !{!100, !100, !100, !100}
!100 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!101 = !{!102, !103, !104}
!102 = !DILocalVariable(name: "a", arg: 1, scope: !97, file: !2, line: 5, type: !100)
!103 = !DILocalVariable(name: "b", arg: 2, scope: !97, file: !2, line: 5, type: !100)
!104 = !DILocalVariable(name: "c", arg: 3, scope: !97, file: !2, line: 5, type: !100)
!105 = !{!106, !106, i64 0}
!106 = !{!"short", !18, i64 0}
!107 = !DILocation(line: 5, column: 42, scope: !97)
!108 = !DILocation(line: 5, column: 60, scope: !97)
!109 = !DILocation(line: 5, column: 78, scope: !97)
!110 = !DILocation(line: 5, column: 117, scope: !97)
!111 = !DILocation(line: 5, column: 120, scope: !97)
!112 = !DILocation(line: 5, column: 123, scope: !97)
!113 = !DILocation(line: 5, column: 90, scope: !97, atomGroup: 1, atomRank: 2)
!114 = !DILocation(line: 5, column: 83, scope: !97, atomGroup: 1, atomRank: 1)
!115 = distinct !DISubprogram(name: "r16", scope: !2, file: !2, line: 6, type: !98, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !116, keyInstructions: true)
!116 = !{!117, !118, !119}
!117 = !DILocalVariable(name: "a", arg: 1, scope: !115, file: !2, line: 6, type: !100)
!118 = !DILocalVariable(name: "b", arg: 2, scope: !115, file: !2, line: 6, type: !100)
!119 = !DILocalVariable(name: "c", arg: 3, scope: !115, file: !2, line: 6, type: !100)
!120 = !DILocation(line: 6, column: 42, scope: !115)
!121 = !DILocation(line: 6, column: 60, scope: !115)
!122 = !DILocation(line: 6, column: 78, scope: !115)
!123 = !DILocation(line: 6, column: 117, scope: !115)
!124 = !DILocation(line: 6, column: 120, scope: !115)
!125 = !DILocation(line: 6, column: 123, scope: !115)
!126 = !DILocation(line: 6, column: 90, scope: !115, atomGroup: 1, atomRank: 2)
!127 = !DILocation(line: 6, column: 83, scope: !115, atomGroup: 1, atomRank: 1)
!128 = distinct !DISubprogram(name: "f32", scope: !2, file: !2, line: 7, type: !129, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !132, keyInstructions: true)
!129 = !DISubroutineType(types: !130)
!130 = !{!131, !131, !131, !131}
!131 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!132 = !{!133, !134, !135}
!133 = !DILocalVariable(name: "a", arg: 1, scope: !128, file: !2, line: 7, type: !131)
!134 = !DILocalVariable(name: "b", arg: 2, scope: !128, file: !2, line: 7, type: !131)
!135 = !DILocalVariable(name: "c", arg: 3, scope: !128, file: !2, line: 7, type: !131)
!136 = !DILocation(line: 7, column: 30, scope: !128)
!137 = !DILocation(line: 7, column: 42, scope: !128)
!138 = !DILocation(line: 7, column: 54, scope: !128)
!139 = !DILocation(line: 7, column: 93, scope: !128)
!140 = !DILocation(line: 7, column: 96, scope: !128)
!141 = !DILocation(line: 7, column: 99, scope: !128)
!142 = !DILocation(line: 7, column: 66, scope: !128, atomGroup: 1, atomRank: 2)
!143 = !DILocation(line: 7, column: 59, scope: !128, atomGroup: 1, atomRank: 1)
!144 = distinct !DISubprogram(name: "r64", scope: !2, file: !2, line: 8, type: !145, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !148, keyInstructions: true)
!145 = !DISubroutineType(types: !146)
!146 = !{!147, !147, !147, !147}
!147 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!148 = !{!149, !150, !151}
!149 = !DILocalVariable(name: "a", arg: 1, scope: !144, file: !2, line: 8, type: !147)
!150 = !DILocalVariable(name: "b", arg: 2, scope: !144, file: !2, line: 8, type: !147)
!151 = !DILocalVariable(name: "c", arg: 3, scope: !144, file: !2, line: 8, type: !147)
!152 = !{!153, !153, i64 0}
!153 = !{!"long long", !18, i64 0}
!154 = !DILocation(line: 8, column: 50, scope: !144)
!155 = !DILocation(line: 8, column: 72, scope: !144)
!156 = !DILocation(line: 8, column: 94, scope: !144)
!157 = !DILocation(line: 8, column: 133, scope: !144)
!158 = !DILocation(line: 8, column: 136, scope: !144)
!159 = !DILocation(line: 8, column: 139, scope: !144)
!160 = !DILocation(line: 8, column: 106, scope: !144, atomGroup: 1, atomRank: 2)
!161 = !DILocation(line: 8, column: 99, scope: !144, atomGroup: 1, atomRank: 1)
