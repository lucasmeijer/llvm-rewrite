; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { i8, i8, [100 x i8] }

@G = dso_local global %struct.S { i8 1, i8 1, [100 x i8] c"fooo\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00" }, align 1, !dbg !0
@.str = private unnamed_addr constant [8 x i8] c"%d, %d\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [10 x i8] c"%d %d %d\0A\00", align 1, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !36 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !42
    #dbg_declare(ptr %2, !41, !DIExpression(), !43)
  %3 = call i64 @strlen(ptr noundef getelementptr inbounds nuw (i8, ptr @G, i64 2)) #5, !dbg !44
  %4 = trunc i64 %3 to i32, !dbg !45
  store i32 %4, ptr %2, align 4, !dbg !46, !tbaa !47
  %5 = load i32, ptr %2, align 4, !dbg !48, !tbaa !47
  %6 = icmp eq i32 %5, 10, !dbg !50
  br i1 %6, label %7, label %9, !dbg !51

7:                                                ; preds = %0
  %8 = call i32 (ptr, ...) @__isoc99_scanf(ptr noundef @.str, ptr noundef @G, ptr noundef getelementptr inbounds nuw (i8, ptr @G, i64 1)), !dbg !52
  br label %9, !dbg !54

9:                                                ; preds = %7, %0
  %10 = load i8, ptr @G, align 1, !dbg !55, !tbaa !56, !range !59, !noundef !60
  %11 = trunc i8 %10 to i1, !dbg !55
  %12 = zext i1 %11 to i32, !dbg !61
  %13 = load i8, ptr getelementptr inbounds nuw (i8, ptr @G, i64 1), align 1, !dbg !62, !tbaa !63, !range !59, !noundef !60
  %14 = trunc i8 %13 to i1, !dbg !62
  %15 = zext i1 %14 to i32, !dbg !64
  %16 = load i32, ptr %2, align 4, !dbg !65, !tbaa !47
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %12, i32 noundef %15, i32 noundef %16), !dbg !66
  %18 = load i32, ptr %2, align 4, !dbg !67, !tbaa !47
  %19 = sub nsw i32 %18, 4, !dbg !68
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !69
  ret i32 %19, !dbg !70
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !71 i64 @strlen(ptr noundef) #2

declare !dbg !78 i32 @__isoc99_scanf(ptr noundef, ...) #3

declare !dbg !83 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }
attributes #5 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!25, !26, !27, !28, !29}
!llvm.ident = !{!30}
!llvm.errno.tbaa = !{!31}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "G", scope: !2, file: !3, line: 7, type: !16, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c", directory: ".", checksumkind: CSK_MD5, checksum: "89316ca5f0f431c78fc4db3b04ae89eb")
!4 = !{!0, !5, !11}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 12, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 14, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 10)
!16 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "S", file: !3, line: 5, size: 816, elements: !17)
!17 = !{!18, !20, !21}
!18 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !16, file: !3, line: 5, baseType: !19, size: 8)
!19 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !16, file: !3, line: 5, baseType: !19, size: 8, offset: 8)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "str", scope: !16, file: !3, line: 5, baseType: !22, size: 800, offset: 16)
!22 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 800, elements: !23)
!23 = !{!24}
!24 = !DISubrange(count: 100)
!25 = !{i32 7, !"Dwarf Version", i32 5}
!26 = !{i32 2, !"Debug Info Version", i32 3}
!27 = !{i32 8, !"PIC Level", i32 2}
!28 = !{i32 7, !"PIE Level", i32 2}
!29 = !{i32 7, !"uwtable", i32 2}
!30 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!31 = !{!32, !33, i64 0}
!32 = !{!"__libc_errno", !33, i64 0}
!33 = !{!"int", !34, i64 0}
!34 = !{!"omnipotent char", !35, i64 0}
!35 = !{!"Simple C/C++ TBAA"}
!36 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 9, type: !37, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !40, keyInstructions: true)
!37 = !DISubroutineType(types: !38)
!38 = !{!39}
!39 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!40 = !{!41}
!41 = !DILocalVariable(name: "X", scope: !36, file: !3, line: 10, type: !39)
!42 = !DILocation(line: 10, column: 2, scope: !36)
!43 = !DILocation(line: 10, column: 6, scope: !36)
!44 = !DILocation(line: 10, column: 10, scope: !36, atomGroup: 1, atomRank: 3)
!45 = !DILocation(line: 10, column: 10, scope: !36, atomGroup: 1, atomRank: 2)
!46 = !DILocation(line: 10, column: 6, scope: !36, atomGroup: 1, atomRank: 1)
!47 = !{!33, !33, i64 0}
!48 = !DILocation(line: 11, column: 6, scope: !49)
!49 = distinct !DILexicalBlock(scope: !36, file: !3, line: 11, column: 6)
!50 = !DILocation(line: 11, column: 8, scope: !49, atomGroup: 2, atomRank: 2)
!51 = !DILocation(line: 11, column: 8, scope: !49, atomGroup: 2, atomRank: 1)
!52 = !DILocation(line: 12, column: 4, scope: !53)
!53 = distinct !DILexicalBlock(scope: !49, file: !3, line: 11, column: 15)
!54 = !DILocation(line: 13, column: 9, scope: !53)
!55 = !DILocation(line: 14, column: 25, scope: !36)
!56 = !{!57, !58, i64 0}
!57 = !{!"S", !58, i64 0, !58, i64 1, !34, i64 2}
!58 = !{!"_Bool", !34, i64 0}
!59 = !{i8 0, i8 2}
!60 = !{}
!61 = !DILocation(line: 14, column: 23, scope: !36)
!62 = !DILocation(line: 14, column: 30, scope: !36)
!63 = !{!57, !58, i64 1}
!64 = !DILocation(line: 14, column: 28, scope: !36)
!65 = !DILocation(line: 14, column: 33, scope: !36)
!66 = !DILocation(line: 14, column: 2, scope: !36)
!67 = !DILocation(line: 15, column: 9, scope: !36)
!68 = !DILocation(line: 15, column: 10, scope: !36, atomGroup: 4, atomRank: 2)
!69 = !DILocation(line: 16, column: 1, scope: !36)
!70 = !DILocation(line: 15, column: 2, scope: !36, atomGroup: 4, atomRank: 1)
!71 = !DISubprogram(name: "strlen", scope: !72, file: !72, line: 439, type: !73, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!72 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!73 = !DISubroutineType(types: !74)
!74 = !{!75, !76}
!75 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!76 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !77, size: 64)
!77 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!78 = !DISubprogram(name: "scanf", linkageName: "__isoc99_scanf", scope: !79, file: !79, line: 473, type: !80, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!79 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!80 = !DISubroutineType(types: !81)
!81 = !{!39, !82, null}
!82 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !76)
!83 = !DISubprogram(name: "printf", scope: !79, file: !79, line: 370, type: !80, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
