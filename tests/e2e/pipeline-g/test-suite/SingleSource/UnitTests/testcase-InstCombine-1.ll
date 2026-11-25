; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { [9 x i8] }

@f = dso_local global i32 0, align 4, !dbg !0
@__const.main.m = private unnamed_addr constant { i8, i8, i8, i8, i8, i8, i8, i8, i8 } { i8 5, i8 0, i8 -40, i8 -1, i8 -1, i8 79, i8 0, i8 20, i8 0 }, align 1
@h = dso_local global %struct.S zeroinitializer, align 1, !dbg !13
@.str = private unnamed_addr constant [2 x i8] c"1\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !38 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.S, align 1
  store i32 0, ptr %1, align 4
  br label %3, !dbg !46

3:                                                ; preds = %7, %0
  %4 = load i32, ptr @f, align 4, !dbg !47, !tbaa !48
  %5 = icmp ne i32 %4, 0, !dbg !49
  br i1 %5, label %6, label %10, !dbg !50

6:                                                ; preds = %3
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !51
    #dbg_declare(ptr %2, !42, !DIExpression(), !52)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %2, ptr align 1 @__const.main.m, i64 9, i1 false), !dbg !53
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 @h, ptr align 1 %2, i64 9, i1 false), !dbg !54, !tbaa.struct !55
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !57
  br label %7, !dbg !58

7:                                                ; preds = %6
  %8 = load i32, ptr @f, align 4, !dbg !59, !tbaa !48
  %9 = add nsw i32 %8, 1, !dbg !60
  store i32 %9, ptr @f, align 4, !dbg !61, !tbaa !48
  br label %3, !dbg !62, !llvm.loop !63

10:                                               ; preds = %3
  %11 = load i72, ptr @h, align 1, !dbg !67
  %12 = shl i72 %11, 14, !dbg !67
  %13 = ashr i72 %12, 57, !dbg !67
  %14 = trunc i72 %13 to i32, !dbg !67
  %15 = sext i32 %14 to i64, !dbg !69
  %16 = load i72, ptr @h, align 1, !dbg !70
  %17 = shl i72 %16, 14, !dbg !70
  %18 = ashr i72 %17, 57, !dbg !70
  %19 = trunc i72 %18 to i32, !dbg !70
  %20 = load i72, ptr @h, align 1, !dbg !71
  %21 = shl i72 %20, 14, !dbg !71
  %22 = ashr i72 %21, 57, !dbg !71
  %23 = trunc i72 %22 to i32, !dbg !71
  %24 = mul nsw i32 %19, %23, !dbg !72
  %25 = sext i32 %24 to i64, !dbg !73
  %26 = sub nsw i64 0, %25, !dbg !74
  %27 = icmp ne i64 %15, %26, !dbg !75
  br i1 %27, label %28, label %30, !dbg !76

28:                                               ; preds = %10
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !77
  br label %30, !dbg !77

30:                                               ; preds = %28, %10
  ret i32 0, !dbg !78
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !79 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!27, !28, !29, !30, !31}
!llvm.ident = !{!32}
!llvm.errno.tbaa = !{!33}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 15, type: !22, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/testcase-InstCombine-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "22564216819c8ae1ee0fc2cafb1cc828")
!4 = !{!5}
!5 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!6 = !{!7, !13, !0}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 16, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 2)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(name: "h", scope: !2, file: !3, line: 14, type: !15, isLocal: false, isDefinition: true)
!15 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "S", file: !3, line: 8, size: 72, align: 8, elements: !16)
!16 = !{!17, !23, !24, !25, !26}
!17 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !15, file: !3, line: 9, baseType: !18, size: 18, flags: DIFlagBitField, extraData: i64 0)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !19, line: 26, baseType: !20)
!19 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !21, line: 41, baseType: !22)
!21 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!22 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !15, file: !3, line: 10, baseType: !18, size: 1, offset: 18, flags: DIFlagBitField, extraData: i64 0)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !15, file: !3, line: 11, baseType: !18, size: 24, offset: 19, flags: DIFlagBitField, extraData: i64 0)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !15, file: !3, line: 12, baseType: !18, size: 15, offset: 43, flags: DIFlagBitField, extraData: i64 0)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !15, file: !3, line: 13, baseType: !18, size: 14, offset: 58, flags: DIFlagBitField, extraData: i64 0)
!27 = !{i32 7, !"Dwarf Version", i32 5}
!28 = !{i32 2, !"Debug Info Version", i32 3}
!29 = !{i32 8, !"PIC Level", i32 2}
!30 = !{i32 7, !"PIE Level", i32 2}
!31 = !{i32 7, !"uwtable", i32 2}
!32 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!33 = !{!34, !35, i64 0}
!34 = !{!"__libc_errno", !35, i64 0}
!35 = !{!"int", !36, i64 0}
!36 = !{!"omnipotent char", !37, i64 0}
!37 = !{!"Simple C/C++ TBAA"}
!38 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !39, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !41, keyInstructions: true)
!39 = !DISubroutineType(types: !40)
!40 = !{!22}
!41 = !{!42}
!42 = !DILocalVariable(name: "m", scope: !43, file: !3, line: 18, type: !15)
!43 = distinct !DILexicalBlock(scope: !44, file: !3, line: 17, column: 18)
!44 = distinct !DILexicalBlock(scope: !45, file: !3, line: 17, column: 3)
!45 = distinct !DILexicalBlock(scope: !38, file: !3, line: 17, column: 3)
!46 = !DILocation(line: 17, column: 3, scope: !38)
!47 = !DILocation(line: 17, column: 10, scope: !44)
!48 = !{!35, !35, i64 0}
!49 = !DILocation(line: 17, column: 3, scope: !45, atomGroup: 1, atomRank: 1)
!50 = !DILocation(line: 17, column: 3, scope: !45, atomGroup: 2, atomRank: 1)
!51 = !DILocation(line: 18, column: 5, scope: !43)
!52 = !DILocation(line: 18, column: 14, scope: !43)
!53 = !DILocation(line: 18, column: 14, scope: !43, atomGroup: 3, atomRank: 1)
!54 = !DILocation(line: 19, column: 9, scope: !43, atomGroup: 4, atomRank: 1)
!55 = !{i64 0, i64 9, !56}
!56 = !{!36, !36, i64 0}
!57 = !DILocation(line: 20, column: 3, scope: !44)
!58 = !DILocation(line: 20, column: 3, scope: !43, atomGroup: 6, atomRank: 1)
!59 = !DILocation(line: 17, column: 14, scope: !44)
!60 = !DILocation(line: 17, column: 14, scope: !44, atomGroup: 5, atomRank: 2)
!61 = !DILocation(line: 17, column: 14, scope: !44, atomGroup: 5, atomRank: 1)
!62 = !DILocation(line: 17, column: 3, scope: !44)
!63 = distinct !{!63, !64, !65, !66}
!64 = !DILocation(line: 17, column: 3, scope: !45)
!65 = !DILocation(line: 20, column: 3, scope: !45)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 21, column: 9, scope: !68)
!68 = distinct !DILexicalBlock(scope: !38, file: !3, line: 21, column: 7)
!69 = !DILocation(line: 21, column: 7, scope: !68)
!70 = !DILocation(line: 21, column: 26, scope: !68)
!71 = !DILocation(line: 21, column: 32, scope: !68)
!72 = !DILocation(line: 21, column: 28, scope: !68)
!73 = !DILocation(line: 21, column: 24, scope: !68)
!74 = !DILocation(line: 21, column: 22, scope: !68)
!75 = !DILocation(line: 21, column: 11, scope: !68, atomGroup: 7, atomRank: 2)
!76 = !DILocation(line: 21, column: 11, scope: !68, atomGroup: 7, atomRank: 1)
!77 = !DILocation(line: 22, column: 5, scope: !68)
!78 = !DILocation(line: 23, column: 3, scope: !38, atomGroup: 8, atomRank: 1)
!79 = !DISubprogram(name: "printf", scope: !80, file: !80, line: 370, type: !81, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!80 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!81 = !DISubroutineType(types: !82)
!82 = !{!22, !83, null}
!83 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !84)
!84 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !85, size: 64)
!85 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
