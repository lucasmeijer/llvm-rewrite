; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/PR1386.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/PR1386.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/PR1386.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.X = type { i128 }

@.str = private unnamed_addr constant [16 x i8] c"bad bits: %llx\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !27 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.X, align 1
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !40
    #dbg_declare(ptr %2, !32, !DIExpression(), !41)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !42
    #dbg_declare(ptr %3, !39, !DIExpression(), !43)
  %4 = load i128, ptr %2, align 1, !dbg !44
  %5 = and i128 %4, -16, !dbg !44
  %6 = or i128 %5, 15, !dbg !45
  store i128 %6, ptr %2, align 1, !dbg !46
  %7 = load i128, ptr %2, align 1, !dbg !47
  %8 = and i128 %7, -295147905179352825841, !dbg !47
  %9 = or i128 %8, 295147905179352825840, !dbg !48
  store i128 %9, ptr %2, align 1, !dbg !49
  %10 = load i128, ptr %2, align 1, !dbg !50
  %11 = and i128 %10, 295147905179352825855, !dbg !50
  %12 = or i128 %11, -295147905179352825856, !dbg !51
  store i128 %12, ptr %2, align 1, !dbg !52
  %13 = getelementptr inbounds i64, ptr %2, i64 1, !dbg !53
  %14 = load i64, ptr %13, align 1, !dbg !53, !tbaa !54
  %15 = xor i64 -1, %14, !dbg !56
  store i64 %15, ptr %3, align 8, !dbg !57, !tbaa !54
  %16 = load i64, ptr %3, align 8, !dbg !58, !tbaa !54
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %16), !dbg !59
  %18 = load i64, ptr %3, align 8, !dbg !60, !tbaa !54
  %19 = icmp ne i64 %18, 0, !dbg !61
  %20 = zext i1 %19 to i32, !dbg !62
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !63
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !63
  ret i32 %20, !dbg !64
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !65 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/PR1386.c", directory: ".", checksumkind: CSK_MD5, checksum: "112928762bfd52aae076459b3494e8ff")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !15, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !14}
!9 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint64_t", file: !10, line: 27, baseType: !11)
!10 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!11 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint64_t", file: !12, line: 45, baseType: !13)
!12 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!13 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!15 = !{!0}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 10, type: !28, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !31, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!30}
!30 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!31 = !{!32, !39}
!32 = !DILocalVariable(name: "x", scope: !27, file: !2, line: 12, type: !33)
!33 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "X", file: !2, line: 4, size: 128, elements: !34)
!34 = !{!35, !37, !38}
!35 = !DIDerivedType(tag: DW_TAG_member, name: "pad", scope: !33, file: !2, line: 5, baseType: !36, size: 4, flags: DIFlagBitField, extraData: i64 0)
!36 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !33, file: !2, line: 6, baseType: !9, size: 64, offset: 4, flags: DIFlagBitField, extraData: i64 0)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !33, file: !2, line: 7, baseType: !9, size: 60, offset: 68, flags: DIFlagBitField, extraData: i64 0)
!39 = !DILocalVariable(name: "bad_bits", scope: !27, file: !2, line: 13, type: !9)
!40 = !DILocation(line: 12, column: 3, scope: !27)
!41 = !DILocation(line: 12, column: 12, scope: !27)
!42 = !DILocation(line: 13, column: 3, scope: !27)
!43 = !DILocation(line: 13, column: 12, scope: !27)
!44 = !DILocation(line: 15, column: 9, scope: !27)
!45 = !DILocation(line: 15, column: 9, scope: !27, atomGroup: 1, atomRank: 2)
!46 = !DILocation(line: 15, column: 9, scope: !27, atomGroup: 1, atomRank: 1)
!47 = !DILocation(line: 16, column: 7, scope: !27)
!48 = !DILocation(line: 16, column: 7, scope: !27, atomGroup: 2, atomRank: 2)
!49 = !DILocation(line: 16, column: 7, scope: !27, atomGroup: 2, atomRank: 1)
!50 = !DILocation(line: 17, column: 7, scope: !27)
!51 = !DILocation(line: 17, column: 7, scope: !27, atomGroup: 3, atomRank: 2)
!52 = !DILocation(line: 17, column: 7, scope: !27, atomGroup: 3, atomRank: 1)
!53 = !DILocation(line: 19, column: 34, scope: !27)
!54 = !{!55, !55, i64 0}
!55 = !{!"long", !25, i64 0}
!56 = !DILocation(line: 19, column: 32, scope: !27, atomGroup: 4, atomRank: 2)
!57 = !DILocation(line: 19, column: 12, scope: !27, atomGroup: 4, atomRank: 1)
!58 = !DILocation(line: 20, column: 30, scope: !27)
!59 = !DILocation(line: 20, column: 3, scope: !27)
!60 = !DILocation(line: 21, column: 10, scope: !27)
!61 = !DILocation(line: 21, column: 19, scope: !27, atomGroup: 6, atomRank: 3)
!62 = !DILocation(line: 21, column: 19, scope: !27, atomGroup: 6, atomRank: 2)
!63 = !DILocation(line: 22, column: 1, scope: !27)
!64 = !DILocation(line: 21, column: 3, scope: !27, atomGroup: 6, atomRank: 1)
!65 = !DISubprogram(name: "printf", scope: !66, file: !66, line: 370, type: !67, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!66 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!67 = !DISubroutineType(types: !68)
!68 = !{!30, !69, null}
!69 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !70)
!70 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !71, size: 64)
!71 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
