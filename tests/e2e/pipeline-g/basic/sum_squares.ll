; @source: tests/e2e/src/basic/sum_squares.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/basic/sum_squares.c'
source_filename = "tests/e2e/src/basic/sum_squares.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !28
    #dbg_declare(ptr %2, !25, !DIExpression(), !29)
  store i32 0, ptr %2, align 4, !dbg !30, !tbaa !31
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !32
    #dbg_declare(ptr %3, !26, !DIExpression(), !33)
  store i32 0, ptr %3, align 4, !dbg !34, !tbaa !31
  br label %4, !dbg !32

4:                                                ; preds = %13, %0
  %5 = load i32, ptr %3, align 4, !dbg !35, !tbaa !31
  %6 = icmp slt i32 %5, 10, !dbg !37
  br i1 %6, label %8, label %7, !dbg !38

7:                                                ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !39
  br label %16

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !dbg !40, !tbaa !31
  %10 = call i32 @square(i32 noundef %9), !dbg !41
  %11 = load i32, ptr %2, align 4, !dbg !42, !tbaa !31
  %12 = add nsw i32 %11, %10, !dbg !43
  store i32 %12, ptr %2, align 4, !dbg !44, !tbaa !31
  br label %13, !dbg !45

13:                                               ; preds = %8
  %14 = load i32, ptr %3, align 4, !dbg !46, !tbaa !31
  %15 = add nsw i32 %14, 1, !dbg !47
  store i32 %15, ptr %3, align 4, !dbg !48, !tbaa !31
  br label %4, !dbg !39, !llvm.loop !49

16:                                               ; preds = %7
  %17 = load i32, ptr %2, align 4, !dbg !53, !tbaa !31
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %17), !dbg !54
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !55
  ret i32 0, !dbg !56
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @square(i32 noundef %0) #0 !dbg !57 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !31
    #dbg_declare(ptr %2, !61, !DIExpression(), !62)
  %3 = load i32, ptr %2, align 4, !dbg !63, !tbaa !31
  %4 = load i32, ptr %2, align 4, !dbg !64, !tbaa !31
  %5 = mul nsw i32 %3, %4, !dbg !65
  ret i32 %5, !dbg !66
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !67 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/basic/sum_squares.c", directory: ".", checksumkind: CSK_MD5, checksum: "5e615d27bbca50851143c0f4668424ca")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !26}
!25 = !DILocalVariable(name: "sum", scope: !20, file: !2, line: 6, type: !23)
!26 = !DILocalVariable(name: "i", scope: !27, file: !2, line: 7, type: !23)
!27 = distinct !DILexicalBlock(scope: !20, file: !2, line: 7, column: 3)
!28 = !DILocation(line: 6, column: 3, scope: !20)
!29 = !DILocation(line: 6, column: 7, scope: !20)
!30 = !DILocation(line: 6, column: 7, scope: !20, atomGroup: 1, atomRank: 1)
!31 = !{!17, !17, i64 0}
!32 = !DILocation(line: 7, column: 8, scope: !27)
!33 = !DILocation(line: 7, column: 12, scope: !27)
!34 = !DILocation(line: 7, column: 12, scope: !27, atomGroup: 2, atomRank: 1)
!35 = !DILocation(line: 7, column: 19, scope: !36)
!36 = distinct !DILexicalBlock(scope: !27, file: !2, line: 7, column: 3)
!37 = !DILocation(line: 7, column: 21, scope: !36, atomGroup: 3, atomRank: 1)
!38 = !DILocation(line: 7, column: 3, scope: !27, atomGroup: 4, atomRank: 1)
!39 = !DILocation(line: 7, column: 3, scope: !36)
!40 = !DILocation(line: 8, column: 19, scope: !36)
!41 = !DILocation(line: 8, column: 12, scope: !36)
!42 = !DILocation(line: 8, column: 9, scope: !36)
!43 = !DILocation(line: 8, column: 9, scope: !36, atomGroup: 5, atomRank: 2)
!44 = !DILocation(line: 8, column: 9, scope: !36, atomGroup: 5, atomRank: 1)
!45 = !DILocation(line: 8, column: 5, scope: !36, atomGroup: 7, atomRank: 1)
!46 = !DILocation(line: 7, column: 28, scope: !36)
!47 = !DILocation(line: 7, column: 28, scope: !36, atomGroup: 6, atomRank: 2)
!48 = !DILocation(line: 7, column: 28, scope: !36, atomGroup: 6, atomRank: 1)
!49 = distinct !{!49, !50, !51, !52}
!50 = !DILocation(line: 7, column: 3, scope: !27)
!51 = !DILocation(line: 8, column: 20, scope: !27)
!52 = !{!"llvm.loop.mustprogress"}
!53 = !DILocation(line: 9, column: 18, scope: !20)
!54 = !DILocation(line: 9, column: 3, scope: !20)
!55 = !DILocation(line: 11, column: 1, scope: !20)
!56 = !DILocation(line: 10, column: 3, scope: !20, atomGroup: 9, atomRank: 1)
!57 = distinct !DISubprogram(name: "square", scope: !2, file: !2, line: 3, type: !58, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !60, keyInstructions: true)
!58 = !DISubroutineType(types: !59)
!59 = !{!23, !23}
!60 = !{!61}
!61 = !DILocalVariable(name: "x", arg: 1, scope: !57, file: !2, line: 3, type: !23)
!62 = !DILocation(line: 3, column: 23, scope: !57)
!63 = !DILocation(line: 3, column: 35, scope: !57)
!64 = !DILocation(line: 3, column: 39, scope: !57)
!65 = !DILocation(line: 3, column: 37, scope: !57, atomGroup: 1, atomRank: 2)
!66 = !DILocation(line: 3, column: 28, scope: !57, atomGroup: 1, atomRank: 1)
!67 = !DISubprogram(name: "printf", scope: !68, file: !68, line: 370, type: !69, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!68 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!69 = !DISubroutineType(types: !70)
!70 = !{!23, !71, null}
!71 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !72)
!72 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !73, size: 64)
!73 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
