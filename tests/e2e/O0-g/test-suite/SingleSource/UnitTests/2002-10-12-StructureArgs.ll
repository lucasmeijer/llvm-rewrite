; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.vec2 = type { double, double }

@.str = private unnamed_addr constant [16 x i8] c"%f, %f, %f, %f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @print(double %0, double %1, double %2, double %3) #0 !dbg !16 {
  %5 = alloca %struct.vec2, align 8
  %6 = alloca %struct.vec2, align 8
  %7 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 0
  store double %0, ptr %7, align 8
  %8 = getelementptr inbounds nuw { double, double }, ptr %5, i32 0, i32 1
  store double %1, ptr %8, align 8
  %9 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 0
  store double %2, ptr %9, align 8
  %10 = getelementptr inbounds nuw { double, double }, ptr %6, i32 0, i32 1
  store double %3, ptr %10, align 8
    #dbg_declare(ptr %5, !25, !DIExpression(), !26)
    #dbg_declare(ptr %6, !27, !DIExpression(), !28)
  %11 = getelementptr inbounds nuw %struct.vec2, ptr %5, i32 0, i32 0, !dbg !29
  %12 = load double, ptr %11, align 8, !dbg !29
  %13 = getelementptr inbounds nuw %struct.vec2, ptr %5, i32 0, i32 1, !dbg !30
  %14 = load double, ptr %13, align 8, !dbg !30
  %15 = getelementptr inbounds nuw %struct.vec2, ptr %6, i32 0, i32 0, !dbg !31
  %16 = load double, ptr %15, align 8, !dbg !31
  %17 = getelementptr inbounds nuw %struct.vec2, ptr %6, i32 0, i32 1, !dbg !32
  %18 = load double, ptr %17, align 8, !dbg !32
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %12, double noundef %14, double noundef %16, double noundef %18), !dbg !33
  ret void, !dbg !34
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.vec2, align 8
  %3 = alloca %struct.vec2, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !39, !DIExpression(), !40)
    #dbg_declare(ptr %3, !41, !DIExpression(), !42)
  %4 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 0, !dbg !43
  store double 5.000000e-01, ptr %4, align 8, !dbg !44
  %5 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 1, !dbg !45
  store double 1.200000e+00, ptr %5, align 8, !dbg !46
  %6 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 0, !dbg !47
  store double -1.230100e+02, ptr %6, align 8, !dbg !48
  %7 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 1, !dbg !49
  store double f0x3FD5555555555555, ptr %7, align 8, !dbg !50
  %8 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !51
  %9 = load double, ptr %8, align 8, !dbg !51
  %10 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !51
  %11 = load double, ptr %10, align 8, !dbg !51
  %12 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !51
  %13 = load double, ptr %12, align 8, !dbg !51
  %14 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !51
  %15 = load double, ptr %14, align 8, !dbg !51
  call void @print(double %9, double %11, double %13, double %15), !dbg !51
  ret i32 0, !dbg !52
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c", directory: ".", checksumkind: CSK_MD5, checksum: "ab16962c76489ca8bc539e15412d0e85")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "print", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19, !19}
!19 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "vec2", file: !2, line: 3, size: 128, elements: !20)
!20 = !{!21, !23}
!21 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !19, file: !2, line: 3, baseType: !22, size: 64)
!22 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !19, file: !2, line: 3, baseType: !22, size: 64, offset: 64)
!24 = !{}
!25 = !DILocalVariable(name: "S", arg: 1, scope: !16, file: !2, line: 5, type: !19)
!26 = !DILocation(line: 5, column: 24, scope: !16)
!27 = !DILocalVariable(name: "T", arg: 2, scope: !16, file: !2, line: 5, type: !19)
!28 = !DILocation(line: 5, column: 39, scope: !16)
!29 = !DILocation(line: 6, column: 31, scope: !16)
!30 = !DILocation(line: 6, column: 36, scope: !16)
!31 = !DILocation(line: 6, column: 41, scope: !16)
!32 = !DILocation(line: 6, column: 46, scope: !16)
!33 = !DILocation(line: 6, column: 2, scope: !16)
!34 = !DILocation(line: 7, column: 1, scope: !16)
!35 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !36, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!36 = !DISubroutineType(types: !37)
!37 = !{!38}
!38 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!39 = !DILocalVariable(name: "U", scope: !35, file: !2, line: 10, type: !19)
!40 = !DILocation(line: 10, column: 14, scope: !35)
!41 = !DILocalVariable(name: "V", scope: !35, file: !2, line: 10, type: !19)
!42 = !DILocation(line: 10, column: 17, scope: !35)
!43 = !DILocation(line: 11, column: 4, scope: !35)
!44 = !DILocation(line: 11, column: 6, scope: !35)
!45 = !DILocation(line: 11, column: 14, scope: !35)
!46 = !DILocation(line: 11, column: 16, scope: !35)
!47 = !DILocation(line: 12, column: 4, scope: !35)
!48 = !DILocation(line: 12, column: 6, scope: !35)
!49 = !DILocation(line: 12, column: 19, scope: !35)
!50 = !DILocation(line: 12, column: 21, scope: !35)
!51 = !DILocation(line: 13, column: 2, scope: !35)
!52 = !DILocation(line: 14, column: 2, scope: !35)
