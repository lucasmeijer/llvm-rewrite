; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [20 x i8] c"%d, %d, %f, %f, %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [24 x i8] c"%d, %ld, %ld, %d, %lld\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @printfn(i32 noundef %0, i16 noundef signext %1, double noundef %2, float noundef %3, i8 noundef signext %4, i8 noundef signext %5, ptr noundef %6, ptr noundef %7, i32 noundef %8, i64 noundef %9) #0 !dbg !28 {
  %11 = alloca i32, align 4
  %12 = alloca i16, align 2
  %13 = alloca double, align 8
  %14 = alloca float, align 4
  %15 = alloca i8, align 1
  %16 = alloca i8, align 1
  %17 = alloca ptr, align 8
  %18 = alloca ptr, align 8
  %19 = alloca i32, align 4
  %20 = alloca i64, align 8
  store i32 %0, ptr %11, align 4, !tbaa !49
    #dbg_declare(ptr %11, !39, !DIExpression(), !50)
  store i16 %1, ptr %12, align 2, !tbaa !51
    #dbg_declare(ptr %12, !40, !DIExpression(), !53)
  store double %2, ptr %13, align 8, !tbaa !54
    #dbg_declare(ptr %13, !41, !DIExpression(), !56)
  store float %3, ptr %14, align 4, !tbaa !57
    #dbg_declare(ptr %14, !42, !DIExpression(), !59)
  store i8 %4, ptr %15, align 1, !tbaa !60
    #dbg_declare(ptr %15, !43, !DIExpression(), !61)
  store i8 %5, ptr %16, align 1, !tbaa !60
    #dbg_declare(ptr %16, !44, !DIExpression(), !62)
  store ptr %6, ptr %17, align 8, !tbaa !63
    #dbg_declare(ptr %17, !45, !DIExpression(), !65)
  store ptr %7, ptr %18, align 8, !tbaa !66
    #dbg_declare(ptr %18, !46, !DIExpression(), !68)
  store i32 %8, ptr %19, align 4, !tbaa !49
    #dbg_declare(ptr %19, !47, !DIExpression(), !69)
  store i64 %9, ptr %20, align 8, !tbaa !70
    #dbg_declare(ptr %20, !48, !DIExpression(), !72)
  %21 = load i32, ptr %11, align 4, !dbg !73, !tbaa !49
  %22 = load i16, ptr %12, align 2, !dbg !74, !tbaa !51
  %23 = sext i16 %22 to i32, !dbg !74
  %24 = load double, ptr %13, align 8, !dbg !75, !tbaa !54
  %25 = load float, ptr %14, align 4, !dbg !76, !tbaa !57
  %26 = fpext float %25 to double, !dbg !76
  %27 = load i8, ptr %15, align 1, !dbg !77, !tbaa !60
  %28 = sext i8 %27 to i32, !dbg !77
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %21, i32 noundef %23, double noundef %24, double noundef %26, i32 noundef %28), !dbg !78
  %30 = load i8, ptr %16, align 1, !dbg !79, !tbaa !60
  %31 = sext i8 %30 to i32, !dbg !79
  %32 = load ptr, ptr %17, align 8, !dbg !80, !tbaa !63
  %33 = ptrtoint ptr %32 to i64, !dbg !81
  %34 = load ptr, ptr %18, align 8, !dbg !82, !tbaa !66
  %35 = ptrtoint ptr %34 to i64, !dbg !83
  %36 = load i32, ptr %19, align 4, !dbg !84, !tbaa !49
  %37 = load i64, ptr %20, align 8, !dbg !85, !tbaa !70
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %31, i64 noundef %33, i64 noundef %35, i32 noundef %36, i64 noundef %37), !dbg !86
  ret void, !dbg !87
}

declare !dbg !88 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !95 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @printfn(i32 noundef 12, i16 noundef signext 2, double noundef 1.232340e+02, float noundef f0x4499E3F1, i8 noundef signext -12, i8 noundef signext 23, ptr noundef inttoptr (i64 123456 to ptr), ptr noundef null, i32 noundef 1234567, i64 noundef 123124124124), !dbg !98
  ret i32 0, !dbg !99
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!17, !18, !19, !20, !21}
!llvm.ident = !{!22}
!llvm.errno.tbaa = !{!23}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-ManyArguments.c", directory: ".", checksumkind: CSK_MD5, checksum: "1080bccdecaee39017f7b780b1e07370")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 20)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 192, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 24)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !16, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14, !15}
!14 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!16 = !{!0, !7}
!17 = !{i32 7, !"Dwarf Version", i32 5}
!18 = !{i32 2, !"Debug Info Version", i32 3}
!19 = !{i32 8, !"PIC Level", i32 2}
!20 = !{i32 7, !"PIE Level", i32 2}
!21 = !{i32 7, !"uwtable", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = !{!24, !25, i64 0}
!24 = !{!"__libc_errno", !25, i64 0}
!25 = !{!"int", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C/C++ TBAA"}
!28 = distinct !DISubprogram(name: "printfn", scope: !2, file: !2, line: 4, type: !29, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !38, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{null, !31, !32, !33, !34, !35, !4, !15, !36, !31, !37}
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!33 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!34 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!35 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !33, size: 64)
!37 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!38 = !{!39, !40, !41, !42, !43, !44, !45, !46, !47, !48}
!39 = !DILocalVariable(name: "a", arg: 1, scope: !28, file: !2, line: 4, type: !31)
!40 = !DILocalVariable(name: "b", arg: 2, scope: !28, file: !2, line: 4, type: !32)
!41 = !DILocalVariable(name: "C", arg: 3, scope: !28, file: !2, line: 4, type: !33)
!42 = !DILocalVariable(name: "D", arg: 4, scope: !28, file: !2, line: 4, type: !34)
!43 = !DILocalVariable(name: "E", arg: 5, scope: !28, file: !2, line: 4, type: !35)
!44 = !DILocalVariable(name: "F", arg: 6, scope: !28, file: !2, line: 4, type: !4)
!45 = !DILocalVariable(name: "G", arg: 7, scope: !28, file: !2, line: 4, type: !15)
!46 = !DILocalVariable(name: "H", arg: 8, scope: !28, file: !2, line: 4, type: !36)
!47 = !DILocalVariable(name: "I", arg: 9, scope: !28, file: !2, line: 4, type: !31)
!48 = !DILocalVariable(name: "J", arg: 10, scope: !28, file: !2, line: 4, type: !37)
!49 = !{!25, !25, i64 0}
!50 = !DILocation(line: 4, column: 18, scope: !28)
!51 = !{!52, !52, i64 0}
!52 = !{!"short", !26, i64 0}
!53 = !DILocation(line: 4, column: 27, scope: !28)
!54 = !{!55, !55, i64 0}
!55 = !{!"double", !26, i64 0}
!56 = !DILocation(line: 4, column: 37, scope: !28)
!57 = !{!58, !58, i64 0}
!58 = !{!"float", !26, i64 0}
!59 = !DILocation(line: 4, column: 46, scope: !28)
!60 = !{!26, !26, i64 0}
!61 = !DILocation(line: 4, column: 61, scope: !28)
!62 = !DILocation(line: 4, column: 69, scope: !28)
!63 = !{!64, !64, i64 0}
!64 = !{!"any pointer", !26, i64 0}
!65 = !DILocation(line: 4, column: 78, scope: !28)
!66 = !{!67, !67, i64 0}
!67 = !{!"p1 double", !64, i64 0}
!68 = !DILocation(line: 4, column: 89, scope: !28)
!69 = !DILocation(line: 4, column: 96, scope: !28)
!70 = !{!71, !71, i64 0}
!71 = !{!"long long", !26, i64 0}
!72 = !DILocation(line: 4, column: 109, scope: !28)
!73 = !DILocation(line: 5, column: 33, scope: !28)
!74 = !DILocation(line: 5, column: 36, scope: !28)
!75 = !DILocation(line: 5, column: 39, scope: !28)
!76 = !DILocation(line: 5, column: 42, scope: !28)
!77 = !DILocation(line: 5, column: 45, scope: !28)
!78 = !DILocation(line: 5, column: 2, scope: !28)
!79 = !DILocation(line: 6, column: 37, scope: !28)
!80 = !DILocation(line: 6, column: 47, scope: !28)
!81 = !DILocation(line: 6, column: 40, scope: !28)
!82 = !DILocation(line: 6, column: 57, scope: !28)
!83 = !DILocation(line: 6, column: 50, scope: !28)
!84 = !DILocation(line: 6, column: 60, scope: !28)
!85 = !DILocation(line: 6, column: 63, scope: !28)
!86 = !DILocation(line: 6, column: 2, scope: !28)
!87 = !DILocation(line: 7, column: 1, scope: !28, atomGroup: 1, atomRank: 1)
!88 = !DISubprogram(name: "printf", scope: !89, file: !89, line: 370, type: !90, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!89 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!90 = !DISubroutineType(types: !91)
!91 = !{!31, !92, null}
!92 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !93)
!93 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !94, size: 64)
!94 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!95 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !96, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!96 = !DISubroutineType(types: !97)
!97 = !{!31}
!98 = !DILocation(line: 10, column: 2, scope: !95)
!99 = !DILocation(line: 11, column: 2, scope: !95, atomGroup: 1, atomRank: 1)
