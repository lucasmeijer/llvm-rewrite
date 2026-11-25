; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @testL(i64 noundef %0) #0 !dbg !27 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !32
    #dbg_declare(ptr %2, !31, !DIExpression(), !34)
  %3 = load i64, ptr %2, align 8, !dbg !35, !tbaa !32
  %4 = sdiv i64 %3, 16, !dbg !36
  %5 = trunc i64 %4 to i32, !dbg !37
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5), !dbg !38
  %7 = load i64, ptr %2, align 8, !dbg !39, !tbaa !32
  %8 = sdiv i64 %7, 70368744177664, !dbg !40
  %9 = trunc i64 %8 to i32, !dbg !41
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9), !dbg !42
  ret void, !dbg !43
}

declare !dbg !44 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @test(i32 noundef %0) #0 !dbg !49 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !54
    #dbg_declare(ptr %2, !53, !DIExpression(), !55)
  %3 = load i32, ptr %2, align 4, !dbg !56, !tbaa !54
  %4 = sdiv i32 %3, 1, !dbg !57
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !58
  %6 = load i32, ptr %2, align 4, !dbg !59, !tbaa !54
  %7 = sdiv i32 %6, 16, !dbg !60
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !61
  %9 = load i32, ptr %2, align 4, !dbg !62, !tbaa !54
  %10 = sdiv i32 %9, 262144, !dbg !63
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10), !dbg !64
  %12 = load i32, ptr %2, align 4, !dbg !65, !tbaa !54
  %13 = sdiv i32 %12, 1073741824, !dbg !66
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %13), !dbg !67
  ret void, !dbg !68
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !69 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !75
    #dbg_declare(ptr %2, !73, !DIExpression(), !76)
  store i32 -1048576, ptr %2, align 4, !dbg !77, !tbaa !54
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !78
    #dbg_declare(ptr %3, !74, !DIExpression(), !79)
  store i64 -9007199254740992, ptr %3, align 8, !dbg !80, !tbaa !32
  %4 = load i32, ptr %2, align 4, !dbg !81, !tbaa !54
  %5 = add nsw i32 %4, 32, !dbg !82
  call void @test(i32 noundef %5), !dbg !83
  %6 = load i32, ptr %2, align 4, !dbg !84, !tbaa !54
  %7 = add nsw i32 %6, 33, !dbg !85
  call void @test(i32 noundef %7), !dbg !86
  %8 = load i64, ptr %3, align 8, !dbg !87, !tbaa !32
  %9 = add nsw i64 %8, 64, !dbg !88
  call void @testL(i64 noundef %9), !dbg !89
  %10 = load i64, ptr %3, align 8, !dbg !90, !tbaa !32
  %11 = add nsw i64 %10, 65, !dbg !91
  call void @testL(i64 noundef %11), !dbg !92
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !93
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !93
  ret i32 0, !dbg !94
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-19-DivTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "147c93ba4ab9f254789c083da67959a0")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !15, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10}
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !11, line: 27, baseType: !12)
!11 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !13, line: 44, baseType: !14)
!13 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !{!0}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "testL", scope: !2, file: !2, line: 9, type: !28, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !30, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{null, !10}
!30 = !{!31}
!31 = !DILocalVariable(name: "Arg", arg: 1, scope: !27, file: !2, line: 9, type: !10)
!32 = !{!33, !33, i64 0}
!33 = !{!"long", !25, i64 0}
!34 = !DILocation(line: 9, column: 20, scope: !27)
!35 = !DILocation(line: 10, column: 25, scope: !27)
!36 = !DILocation(line: 10, column: 29, scope: !27)
!37 = !DILocation(line: 10, column: 18, scope: !27)
!38 = !DILocation(line: 10, column: 3, scope: !27)
!39 = !DILocation(line: 11, column: 25, scope: !27)
!40 = !DILocation(line: 11, column: 29, scope: !27)
!41 = !DILocation(line: 11, column: 18, scope: !27)
!42 = !DILocation(line: 11, column: 3, scope: !27)
!43 = !DILocation(line: 12, column: 1, scope: !27, atomGroup: 1, atomRank: 1)
!44 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 7, type: !45, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!45 = !DISubroutineType(types: !46)
!46 = !{!9, !47, null}
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !48, size: 64)
!48 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!49 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 14, type: !50, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !52, keyInstructions: true)
!50 = !DISubroutineType(types: !51)
!51 = !{null, !9}
!52 = !{!53}
!53 = !DILocalVariable(name: "Arg", arg: 1, scope: !49, file: !2, line: 14, type: !9)
!54 = !{!24, !24, i64 0}
!55 = !DILocation(line: 14, column: 15, scope: !49)
!56 = !DILocation(line: 15, column: 18, scope: !49)
!57 = !DILocation(line: 15, column: 22, scope: !49)
!58 = !DILocation(line: 15, column: 3, scope: !49)
!59 = !DILocation(line: 16, column: 18, scope: !49)
!60 = !DILocation(line: 16, column: 22, scope: !49)
!61 = !DILocation(line: 16, column: 3, scope: !49)
!62 = !DILocation(line: 17, column: 18, scope: !49)
!63 = !DILocation(line: 17, column: 22, scope: !49)
!64 = !DILocation(line: 17, column: 3, scope: !49)
!65 = !DILocation(line: 18, column: 18, scope: !49)
!66 = !DILocation(line: 18, column: 22, scope: !49)
!67 = !DILocation(line: 18, column: 3, scope: !49)
!68 = !DILocation(line: 19, column: 1, scope: !49, atomGroup: 1, atomRank: 1)
!69 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 21, type: !70, scopeLine: 21, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !72, keyInstructions: true)
!70 = !DISubroutineType(types: !71)
!71 = !{!9}
!72 = !{!73, !74}
!73 = !DILocalVariable(name: "B20", scope: !69, file: !2, line: 22, type: !9)
!74 = !DILocalVariable(name: "B53", scope: !69, file: !2, line: 23, type: !10)
!75 = !DILocation(line: 22, column: 3, scope: !69)
!76 = !DILocation(line: 22, column: 7, scope: !69)
!77 = !DILocation(line: 22, column: 7, scope: !69, atomGroup: 1, atomRank: 1)
!78 = !DILocation(line: 23, column: 3, scope: !69)
!79 = !DILocation(line: 23, column: 11, scope: !69)
!80 = !DILocation(line: 23, column: 11, scope: !69, atomGroup: 2, atomRank: 1)
!81 = !DILocation(line: 25, column: 8, scope: !69)
!82 = !DILocation(line: 25, column: 12, scope: !69)
!83 = !DILocation(line: 25, column: 3, scope: !69)
!84 = !DILocation(line: 26, column: 8, scope: !69)
!85 = !DILocation(line: 26, column: 12, scope: !69)
!86 = !DILocation(line: 26, column: 3, scope: !69)
!87 = !DILocation(line: 28, column: 9, scope: !69)
!88 = !DILocation(line: 28, column: 13, scope: !69)
!89 = !DILocation(line: 28, column: 3, scope: !69)
!90 = !DILocation(line: 29, column: 9, scope: !69)
!91 = !DILocation(line: 29, column: 13, scope: !69)
!92 = !DILocation(line: 29, column: 3, scope: !69)
!93 = !DILocation(line: 32, column: 1, scope: !69)
!94 = !DILocation(line: 31, column: 3, scope: !69, atomGroup: 4, atomRank: 1)
