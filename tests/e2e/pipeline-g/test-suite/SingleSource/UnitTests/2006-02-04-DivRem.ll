; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%u %u %u %u\0A\00", align 1, !dbg !0
@i = dso_local global i32 0, align 4, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @test(i32 noundef %0, i32 noundef %1) #0 !dbg !23 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !30
    #dbg_declare(ptr %3, !28, !DIExpression(), !31)
  store i32 %1, ptr %4, align 4, !tbaa !30
    #dbg_declare(ptr %4, !29, !DIExpression(), !32)
  %5 = load i32, ptr %3, align 4, !dbg !33, !tbaa !30
  %6 = load i32, ptr %4, align 4, !dbg !34, !tbaa !30
  %7 = load i32, ptr %3, align 4, !dbg !35, !tbaa !30
  %8 = load i32, ptr %4, align 4, !dbg !36, !tbaa !30
  %9 = and i32 %8, 15, !dbg !37
  %10 = shl i32 8, %9, !dbg !38
  %11 = udiv i32 %7, %10, !dbg !39
  %12 = load i32, ptr %3, align 4, !dbg !40, !tbaa !30
  %13 = load i32, ptr %4, align 4, !dbg !41, !tbaa !30
  %14 = and i32 %13, 15, !dbg !42
  %15 = shl i32 8, %14, !dbg !43
  %16 = urem i32 %12, %15, !dbg !44
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5, i32 noundef %6, i32 noundef %11, i32 noundef %16), !dbg !45
  ret void, !dbg !46
}

declare !dbg !47 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !54 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !60
    #dbg_declare(ptr %2, !58, !DIExpression(), !61)
  store i32 10, ptr @i, align 4, !dbg !62, !tbaa !30
  br label %3, !dbg !64

3:                                                ; preds = %12, %0
  %4 = load i32, ptr @i, align 4, !dbg !65, !tbaa !30
  %5 = icmp slt i32 %4, 139045193, !dbg !67
  br i1 %5, label %6, label %15, !dbg !68

6:                                                ; preds = %3
  %7 = load i32, ptr @i, align 4, !dbg !69, !tbaa !30
  %8 = load i32, ptr @i, align 4, !dbg !71, !tbaa !30
  %9 = xor i32 %8, 12345, !dbg !72
  call void @test(i32 noundef %7, i32 noundef %9), !dbg !73
  %10 = load i32, ptr @i, align 4, !dbg !74, !tbaa !30
  %11 = add nsw i32 %10, 1, !dbg !75
  store i32 %11, ptr @i, align 4, !dbg !76, !tbaa !30
  br label %12, !dbg !77

12:                                               ; preds = %6
  %13 = load i32, ptr @i, align 4, !dbg !78, !tbaa !30
  %14 = mul nsw i32 %13, -3, !dbg !79
  store i32 %14, ptr @i, align 4, !dbg !80, !tbaa !30
  br label %3, !dbg !81, !llvm.loop !82

15:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !86
  ret i32 0, !dbg !87
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!12, !13, !14, !15, !16}
!llvm.ident = !{!17}
!llvm.errno.tbaa = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-02-04-DivRem.c", directory: ".", checksumkind: CSK_MD5, checksum: "b883065c228cd091126b0e9ee18ec3e9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "i", scope: !9, file: !2, line: 7, type: !11, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !10, splitDebugInlining: false, nameTableKind: None)
!10 = !{!0, !7}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!18 = !{!19, !20, i64 0}
!19 = !{!"__libc_errno", !20, i64 0}
!20 = !{!"int", !21, i64 0}
!21 = !{!"omnipotent char", !22, i64 0}
!22 = !{!"Simple C/C++ TBAA"}
!23 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !24, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !27, keyInstructions: true)
!24 = !DISubroutineType(types: !25)
!25 = !{null, !26, !26}
!26 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!27 = !{!28, !29}
!28 = !DILocalVariable(name: "X", arg: 1, scope: !23, file: !2, line: 3, type: !26)
!29 = !DILocalVariable(name: "Y", arg: 2, scope: !23, file: !2, line: 3, type: !26)
!30 = !{!20, !20, i64 0}
!31 = !DILocation(line: 3, column: 20, scope: !23)
!32 = !DILocation(line: 3, column: 32, scope: !23)
!33 = !DILocation(line: 4, column: 27, scope: !23)
!34 = !DILocation(line: 4, column: 30, scope: !23)
!35 = !DILocation(line: 4, column: 33, scope: !23)
!36 = !DILocation(line: 4, column: 44, scope: !23)
!37 = !DILocation(line: 4, column: 45, scope: !23)
!38 = !DILocation(line: 4, column: 40, scope: !23)
!39 = !DILocation(line: 4, column: 35, scope: !23)
!40 = !DILocation(line: 4, column: 52, scope: !23)
!41 = !DILocation(line: 4, column: 63, scope: !23)
!42 = !DILocation(line: 4, column: 64, scope: !23)
!43 = !DILocation(line: 4, column: 59, scope: !23)
!44 = !DILocation(line: 4, column: 54, scope: !23)
!45 = !DILocation(line: 4, column: 3, scope: !23)
!46 = !DILocation(line: 5, column: 1, scope: !23, atomGroup: 1, atomRank: 1)
!47 = !DISubprogram(name: "printf", scope: !48, file: !48, line: 370, type: !49, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!48 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!49 = !DISubroutineType(types: !50)
!50 = !{!11, !51, null}
!51 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !52)
!52 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !53, size: 64)
!53 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!54 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !55, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !57, keyInstructions: true)
!55 = !DISubroutineType(types: !56)
!56 = !{!11}
!57 = !{!58}
!58 = !DILocalVariable(name: "l", scope: !54, file: !2, line: 9, type: !59)
!59 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!60 = !DILocation(line: 9, column: 3, scope: !54)
!61 = !DILocation(line: 9, column: 13, scope: !54)
!62 = !DILocation(line: 11, column: 8, scope: !63, atomGroup: 1, atomRank: 1)
!63 = distinct !DILexicalBlock(scope: !54, file: !2, line: 11, column: 3)
!64 = !DILocation(line: 11, column: 7, scope: !63)
!65 = !DILocation(line: 11, column: 13, scope: !66)
!66 = distinct !DILexicalBlock(scope: !63, file: !2, line: 11, column: 3)
!67 = !DILocation(line: 11, column: 14, scope: !66, atomGroup: 2, atomRank: 1)
!68 = !DILocation(line: 11, column: 3, scope: !63, atomGroup: 3, atomRank: 1)
!69 = !DILocation(line: 12, column: 10, scope: !70)
!70 = distinct !DILexicalBlock(scope: !66, file: !2, line: 11, column: 33)
!71 = !DILocation(line: 12, column: 13, scope: !70)
!72 = !DILocation(line: 12, column: 14, scope: !70)
!73 = !DILocation(line: 12, column: 5, scope: !70)
!74 = !DILocation(line: 13, column: 6, scope: !70)
!75 = !DILocation(line: 13, column: 6, scope: !70, atomGroup: 4, atomRank: 2)
!76 = !DILocation(line: 13, column: 6, scope: !70, atomGroup: 4, atomRank: 1)
!77 = !DILocation(line: 14, column: 3, scope: !70, atomGroup: 6, atomRank: 1)
!78 = !DILocation(line: 11, column: 27, scope: !66)
!79 = !DILocation(line: 11, column: 27, scope: !66, atomGroup: 5, atomRank: 2)
!80 = !DILocation(line: 11, column: 27, scope: !66, atomGroup: 5, atomRank: 1)
!81 = !DILocation(line: 11, column: 3, scope: !66)
!82 = distinct !{!82, !83, !84, !85}
!83 = !DILocation(line: 11, column: 3, scope: !63)
!84 = !DILocation(line: 14, column: 3, scope: !63)
!85 = !{!"llvm.loop.mustprogress"}
!86 = !DILocation(line: 17, column: 1, scope: !54)
!87 = !DILocation(line: 16, column: 3, scope: !54, atomGroup: 8, atomRank: 1)
