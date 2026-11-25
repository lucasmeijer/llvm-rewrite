; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.vec2 = type { double, double }

@.str = private unnamed_addr constant [8 x i8] c"%f, %f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @print(double %0, double %1) #0 !dbg !20 {
  %3 = alloca %struct.vec2, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !29, !DIExpression(), !30)
  %6 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 0, !dbg !31
  %7 = load double, ptr %6, align 8, !dbg !31, !tbaa !32
  %8 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 1, !dbg !35
  %9 = load double, ptr %8, align 8, !dbg !35, !tbaa !36
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %7, double noundef %9), !dbg !37
  ret void, !dbg !38
}

declare !dbg !39 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !47 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.vec2, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !52
    #dbg_declare(ptr %2, !51, !DIExpression(), !53)
  %3 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 0, !dbg !54
  store double 5.000000e-01, ptr %3, align 8, !dbg !55, !tbaa !32
  %4 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 1, !dbg !56
  store double 1.200000e+00, ptr %4, align 8, !dbg !57, !tbaa !36
  %5 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !58
  %6 = load double, ptr %5, align 8, !dbg !58
  %7 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !58
  %8 = load double, ptr %7, align 8, !dbg !58
  call void @print(double %6, double %8), !dbg !58
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !59
  ret i32 0, !dbg !60
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c", directory: ".", checksumkind: CSK_MD5, checksum: "1a66c9158fbc84f6692302d85c6e9fe1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 8)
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
!20 = distinct !DISubprogram(name: "print", scope: !2, file: !2, line: 5, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !28, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23}
!23 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "vec2", file: !2, line: 3, size: 128, elements: !24)
!24 = !{!25, !27}
!25 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !23, file: !2, line: 3, baseType: !26, size: 64)
!26 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !23, file: !2, line: 3, baseType: !26, size: 64, offset: 64)
!28 = !{!29}
!29 = !DILocalVariable(name: "S", arg: 1, scope: !20, file: !2, line: 5, type: !23)
!30 = !DILocation(line: 5, column: 24, scope: !20)
!31 = !DILocation(line: 6, column: 23, scope: !20)
!32 = !{!33, !34, i64 0}
!33 = !{!"vec2", !34, i64 0, !34, i64 8}
!34 = !{!"double", !18, i64 0}
!35 = !DILocation(line: 6, column: 28, scope: !20)
!36 = !{!33, !34, i64 8}
!37 = !DILocation(line: 6, column: 2, scope: !20)
!38 = !DILocation(line: 7, column: 1, scope: !20, atomGroup: 1, atomRank: 1)
!39 = !DISubprogram(name: "printf", scope: !40, file: !40, line: 370, type: !41, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!40 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!41 = !DISubroutineType(types: !42)
!42 = !{!43, !44, null}
!43 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!44 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !45)
!45 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !46, size: 64)
!46 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!47 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !48, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !50, keyInstructions: true)
!48 = !DISubroutineType(types: !49)
!49 = !{!43}
!50 = !{!51}
!51 = !DILocalVariable(name: "U", scope: !47, file: !2, line: 10, type: !23)
!52 = !DILocation(line: 10, column: 2, scope: !47)
!53 = !DILocation(line: 10, column: 14, scope: !47)
!54 = !DILocation(line: 11, column: 4, scope: !47)
!55 = !DILocation(line: 11, column: 6, scope: !47, atomGroup: 1, atomRank: 1)
!56 = !DILocation(line: 11, column: 14, scope: !47)
!57 = !DILocation(line: 11, column: 16, scope: !47, atomGroup: 2, atomRank: 1)
!58 = !DILocation(line: 12, column: 2, scope: !47)
!59 = !DILocation(line: 14, column: 1, scope: !47)
!60 = !DILocation(line: 13, column: 2, scope: !47, atomGroup: 4, atomRank: 1)
