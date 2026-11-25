; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.List = type { ptr, i32 }

@Node0 = dso_local global { ptr, i32, [4 x i8] } { ptr null, i32 5, [4 x i8] zeroinitializer }, align 8, !dbg !0
@Node1 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node0, i32 4, [4 x i8] zeroinitializer }, align 8, !dbg !5
@Node2 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node1, i32 3, [4 x i8] zeroinitializer }, align 8, !dbg !14
@Node3 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node2, i32 2, [4 x i8] zeroinitializer }, align 8, !dbg !16
@Node4 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node3, i32 1, [4 x i8] zeroinitializer }, align 8, !dbg !18
@Node5 = dso_local global { ptr, i32, [4 x i8] } { ptr @Node4, i32 0, [4 x i8] zeroinitializer }, align 8, !dbg !20
@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !22

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !39 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !46
    #dbg_declare(ptr %2, !43, !DIExpression(), !47)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !46
    #dbg_declare(ptr %3, !45, !DIExpression(), !48)
  store ptr null, ptr %2, align 8, !dbg !49, !tbaa !51
  store ptr @Node5, ptr %3, align 8, !dbg !54, !tbaa !51
  br label %4, !dbg !55

4:                                                ; preds = %21, %0
  %5 = load ptr, ptr %3, align 8, !dbg !56, !tbaa !51
  %6 = icmp ne ptr %5, null, !dbg !58
  br i1 %6, label %7, label %26, !dbg !59

7:                                                ; preds = %4
  %8 = load ptr, ptr %3, align 8, !dbg !60, !tbaa !51
  %9 = getelementptr inbounds nuw %struct.List, ptr %8, i32 0, i32 1, !dbg !62
  %10 = load i32, ptr %9, align 8, !dbg !62, !tbaa !63
  %11 = load ptr, ptr %2, align 8, !dbg !65, !tbaa !51
  %12 = icmp ne ptr %11, null, !dbg !66
  br i1 %12, label %13, label %17, !dbg !67

13:                                               ; preds = %7
  %14 = load ptr, ptr %2, align 8, !dbg !68, !tbaa !51
  %15 = getelementptr inbounds nuw %struct.List, ptr %14, i32 0, i32 1, !dbg !69
  %16 = load i32, ptr %15, align 8, !dbg !69, !tbaa !63
  br label %18, !dbg !65

17:                                               ; preds = %7
  br label %18, !dbg !65

18:                                               ; preds = %17, %13
  %19 = phi i32 [ %16, %13 ], [ -1, %17 ], !dbg !65
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %10, i32 noundef %19), !dbg !70
  br label %21, !dbg !71

21:                                               ; preds = %18
  %22 = load ptr, ptr %3, align 8, !dbg !72, !tbaa !51
  store ptr %22, ptr %2, align 8, !dbg !73, !tbaa !51
  %23 = load ptr, ptr %3, align 8, !dbg !74, !tbaa !51
  %24 = getelementptr inbounds nuw %struct.List, ptr %23, i32 0, i32 0, !dbg !75
  %25 = load ptr, ptr %24, align 8, !dbg !76, !tbaa !77
  store ptr %25, ptr %3, align 8, !dbg !78, !tbaa !51
  br label %4, !dbg !79, !llvm.loop !80

26:                                               ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !84
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !84
  ret i32 0, !dbg !85
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !86 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!28, !29, !30, !31, !32}
!llvm.ident = !{!33}
!llvm.errno.tbaa = !{!34}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "Node0", scope: !2, file: !3, line: 8, type: !7, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-02-DependentPHI.c", directory: ".", checksumkind: CSK_MD5, checksum: "379089e3a16c1e49f34c525fe2f73b1d")
!4 = !{!0, !5, !14, !16, !18, !20, !22}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(name: "Node1", scope: !2, file: !3, line: 9, type: !7, isLocal: false, isDefinition: true)
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "List", file: !3, line: 6, baseType: !8)
!8 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "List", file: !3, line: 3, size: 128, elements: !9)
!9 = !{!10, !12}
!10 = !DIDerivedType(tag: DW_TAG_member, name: "Next", scope: !8, file: !3, line: 4, baseType: !11, size: 64)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_member, name: "Data", scope: !8, file: !3, line: 5, baseType: !13, size: 32, offset: 64)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(name: "Node2", scope: !2, file: !3, line: 10, type: !7, isLocal: false, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "Node3", scope: !2, file: !3, line: 11, type: !7, isLocal: false, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "Node4", scope: !2, file: !3, line: 12, type: !7, isLocal: false, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(name: "Node5", scope: !2, file: !3, line: 13, type: !7, isLocal: false, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !3, line: 19, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 56, elements: !26)
!25 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!26 = !{!27}
!27 = !DISubrange(count: 7)
!28 = !{i32 7, !"Dwarf Version", i32 5}
!29 = !{i32 2, !"Debug Info Version", i32 3}
!30 = !{i32 8, !"PIC Level", i32 2}
!31 = !{i32 7, !"PIE Level", i32 2}
!32 = !{i32 7, !"uwtable", i32 2}
!33 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!34 = !{!35, !36, i64 0}
!35 = !{!"__libc_errno", !36, i64 0}
!36 = !{!"int", !37, i64 0}
!37 = !{!"omnipotent char", !38, i64 0}
!38 = !{!"Simple C/C++ TBAA"}
!39 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !40, scopeLine: 16, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !42, keyInstructions: true)
!40 = !DISubroutineType(types: !41)
!41 = !{!13}
!42 = !{!43, !45}
!43 = !DILocalVariable(name: "PrevL", scope: !39, file: !3, line: 17, type: !44)
!44 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !7, size: 64)
!45 = !DILocalVariable(name: "CurL", scope: !39, file: !3, line: 17, type: !44)
!46 = !DILocation(line: 17, column: 5, scope: !39)
!47 = !DILocation(line: 17, column: 11, scope: !39)
!48 = !DILocation(line: 17, column: 19, scope: !39)
!49 = !DILocation(line: 18, column: 16, scope: !50, atomGroup: 1, atomRank: 1)
!50 = distinct !DILexicalBlock(scope: !39, file: !3, line: 18, column: 5)
!51 = !{!52, !52, i64 0}
!52 = !{!"p1 _ZTS4List", !53, i64 0}
!53 = !{!"any pointer", !37, i64 0}
!54 = !DILocation(line: 18, column: 26, scope: !50, atomGroup: 2, atomRank: 1)
!55 = !DILocation(line: 18, column: 10, scope: !50)
!56 = !DILocation(line: 18, column: 36, scope: !57)
!57 = distinct !DILexicalBlock(scope: !50, file: !3, line: 18, column: 5)
!58 = !DILocation(line: 18, column: 5, scope: !50, atomGroup: 3, atomRank: 1)
!59 = !DILocation(line: 18, column: 5, scope: !50, atomGroup: 4, atomRank: 1)
!60 = !DILocation(line: 19, column: 20, scope: !61)
!61 = distinct !DILexicalBlock(scope: !57, file: !3, line: 18, column: 75)
!62 = !DILocation(line: 19, column: 26, scope: !61)
!63 = !{!64, !36, i64 8}
!64 = !{!"List", !52, i64 0, !36, i64 8}
!65 = !DILocation(line: 19, column: 32, scope: !61)
!66 = !DILocation(line: 19, column: 32, scope: !61, atomGroup: 5, atomRank: 2)
!67 = !DILocation(line: 19, column: 32, scope: !61, atomGroup: 5, atomRank: 1)
!68 = !DILocation(line: 19, column: 40, scope: !61)
!69 = !DILocation(line: 19, column: 47, scope: !61)
!70 = !DILocation(line: 19, column: 2, scope: !61)
!71 = !DILocation(line: 20, column: 5, scope: !61, atomGroup: 8, atomRank: 1)
!72 = !DILocation(line: 18, column: 50, scope: !57, atomGroup: 6, atomRank: 2)
!73 = !DILocation(line: 18, column: 48, scope: !57, atomGroup: 6, atomRank: 1)
!74 = !DILocation(line: 18, column: 63, scope: !57)
!75 = !DILocation(line: 18, column: 69, scope: !57)
!76 = !DILocation(line: 18, column: 69, scope: !57, atomGroup: 7, atomRank: 2)
!77 = !{!64, !52, i64 0}
!78 = !DILocation(line: 18, column: 61, scope: !57, atomGroup: 7, atomRank: 1)
!79 = !DILocation(line: 18, column: 5, scope: !57)
!80 = distinct !{!80, !81, !82, !83}
!81 = !DILocation(line: 18, column: 5, scope: !50)
!82 = !DILocation(line: 20, column: 5, scope: !50)
!83 = !{!"llvm.loop.mustprogress"}
!84 = !DILocation(line: 22, column: 1, scope: !39)
!85 = !DILocation(line: 21, column: 5, scope: !39, atomGroup: 10, atomRank: 1)
!86 = !DISubprogram(name: "printf", scope: !87, file: !87, line: 370, type: !88, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!87 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!88 = !DISubroutineType(types: !89)
!89 = !{!13, !90, null}
!90 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !91)
!91 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !92, size: 64)
!92 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !25)
