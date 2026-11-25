; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.sometimes.1 = type { i16, i16, i16, i16 }
%struct.sometimes = type { i32, i32 }
%struct.sometimes.0 = type { i8 }

@Y = dso_local global %struct.sometimes.1 zeroinitializer, align 2, !dbg !0
@.str = private unnamed_addr constant [14 x i8] c"Result is %d\0A\00", align 1, !dbg !5

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca %struct.sometimes, align 4
  %4 = alloca %struct.sometimes.0, align 1
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !47
    #dbg_declare(ptr %2, !34, !DIExpression(), !48)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !49
    #dbg_declare(ptr %3, !39, !DIExpression(), !50)
  %5 = getelementptr inbounds nuw %struct.sometimes, ptr %3, i32 0, i32 0, !dbg !51
  store i32 1, ptr %5, align 4, !dbg !52, !tbaa !53
  %6 = getelementptr inbounds nuw %struct.sometimes, ptr %3, i32 0, i32 0, !dbg !55
  %7 = load i32, ptr %6, align 4, !dbg !56, !tbaa !53
  store i32 %7, ptr %2, align 4, !dbg !57, !tbaa !58
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !59
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !60
    #dbg_declare(ptr %4, !45, !DIExpression(), !61)
  %8 = getelementptr inbounds nuw %struct.sometimes.0, ptr %4, i32 0, i32 0, !dbg !62
  store i8 -1, ptr %8, align 1, !dbg !63, !tbaa !64
  %9 = getelementptr inbounds nuw %struct.sometimes.0, ptr %4, i32 0, i32 0, !dbg !66
  %10 = load i8, ptr %9, align 1, !dbg !66, !tbaa !64
  %11 = sext i8 %10 to i32, !dbg !67
  %12 = load i32, ptr %2, align 4, !dbg !68, !tbaa !58
  %13 = add nsw i32 %12, %11, !dbg !69
  store i32 %13, ptr %2, align 4, !dbg !70, !tbaa !58
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !71
  %14 = load i16, ptr @Y, align 2, !dbg !72, !tbaa !73
  %15 = sext i16 %14 to i32, !dbg !76
  %16 = load i32, ptr %2, align 4, !dbg !77, !tbaa !58
  %17 = add nsw i32 %16, %15, !dbg !78
  store i32 %17, ptr %2, align 4, !dbg !79, !tbaa !58
  %18 = load i32, ptr %2, align 4, !dbg !80, !tbaa !58
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18), !dbg !81
  %20 = load i32, ptr %2, align 4, !dbg !82, !tbaa !58
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !83
  ret i32 %20, !dbg !84
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !85 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!18, !19, !20, !21, !22}
!llvm.ident = !{!23}
!llvm.errno.tbaa = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Y", scope: !2, file: !3, line: 6, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/2003-05-22-LocalTypeTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "0300850a8a9c15d67f09cc826def6b73")
!4 = !{!5, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 112, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 14)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sometimes", file: !3, line: 3, size: 64, elements: !12)
!12 = !{!13, !15, !16, !17}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "offset", scope: !11, file: !3, line: 4, baseType: !14, size: 16)
!14 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!15 = !DIDerivedType(tag: DW_TAG_member, name: "bit", scope: !11, file: !3, line: 4, baseType: !14, size: 16, offset: 16)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "live_length", scope: !11, file: !3, line: 5, baseType: !14, size: 16, offset: 32)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "calls_crossed", scope: !11, file: !3, line: 5, baseType: !14, size: 16, offset: 48)
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = !{!25, !26, i64 0}
!25 = !{!"__libc_errno", !26, i64 0}
!26 = !{!"int", !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C/C++ TBAA"}
!29 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 8, type: !30, scopeLine: 8, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !33, keyInstructions: true)
!30 = !DISubroutineType(types: !31)
!31 = !{!32}
!32 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!33 = !{!34, !35, !39, !41, !45}
!34 = !DILocalVariable(name: "X", scope: !29, file: !3, line: 9, type: !32)
!35 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sometimes", scope: !29, file: !3, line: 11, size: 64, elements: !36)
!36 = !{!37, !38}
!37 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !35, file: !3, line: 11, baseType: !32, size: 32)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !35, file: !3, line: 11, baseType: !32, size: 32, offset: 32)
!39 = !DILocalVariable(name: "S", scope: !40, file: !3, line: 11, type: !35)
!40 = distinct !DILexicalBlock(scope: !29, file: !3, line: 10, column: 3)
!41 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sometimes", scope: !29, file: !3, line: 16, size: 8, elements: !42)
!42 = !{!43}
!43 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !41, file: !3, line: 16, baseType: !44, size: 8)
!44 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!45 = !DILocalVariable(name: "S", scope: !46, file: !3, line: 16, type: !41)
!46 = distinct !DILexicalBlock(scope: !29, file: !3, line: 15, column: 3)
!47 = !DILocation(line: 9, column: 3, scope: !29)
!48 = !DILocation(line: 9, column: 7, scope: !29)
!49 = !DILocation(line: 11, column: 5, scope: !40)
!50 = !DILocation(line: 11, column: 36, scope: !40)
!51 = !DILocation(line: 12, column: 7, scope: !40)
!52 = !DILocation(line: 12, column: 9, scope: !40, atomGroup: 1, atomRank: 1)
!53 = !{!54, !26, i64 0}
!54 = !{!"sometimes", !26, i64 0, !26, i64 4}
!55 = !DILocation(line: 13, column: 11, scope: !40)
!56 = !DILocation(line: 13, column: 11, scope: !40, atomGroup: 2, atomRank: 2)
!57 = !DILocation(line: 13, column: 7, scope: !40, atomGroup: 2, atomRank: 1)
!58 = !{!26, !26, i64 0}
!59 = !DILocation(line: 14, column: 3, scope: !29)
!60 = !DILocation(line: 16, column: 5, scope: !46)
!61 = !DILocation(line: 16, column: 41, scope: !46)
!62 = !DILocation(line: 17, column: 7, scope: !46)
!63 = !DILocation(line: 17, column: 9, scope: !46, atomGroup: 3, atomRank: 1)
!64 = !{!65, !27, i64 0}
!65 = !{!"sometimes", !27, i64 0}
!66 = !DILocation(line: 18, column: 12, scope: !46)
!67 = !DILocation(line: 18, column: 10, scope: !46)
!68 = !DILocation(line: 18, column: 7, scope: !46)
!69 = !DILocation(line: 18, column: 7, scope: !46, atomGroup: 4, atomRank: 2)
!70 = !DILocation(line: 18, column: 7, scope: !46, atomGroup: 4, atomRank: 1)
!71 = !DILocation(line: 19, column: 3, scope: !29)
!72 = !DILocation(line: 20, column: 10, scope: !29)
!73 = !{!74, !75, i64 0}
!74 = !{!"sometimes", !75, i64 0, !75, i64 2, !75, i64 4, !75, i64 6}
!75 = !{!"short", !27, i64 0}
!76 = !DILocation(line: 20, column: 8, scope: !29)
!77 = !DILocation(line: 20, column: 5, scope: !29)
!78 = !DILocation(line: 20, column: 5, scope: !29, atomGroup: 5, atomRank: 2)
!79 = !DILocation(line: 20, column: 5, scope: !29, atomGroup: 5, atomRank: 1)
!80 = !DILocation(line: 22, column: 28, scope: !29)
!81 = !DILocation(line: 22, column: 3, scope: !29)
!82 = !DILocation(line: 23, column: 10, scope: !29, atomGroup: 7, atomRank: 2)
!83 = !DILocation(line: 24, column: 1, scope: !29)
!84 = !DILocation(line: 23, column: 3, scope: !29, atomGroup: 7, atomRank: 1)
!85 = !DISubprogram(name: "printf", scope: !86, file: !86, line: 370, type: !87, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!86 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!87 = !DISubroutineType(types: !88)
!88 = !{!32, !89, null}
!89 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !90)
!90 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !91, size: 64)
!91 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
