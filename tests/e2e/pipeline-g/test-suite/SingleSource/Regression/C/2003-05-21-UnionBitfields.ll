; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { double }
%struct.anon = type { i32, i32 }

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @target_isinf(double noundef %0) #0 !dbg !20 {
  %2 = alloca double, align 8
  %3 = alloca %union.anon, align 8
  store double %0, ptr %2, align 8, !tbaa !39
    #dbg_declare(ptr %2, !26, !DIExpression(), !41)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !42
    #dbg_declare(ptr %3, !38, !DIExpression(), !43)
  %4 = load double, ptr %2, align 8, !dbg !44, !tbaa !39
  store double %4, ptr %3, align 8, !dbg !45, !tbaa !46
  %5 = getelementptr inbounds nuw %struct.anon, ptr %3, i32 0, i32 1, !dbg !47
  %6 = load i32, ptr %5, align 4, !dbg !47
  %7 = lshr i32 %6, 20, !dbg !47
  %8 = and i32 %7, 2047, !dbg !47
  %9 = icmp eq i32 %8, 2047, !dbg !48
  br i1 %9, label %10, label %19, !dbg !49

10:                                               ; preds = %1
  %11 = getelementptr inbounds nuw %struct.anon, ptr %3, i32 0, i32 1, !dbg !50
  %12 = load i32, ptr %11, align 4, !dbg !50
  %13 = and i32 %12, 1048575, !dbg !50
  %14 = icmp eq i32 %13, 0, !dbg !51
  br i1 %14, label %15, label %19, !dbg !52

15:                                               ; preds = %10
  %16 = getelementptr inbounds nuw %struct.anon, ptr %3, i32 0, i32 0, !dbg !53
  %17 = load i32, ptr %16, align 8, !dbg !53, !tbaa !46
  %18 = icmp eq i32 %17, 0, !dbg !54
  br label %19

19:                                               ; preds = %15, %10, %1
  %20 = phi i1 [ false, %10 ], [ false, %1 ], [ %18, %15 ], !dbg !55
  %21 = zext i1 %20 to i32, !dbg !56
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !57
  ret i32 %21, !dbg !58
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !59 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i32 @target_isinf(double noundef 1.234420e+03), !dbg !62
  %3 = call i32 @target_isinf(double noundef +inf), !dbg !63
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %2, i32 noundef %3), !dbg !64
  ret i32 0, !dbg !65
}

declare !dbg !66 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-21-UnionBitfields.c", directory: ".", checksumkind: CSK_MD5, checksum: "5e68bac551bf8f21cf8f95c5469d7ec7")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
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
!20 = distinct !DISubprogram(name: "target_isinf", scope: !2, file: !2, line: 4, type: !21, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !25, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!25 = !{!26, !27, !38}
!26 = !DILocalVariable(name: "x", arg: 1, scope: !20, file: !2, line: 4, type: !24)
!27 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !20, file: !2, line: 5, size: 64, elements: !28)
!28 = !{!29, !30}
!29 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !27, file: !2, line: 6, baseType: !24, size: 64)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "big_endian", scope: !27, file: !2, line: 12, baseType: !31, size: 64)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !27, file: !2, line: 7, size: 64, elements: !32)
!32 = !{!33, !35, !36, !37}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "mantissa2", scope: !31, file: !2, line: 8, baseType: !34, size: 32)
!34 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "mantissa1", scope: !31, file: !2, line: 9, baseType: !34, size: 20, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "exponent", scope: !31, file: !2, line: 10, baseType: !34, size: 11, offset: 52, flags: DIFlagBitField, extraData: i64 32)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "sign", scope: !31, file: !2, line: 11, baseType: !34, size: 1, offset: 63, flags: DIFlagBitField, extraData: i64 32)
!38 = !DILocalVariable(name: "u", scope: !20, file: !2, line: 13, type: !27)
!39 = !{!40, !40, i64 0}
!40 = !{!"double", !18, i64 0}
!41 = !DILocation(line: 4, column: 25, scope: !20)
!42 = !DILocation(line: 5, column: 3, scope: !20)
!43 = !DILocation(line: 13, column: 5, scope: !20)
!44 = !DILocation(line: 15, column: 9, scope: !20, atomGroup: 1, atomRank: 2)
!45 = !DILocation(line: 15, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!46 = !{!18, !18, i64 0}
!47 = !DILocation(line: 16, column: 24, scope: !20)
!48 = !DILocation(line: 16, column: 33, scope: !20, atomGroup: 3, atomRank: 2)
!49 = !DILocation(line: 16, column: 41, scope: !20, atomGroup: 3, atomRank: 1)
!50 = !DILocation(line: 16, column: 57, scope: !20)
!51 = !DILocation(line: 16, column: 67, scope: !20, atomGroup: 4, atomRank: 2)
!52 = !DILocation(line: 16, column: 72, scope: !20, atomGroup: 4, atomRank: 1)
!53 = !DILocation(line: 16, column: 88, scope: !20)
!54 = !DILocation(line: 16, column: 98, scope: !20)
!55 = !DILocation(line: 0, scope: !20)
!56 = !DILocation(line: 16, column: 72, scope: !20, atomGroup: 5, atomRank: 2)
!57 = !DILocation(line: 17, column: 1, scope: !20)
!58 = !DILocation(line: 16, column: 3, scope: !20, atomGroup: 5, atomRank: 1)
!59 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 19, type: !60, scopeLine: 19, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!60 = !DISubroutineType(types: !61)
!61 = !{!23}
!62 = !DILocation(line: 20, column: 21, scope: !59)
!63 = !DILocation(line: 20, column: 44, scope: !59)
!64 = !DILocation(line: 20, column: 3, scope: !59)
!65 = !DILocation(line: 21, column: 3, scope: !59, atomGroup: 1, atomRank: 1)
!66 = !DISubprogram(name: "printf", scope: !67, file: !67, line: 370, type: !68, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!67 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!68 = !DISubroutineType(types: !69)
!69 = !{!23, !70, null}
!70 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !71)
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !72, size: 64)
!72 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
