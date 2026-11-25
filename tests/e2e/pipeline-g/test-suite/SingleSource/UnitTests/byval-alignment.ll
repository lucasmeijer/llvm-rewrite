; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/byval-alignment.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.s0 = type { x86_fp80, x86_fp80 }

@g0 = dso_local global %struct.s0 zeroinitializer, align 16, !dbg !0
@__const.main.a = private unnamed_addr constant %struct.s0 { x86_fp80 1.000000e+00, x86_fp80 2.000000e+00 }, align 16
@.str = private unnamed_addr constant [24 x i8] c"g0.x: %.4f, g0.y: %.4f\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @f0(i32 noundef %0, ptr noundef byval(%struct.s0) align 16 %1) #0 !dbg !29 {
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !36
    #dbg_declare(ptr %3, !34, !DIExpression(), !37)
    #dbg_declare(ptr %1, !35, !DIExpression(), !38)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 @g0, ptr align 16 %1, i64 32, i1 false), !dbg !39, !tbaa.struct !40
  %4 = load i32, ptr %3, align 4, !dbg !43, !tbaa !36
  %5 = sitofp i32 %4 to x86_fp80, !dbg !43
  %6 = load x86_fp80, ptr @g0, align 16, !dbg !44, !tbaa !45
  %7 = fadd x86_fp80 %6, %5, !dbg !47
  store x86_fp80 %7, ptr @g0, align 16, !dbg !48, !tbaa !45
  %8 = load i32, ptr %3, align 4, !dbg !49, !tbaa !36
  %9 = sitofp i32 %8 to x86_fp80, !dbg !49
  %10 = load x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @g0, i64 16), align 16, !dbg !50, !tbaa !51
  %11 = fadd x86_fp80 %10, %9, !dbg !52
  store x86_fp80 %11, ptr getelementptr inbounds nuw (i8, ptr @g0, i64 16), align 16, !dbg !53, !tbaa !51
  ret void, !dbg !54
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #2 !dbg !55 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.s0, align 16
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !60
    #dbg_declare(ptr %2, !59, !DIExpression(), !61)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %2, ptr align 16 @__const.main.a, i64 32, i1 false), !dbg !62
  call void @f0(i32 noundef 1, ptr noundef byval(%struct.s0) align 16 %2), !dbg !63
  %3 = load x86_fp80, ptr @g0, align 16, !dbg !64, !tbaa !45
  %4 = fptrunc x86_fp80 %3 to double, !dbg !65
  %5 = load x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @g0, i64 16), align 16, !dbg !66, !tbaa !51
  %6 = fptrunc x86_fp80 %5 to double, !dbg !67
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4, double noundef %6), !dbg !68
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !69
  ret i32 0, !dbg !70
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !71 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!18, !19, !20, !21, !22}
!llvm.ident = !{!23}
!llvm.errno.tbaa = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "g0", scope: !2, file: !3, line: 7, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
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
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = !{!25, !26, i64 0}
!25 = !{!"__libc_errno", !26, i64 0}
!26 = !{!"int", !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C/C++ TBAA"}
!29 = distinct !DISubprogram(name: "f0", scope: !3, file: !3, line: 10, type: !30, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !33, keyInstructions: true)
!30 = !DISubroutineType(types: !31)
!31 = !{null, !32, !13}
!32 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!33 = !{!34, !35}
!34 = !DILocalVariable(name: "i", arg: 1, scope: !29, file: !3, line: 10, type: !32)
!35 = !DILocalVariable(name: "y", arg: 2, scope: !29, file: !3, line: 10, type: !13)
!36 = !{!26, !26, i64 0}
!37 = !DILocation(line: 10, column: 13, scope: !29)
!38 = !DILocation(line: 10, column: 26, scope: !29)
!39 = !DILocation(line: 11, column: 8, scope: !29, atomGroup: 1, atomRank: 1)
!40 = !{i64 0, i64 16, !41, i64 16, i64 16, !41}
!41 = !{!42, !42, i64 0}
!42 = !{!"long double", !27, i64 0}
!43 = !DILocation(line: 12, column: 11, scope: !29)
!44 = !DILocation(line: 12, column: 8, scope: !29)
!45 = !{!46, !42, i64 0}
!46 = !{!"s0", !42, i64 0, !42, i64 16}
!47 = !DILocation(line: 12, column: 8, scope: !29, atomGroup: 2, atomRank: 2)
!48 = !DILocation(line: 12, column: 8, scope: !29, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 13, column: 11, scope: !29)
!50 = !DILocation(line: 13, column: 8, scope: !29)
!51 = !{!46, !42, i64 16}
!52 = !DILocation(line: 13, column: 8, scope: !29, atomGroup: 3, atomRank: 2)
!53 = !DILocation(line: 13, column: 8, scope: !29, atomGroup: 3, atomRank: 1)
!54 = !DILocation(line: 14, column: 1, scope: !29, atomGroup: 4, atomRank: 1)
!55 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 16, type: !56, scopeLine: 16, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !58, keyInstructions: true)
!56 = !DISubroutineType(types: !57)
!57 = !{!32}
!58 = !{!59}
!59 = !DILocalVariable(name: "a", scope: !55, file: !3, line: 17, type: !13)
!60 = !DILocation(line: 17, column: 3, scope: !55)
!61 = !DILocation(line: 17, column: 13, scope: !55)
!62 = !DILocation(line: 17, column: 13, scope: !55, atomGroup: 1, atomRank: 1)
!63 = !DILocation(line: 18, column: 3, scope: !55)
!64 = !DILocation(line: 19, column: 50, scope: !55)
!65 = !DILocation(line: 19, column: 38, scope: !55)
!66 = !DILocation(line: 19, column: 65, scope: !55)
!67 = !DILocation(line: 19, column: 53, scope: !55)
!68 = !DILocation(line: 19, column: 3, scope: !55)
!69 = !DILocation(line: 21, column: 1, scope: !55)
!70 = !DILocation(line: 20, column: 3, scope: !55, atomGroup: 3, atomRank: 1)
!71 = !DISubprogram(name: "printf", scope: !72, file: !72, line: 370, type: !73, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!72 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!73 = !DISubroutineType(types: !74)
!74 = !{!32, !75, null}
!75 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !76)
!76 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !77, size: 64)
!77 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
