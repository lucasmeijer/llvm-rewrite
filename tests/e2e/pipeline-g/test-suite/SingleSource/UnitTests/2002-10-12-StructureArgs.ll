; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.vec2 = type { double, double }

@.str = private unnamed_addr constant [16 x i8] c"%f, %f, %f, %f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @print(double %0, double %1, double %2, double %3) #0 !dbg !20 {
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
    #dbg_declare(ptr %5, !29, !DIExpression(), !31)
    #dbg_declare(ptr %6, !30, !DIExpression(), !32)
  %11 = getelementptr inbounds nuw %struct.vec2, ptr %5, i32 0, i32 0, !dbg !33
  %12 = load double, ptr %11, align 8, !dbg !33, !tbaa !34
  %13 = getelementptr inbounds nuw %struct.vec2, ptr %5, i32 0, i32 1, !dbg !37
  %14 = load double, ptr %13, align 8, !dbg !37, !tbaa !38
  %15 = getelementptr inbounds nuw %struct.vec2, ptr %6, i32 0, i32 0, !dbg !39
  %16 = load double, ptr %15, align 8, !dbg !39, !tbaa !34
  %17 = getelementptr inbounds nuw %struct.vec2, ptr %6, i32 0, i32 1, !dbg !40
  %18 = load double, ptr %17, align 8, !dbg !40, !tbaa !38
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %12, double noundef %14, double noundef %16, double noundef %18), !dbg !41
  ret void, !dbg !42
}

declare !dbg !43 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !51 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.vec2, align 8
  %3 = alloca %struct.vec2, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !57
    #dbg_declare(ptr %2, !55, !DIExpression(), !58)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !57
    #dbg_declare(ptr %3, !56, !DIExpression(), !59)
  %4 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 0, !dbg !60
  store double 5.000000e-01, ptr %4, align 8, !dbg !61, !tbaa !34
  %5 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 1, !dbg !62
  store double 1.200000e+00, ptr %5, align 8, !dbg !63, !tbaa !38
  %6 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 0, !dbg !64
  store double -1.230100e+02, ptr %6, align 8, !dbg !65, !tbaa !34
  %7 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 1, !dbg !66
  store double f0x3FD5555555555555, ptr %7, align 8, !dbg !67, !tbaa !38
  %8 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !68
  %9 = load double, ptr %8, align 8, !dbg !68
  %10 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !68
  %11 = load double, ptr %10, align 8, !dbg !68
  %12 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0, !dbg !68
  %13 = load double, ptr %12, align 8, !dbg !68
  %14 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1, !dbg !68
  %15 = load double, ptr %14, align 8, !dbg !68
  call void @print(double %9, double %11, double %13, double %15), !dbg !68
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !69
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !69
  ret i32 0, !dbg !70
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
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgs.c", directory: ".", checksumkind: CSK_MD5, checksum: "ab16962c76489ca8bc539e15412d0e85")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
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
!22 = !{null, !23, !23}
!23 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "vec2", file: !2, line: 3, size: 128, elements: !24)
!24 = !{!25, !27}
!25 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !23, file: !2, line: 3, baseType: !26, size: 64)
!26 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !23, file: !2, line: 3, baseType: !26, size: 64, offset: 64)
!28 = !{!29, !30}
!29 = !DILocalVariable(name: "S", arg: 1, scope: !20, file: !2, line: 5, type: !23)
!30 = !DILocalVariable(name: "T", arg: 2, scope: !20, file: !2, line: 5, type: !23)
!31 = !DILocation(line: 5, column: 24, scope: !20)
!32 = !DILocation(line: 5, column: 39, scope: !20)
!33 = !DILocation(line: 6, column: 31, scope: !20)
!34 = !{!35, !36, i64 0}
!35 = !{!"vec2", !36, i64 0, !36, i64 8}
!36 = !{!"double", !18, i64 0}
!37 = !DILocation(line: 6, column: 36, scope: !20)
!38 = !{!35, !36, i64 8}
!39 = !DILocation(line: 6, column: 41, scope: !20)
!40 = !DILocation(line: 6, column: 46, scope: !20)
!41 = !DILocation(line: 6, column: 2, scope: !20)
!42 = !DILocation(line: 7, column: 1, scope: !20, atomGroup: 1, atomRank: 1)
!43 = !DISubprogram(name: "printf", scope: !44, file: !44, line: 370, type: !45, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!44 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!45 = !DISubroutineType(types: !46)
!46 = !{!47, !48, null}
!47 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!48 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !49)
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !50, size: 64)
!50 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!51 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !52, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !54, keyInstructions: true)
!52 = !DISubroutineType(types: !53)
!53 = !{!47}
!54 = !{!55, !56}
!55 = !DILocalVariable(name: "U", scope: !51, file: !2, line: 10, type: !23)
!56 = !DILocalVariable(name: "V", scope: !51, file: !2, line: 10, type: !23)
!57 = !DILocation(line: 10, column: 2, scope: !51)
!58 = !DILocation(line: 10, column: 14, scope: !51)
!59 = !DILocation(line: 10, column: 17, scope: !51)
!60 = !DILocation(line: 11, column: 4, scope: !51)
!61 = !DILocation(line: 11, column: 6, scope: !51, atomGroup: 1, atomRank: 1)
!62 = !DILocation(line: 11, column: 14, scope: !51)
!63 = !DILocation(line: 11, column: 16, scope: !51, atomGroup: 2, atomRank: 1)
!64 = !DILocation(line: 12, column: 4, scope: !51)
!65 = !DILocation(line: 12, column: 6, scope: !51, atomGroup: 3, atomRank: 1)
!66 = !DILocation(line: 12, column: 19, scope: !51)
!67 = !DILocation(line: 12, column: 21, scope: !51, atomGroup: 4, atomRank: 1)
!68 = !DILocation(line: 13, column: 2, scope: !51)
!69 = !DILocation(line: 15, column: 1, scope: !51)
!70 = !DILocation(line: 14, column: 2, scope: !51, atomGroup: 6, atomRank: 1)
