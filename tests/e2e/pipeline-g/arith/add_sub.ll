; @source: tests/e2e/src/arith/add_sub.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/add_sub.c'
source_filename = "tests/e2e/src/arith/add_sub.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !13 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #2, !dbg !22
    #dbg_declare(ptr %2, !18, !DIExpression(), !23)
  store i32 100, ptr %2, align 4, !dbg !24, !tbaa !25
  call void @llvm.lifetime.start.p0(ptr %3) #2, !dbg !22
    #dbg_declare(ptr %3, !19, !DIExpression(), !26)
  store i32 58, ptr %3, align 4, !dbg !27, !tbaa !25
  call void @llvm.lifetime.start.p0(ptr %4) #2, !dbg !22
    #dbg_declare(ptr %4, !20, !DIExpression(), !28)
  store i32 -7, ptr %4, align 4, !dbg !29, !tbaa !25
  call void @llvm.lifetime.start.p0(ptr %5) #2, !dbg !30
    #dbg_declare(ptr %5, !21, !DIExpression(), !31)
  %6 = load i32, ptr %2, align 4, !dbg !32, !tbaa !25
  %7 = load i32, ptr %3, align 4, !dbg !33, !tbaa !25
  %8 = sub nsw i32 %6, %7, !dbg !34
  %9 = load i32, ptr %4, align 4, !dbg !35, !tbaa !25
  %10 = add nsw i32 %8, %9, !dbg !36
  store i32 %10, ptr %5, align 4, !dbg !37, !tbaa !25
  %11 = load i32, ptr %5, align 4, !dbg !38, !tbaa !25
  %12 = load i32, ptr %2, align 4, !dbg !39, !tbaa !25
  %13 = load i32, ptr %3, align 4, !dbg !40, !tbaa !25
  %14 = add nsw i32 %12, %13, !dbg !41
  %15 = sdiv i32 %14, 2, !dbg !42
  %16 = add nsw i32 %11, %15, !dbg !43
  store i32 %16, ptr %5, align 4, !dbg !44, !tbaa !25
  %17 = load i32, ptr %5, align 4, !dbg !45, !tbaa !25
  %18 = sub nsw i32 %17, 100, !dbg !46
  call void @llvm.lifetime.end.p0(ptr %5) #2, !dbg !47
  call void @llvm.lifetime.end.p0(ptr %4) #2, !dbg !47
  call void @llvm.lifetime.end.p0(ptr %3) #2, !dbg !47
  call void @llvm.lifetime.end.p0(ptr %2) #2, !dbg !47
  ret i32 %18, !dbg !48
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/arith/add_sub.c", directory: ".", checksumkind: CSK_MD5, checksum: "56031f9fdcad9a3db5bcbbd14ce942f4")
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
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 1, type: !14, scopeLine: 1, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18, !19, !20, !21}
!18 = !DILocalVariable(name: "a", scope: !13, file: !1, line: 2, type: !16)
!19 = !DILocalVariable(name: "b", scope: !13, file: !1, line: 2, type: !16)
!20 = !DILocalVariable(name: "c", scope: !13, file: !1, line: 2, type: !16)
!21 = !DILocalVariable(name: "r", scope: !13, file: !1, line: 3, type: !16)
!22 = !DILocation(line: 2, column: 3, scope: !13)
!23 = !DILocation(line: 2, column: 7, scope: !13)
!24 = !DILocation(line: 2, column: 7, scope: !13, atomGroup: 1, atomRank: 1)
!25 = !{!10, !10, i64 0}
!26 = !DILocation(line: 2, column: 16, scope: !13)
!27 = !DILocation(line: 2, column: 16, scope: !13, atomGroup: 2, atomRank: 1)
!28 = !DILocation(line: 2, column: 24, scope: !13)
!29 = !DILocation(line: 2, column: 24, scope: !13, atomGroup: 3, atomRank: 1)
!30 = !DILocation(line: 3, column: 3, scope: !13)
!31 = !DILocation(line: 3, column: 7, scope: !13)
!32 = !DILocation(line: 3, column: 11, scope: !13)
!33 = !DILocation(line: 3, column: 15, scope: !13)
!34 = !DILocation(line: 3, column: 13, scope: !13)
!35 = !DILocation(line: 3, column: 19, scope: !13)
!36 = !DILocation(line: 3, column: 17, scope: !13, atomGroup: 4, atomRank: 2)
!37 = !DILocation(line: 3, column: 7, scope: !13, atomGroup: 4, atomRank: 1)
!38 = !DILocation(line: 4, column: 7, scope: !13)
!39 = !DILocation(line: 4, column: 12, scope: !13)
!40 = !DILocation(line: 4, column: 16, scope: !13)
!41 = !DILocation(line: 4, column: 14, scope: !13)
!42 = !DILocation(line: 4, column: 19, scope: !13)
!43 = !DILocation(line: 4, column: 9, scope: !13, atomGroup: 5, atomRank: 2)
!44 = !DILocation(line: 4, column: 5, scope: !13, atomGroup: 5, atomRank: 1)
!45 = !DILocation(line: 5, column: 10, scope: !13)
!46 = !DILocation(line: 5, column: 12, scope: !13, atomGroup: 7, atomRank: 2)
!47 = !DILocation(line: 6, column: 1, scope: !13)
!48 = !DILocation(line: 5, column: 3, scope: !13, atomGroup: 7, atomRank: 1)
