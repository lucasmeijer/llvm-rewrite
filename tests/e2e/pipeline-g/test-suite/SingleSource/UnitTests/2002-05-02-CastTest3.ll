; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"s1   = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"us2  = %u\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !24 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !36
    #dbg_declare(ptr %4, !31, !DIExpression(), !37)
  store ptr %1, ptr %5, align 8, !tbaa !38
    #dbg_declare(ptr %5, !32, !DIExpression(), !42)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !43
    #dbg_declare(ptr %6, !33, !DIExpression(), !44)
  %8 = load i32, ptr %4, align 4, !dbg !45, !tbaa !36
  %9 = icmp sge i32 %8, 3, !dbg !46
  br i1 %9, label %10, label %12, !dbg !47

10:                                               ; preds = %2
  %11 = load i32, ptr %4, align 4, !dbg !48, !tbaa !36
  br label %13, !dbg !49

12:                                               ; preds = %2
  br label %13, !dbg !49

13:                                               ; preds = %12, %10
  %14 = phi i32 [ %11, %10 ], [ -769, %12 ], !dbg !50
  %15 = trunc i32 %14 to i16, !dbg !51
  store i16 %15, ptr %6, align 2, !dbg !52, !tbaa !53
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !55
    #dbg_declare(ptr %7, !35, !DIExpression(), !56)
  %16 = load i16, ptr %6, align 2, !dbg !57, !tbaa !53
  store i16 %16, ptr %7, align 2, !dbg !58, !tbaa !53
  %17 = load i16, ptr %6, align 2, !dbg !59, !tbaa !53
  %18 = sext i16 %17 to i32, !dbg !59
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18), !dbg !60
  %20 = load i16, ptr %7, align 2, !dbg !61, !tbaa !53
  %21 = zext i16 %20 to i32, !dbg !61
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21), !dbg !62
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !63
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !63
  ret i32 0, !dbg !64
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !65 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!13, !14, !15, !16, !17}
!llvm.ident = !{!18}
!llvm.errno.tbaa = !{!19}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest3.c", directory: ".", checksumkind: CSK_MD5, checksum: "5ef8987b61bbfa409ed17c1e689d597f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11}
!11 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!12 = !{!0, !7}
!13 = !{i32 7, !"Dwarf Version", i32 5}
!14 = !{i32 2, !"Debug Info Version", i32 3}
!15 = !{i32 8, !"PIC Level", i32 2}
!16 = !{i32 7, !"PIE Level", i32 2}
!17 = !{i32 7, !"uwtable", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = !{!20, !21, i64 0}
!20 = !{!"__libc_errno", !21, i64 0}
!21 = !{!"int", !22, i64 0}
!22 = !{!"omnipotent char", !23, i64 0}
!23 = !{!"Simple C/C++ TBAA"}
!24 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !25, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !30, keyInstructions: true)
!25 = !DISubroutineType(types: !26)
!26 = !{!27, !27, !28}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !29, size: 64)
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!30 = !{!31, !32, !33, !35}
!31 = !DILocalVariable(name: "argc", arg: 1, scope: !24, file: !2, line: 3, type: !27)
!32 = !DILocalVariable(name: "argv", arg: 2, scope: !24, file: !2, line: 3, type: !28)
!33 = !DILocalVariable(name: "s1", scope: !24, file: !2, line: 4, type: !34)
!34 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!35 = !DILocalVariable(name: "us2", scope: !24, file: !2, line: 6, type: !11)
!36 = !{!21, !21, i64 0}
!37 = !DILocation(line: 3, column: 14, scope: !24)
!38 = !{!39, !39, i64 0}
!39 = !{!"p2 omnipotent char", !40, i64 0}
!40 = !{!"any p2 pointer", !41, i64 0}
!41 = !{!"any pointer", !22, i64 0}
!42 = !DILocation(line: 3, column: 27, scope: !24)
!43 = !DILocation(line: 4, column: 3, scope: !24)
!44 = !DILocation(line: 4, column: 9, scope: !24)
!45 = !DILocation(line: 4, column: 15, scope: !24)
!46 = !DILocation(line: 4, column: 20, scope: !24, atomGroup: 2, atomRank: 2)
!47 = !DILocation(line: 4, column: 14, scope: !24, atomGroup: 2, atomRank: 1)
!48 = !DILocation(line: 4, column: 27, scope: !24)
!49 = !DILocation(line: 4, column: 14, scope: !24)
!50 = !DILocation(line: 4, column: 14, scope: !24, atomGroup: 1, atomRank: 3)
!51 = !DILocation(line: 4, column: 14, scope: !24, atomGroup: 1, atomRank: 2)
!52 = !DILocation(line: 4, column: 9, scope: !24, atomGroup: 1, atomRank: 1)
!53 = !{!54, !54, i64 0}
!54 = !{!"short", !22, i64 0}
!55 = !DILocation(line: 6, column: 3, scope: !24)
!56 = !DILocation(line: 6, column: 18, scope: !24)
!57 = !DILocation(line: 6, column: 41, scope: !24, atomGroup: 3, atomRank: 2)
!58 = !DILocation(line: 6, column: 18, scope: !24, atomGroup: 3, atomRank: 1)
!59 = !DILocation(line: 8, column: 27, scope: !24)
!60 = !DILocation(line: 8, column: 3, scope: !24)
!61 = !DILocation(line: 9, column: 27, scope: !24)
!62 = !DILocation(line: 9, column: 3, scope: !24)
!63 = !DILocation(line: 11, column: 1, scope: !24)
!64 = !DILocation(line: 10, column: 3, scope: !24, atomGroup: 5, atomRank: 1)
!65 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !66, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!66 = !DISubroutineType(types: !67)
!67 = !{!27, !68, null}
!68 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !69, size: 64)
!69 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
