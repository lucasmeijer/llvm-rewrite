; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !13 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !26
    #dbg_declare(ptr %4, !21, !DIExpression(), !27)
  store ptr %1, ptr %5, align 8, !tbaa !28
    #dbg_declare(ptr %5, !22, !DIExpression(), !32)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !33
    #dbg_declare(ptr %6, !23, !DIExpression(), !34)
  store i32 40, ptr %6, align 4, !dbg !35, !tbaa !26
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !36
    #dbg_declare(ptr %7, !24, !DIExpression(), !37)
  store i32 8, ptr %7, align 4, !dbg !38, !tbaa !26
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !39
    #dbg_declare(ptr %8, !25, !DIExpression(), !40)
  store i32 32, ptr %8, align 4, !dbg !41, !tbaa !26
  %9 = load i32, ptr %6, align 4, !dbg !42, !tbaa !26
  %10 = icmp ne i32 %9, 40, !dbg !44
  br i1 %10, label %11, label %12, !dbg !45

11:                                               ; preds = %2
  call void @abort() #4, !dbg !46
  unreachable, !dbg !46

12:                                               ; preds = %2
  %13 = load i32, ptr %7, align 4, !dbg !47, !tbaa !26
  %14 = icmp ne i32 %13, 8, !dbg !49
  br i1 %14, label %15, label %16, !dbg !50

15:                                               ; preds = %12
  call void @abort() #4, !dbg !51
  unreachable, !dbg !51

16:                                               ; preds = %12
  %17 = load i32, ptr %8, align 4, !dbg !52, !tbaa !26
  %18 = icmp ne i32 %17, 32, !dbg !54
  br i1 %18, label %19, label %20, !dbg !55

19:                                               ; preds = %16
  call void @abort() #4, !dbg !56
  unreachable, !dbg !56

20:                                               ; preds = %16
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !57
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !57
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !57
  ret i32 0, !dbg !58
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: noreturn nounwind
declare void @abort() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }
attributes #4 = { noreturn nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct-bitfield-1.c", directory: ".", checksumkind: CSK_MD5, checksum: "53f77652ed94b3a02a5da47de753737b")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 22, type: !14, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !20, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16, !17}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !18, size: 64)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!19 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!20 = !{!21, !22, !23, !24, !25}
!21 = !DILocalVariable(name: "argc", arg: 1, scope: !13, file: !1, line: 22, type: !16)
!22 = !DILocalVariable(name: "argv", arg: 2, scope: !13, file: !1, line: 22, type: !17)
!23 = !DILocalVariable(name: "sizeof_packoddity", scope: !13, file: !1, line: 25, type: !16)
!24 = !DILocalVariable(name: "offsetof_foo", scope: !13, file: !1, line: 26, type: !16)
!25 = !DILocalVariable(name: "offsetof_pv2", scope: !13, file: !1, line: 27, type: !16)
!26 = !{!10, !10, i64 0}
!27 = !DILocation(line: 22, column: 14, scope: !13)
!28 = !{!29, !29, i64 0}
!29 = !{!"p2 omnipotent char", !30, i64 0}
!30 = !{!"any p2 pointer", !31, i64 0}
!31 = !{!"any pointer", !11, i64 0}
!32 = !DILocation(line: 22, column: 26, scope: !13)
!33 = !DILocation(line: 25, column: 2, scope: !13)
!34 = !DILocation(line: 25, column: 6, scope: !13)
!35 = !DILocation(line: 25, column: 6, scope: !13, atomGroup: 1, atomRank: 1)
!36 = !DILocation(line: 26, column: 2, scope: !13)
!37 = !DILocation(line: 26, column: 6, scope: !13)
!38 = !DILocation(line: 26, column: 6, scope: !13, atomGroup: 2, atomRank: 1)
!39 = !DILocation(line: 27, column: 2, scope: !13)
!40 = !DILocation(line: 27, column: 6, scope: !13)
!41 = !DILocation(line: 27, column: 6, scope: !13, atomGroup: 3, atomRank: 1)
!42 = !DILocation(line: 28, column: 13, scope: !43)
!43 = distinct !DILexicalBlock(scope: !13, file: !1, line: 28, column: 13)
!44 = !DILocation(line: 28, column: 31, scope: !43, atomGroup: 4, atomRank: 2)
!45 = !DILocation(line: 28, column: 31, scope: !43, atomGroup: 4, atomRank: 1)
!46 = !DILocation(line: 29, column: 10, scope: !43)
!47 = !DILocation(line: 30, column: 13, scope: !48)
!48 = distinct !DILexicalBlock(scope: !13, file: !1, line: 30, column: 13)
!49 = !DILocation(line: 30, column: 26, scope: !48, atomGroup: 5, atomRank: 2)
!50 = !DILocation(line: 30, column: 26, scope: !48, atomGroup: 5, atomRank: 1)
!51 = !DILocation(line: 31, column: 11, scope: !48)
!52 = !DILocation(line: 32, column: 13, scope: !53)
!53 = distinct !DILexicalBlock(scope: !13, file: !1, line: 32, column: 13)
!54 = !DILocation(line: 32, column: 26, scope: !53, atomGroup: 6, atomRank: 2)
!55 = !DILocation(line: 32, column: 26, scope: !53, atomGroup: 6, atomRank: 1)
!56 = !DILocation(line: 33, column: 11, scope: !53)
!57 = !DILocation(line: 35, column: 1, scope: !13)
!58 = !DILocation(line: 34, column: 2, scope: !13, atomGroup: 8, atomRank: 1)
