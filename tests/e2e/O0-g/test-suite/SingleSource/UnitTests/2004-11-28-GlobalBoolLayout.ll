; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-11-28-GlobalBoolLayout.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { i8, i8, [100 x i8] }

@G = dso_local global %struct.S { i8 1, i8 1, [100 x i8] c"fooo\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00" }, align 1, !dbg !0
@.str = private unnamed_addr constant [8 x i8] c"%d, %d\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [10 x i8] c"%d %d %d\0A\00", align 1, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !32 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !37, !DIExpression(), !38)
  %3 = call i64 @strlen(ptr noundef getelementptr inbounds nuw (i8, ptr @G, i64 2)) #3, !dbg !39
  %4 = trunc i64 %3 to i32, !dbg !39
  store i32 %4, ptr %2, align 4, !dbg !38
  %5 = load i32, ptr %2, align 4, !dbg !40
  %6 = icmp eq i32 %5, 10, !dbg !42
  br i1 %6, label %7, label %9, !dbg !42

7:                                                ; preds = %0
  %8 = call i32 (ptr, ...) @__isoc99_scanf(ptr noundef @.str, ptr noundef @G, ptr noundef getelementptr inbounds nuw (i8, ptr @G, i64 1)), !dbg !43
  br label %9, !dbg !45

9:                                                ; preds = %7, %0
  %10 = load i8, ptr @G, align 1, !dbg !46
  %11 = icmp ne i8 %10, 0, !dbg !46
  %12 = zext i1 %11 to i32, !dbg !47
  %13 = load i8, ptr getelementptr inbounds nuw (i8, ptr @G, i64 1), align 1, !dbg !48
  %14 = icmp ne i8 %13, 0, !dbg !48
  %15 = zext i1 %14 to i32, !dbg !49
  %16 = load i32, ptr %2, align 4, !dbg !50
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %12, i32 noundef %15, i32 noundef %16), !dbg !51
  %18 = load i32, ptr %2, align 4, !dbg !52
  %19 = sub nsw i32 %18, 4, !dbg !53
  ret i32 %19, !dbg !54
}

; Function Attrs: nounwind willreturn memory(read)
declare i64 @strlen(ptr noundef) #1

declare i32 @__isoc99_scanf(ptr noundef, ...) #2

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!25, !26, !27, !28, !29, !30}
!llvm.ident = !{!31}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "G", scope: !2, file: !3, line: 7, type: !16, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!30 = !{i32 7, !"frame-pointer", i32 2}
!31 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!32 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 9, type: !33, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !36)
!33 = !DISubroutineType(types: !34)
!34 = !{!35}
!35 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!36 = !{}
!37 = !DILocalVariable(name: "X", scope: !32, file: !3, line: 10, type: !35)
!38 = !DILocation(line: 10, column: 6, scope: !32)
!39 = !DILocation(line: 10, column: 10, scope: !32)
!40 = !DILocation(line: 11, column: 6, scope: !41)
!41 = distinct !DILexicalBlock(scope: !32, file: !3, line: 11, column: 6)
!42 = !DILocation(line: 11, column: 8, scope: !41)
!43 = !DILocation(line: 12, column: 4, scope: !44)
!44 = distinct !DILexicalBlock(scope: !41, file: !3, line: 11, column: 15)
!45 = !DILocation(line: 13, column: 9, scope: !44)
!46 = !DILocation(line: 14, column: 25, scope: !32)
!47 = !DILocation(line: 14, column: 23, scope: !32)
!48 = !DILocation(line: 14, column: 30, scope: !32)
!49 = !DILocation(line: 14, column: 28, scope: !32)
!50 = !DILocation(line: 14, column: 33, scope: !32)
!51 = !DILocation(line: 14, column: 2, scope: !32)
!52 = !DILocation(line: 15, column: 9, scope: !32)
!53 = !DILocation(line: 15, column: 10, scope: !32)
!54 = !DILocation(line: 15, column: 2, scope: !32)
