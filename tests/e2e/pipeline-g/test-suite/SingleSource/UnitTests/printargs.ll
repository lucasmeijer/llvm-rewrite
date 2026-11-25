; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [23 x i8] c"#Args = %d. They are:\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !30
    #dbg_declare(ptr %4, !27, !DIExpression(), !31)
  store ptr %1, ptr %5, align 8, !tbaa !32
    #dbg_declare(ptr %5, !28, !DIExpression(), !36)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !37
    #dbg_declare(ptr %6, !29, !DIExpression(), !38)
  %7 = load i32, ptr %4, align 4, !dbg !39, !tbaa !30
  %8 = sub nsw i32 %7, 1, !dbg !40
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8), !dbg !41
  store i32 1, ptr %6, align 4, !dbg !42, !tbaa !30
  br label %10, !dbg !44

10:                                               ; preds = %21, %2
  %11 = load i32, ptr %6, align 4, !dbg !45, !tbaa !30
  %12 = load i32, ptr %4, align 4, !dbg !47, !tbaa !30
  %13 = icmp slt i32 %11, %12, !dbg !48
  br i1 %13, label %14, label %24, !dbg !49

14:                                               ; preds = %10
  %15 = load ptr, ptr %5, align 8, !dbg !50, !tbaa !32
  %16 = load i32, ptr %6, align 4, !dbg !51, !tbaa !30
  %17 = sext i32 %16 to i64, !dbg !50
  %18 = getelementptr inbounds ptr, ptr %15, i64 %17, !dbg !50
  %19 = load ptr, ptr %18, align 8, !dbg !50, !tbaa !52
  %20 = call i32 @puts(ptr noundef %19), !dbg !54
  br label %21, !dbg !55

21:                                               ; preds = %14
  %22 = load i32, ptr %6, align 4, !dbg !56, !tbaa !30
  %23 = add nsw i32 %22, 1, !dbg !57
  store i32 %23, ptr %6, align 4, !dbg !58, !tbaa !30
  br label %10, !dbg !59, !llvm.loop !60

24:                                               ; preds = %10
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !64
  ret i32 0, !dbg !65
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !66 i32 @printf(ptr noundef, ...) #2

declare !dbg !73 i32 @puts(ptr noundef) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c", directory: ".", checksumkind: CSK_MD5, checksum: "1b9968a0b5c1700b828e5ea64264632f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 23)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!26 = !{!27, !28, !29}
!27 = !DILocalVariable(name: "argc", arg: 1, scope: !20, file: !2, line: 5, type: !23)
!28 = !DILocalVariable(name: "argv", arg: 2, scope: !20, file: !2, line: 5, type: !24)
!29 = !DILocalVariable(name: "i", scope: !20, file: !2, line: 6, type: !23)
!30 = !{!17, !17, i64 0}
!31 = !DILocation(line: 5, column: 14, scope: !20)
!32 = !{!33, !33, i64 0}
!33 = !{!"p2 omnipotent char", !34, i64 0}
!34 = !{!"any p2 pointer", !35, i64 0}
!35 = !{!"any pointer", !18, i64 0}
!36 = !DILocation(line: 5, column: 27, scope: !20)
!37 = !DILocation(line: 6, column: 2, scope: !20)
!38 = !DILocation(line: 6, column: 6, scope: !20)
!39 = !DILocation(line: 7, column: 36, scope: !20)
!40 = !DILocation(line: 7, column: 40, scope: !20)
!41 = !DILocation(line: 7, column: 2, scope: !20)
!42 = !DILocation(line: 8, column: 9, scope: !43, atomGroup: 1, atomRank: 1)
!43 = distinct !DILexicalBlock(scope: !20, file: !2, line: 8, column: 2)
!44 = !DILocation(line: 8, column: 7, scope: !43)
!45 = !DILocation(line: 8, column: 14, scope: !46)
!46 = distinct !DILexicalBlock(scope: !43, file: !2, line: 8, column: 2)
!47 = !DILocation(line: 8, column: 18, scope: !46)
!48 = !DILocation(line: 8, column: 16, scope: !46, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 8, column: 2, scope: !43, atomGroup: 3, atomRank: 1)
!50 = !DILocation(line: 9, column: 8, scope: !46)
!51 = !DILocation(line: 9, column: 13, scope: !46)
!52 = !{!53, !53, i64 0}
!53 = !{!"p1 omnipotent char", !35, i64 0}
!54 = !DILocation(line: 9, column: 3, scope: !46)
!55 = !DILocation(line: 9, column: 3, scope: !46, atomGroup: 5, atomRank: 1)
!56 = !DILocation(line: 8, column: 24, scope: !46)
!57 = !DILocation(line: 8, column: 24, scope: !46, atomGroup: 4, atomRank: 2)
!58 = !DILocation(line: 8, column: 24, scope: !46, atomGroup: 4, atomRank: 1)
!59 = !DILocation(line: 8, column: 2, scope: !46)
!60 = distinct !{!60, !61, !62, !63}
!61 = !DILocation(line: 8, column: 2, scope: !43)
!62 = !DILocation(line: 9, column: 15, scope: !43)
!63 = !{!"llvm.loop.mustprogress"}
!64 = !DILocation(line: 11, column: 1, scope: !20)
!65 = !DILocation(line: 10, column: 9, scope: !20, atomGroup: 7, atomRank: 1)
!66 = !DISubprogram(name: "printf", scope: !67, file: !67, line: 370, type: !68, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!67 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!68 = !DISubroutineType(types: !69)
!69 = !{!23, !70, null}
!70 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !71)
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !72, size: 64)
!72 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!73 = !DISubprogram(name: "puts", scope: !2, file: !2, line: 3, type: !74, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!74 = !DISubroutineType(types: !75)
!75 = !{!23, !71}
