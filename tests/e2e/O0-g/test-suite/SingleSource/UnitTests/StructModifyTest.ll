; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S1Ty = type { i32, float, double, i64 }
%struct.S2Ty = type { %struct.S1Ty, %struct.S1Ty }

@.str = private unnamed_addr constant [18 x i8] c"%d, %f, %f, %lld\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @printS1(ptr noundef %0) #0 !dbg !16 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !32, !DIExpression(), !33)
  %3 = load ptr, ptr %2, align 8, !dbg !34
  %4 = getelementptr inbounds nuw %struct.S1Ty, ptr %3, i32 0, i32 0, !dbg !35
  %5 = load i32, ptr %4, align 8, !dbg !35
  %6 = load ptr, ptr %2, align 8, !dbg !36
  %7 = getelementptr inbounds nuw %struct.S1Ty, ptr %6, i32 0, i32 1, !dbg !37
  %8 = load float, ptr %7, align 4, !dbg !37
  %9 = fpext float %8 to double, !dbg !36
  %10 = load ptr, ptr %2, align 8, !dbg !38
  %11 = getelementptr inbounds nuw %struct.S1Ty, ptr %10, i32 0, i32 2, !dbg !39
  %12 = load double, ptr %11, align 8, !dbg !39
  %13 = load ptr, ptr %2, align 8, !dbg !40
  %14 = getelementptr inbounds nuw %struct.S1Ty, ptr %13, i32 0, i32 3, !dbg !41
  %15 = load i64, ptr %14, align 8, !dbg !41
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %5, double noundef %9, double noundef %12, i64 noundef %15), !dbg !42
  ret void, !dbg !43
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !44 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.S2Ty, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !47, !DIExpression(), !53)
  %3 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !54
  %4 = getelementptr inbounds nuw %struct.S1Ty, ptr %3, i32 0, i32 0, !dbg !55
  store i32 1, ptr %4, align 8, !dbg !56
  %5 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !57
  %6 = getelementptr inbounds nuw %struct.S1Ty, ptr %5, i32 0, i32 1, !dbg !58
  store float 1.234200e+02, ptr %6, align 4, !dbg !59
  %7 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !60
  %8 = getelementptr inbounds nuw %struct.S1Ty, ptr %7, i32 0, i32 2, !dbg !61
  store double 1.900000e+01, ptr %8, align 8, !dbg !62
  %9 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !63
  %10 = getelementptr inbounds nuw %struct.S1Ty, ptr %9, i32 0, i32 3, !dbg !64
  store i64 123455678902, ptr %10, align 8, !dbg !65
  %11 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !66
  %12 = getelementptr inbounds nuw %struct.S1Ty, ptr %11, i32 0, i32 0, !dbg !67
  store i32 2, ptr %12, align 8, !dbg !68
  %13 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !69
  %14 = getelementptr inbounds nuw %struct.S1Ty, ptr %13, i32 0, i32 1, !dbg !70
  store float 2.342000e+01, ptr %14, align 4, !dbg !71
  %15 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !72
  %16 = getelementptr inbounds nuw %struct.S1Ty, ptr %15, i32 0, i32 2, !dbg !73
  store double 2.900000e+01, ptr %16, align 8, !dbg !74
  %17 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !75
  %18 = getelementptr inbounds nuw %struct.S1Ty, ptr %17, i32 0, i32 3, !dbg !76
  store i64 23455678902, ptr %18, align 8, !dbg !77
  %19 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 0, !dbg !78
  call void @printS1(ptr noundef %19), !dbg !79
  %20 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !80
  call void @printS1(ptr noundef %20), !dbg !81
  ret i32 0, !dbg !82
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/StructModifyTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "5b010a31371ecea94fe52ba78b800296")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 18)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "printS1", scope: !2, file: !2, line: 13, type: !17, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !31)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19}
!19 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !20, size: 64)
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "S1Ty", file: !2, line: 6, baseType: !21)
!21 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 1, size: 192, elements: !22)
!22 = !{!23, !25, !27, !29}
!23 = !DIDerivedType(tag: DW_TAG_member, name: "w", scope: !21, file: !2, line: 2, baseType: !24, size: 32)
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !21, file: !2, line: 3, baseType: !26, size: 32, offset: 32)
!26 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !21, file: !2, line: 4, baseType: !28, size: 64, offset: 64)
!28 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "z", scope: !21, file: !2, line: 5, baseType: !30, size: 64, offset: 128)
!30 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!31 = !{}
!32 = !DILocalVariable(name: "V", arg: 1, scope: !16, file: !2, line: 13, type: !19)
!33 = !DILocation(line: 13, column: 20, scope: !16)
!34 = !DILocation(line: 14, column: 32, scope: !16)
!35 = !DILocation(line: 14, column: 35, scope: !16)
!36 = !DILocation(line: 14, column: 38, scope: !16)
!37 = !DILocation(line: 14, column: 41, scope: !16)
!38 = !DILocation(line: 14, column: 44, scope: !16)
!39 = !DILocation(line: 14, column: 47, scope: !16)
!40 = !DILocation(line: 14, column: 50, scope: !16)
!41 = !DILocation(line: 14, column: 53, scope: !16)
!42 = !DILocation(line: 14, column: 3, scope: !16)
!43 = !DILocation(line: 15, column: 1, scope: !16)
!44 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 17, type: !45, scopeLine: 17, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !31)
!45 = !DISubroutineType(types: !46)
!46 = !{!24}
!47 = !DILocalVariable(name: "E", scope: !44, file: !2, line: 18, type: !48)
!48 = !DIDerivedType(tag: DW_TAG_typedef, name: "S2Ty", file: !2, line: 10, baseType: !49)
!49 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 8, size: 384, elements: !50)
!50 = !{!51, !52}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !49, file: !2, line: 9, baseType: !20, size: 192)
!52 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !49, file: !2, line: 9, baseType: !20, size: 192, offset: 192)
!53 = !DILocation(line: 18, column: 8, scope: !44)
!54 = !DILocation(line: 19, column: 5, scope: !44)
!55 = !DILocation(line: 19, column: 7, scope: !44)
!56 = !DILocation(line: 19, column: 9, scope: !44)
!57 = !DILocation(line: 20, column: 5, scope: !44)
!58 = !DILocation(line: 20, column: 7, scope: !44)
!59 = !DILocation(line: 20, column: 9, scope: !44)
!60 = !DILocation(line: 21, column: 5, scope: !44)
!61 = !DILocation(line: 21, column: 7, scope: !44)
!62 = !DILocation(line: 21, column: 9, scope: !44)
!63 = !DILocation(line: 22, column: 5, scope: !44)
!64 = !DILocation(line: 22, column: 7, scope: !44)
!65 = !DILocation(line: 22, column: 9, scope: !44)
!66 = !DILocation(line: 23, column: 5, scope: !44)
!67 = !DILocation(line: 23, column: 7, scope: !44)
!68 = !DILocation(line: 23, column: 9, scope: !44)
!69 = !DILocation(line: 24, column: 5, scope: !44)
!70 = !DILocation(line: 24, column: 7, scope: !44)
!71 = !DILocation(line: 24, column: 9, scope: !44)
!72 = !DILocation(line: 25, column: 5, scope: !44)
!73 = !DILocation(line: 25, column: 7, scope: !44)
!74 = !DILocation(line: 25, column: 9, scope: !44)
!75 = !DILocation(line: 26, column: 5, scope: !44)
!76 = !DILocation(line: 26, column: 7, scope: !44)
!77 = !DILocation(line: 26, column: 9, scope: !44)
!78 = !DILocation(line: 28, column: 14, scope: !44)
!79 = !DILocation(line: 28, column: 3, scope: !44)
!80 = !DILocation(line: 29, column: 14, scope: !44)
!81 = !DILocation(line: 29, column: 3, scope: !44)
!82 = !DILocation(line: 30, column: 3, scope: !44)
