; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"us2  = %u\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !26 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !35
    #dbg_declare(ptr %4, !30, !DIExpression(), !36)
  store ptr %1, ptr %5, align 8, !tbaa !37
    #dbg_declare(ptr %5, !31, !DIExpression(), !41)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !42
    #dbg_declare(ptr %6, !32, !DIExpression(), !43)
  %8 = load i32, ptr %4, align 4, !dbg !44, !tbaa !35
  %9 = icmp sgt i32 %8, 120, !dbg !45
  br i1 %9, label %10, label %15, !dbg !46

10:                                               ; preds = %2
  %11 = load ptr, ptr %5, align 8, !dbg !47, !tbaa !37
  %12 = getelementptr inbounds ptr, ptr %11, i64 1, !dbg !47
  %13 = load ptr, ptr %12, align 8, !dbg !47, !tbaa !48
  %14 = call i32 @atoi(ptr noundef %13) #6, !dbg !50
  br label %16, !dbg !51

15:                                               ; preds = %2
  br label %16, !dbg !51

16:                                               ; preds = %15, %10
  %17 = phi i32 [ %14, %10 ], [ -769, %15 ], !dbg !52
  %18 = trunc i32 %17 to i16, !dbg !53
  store i16 %18, ptr %6, align 2, !dbg !54, !tbaa !55
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !57
    #dbg_declare(ptr %7, !34, !DIExpression(), !58)
  %19 = load i16, ptr %6, align 2, !dbg !59, !tbaa !55
  store i16 %19, ptr %7, align 2, !dbg !60, !tbaa !55
  %20 = load i16, ptr %7, align 2, !dbg !61, !tbaa !55
  %21 = zext i16 %20 to i32, !dbg !61
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21), !dbg !62
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !63
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !63
  ret i32 0, !dbg !64
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !65 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !48
    #dbg_declare(ptr %2, !72, !DIExpression(), !73)
  %3 = load ptr, ptr %2, align 8, !dbg !74, !tbaa !48
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #5, !dbg !75
  %5 = trunc i64 %4 to i32, !dbg !76
  ret i32 %5, !dbg !77
}

declare !dbg !78 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !83 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest2.c", directory: ".", checksumkind: CSK_MD5, checksum: "18b77b6af2306e4a8ad08bfe82355281")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !14, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10, !11, !13}
!9 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!10 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !12, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!14 = !{!0}
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = !{!22, !23, i64 0}
!22 = !{!"__libc_errno", !23, i64 0}
!23 = !{!"int", !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C/C++ TBAA"}
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 6, type: !27, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !29, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{!10, !10, !11}
!29 = !{!30, !31, !32, !34}
!30 = !DILocalVariable(name: "argc", arg: 1, scope: !26, file: !2, line: 6, type: !10)
!31 = !DILocalVariable(name: "argv", arg: 2, scope: !26, file: !2, line: 6, type: !11)
!32 = !DILocalVariable(name: "s1", scope: !26, file: !2, line: 7, type: !33)
!33 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!34 = !DILocalVariable(name: "us2", scope: !26, file: !2, line: 9, type: !9)
!35 = !{!23, !23, i64 0}
!36 = !DILocation(line: 6, column: 10, scope: !26)
!37 = !{!38, !38, i64 0}
!38 = !{!"p2 omnipotent char", !39, i64 0}
!39 = !{!"any p2 pointer", !40, i64 0}
!40 = !{!"any pointer", !24, i64 0}
!41 = !DILocation(line: 6, column: 23, scope: !26)
!42 = !DILocation(line: 7, column: 3, scope: !26)
!43 = !DILocation(line: 7, column: 9, scope: !26)
!44 = !DILocation(line: 7, column: 15, scope: !26)
!45 = !DILocation(line: 7, column: 20, scope: !26, atomGroup: 2, atomRank: 2)
!46 = !DILocation(line: 7, column: 14, scope: !26, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 7, column: 34, scope: !26)
!48 = !{!49, !49, i64 0}
!49 = !{!"p1 omnipotent char", !40, i64 0}
!50 = !DILocation(line: 7, column: 29, scope: !26)
!51 = !DILocation(line: 7, column: 14, scope: !26)
!52 = !DILocation(line: 7, column: 14, scope: !26, atomGroup: 1, atomRank: 3)
!53 = !DILocation(line: 7, column: 14, scope: !26, atomGroup: 1, atomRank: 2)
!54 = !DILocation(line: 7, column: 9, scope: !26, atomGroup: 1, atomRank: 1)
!55 = !{!56, !56, i64 0}
!56 = !{!"short", !24, i64 0}
!57 = !DILocation(line: 9, column: 3, scope: !26)
!58 = !DILocation(line: 9, column: 18, scope: !26)
!59 = !DILocation(line: 9, column: 41, scope: !26, atomGroup: 3, atomRank: 2)
!60 = !DILocation(line: 9, column: 18, scope: !26, atomGroup: 3, atomRank: 1)
!61 = !DILocation(line: 10, column: 27, scope: !26)
!62 = !DILocation(line: 10, column: 3, scope: !26)
!63 = !DILocation(line: 12, column: 1, scope: !26)
!64 = !DILocation(line: 11, column: 3, scope: !26, atomGroup: 5, atomRank: 1)
!65 = distinct !DISubprogram(name: "atoi", scope: !66, file: !66, line: 485, type: !67, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !71, keyInstructions: true)
!66 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!67 = !DISubroutineType(types: !68)
!68 = !{!10, !69}
!69 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !70, size: 64)
!70 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!71 = !{!72}
!72 = !DILocalVariable(name: "__nptr", arg: 1, scope: !65, file: !66, line: 485, type: !69)
!73 = !DILocation(line: 485, column: 26, scope: !65)
!74 = !DILocation(line: 487, column: 24, scope: !65)
!75 = !DILocation(line: 487, column: 16, scope: !65, atomGroup: 1, atomRank: 3)
!76 = !DILocation(line: 487, column: 10, scope: !65, atomGroup: 1, atomRank: 2)
!77 = !DILocation(line: 487, column: 3, scope: !65, atomGroup: 1, atomRank: 1)
!78 = !DISubprogram(name: "printf", scope: !79, file: !79, line: 370, type: !80, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!79 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!80 = !DISubroutineType(types: !81)
!81 = !{!10, !82, null}
!82 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !69)
!83 = !DISubprogram(name: "strtol", scope: !66, file: !66, line: 181, type: !84, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!84 = !DISubroutineType(types: !85)
!85 = !{!86, !82, !87, !10}
!86 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!87 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !11)
