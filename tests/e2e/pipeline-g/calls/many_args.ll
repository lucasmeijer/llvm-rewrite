; @source: tests/e2e/src/calls/many_args.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/many_args.c'
source_filename = "tests/e2e/src/calls/many_args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i64 @f(i32 noundef %0, i64 noundef %1, i16 noundef signext %2, i8 noundef signext %3, i32 noundef %4, i64 noundef %5, i32 noundef %6, i64 noundef %7, i32 noundef %8, i8 noundef signext %9, i64 noundef %10) #0 !dbg !20 {
  %12 = alloca i32, align 4
  %13 = alloca i64, align 8
  %14 = alloca i16, align 2
  %15 = alloca i8, align 1
  %16 = alloca i32, align 4
  %17 = alloca i64, align 8
  %18 = alloca i32, align 4
  %19 = alloca i64, align 8
  %20 = alloca i32, align 4
  %21 = alloca i8, align 1
  %22 = alloca i64, align 8
  store i32 %0, ptr %12, align 4, !tbaa !38
    #dbg_declare(ptr %12, !27, !DIExpression(), !39)
  store i64 %1, ptr %13, align 8, !tbaa !40
    #dbg_declare(ptr %13, !28, !DIExpression(), !42)
  store i16 %2, ptr %14, align 2, !tbaa !43
    #dbg_declare(ptr %14, !29, !DIExpression(), !45)
  store i8 %3, ptr %15, align 1, !tbaa !46
    #dbg_declare(ptr %15, !30, !DIExpression(), !47)
  store i32 %4, ptr %16, align 4, !tbaa !38
    #dbg_declare(ptr %16, !31, !DIExpression(), !48)
  store i64 %5, ptr %17, align 8, !tbaa !40
    #dbg_declare(ptr %17, !32, !DIExpression(), !49)
  store i32 %6, ptr %18, align 4, !tbaa !38
    #dbg_declare(ptr %18, !33, !DIExpression(), !50)
  store i64 %7, ptr %19, align 8, !tbaa !40
    #dbg_declare(ptr %19, !34, !DIExpression(), !51)
  store i32 %8, ptr %20, align 4, !tbaa !38
    #dbg_declare(ptr %20, !35, !DIExpression(), !52)
  store i8 %9, ptr %21, align 1, !tbaa !46
    #dbg_declare(ptr %21, !36, !DIExpression(), !53)
  store i64 %10, ptr %22, align 8, !tbaa !40
    #dbg_declare(ptr %22, !37, !DIExpression(), !54)
  %23 = load i32, ptr %12, align 4, !dbg !55, !tbaa !38
  %24 = sext i32 %23 to i64, !dbg !55
  %25 = load i64, ptr %13, align 8, !dbg !56, !tbaa !40
  %26 = mul nsw i64 %25, 2, !dbg !57
  %27 = add nsw i64 %24, %26, !dbg !58
  %28 = load i16, ptr %14, align 2, !dbg !59, !tbaa !43
  %29 = sext i16 %28 to i32, !dbg !59
  %30 = mul nsw i32 %29, 3, !dbg !60
  %31 = sext i32 %30 to i64, !dbg !59
  %32 = add nsw i64 %27, %31, !dbg !61
  %33 = load i8, ptr %15, align 1, !dbg !62, !tbaa !46
  %34 = sext i8 %33 to i32, !dbg !62
  %35 = mul nsw i32 %34, 4, !dbg !63
  %36 = sext i32 %35 to i64, !dbg !62
  %37 = add nsw i64 %32, %36, !dbg !64
  %38 = load i32, ptr %16, align 4, !dbg !65, !tbaa !38
  %39 = mul nsw i32 %38, 5, !dbg !66
  %40 = sext i32 %39 to i64, !dbg !65
  %41 = add nsw i64 %37, %40, !dbg !67
  %42 = load i64, ptr %17, align 8, !dbg !68, !tbaa !40
  %43 = mul nsw i64 %42, 6, !dbg !69
  %44 = add nsw i64 %41, %43, !dbg !70
  %45 = load i32, ptr %18, align 4, !dbg !71, !tbaa !38
  %46 = mul nsw i32 %45, 7, !dbg !72
  %47 = sext i32 %46 to i64, !dbg !71
  %48 = add nsw i64 %44, %47, !dbg !73
  %49 = load i64, ptr %19, align 8, !dbg !74, !tbaa !40
  %50 = mul nsw i64 %49, 8, !dbg !75
  %51 = add nsw i64 %48, %50, !dbg !76
  %52 = load i32, ptr %20, align 4, !dbg !77, !tbaa !38
  %53 = mul nsw i32 %52, 9, !dbg !78
  %54 = sext i32 %53 to i64, !dbg !77
  %55 = add nsw i64 %51, %54, !dbg !79
  %56 = load i8, ptr %21, align 1, !dbg !80, !tbaa !46
  %57 = sext i8 %56 to i32, !dbg !80
  %58 = mul nsw i32 %57, 10, !dbg !81
  %59 = sext i32 %58 to i64, !dbg !80
  %60 = add nsw i64 %55, %59, !dbg !82
  %61 = load i64, ptr %22, align 8, !dbg !83, !tbaa !40
  %62 = mul nsw i64 %61, 11, !dbg !84
  %63 = add nsw i64 %60, %62, !dbg !85
  ret i64 %63, !dbg !86
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !87 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i64 @f(i32 noundef 1, i64 noundef 2, i16 noundef signext 3, i8 noundef signext 4, i32 noundef 5, i64 noundef 6, i32 noundef 7, i64 noundef 8, i32 noundef 9, i8 noundef signext 10, i64 noundef 11), !dbg !90
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %2), !dbg !91
  %4 = call i64 @f(i32 noundef -1, i64 noundef -2000000000000, i16 noundef signext -3, i8 noundef signext -4, i32 noundef -5, i64 noundef 6, i32 noundef -7, i64 noundef 8, i32 noundef -9, i8 noundef signext 120, i64 noundef 123456789012), !dbg !92
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %4), !dbg !93
  ret i32 0, !dbg !94
}

declare !dbg !95 i32 @printf(ptr noundef, ...) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/many_args.c", directory: ".", checksumkind: CSK_MD5, checksum: "96b9f3f03825249a598f0be3db8c8fcd")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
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
!20 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !21, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !24, !23, !25, !4, !24, !23, !24, !23, !24, !4, !23}
!23 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!26 = !{!27, !28, !29, !30, !31, !32, !33, !34, !35, !36, !37}
!27 = !DILocalVariable(name: "a", arg: 1, scope: !20, file: !2, line: 2, type: !24)
!28 = !DILocalVariable(name: "b", arg: 2, scope: !20, file: !2, line: 2, type: !23)
!29 = !DILocalVariable(name: "c", arg: 3, scope: !20, file: !2, line: 2, type: !25)
!30 = !DILocalVariable(name: "d", arg: 4, scope: !20, file: !2, line: 2, type: !4)
!31 = !DILocalVariable(name: "e", arg: 5, scope: !20, file: !2, line: 2, type: !24)
!32 = !DILocalVariable(name: "f", arg: 6, scope: !20, file: !2, line: 2, type: !23)
!33 = !DILocalVariable(name: "g", arg: 7, scope: !20, file: !2, line: 2, type: !24)
!34 = !DILocalVariable(name: "h", arg: 8, scope: !20, file: !2, line: 2, type: !23)
!35 = !DILocalVariable(name: "i", arg: 9, scope: !20, file: !2, line: 2, type: !24)
!36 = !DILocalVariable(name: "j", arg: 10, scope: !20, file: !2, line: 2, type: !4)
!37 = !DILocalVariable(name: "k", arg: 11, scope: !20, file: !2, line: 2, type: !23)
!38 = !{!17, !17, i64 0}
!39 = !DILocation(line: 2, column: 12, scope: !20)
!40 = !{!41, !41, i64 0}
!41 = !{!"long", !18, i64 0}
!42 = !DILocation(line: 2, column: 20, scope: !20)
!43 = !{!44, !44, i64 0}
!44 = !{!"short", !18, i64 0}
!45 = !DILocation(line: 2, column: 29, scope: !20)
!46 = !{!18, !18, i64 0}
!47 = !DILocation(line: 2, column: 37, scope: !20)
!48 = !DILocation(line: 2, column: 44, scope: !20)
!49 = !DILocation(line: 2, column: 52, scope: !20)
!50 = !DILocation(line: 2, column: 59, scope: !20)
!51 = !DILocation(line: 2, column: 67, scope: !20)
!52 = !DILocation(line: 2, column: 74, scope: !20)
!53 = !DILocation(line: 2, column: 82, scope: !20)
!54 = !DILocation(line: 2, column: 90, scope: !20)
!55 = !DILocation(line: 3, column: 10, scope: !20)
!56 = !DILocation(line: 3, column: 14, scope: !20)
!57 = !DILocation(line: 3, column: 16, scope: !20)
!58 = !DILocation(line: 3, column: 12, scope: !20)
!59 = !DILocation(line: 3, column: 22, scope: !20)
!60 = !DILocation(line: 3, column: 24, scope: !20)
!61 = !DILocation(line: 3, column: 20, scope: !20)
!62 = !DILocation(line: 3, column: 30, scope: !20)
!63 = !DILocation(line: 3, column: 32, scope: !20)
!64 = !DILocation(line: 3, column: 28, scope: !20)
!65 = !DILocation(line: 3, column: 38, scope: !20)
!66 = !DILocation(line: 3, column: 40, scope: !20)
!67 = !DILocation(line: 3, column: 36, scope: !20)
!68 = !DILocation(line: 3, column: 46, scope: !20)
!69 = !DILocation(line: 3, column: 48, scope: !20)
!70 = !DILocation(line: 3, column: 44, scope: !20)
!71 = !DILocation(line: 3, column: 54, scope: !20)
!72 = !DILocation(line: 3, column: 56, scope: !20)
!73 = !DILocation(line: 3, column: 52, scope: !20)
!74 = !DILocation(line: 3, column: 62, scope: !20)
!75 = !DILocation(line: 3, column: 64, scope: !20)
!76 = !DILocation(line: 3, column: 60, scope: !20)
!77 = !DILocation(line: 3, column: 70, scope: !20)
!78 = !DILocation(line: 3, column: 72, scope: !20)
!79 = !DILocation(line: 3, column: 68, scope: !20)
!80 = !DILocation(line: 3, column: 78, scope: !20)
!81 = !DILocation(line: 3, column: 80, scope: !20)
!82 = !DILocation(line: 3, column: 76, scope: !20)
!83 = !DILocation(line: 3, column: 87, scope: !20)
!84 = !DILocation(line: 3, column: 89, scope: !20)
!85 = !DILocation(line: 3, column: 85, scope: !20, atomGroup: 1, atomRank: 2)
!86 = !DILocation(line: 3, column: 3, scope: !20, atomGroup: 1, atomRank: 1)
!87 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !88, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!88 = !DISubroutineType(types: !89)
!89 = !{!24}
!90 = !DILocation(line: 6, column: 19, scope: !87)
!91 = !DILocation(line: 6, column: 3, scope: !87)
!92 = !DILocation(line: 7, column: 19, scope: !87)
!93 = !DILocation(line: 7, column: 3, scope: !87)
!94 = !DILocation(line: 8, column: 3, scope: !87, atomGroup: 1, atomRank: 1)
!95 = !DISubprogram(name: "printf", scope: !96, file: !96, line: 370, type: !97, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!96 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!97 = !DISubroutineType(types: !98)
!98 = !{!24, !99, null}
!99 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !100)
!100 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !101, size: 64)
!101 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
