; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [14 x i8] c"bs0  = %d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !20 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !33
    #dbg_declare(ptr %4, !27, !DIExpression(), !34)
  store ptr %1, ptr %5, align 8, !tbaa !35
    #dbg_declare(ptr %5, !28, !DIExpression(), !39)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !40
    #dbg_declare(ptr %6, !29, !DIExpression(), !41)
  store i8 -1, ptr %6, align 1, !dbg !42, !tbaa !43
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !44
    #dbg_declare(ptr %7, !31, !DIExpression(), !45)
  store i8 -1, ptr %7, align 1, !dbg !46, !tbaa !43
  %8 = load i8, ptr %6, align 1, !dbg !47, !tbaa !43
  %9 = sext i8 %8 to i32, !dbg !47
  %10 = load i8, ptr %7, align 1, !dbg !48, !tbaa !43
  %11 = zext i8 %10 to i32, !dbg !48
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9, i32 noundef %11), !dbg !49
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !50
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !50
  ret i32 0, !dbg !51
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !52 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest1.c", directory: ".", checksumkind: CSK_MD5, checksum: "ed91439d2dfe19051d970266f71e6535")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 4, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !23, !24}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!26 = !{!27, !28, !29, !31}
!27 = !DILocalVariable(name: "argc", arg: 1, scope: !20, file: !2, line: 4, type: !23)
!28 = !DILocalVariable(name: "argv", arg: 2, scope: !20, file: !2, line: 4, type: !24)
!29 = !DILocalVariable(name: "c0", scope: !20, file: !2, line: 6, type: !30)
!30 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!31 = !DILocalVariable(name: "c1", scope: !20, file: !2, line: 7, type: !32)
!32 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!33 = !{!17, !17, i64 0}
!34 = !DILocation(line: 4, column: 10, scope: !20)
!35 = !{!36, !36, i64 0}
!36 = !{!"p2 omnipotent char", !37, i64 0}
!37 = !{!"any p2 pointer", !38, i64 0}
!38 = !{!"any pointer", !18, i64 0}
!39 = !DILocation(line: 4, column: 23, scope: !20)
!40 = !DILocation(line: 6, column: 3, scope: !20)
!41 = !DILocation(line: 6, column: 15, scope: !20)
!42 = !DILocation(line: 6, column: 15, scope: !20, atomGroup: 1, atomRank: 1)
!43 = !{!18, !18, i64 0}
!44 = !DILocation(line: 7, column: 3, scope: !20)
!45 = !DILocation(line: 7, column: 17, scope: !20)
!46 = !DILocation(line: 7, column: 17, scope: !20, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 8, column: 28, scope: !20)
!48 = !DILocation(line: 8, column: 32, scope: !20)
!49 = !DILocation(line: 8, column: 3, scope: !20)
!50 = !DILocation(line: 10, column: 1, scope: !20)
!51 = !DILocation(line: 9, column: 3, scope: !20, atomGroup: 4, atomRank: 1)
!52 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !53, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!53 = !DISubroutineType(types: !54)
!54 = !{!23, !55, null}
!55 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !56, size: 64)
!56 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
