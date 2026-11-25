; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [16 x i8] c"%d %d %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @test(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !20 {
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  store i32 %0, ptr %5, align 4, !tbaa !34
    #dbg_declare(ptr %5, !25, !DIExpression(), !35)
  store i32 %1, ptr %6, align 4, !tbaa !34
    #dbg_declare(ptr %6, !26, !DIExpression(), !36)
  store i32 %2, ptr %7, align 4, !tbaa !34
    #dbg_declare(ptr %7, !27, !DIExpression(), !37)
  store i32 %3, ptr %8, align 4, !tbaa !34
    #dbg_declare(ptr %8, !28, !DIExpression(), !38)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !39
    #dbg_declare(ptr %9, !29, !DIExpression(), !40)
  %14 = load i32, ptr %5, align 4, !dbg !41, !tbaa !34
  %15 = load i32, ptr %6, align 4, !dbg !42, !tbaa !34
  %16 = xor i32 %14, %15, !dbg !43
  %17 = load i32, ptr %7, align 4, !dbg !44, !tbaa !34
  %18 = xor i32 %16, %17, !dbg !45
  %19 = load i32, ptr %8, align 4, !dbg !46, !tbaa !34
  %20 = xor i32 %18, %19, !dbg !47
  store i32 %20, ptr %9, align 4, !dbg !48, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !49
    #dbg_declare(ptr %10, !30, !DIExpression(), !50)
  %21 = load i32, ptr %5, align 4, !dbg !51, !tbaa !34
  %22 = load i32, ptr %6, align 4, !dbg !52, !tbaa !34
  %23 = or i32 %21, %22, !dbg !53
  %24 = load i32, ptr %7, align 4, !dbg !54, !tbaa !34
  %25 = or i32 %23, %24, !dbg !55
  %26 = load i32, ptr %8, align 4, !dbg !56, !tbaa !34
  %27 = or i32 %25, %26, !dbg !57
  store i32 %27, ptr %10, align 4, !dbg !58, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !59
    #dbg_declare(ptr %11, !31, !DIExpression(), !60)
  %28 = load i32, ptr %5, align 4, !dbg !61, !tbaa !34
  %29 = load i32, ptr %6, align 4, !dbg !62, !tbaa !34
  %30 = and i32 %28, %29, !dbg !63
  %31 = load i32, ptr %7, align 4, !dbg !64, !tbaa !34
  %32 = and i32 %30, %31, !dbg !65
  %33 = load i32, ptr %8, align 4, !dbg !66, !tbaa !34
  %34 = and i32 %32, %33, !dbg !67
  store i32 %34, ptr %11, align 4, !dbg !68, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %12) #3, !dbg !69
    #dbg_declare(ptr %12, !32, !DIExpression(), !70)
  %35 = load i32, ptr %5, align 4, !dbg !71, !tbaa !34
  %36 = load i32, ptr %6, align 4, !dbg !72, !tbaa !34
  %37 = xor i32 %36, -1, !dbg !73
  %38 = and i32 %35, %37, !dbg !74
  %39 = load i32, ptr %7, align 4, !dbg !75, !tbaa !34
  %40 = load i32, ptr %8, align 4, !dbg !76, !tbaa !34
  %41 = xor i32 %40, -1, !dbg !77
  %42 = and i32 %39, %41, !dbg !78
  %43 = xor i32 %38, %42, !dbg !79
  store i32 %43, ptr %12, align 4, !dbg !80, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %13) #3, !dbg !81
    #dbg_declare(ptr %13, !33, !DIExpression(), !82)
  %44 = load i32, ptr %5, align 4, !dbg !83, !tbaa !34
  %45 = load i32, ptr %6, align 4, !dbg !84, !tbaa !34
  %46 = xor i32 %45, -1, !dbg !85
  %47 = or i32 %44, %46, !dbg !86
  %48 = load i32, ptr %7, align 4, !dbg !87, !tbaa !34
  %49 = load i32, ptr %8, align 4, !dbg !88, !tbaa !34
  %50 = xor i32 %49, -1, !dbg !89
  %51 = or i32 %48, %50, !dbg !90
  %52 = xor i32 %47, %51, !dbg !91
  store i32 %52, ptr %13, align 4, !dbg !92, !tbaa !34
  %53 = load i32, ptr %9, align 4, !dbg !93, !tbaa !34
  %54 = load i32, ptr %10, align 4, !dbg !94, !tbaa !34
  %55 = load i32, ptr %11, align 4, !dbg !95, !tbaa !34
  %56 = load i32, ptr %12, align 4, !dbg !96, !tbaa !34
  %57 = load i32, ptr %13, align 4, !dbg !97, !tbaa !34
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %53, i32 noundef %54, i32 noundef %55, i32 noundef %56, i32 noundef %57), !dbg !98
  call void @llvm.lifetime.end.p0(ptr %13) #3, !dbg !99
  call void @llvm.lifetime.end.p0(ptr %12) #3, !dbg !99
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !99
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !99
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !99
  ret void, !dbg !100
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !101 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !108 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(i32 noundef 7, i32 noundef 8, i32 noundef -5, i32 noundef 5), !dbg !111
  ret i32 0, !dbg !112
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "d2a283a895e72617b455860968e937f1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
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
!20 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !21, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23, !23, !23, !23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26, !27, !28, !29, !30, !31, !32, !33}
!25 = !DILocalVariable(name: "A", arg: 1, scope: !20, file: !2, line: 3, type: !23)
!26 = !DILocalVariable(name: "B", arg: 2, scope: !20, file: !2, line: 3, type: !23)
!27 = !DILocalVariable(name: "C", arg: 3, scope: !20, file: !2, line: 3, type: !23)
!28 = !DILocalVariable(name: "D", arg: 4, scope: !20, file: !2, line: 3, type: !23)
!29 = !DILocalVariable(name: "bxor", scope: !20, file: !2, line: 4, type: !23)
!30 = !DILocalVariable(name: "bor", scope: !20, file: !2, line: 5, type: !23)
!31 = !DILocalVariable(name: "band", scope: !20, file: !2, line: 6, type: !23)
!32 = !DILocalVariable(name: "bandnot", scope: !20, file: !2, line: 7, type: !23)
!33 = !DILocalVariable(name: "bornot", scope: !20, file: !2, line: 8, type: !23)
!34 = !{!17, !17, i64 0}
!35 = !DILocation(line: 3, column: 15, scope: !20)
!36 = !DILocation(line: 3, column: 22, scope: !20)
!37 = !DILocation(line: 3, column: 29, scope: !20)
!38 = !DILocation(line: 3, column: 36, scope: !20)
!39 = !DILocation(line: 4, column: 3, scope: !20)
!40 = !DILocation(line: 4, column: 7, scope: !20)
!41 = !DILocation(line: 4, column: 14, scope: !20)
!42 = !DILocation(line: 4, column: 18, scope: !20)
!43 = !DILocation(line: 4, column: 16, scope: !20)
!44 = !DILocation(line: 4, column: 22, scope: !20)
!45 = !DILocation(line: 4, column: 20, scope: !20)
!46 = !DILocation(line: 4, column: 26, scope: !20)
!47 = !DILocation(line: 4, column: 24, scope: !20, atomGroup: 1, atomRank: 2)
!48 = !DILocation(line: 4, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!49 = !DILocation(line: 5, column: 3, scope: !20)
!50 = !DILocation(line: 5, column: 7, scope: !20)
!51 = !DILocation(line: 5, column: 14, scope: !20)
!52 = !DILocation(line: 5, column: 18, scope: !20)
!53 = !DILocation(line: 5, column: 16, scope: !20)
!54 = !DILocation(line: 5, column: 22, scope: !20)
!55 = !DILocation(line: 5, column: 20, scope: !20)
!56 = !DILocation(line: 5, column: 26, scope: !20)
!57 = !DILocation(line: 5, column: 24, scope: !20, atomGroup: 2, atomRank: 2)
!58 = !DILocation(line: 5, column: 7, scope: !20, atomGroup: 2, atomRank: 1)
!59 = !DILocation(line: 6, column: 3, scope: !20)
!60 = !DILocation(line: 6, column: 7, scope: !20)
!61 = !DILocation(line: 6, column: 14, scope: !20)
!62 = !DILocation(line: 6, column: 18, scope: !20)
!63 = !DILocation(line: 6, column: 16, scope: !20)
!64 = !DILocation(line: 6, column: 22, scope: !20)
!65 = !DILocation(line: 6, column: 20, scope: !20)
!66 = !DILocation(line: 6, column: 26, scope: !20)
!67 = !DILocation(line: 6, column: 24, scope: !20, atomGroup: 3, atomRank: 2)
!68 = !DILocation(line: 6, column: 7, scope: !20, atomGroup: 3, atomRank: 1)
!69 = !DILocation(line: 7, column: 3, scope: !20)
!70 = !DILocation(line: 7, column: 7, scope: !20)
!71 = !DILocation(line: 7, column: 18, scope: !20)
!72 = !DILocation(line: 7, column: 23, scope: !20)
!73 = !DILocation(line: 7, column: 22, scope: !20)
!74 = !DILocation(line: 7, column: 20, scope: !20)
!75 = !DILocation(line: 7, column: 29, scope: !20)
!76 = !DILocation(line: 7, column: 34, scope: !20)
!77 = !DILocation(line: 7, column: 33, scope: !20)
!78 = !DILocation(line: 7, column: 31, scope: !20)
!79 = !DILocation(line: 7, column: 26, scope: !20, atomGroup: 4, atomRank: 2)
!80 = !DILocation(line: 7, column: 7, scope: !20, atomGroup: 4, atomRank: 1)
!81 = !DILocation(line: 8, column: 3, scope: !20)
!82 = !DILocation(line: 8, column: 7, scope: !20)
!83 = !DILocation(line: 8, column: 18, scope: !20)
!84 = !DILocation(line: 8, column: 23, scope: !20)
!85 = !DILocation(line: 8, column: 22, scope: !20)
!86 = !DILocation(line: 8, column: 20, scope: !20)
!87 = !DILocation(line: 8, column: 29, scope: !20)
!88 = !DILocation(line: 8, column: 34, scope: !20)
!89 = !DILocation(line: 8, column: 33, scope: !20)
!90 = !DILocation(line: 8, column: 31, scope: !20)
!91 = !DILocation(line: 8, column: 26, scope: !20, atomGroup: 5, atomRank: 2)
!92 = !DILocation(line: 8, column: 7, scope: !20, atomGroup: 5, atomRank: 1)
!93 = !DILocation(line: 10, column: 30, scope: !20)
!94 = !DILocation(line: 10, column: 36, scope: !20)
!95 = !DILocation(line: 10, column: 41, scope: !20)
!96 = !DILocation(line: 10, column: 47, scope: !20)
!97 = !DILocation(line: 10, column: 56, scope: !20)
!98 = !DILocation(line: 10, column: 3, scope: !20)
!99 = !DILocation(line: 11, column: 1, scope: !20)
!100 = !DILocation(line: 11, column: 1, scope: !20, atomGroup: 6, atomRank: 1)
!101 = !DISubprogram(name: "printf", scope: !102, file: !102, line: 370, type: !103, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!102 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!103 = !DISubroutineType(types: !104)
!104 = !{!23, !105, null}
!105 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !106)
!106 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !107, size: 64)
!107 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!108 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !109, scopeLine: 13, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!109 = !DISubroutineType(types: !110)
!110 = !{!23}
!111 = !DILocation(line: 14, column: 3, scope: !108)
!112 = !DILocation(line: 15, column: 3, scope: !108, atomGroup: 1, atomRank: 1)
