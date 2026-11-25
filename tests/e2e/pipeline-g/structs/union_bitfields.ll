; @source: tests/e2e/src/structs/union_bitfields.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/union_bitfields.c'
source_filename = "tests/e2e/src/structs/union_bitfields.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.u = type { i32 }
%struct.flags = type { i32 }

@.str = private unnamed_addr constant [12 x i8] c"%08x %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"%u %u %d %u %zu\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca %union.u, align 4
  %3 = alloca %struct.flags, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !49
    #dbg_declare(ptr %2, !30, !DIExpression(), !50)
  store float 1.000000e+00, ptr %2, align 4, !dbg !51, !tbaa !52
  %4 = load i32, ptr %2, align 4, !dbg !53, !tbaa !52
  %5 = getelementptr inbounds [4 x i8], ptr %2, i64 0, i64 0, !dbg !54
  %6 = load i8, ptr %5, align 4, !dbg !54, !tbaa !52
  %7 = zext i8 %6 to i32, !dbg !54
  %8 = getelementptr inbounds [4 x i8], ptr %2, i64 0, i64 3, !dbg !55
  %9 = load i8, ptr %8, align 1, !dbg !55, !tbaa !52
  %10 = zext i8 %9 to i32, !dbg !55
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %4, i32 noundef %7, i32 noundef %10), !dbg !56
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !57
    #dbg_declare(ptr %3, !42, !DIExpression(), !58)
  call void @llvm.memset.p0.i64(ptr align 4 %3, i8 0, i64 4, i1 false), !dbg !59
  %12 = load i32, ptr %3, align 4, !dbg !60
  %13 = and i32 %12, -8, !dbg !60
  %14 = or i32 %13, 5, !dbg !61
  store i32 %14, ptr %3, align 4, !dbg !62
  %15 = load i32, ptr %3, align 4, !dbg !63
  %16 = and i32 %15, -249, !dbg !63
  %17 = or i32 %16, 248, !dbg !64
  store i32 %17, ptr %3, align 4, !dbg !65
  %18 = load i32, ptr %3, align 4, !dbg !66
  %19 = and i32 %18, -3841, !dbg !66
  %20 = or i32 %19, 3328, !dbg !67
  store i32 %20, ptr %3, align 4, !dbg !68
  %21 = load i32, ptr %3, align 4, !dbg !69
  %22 = and i32 %21, 4095, !dbg !69
  %23 = or i32 %22, -198967296, !dbg !70
  store i32 %23, ptr %3, align 4, !dbg !71
  %24 = load i32, ptr %3, align 4, !dbg !72
  %25 = and i32 %24, 7, !dbg !72
  %26 = add nsw i32 %25, 4, !dbg !72
  %27 = load i32, ptr %3, align 4, !dbg !72
  %28 = and i32 %26, 7, !dbg !72
  %29 = and i32 %27, -8, !dbg !72
  %30 = or i32 %29, %28, !dbg !73
  store i32 %30, ptr %3, align 4, !dbg !74
  %31 = load i32, ptr %3, align 4, !dbg !75
  %32 = and i32 %31, 7, !dbg !75
  %33 = load i32, ptr %3, align 4, !dbg !76
  %34 = lshr i32 %33, 3, !dbg !76
  %35 = and i32 %34, 31, !dbg !76
  %36 = load i32, ptr %3, align 4, !dbg !77
  %37 = shl i32 %36, 20, !dbg !77
  %38 = ashr i32 %37, 28, !dbg !77
  %39 = load i32, ptr %3, align 4, !dbg !78
  %40 = lshr i32 %39, 12, !dbg !78
  %41 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, i32 noundef %35, i32 noundef %38, i32 noundef %40, i64 noundef 4), !dbg !79
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !80
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !80
  ret i32 0, !dbg !81
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !82 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/union_bitfields.c", directory: ".", checksumkind: CSK_MD5, checksum: "531d30796298d8b0969aa10b0b830cb4")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 12)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !26, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !42}
!30 = !DILocalVariable(name: "x", scope: !25, file: !2, line: 6, type: !31)
!31 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "u", file: !2, line: 3, size: 32, elements: !32)
!32 = !{!33, !35, !37}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !31, file: !2, line: 3, baseType: !34, size: 32)
!34 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "f", scope: !31, file: !2, line: 3, baseType: !36, size: 32)
!36 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !31, file: !2, line: 3, baseType: !38, size: 32)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !39, size: 32, elements: !40)
!39 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!40 = !{!41}
!41 = !DISubrange(count: 4)
!42 = !DILocalVariable(name: "f", scope: !25, file: !2, line: 9, type: !43)
!43 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "flags", file: !2, line: 4, size: 32, elements: !44)
!44 = !{!45, !46, !47, !48}
!45 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !43, file: !2, line: 4, baseType: !34, size: 3, flags: DIFlagBitField, extraData: i64 0)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !43, file: !2, line: 4, baseType: !34, size: 5, offset: 3, flags: DIFlagBitField, extraData: i64 0)
!47 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !43, file: !2, line: 4, baseType: !28, size: 4, offset: 8, flags: DIFlagBitField, extraData: i64 0)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !43, file: !2, line: 4, baseType: !34, size: 20, offset: 12, flags: DIFlagBitField, extraData: i64 0)
!49 = !DILocation(line: 6, column: 3, scope: !25)
!50 = !DILocation(line: 6, column: 11, scope: !25)
!51 = !DILocation(line: 7, column: 7, scope: !25, atomGroup: 1, atomRank: 1)
!52 = !{!23, !23, i64 0}
!53 = !DILocation(line: 8, column: 28, scope: !25)
!54 = !DILocation(line: 8, column: 31, scope: !25)
!55 = !DILocation(line: 8, column: 39, scope: !25)
!56 = !DILocation(line: 8, column: 3, scope: !25)
!57 = !DILocation(line: 9, column: 3, scope: !25)
!58 = !DILocation(line: 9, column: 16, scope: !25)
!59 = !DILocation(line: 10, column: 3, scope: !25, atomGroup: 2, atomRank: 1)
!60 = !DILocation(line: 11, column: 7, scope: !25)
!61 = !DILocation(line: 11, column: 7, scope: !25, atomGroup: 3, atomRank: 2)
!62 = !DILocation(line: 11, column: 7, scope: !25, atomGroup: 3, atomRank: 1)
!63 = !DILocation(line: 11, column: 16, scope: !25)
!64 = !DILocation(line: 11, column: 16, scope: !25, atomGroup: 4, atomRank: 2)
!65 = !DILocation(line: 11, column: 16, scope: !25, atomGroup: 4, atomRank: 1)
!66 = !DILocation(line: 11, column: 26, scope: !25)
!67 = !DILocation(line: 11, column: 26, scope: !25, atomGroup: 5, atomRank: 2)
!68 = !DILocation(line: 11, column: 26, scope: !25, atomGroup: 5, atomRank: 1)
!69 = !DILocation(line: 11, column: 36, scope: !25)
!70 = !DILocation(line: 11, column: 36, scope: !25, atomGroup: 6, atomRank: 2)
!71 = !DILocation(line: 11, column: 36, scope: !25, atomGroup: 6, atomRank: 1)
!72 = !DILocation(line: 12, column: 7, scope: !25)
!73 = !DILocation(line: 12, column: 7, scope: !25, atomGroup: 7, atomRank: 2)
!74 = !DILocation(line: 12, column: 7, scope: !25, atomGroup: 7, atomRank: 1)
!75 = !DILocation(line: 13, column: 33, scope: !25)
!76 = !DILocation(line: 13, column: 38, scope: !25)
!77 = !DILocation(line: 13, column: 43, scope: !25)
!78 = !DILocation(line: 13, column: 48, scope: !25)
!79 = !DILocation(line: 13, column: 3, scope: !25)
!80 = !DILocation(line: 15, column: 1, scope: !25)
!81 = !DILocation(line: 14, column: 3, scope: !25, atomGroup: 9, atomRank: 1)
!82 = !DISubprogram(name: "printf", scope: !83, file: !83, line: 370, type: !84, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!83 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!84 = !DISubroutineType(types: !85)
!85 = !{!28, !86, null}
!86 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !87)
!87 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !88, size: 64)
!88 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
