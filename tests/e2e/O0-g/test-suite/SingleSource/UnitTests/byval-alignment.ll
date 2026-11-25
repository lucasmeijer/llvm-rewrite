; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.s0 = type { x86_fp80, x86_fp80 }

@g0 = dso_local global %struct.s0 zeroinitializer, align 16, !dbg !0
@__const.main.a = private unnamed_addr constant %struct.s0 { x86_fp80 1.000000e+00, x86_fp80 2.000000e+00 }, align 16
@.str = private unnamed_addr constant [24 x i8] c"g0.x: %.4f, g0.y: %.4f\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @f0(i32 noundef %0, ptr noundef byval(%struct.s0) align 16 %1) #0 !dbg !25 {
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !30, !DIExpression(), !31)
    #dbg_declare(ptr %1, !32, !DIExpression(), !33)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 @g0, ptr align 16 %1, i64 32, i1 false), !dbg !34
  %4 = load i32, ptr %3, align 4, !dbg !35
  %5 = sitofp i32 %4 to x86_fp80, !dbg !35
  %6 = load x86_fp80, ptr @g0, align 16, !dbg !36
  %7 = fadd x86_fp80 %6, %5, !dbg !36
  store x86_fp80 %7, ptr @g0, align 16, !dbg !36
  %8 = load i32, ptr %3, align 4, !dbg !37
  %9 = sitofp i32 %8 to x86_fp80, !dbg !37
  %10 = load x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @g0, i64 16), align 16, !dbg !38
  %11 = fadd x86_fp80 %10, %9, !dbg !38
  store x86_fp80 %11, ptr getelementptr inbounds nuw (i8, ptr @g0, i64 16), align 16, !dbg !38
  ret void, !dbg !39
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !40 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.s0, align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !43, !DIExpression(), !44)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.a, i64 32, i1 false), !dbg !44
  call void @f0(i32 noundef 1, ptr noundef byval(%struct.s0) align 16 %2), !dbg !45
  %3 = load x86_fp80, ptr @g0, align 16, !dbg !46
  %4 = fptrunc x86_fp80 %3 to double, !dbg !47
  %5 = load x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @g0, i64 16), align 16, !dbg !48
  %6 = fptrunc x86_fp80 %5 to double, !dbg !49
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4, double noundef %6), !dbg !50
  ret i32 0, !dbg !51
}

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!18, !19, !20, !21, !22, !23}
!llvm.ident = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "g0", scope: !2, file: !3, line: 7, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c", directory: ".", checksumkind: CSK_MD5, checksum: "e62c5d581f2605bf4d56b5b62c4798c8")
!4 = !{!5}
!5 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!6 = !{!7, !0}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 19, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 192, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 24)
!13 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s0", file: !3, line: 3, size: 256, elements: !14)
!14 = !{!15, !17}
!15 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !13, file: !3, line: 4, baseType: !16, size: 128)
!16 = !DIBasicType(name: "long double", size: 128, encoding: DW_ATE_float)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !13, file: !3, line: 4, baseType: !16, size: 128, offset: 128)
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{i32 7, !"frame-pointer", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = distinct !DISubprogram(name: "f0", scope: !3, file: !3, line: 10, type: !26, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !29)
!26 = !DISubroutineType(types: !27)
!27 = !{null, !28, !13}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{}
!30 = !DILocalVariable(name: "i", arg: 1, scope: !25, file: !3, line: 10, type: !28)
!31 = !DILocation(line: 10, column: 13, scope: !25)
!32 = !DILocalVariable(name: "y", arg: 2, scope: !25, file: !3, line: 10, type: !13)
!33 = !DILocation(line: 10, column: 26, scope: !25)
!34 = !DILocation(line: 11, column: 8, scope: !25)
!35 = !DILocation(line: 12, column: 11, scope: !25)
!36 = !DILocation(line: 12, column: 8, scope: !25)
!37 = !DILocation(line: 13, column: 11, scope: !25)
!38 = !DILocation(line: 13, column: 8, scope: !25)
!39 = !DILocation(line: 14, column: 1, scope: !25)
!40 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !41, scopeLine: 16, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !29)
!41 = !DISubroutineType(types: !42)
!42 = !{!28}
!43 = !DILocalVariable(name: "a", scope: !40, file: !3, line: 17, type: !13)
!44 = !DILocation(line: 17, column: 13, scope: !40)
!45 = !DILocation(line: 18, column: 3, scope: !40)
!46 = !DILocation(line: 19, column: 50, scope: !40)
!47 = !DILocation(line: 19, column: 38, scope: !40)
!48 = !DILocation(line: 19, column: 65, scope: !40)
!49 = !DILocation(line: 19, column: 53, scope: !40)
!50 = !DILocation(line: 19, column: 3, scope: !40)
!51 = !DILocation(line: 20, column: 3, scope: !40)
