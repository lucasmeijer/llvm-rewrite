; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@Array = dso_local global [32 x i32] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !5
@Foo = dso_local global i32 0, align 4, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !34
    #dbg_declare(ptr %2, !32, !DIExpression(), !35)
  store i32 0, ptr %2, align 4, !dbg !36, !tbaa !38
  br label %3, !dbg !39

3:                                                ; preds = %10, %0
  %4 = load i32, ptr %2, align 4, !dbg !40, !tbaa !38
  %5 = icmp ne i32 %4, 32, !dbg !42
  br i1 %5, label %6, label %13, !dbg !43

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !44, !tbaa !38
  %8 = zext i32 %7 to i64, !dbg !45
  %9 = getelementptr inbounds nuw [32 x i32], ptr @Array, i64 0, i64 %8, !dbg !45
  store i32 5, ptr %9, align 4, !dbg !46, !tbaa !38
  br label %10, !dbg !47

10:                                               ; preds = %6
  %11 = load i32, ptr %2, align 4, !dbg !48, !tbaa !38
  %12 = add i32 %11, 1, !dbg !49
  store i32 %12, ptr %2, align 4, !dbg !50, !tbaa !38
  br label %3, !dbg !51, !llvm.loop !52

13:                                               ; preds = %3
  %14 = load i32, ptr @Foo, align 4, !dbg !56, !tbaa !38
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %14), !dbg !57
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !58
  ret i32 0, !dbg !59
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !60 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!17, !18, !19, !20, !21}
!llvm.ident = !{!22}
!llvm.errno.tbaa = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Array", scope: !2, file: !3, line: 5, type: !14, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-09-ArrayResolution.c", directory: ".", checksumkind: CSK_MD5, checksum: "0e9e7cdc3bc9ebc92275f19658ee3bde")
!4 = !{!5, !0, !11}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 13, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 32, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 4)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(name: "Foo", scope: !2, file: !3, line: 6, type: !13, isLocal: false, isDefinition: true)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 1024, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 32)
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = !{!24, !25, i64 0}
!24 = !{!"__libc_errno", !25, i64 0}
!25 = !{!"int", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C/C++ TBAA"}
!28 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 8, type: !29, scopeLine: 8, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !31, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{!13}
!31 = !{!32}
!32 = !DILocalVariable(name: "i", scope: !28, file: !3, line: 9, type: !33)
!33 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!34 = !DILocation(line: 9, column: 3, scope: !28)
!35 = !DILocation(line: 9, column: 12, scope: !28)
!36 = !DILocation(line: 10, column: 10, scope: !37, atomGroup: 1, atomRank: 1)
!37 = distinct !DILexicalBlock(scope: !28, file: !3, line: 10, column: 3)
!38 = !{!25, !25, i64 0}
!39 = !DILocation(line: 10, column: 8, scope: !37)
!40 = !DILocation(line: 10, column: 15, scope: !41)
!41 = distinct !DILexicalBlock(scope: !37, file: !3, line: 10, column: 3)
!42 = !DILocation(line: 10, column: 17, scope: !41, atomGroup: 2, atomRank: 1)
!43 = !DILocation(line: 10, column: 3, scope: !37, atomGroup: 3, atomRank: 1)
!44 = !DILocation(line: 11, column: 11, scope: !41)
!45 = !DILocation(line: 11, column: 5, scope: !41)
!46 = !DILocation(line: 11, column: 14, scope: !41, atomGroup: 4, atomRank: 1)
!47 = !DILocation(line: 11, column: 5, scope: !41, atomGroup: 6, atomRank: 1)
!48 = !DILocation(line: 10, column: 25, scope: !41)
!49 = !DILocation(line: 10, column: 25, scope: !41, atomGroup: 5, atomRank: 2)
!50 = !DILocation(line: 10, column: 25, scope: !41, atomGroup: 5, atomRank: 1)
!51 = !DILocation(line: 10, column: 3, scope: !41)
!52 = distinct !{!52, !53, !54, !55}
!53 = !DILocation(line: 10, column: 3, scope: !37)
!54 = !DILocation(line: 11, column: 16, scope: !37)
!55 = !{!"llvm.loop.mustprogress"}
!56 = !DILocation(line: 13, column: 18, scope: !28)
!57 = !DILocation(line: 13, column: 3, scope: !28)
!58 = !DILocation(line: 15, column: 1, scope: !28)
!59 = !DILocation(line: 14, column: 3, scope: !28, atomGroup: 8, atomRank: 1)
!60 = !DISubprogram(name: "printf", scope: !61, file: !61, line: 370, type: !62, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!61 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!62 = !DISubroutineType(types: !63)
!63 = !{!13, !64, null}
!64 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !65)
!65 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !66, size: 64)
!66 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
