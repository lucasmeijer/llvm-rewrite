; @source: tests/e2e/src/memory/static_local_volatile.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/static_local_volatile.c'
source_filename = "tests/e2e/src/memory/static_local_volatile.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0
@next_id.id = internal global i32 100, align 4, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !34
    #dbg_declare(ptr %2, !29, !DIExpression(), !35)
  store volatile i32 3, ptr %2, align 4, !dbg !36, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !38
    #dbg_declare(ptr %3, !31, !DIExpression(), !39)
  store i32 0, ptr %3, align 4, !dbg !40, !tbaa !37
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !41
    #dbg_declare(ptr %4, !32, !DIExpression(), !42)
  store i32 0, ptr %4, align 4, !dbg !43, !tbaa !37
  br label %5, !dbg !41

5:                                                ; preds = %17, %0
  %6 = load i32, ptr %4, align 4, !dbg !44, !tbaa !37
  %7 = icmp slt i32 %6, 5, !dbg !46
  br i1 %7, label %9, label %8, !dbg !47

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !48
  br label %20

9:                                                ; preds = %5
  %10 = load volatile i32, ptr %2, align 4, !dbg !49, !tbaa !37
  %11 = mul nsw i32 %10, 2, !dbg !51
  store volatile i32 %11, ptr %2, align 4, !dbg !52, !tbaa !37
  %12 = call i32 @next_id(), !dbg !53
  %13 = load volatile i32, ptr %2, align 4, !dbg !54, !tbaa !37
  %14 = add nsw i32 %12, %13, !dbg !55
  %15 = load i32, ptr %3, align 4, !dbg !56, !tbaa !37
  %16 = add nsw i32 %15, %14, !dbg !57
  store i32 %16, ptr %3, align 4, !dbg !58, !tbaa !37
  br label %17, !dbg !59

17:                                               ; preds = %9
  %18 = load i32, ptr %4, align 4, !dbg !60, !tbaa !37
  %19 = add nsw i32 %18, 1, !dbg !61
  store i32 %19, ptr %4, align 4, !dbg !62, !tbaa !37
  br label %5, !dbg !48, !llvm.loop !63

20:                                               ; preds = %8
  %21 = load i32, ptr %3, align 4, !dbg !67, !tbaa !37
  %22 = load volatile i32, ptr %2, align 4, !dbg !68, !tbaa !37
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %22), !dbg !69
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !70
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !70
  ret i32 0, !dbg !71
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @next_id() #0 !dbg !9 {
  %1 = load i32, ptr @next_id.id, align 4, !dbg !72, !tbaa !37
  %2 = add nsw i32 %1, 1, !dbg !73
  store i32 %2, ptr @next_id.id, align 4, !dbg !74, !tbaa !37
  ret i32 %1, !dbg !75
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !76 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/static_local_volatile.c", directory: ".", checksumkind: CSK_MD5, checksum: "e80251025af596413b7316ec0cf7eae1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "id", scope: !9, file: !2, line: 2, type: !12, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "next_id", scope: !2, file: !2, line: 2, type: !10, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !15, keyInstructions: true)
!10 = !DISubroutineType(types: !11)
!11 = !{!12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
!14 = !{!0}
!15 = !{!7}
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
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !10, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !28, keyInstructions: true)
!28 = !{!29, !31, !32}
!29 = !DILocalVariable(name: "v", scope: !27, file: !2, line: 4, type: !30)
!30 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !12)
!31 = !DILocalVariable(name: "s", scope: !27, file: !2, line: 5, type: !12)
!32 = !DILocalVariable(name: "i", scope: !33, file: !2, line: 6, type: !12)
!33 = distinct !DILexicalBlock(scope: !27, file: !2, line: 6, column: 3)
!34 = !DILocation(line: 4, column: 3, scope: !27)
!35 = !DILocation(line: 4, column: 16, scope: !27)
!36 = !DILocation(line: 4, column: 16, scope: !27, atomGroup: 1, atomRank: 1)
!37 = !{!24, !24, i64 0}
!38 = !DILocation(line: 5, column: 3, scope: !27)
!39 = !DILocation(line: 5, column: 7, scope: !27)
!40 = !DILocation(line: 5, column: 7, scope: !27, atomGroup: 2, atomRank: 1)
!41 = !DILocation(line: 6, column: 8, scope: !33)
!42 = !DILocation(line: 6, column: 12, scope: !33)
!43 = !DILocation(line: 6, column: 12, scope: !33, atomGroup: 3, atomRank: 1)
!44 = !DILocation(line: 6, column: 19, scope: !45)
!45 = distinct !DILexicalBlock(scope: !33, file: !2, line: 6, column: 3)
!46 = !DILocation(line: 6, column: 21, scope: !45, atomGroup: 4, atomRank: 1)
!47 = !DILocation(line: 6, column: 3, scope: !33, atomGroup: 5, atomRank: 1)
!48 = !DILocation(line: 6, column: 3, scope: !45)
!49 = !DILocation(line: 6, column: 37, scope: !50)
!50 = distinct !DILexicalBlock(scope: !45, file: !2, line: 6, column: 31)
!51 = !DILocation(line: 6, column: 39, scope: !50, atomGroup: 6, atomRank: 2)
!52 = !DILocation(line: 6, column: 35, scope: !50, atomGroup: 6, atomRank: 1)
!53 = !DILocation(line: 6, column: 49, scope: !50)
!54 = !DILocation(line: 6, column: 61, scope: !50)
!55 = !DILocation(line: 6, column: 59, scope: !50)
!56 = !DILocation(line: 6, column: 46, scope: !50)
!57 = !DILocation(line: 6, column: 46, scope: !50, atomGroup: 7, atomRank: 2)
!58 = !DILocation(line: 6, column: 46, scope: !50, atomGroup: 7, atomRank: 1)
!59 = !DILocation(line: 6, column: 64, scope: !50, atomGroup: 9, atomRank: 1)
!60 = !DILocation(line: 6, column: 27, scope: !45)
!61 = !DILocation(line: 6, column: 27, scope: !45, atomGroup: 8, atomRank: 2)
!62 = !DILocation(line: 6, column: 27, scope: !45, atomGroup: 8, atomRank: 1)
!63 = distinct !{!63, !64, !65, !66}
!64 = !DILocation(line: 6, column: 3, scope: !33)
!65 = !DILocation(line: 6, column: 64, scope: !33)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 7, column: 21, scope: !27)
!68 = !DILocation(line: 7, column: 24, scope: !27)
!69 = !DILocation(line: 7, column: 3, scope: !27)
!70 = !DILocation(line: 9, column: 1, scope: !27)
!71 = !DILocation(line: 8, column: 3, scope: !27, atomGroup: 11, atomRank: 1)
!72 = !DILocation(line: 2, column: 58, scope: !9, atomGroup: 1, atomRank: 2)
!73 = !DILocation(line: 2, column: 58, scope: !9, atomGroup: 2, atomRank: 2)
!74 = !DILocation(line: 2, column: 58, scope: !9, atomGroup: 2, atomRank: 1)
!75 = !DILocation(line: 2, column: 49, scope: !9, atomGroup: 1, atomRank: 1)
!76 = !DISubprogram(name: "printf", scope: !77, file: !77, line: 370, type: !78, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!77 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!78 = !DISubroutineType(types: !79)
!79 = !{!12, !80, null}
!80 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !81)
!81 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !82, size: 64)
!82 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
