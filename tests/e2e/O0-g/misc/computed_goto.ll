; @source: tests/e2e/src/misc/computed_goto.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/computed_goto.c'
source_filename = "tests/e2e/src/misc/computed_goto.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.prog = private unnamed_addr constant [10 x i8] c"\00\00\01\01\00\02\01\00\01\03", align 1
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0
@run.ops = internal global [4 x ptr] [ptr blockaddress(@run, %14), ptr blockaddress(@run, %26), ptr blockaddress(@run, %38), ptr blockaddress(@run, %50)], align 16, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  %2 = alloca [10 x i8], align 1
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !32, !DIExpression(), !36)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %2, ptr align 1 @__const.main.prog, i64 10, i1 false), !dbg !36
  %3 = getelementptr inbounds [10 x i8], ptr %2, i64 0, i64 0, !dbg !37
  %4 = call i32 @run(ptr noundef %3), !dbg !38
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4), !dbg !39
  ret i32 0, !dbg !40
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @run(ptr noundef %0) #0 !dbg !9 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !41, !DIExpression(), !42)
    #dbg_declare(ptr %3, !43, !DIExpression(), !44)
  store i32 0, ptr %3, align 4, !dbg !44
    #dbg_declare(ptr %4, !45, !DIExpression(), !46)
  store i32 0, ptr %4, align 4, !dbg !46
  %5 = load ptr, ptr %2, align 8, !dbg !47
  %6 = load i32, ptr %4, align 4, !dbg !48
  %7 = add nsw i32 %6, 1, !dbg !48
  store i32 %7, ptr %4, align 4, !dbg !48
  %8 = sext i32 %6 to i64, !dbg !47
  %9 = getelementptr inbounds i8, ptr %5, i64 %8, !dbg !47
  %10 = load i8, ptr %9, align 1, !dbg !47
  %11 = zext i8 %10 to i64, !dbg !49
  %12 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %11, !dbg !49
  %13 = load ptr, ptr %12, align 8, !dbg !49
  br label %52, !dbg !50

14:                                               ; preds = %52
    #dbg_label(!51, !52)
  %15 = load i32, ptr %3, align 4, !dbg !53
  %16 = add nsw i32 %15, 1, !dbg !53
  store i32 %16, ptr %3, align 4, !dbg !53
  %17 = load ptr, ptr %2, align 8, !dbg !54
  %18 = load i32, ptr %4, align 4, !dbg !55
  %19 = add nsw i32 %18, 1, !dbg !55
  store i32 %19, ptr %4, align 4, !dbg !55
  %20 = sext i32 %18 to i64, !dbg !54
  %21 = getelementptr inbounds i8, ptr %17, i64 %20, !dbg !54
  %22 = load i8, ptr %21, align 1, !dbg !54
  %23 = zext i8 %22 to i64, !dbg !56
  %24 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %23, !dbg !56
  %25 = load ptr, ptr %24, align 8, !dbg !56
  br label %52, !dbg !57

26:                                               ; preds = %52
    #dbg_label(!58, !59)
  %27 = load i32, ptr %3, align 4, !dbg !60
  %28 = mul nsw i32 %27, 2, !dbg !60
  store i32 %28, ptr %3, align 4, !dbg !60
  %29 = load ptr, ptr %2, align 8, !dbg !61
  %30 = load i32, ptr %4, align 4, !dbg !62
  %31 = add nsw i32 %30, 1, !dbg !62
  store i32 %31, ptr %4, align 4, !dbg !62
  %32 = sext i32 %30 to i64, !dbg !61
  %33 = getelementptr inbounds i8, ptr %29, i64 %32, !dbg !61
  %34 = load i8, ptr %33, align 1, !dbg !61
  %35 = zext i8 %34 to i64, !dbg !63
  %36 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %35, !dbg !63
  %37 = load ptr, ptr %36, align 8, !dbg !63
  br label %52, !dbg !64

38:                                               ; preds = %52
    #dbg_label(!65, !66)
  %39 = load i32, ptr %3, align 4, !dbg !67
  %40 = sub nsw i32 %39, 3, !dbg !67
  store i32 %40, ptr %3, align 4, !dbg !67
  %41 = load ptr, ptr %2, align 8, !dbg !68
  %42 = load i32, ptr %4, align 4, !dbg !69
  %43 = add nsw i32 %42, 1, !dbg !69
  store i32 %43, ptr %4, align 4, !dbg !69
  %44 = sext i32 %42 to i64, !dbg !68
  %45 = getelementptr inbounds i8, ptr %41, i64 %44, !dbg !68
  %46 = load i8, ptr %45, align 1, !dbg !68
  %47 = zext i8 %46 to i64, !dbg !70
  %48 = getelementptr inbounds nuw [4 x ptr], ptr @run.ops, i64 0, i64 %47, !dbg !70
  %49 = load ptr, ptr %48, align 8, !dbg !70
  br label %52, !dbg !71

50:                                               ; preds = %52
    #dbg_label(!72, !73)
  %51 = load i32, ptr %3, align 4, !dbg !74
  ret i32 %51, !dbg !75

52:                                               ; preds = %38, %26, %14, %1
  %53 = phi ptr [ %13, %1 ], [ %25, %14 ], [ %37, %26 ], [ %49, %38 ]
  indirectbr ptr %53, [label %14, label %26, label %38, label %50]
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!16}
!llvm.module.flags = !{!21, !22, !23, !24, !25, !26}
!llvm.ident = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/misc/computed_goto.c", directory: ".", checksumkind: CSK_MD5, checksum: "2e2819f2b0391d28a00b24812029f947")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "ops", scope: !9, file: !2, line: 3, type: !19, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "run", scope: !2, file: !2, line: 2, type: !10, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !16, retainedNodes: !18)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !13}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!14 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !15)
!15 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!16 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !17, splitDebugInlining: false, nameTableKind: None)
!17 = !{!0}
!18 = !{!7}
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 256, elements: !5)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{i32 7, !"frame-pointer", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !29, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !16, retainedNodes: !31)
!29 = !DISubroutineType(types: !30)
!30 = !{!12}
!31 = !{}
!32 = !DILocalVariable(name: "prog", scope: !28, file: !2, line: 12, type: !33)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 80, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 10)
!36 = !DILocation(line: 12, column: 23, scope: !28)
!37 = !DILocation(line: 13, column: 22, scope: !28)
!38 = !DILocation(line: 13, column: 18, scope: !28)
!39 = !DILocation(line: 13, column: 3, scope: !28)
!40 = !DILocation(line: 14, column: 3, scope: !28)
!41 = !DILocalVariable(name: "code", arg: 1, scope: !9, file: !2, line: 2, type: !13)
!42 = !DILocation(line: 2, column: 37, scope: !9)
!43 = !DILocalVariable(name: "acc", scope: !9, file: !2, line: 4, type: !12)
!44 = !DILocation(line: 4, column: 7, scope: !9)
!45 = !DILocalVariable(name: "pc", scope: !9, file: !2, line: 4, type: !12)
!46 = !DILocation(line: 4, column: 16, scope: !9)
!47 = !DILocation(line: 5, column: 13, scope: !9)
!48 = !DILocation(line: 5, column: 20, scope: !9)
!49 = !DILocation(line: 5, column: 9, scope: !9)
!50 = !DILocation(line: 5, column: 3, scope: !9)
!51 = !DILabel(scope: !9, name: "op_inc", file: !2, line: 6, column: 1)
!52 = !DILocation(line: 6, column: 1, scope: !9)
!53 = !DILocation(line: 6, column: 13, scope: !9)
!54 = !DILocation(line: 6, column: 29, scope: !9)
!55 = !DILocation(line: 6, column: 36, scope: !9)
!56 = !DILocation(line: 6, column: 25, scope: !9)
!57 = !DILocation(line: 6, column: 19, scope: !9)
!58 = !DILabel(scope: !9, name: "op_dbl", file: !2, line: 7, column: 1)
!59 = !DILocation(line: 7, column: 1, scope: !9)
!60 = !DILocation(line: 7, column: 13, scope: !9)
!61 = !DILocation(line: 7, column: 29, scope: !9)
!62 = !DILocation(line: 7, column: 36, scope: !9)
!63 = !DILocation(line: 7, column: 25, scope: !9)
!64 = !DILocation(line: 7, column: 19, scope: !9)
!65 = !DILabel(scope: !9, name: "op_dec", file: !2, line: 8, column: 1)
!66 = !DILocation(line: 8, column: 1, scope: !9)
!67 = !DILocation(line: 8, column: 13, scope: !9)
!68 = !DILocation(line: 8, column: 29, scope: !9)
!69 = !DILocation(line: 8, column: 36, scope: !9)
!70 = !DILocation(line: 8, column: 25, scope: !9)
!71 = !DILocation(line: 8, column: 19, scope: !9)
!72 = !DILabel(scope: !9, name: "op_halt", file: !2, line: 9, column: 1)
!73 = !DILocation(line: 9, column: 1, scope: !9)
!74 = !DILocation(line: 9, column: 17, scope: !9)
!75 = !DILocation(line: 9, column: 10, scope: !9)
