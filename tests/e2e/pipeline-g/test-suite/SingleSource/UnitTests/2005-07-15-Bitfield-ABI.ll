; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%union.anon = type { i32 }

@.str = private unnamed_addr constant [4 x i8] c"%x\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @test(ptr noundef %0, i32 noundef %1) #0 !dbg !20 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !33
    #dbg_declare(ptr %3, !31, !DIExpression(), !36)
  store i32 %1, ptr %4, align 4, !tbaa !37
    #dbg_declare(ptr %4, !32, !DIExpression(), !38)
  %5 = load i32, ptr %4, align 4, !dbg !39, !tbaa !37
  %6 = load ptr, ptr %3, align 8, !dbg !40, !tbaa !33
  %7 = load i32, ptr %6, align 4, !dbg !41
  %8 = and i32 %5, 15, !dbg !41
  %9 = shl i32 %8, 6, !dbg !41
  %10 = and i32 %7, -961, !dbg !41
  %11 = or i32 %10, %9, !dbg !42
  store i32 %11, ptr %6, align 4, !dbg !43
  %12 = shl i32 %8, 28, !dbg !41
  %13 = ashr i32 %12, 28, !dbg !41
  ret void, !dbg !44
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !45 {
  %1 = alloca i32, align 4
  %2 = alloca %union.anon, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !54
    #dbg_declare(ptr %2, !53, !DIExpression(), !55)
  store i32 -1, ptr %2, align 4, !dbg !56, !tbaa !57
  call void @test(ptr noundef %2, i32 noundef 0), !dbg !58
  %3 = load i32, ptr %2, align 4, !dbg !59, !tbaa !57
  %4 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %3), !dbg !60
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !61
  ret i32 0, !dbg !62
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !63 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-07-15-Bitfield-ABI.c", directory: ".", checksumkind: CSK_MD5, checksum: "912266ffc7866def147ff05463ba479f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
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
!20 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 9, type: !21, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !30, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23, !27}
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !24, size: 64)
!24 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "X", file: !2, line: 3, size: 32, elements: !25)
!25 = !{!26, !28, !29}
!26 = !DIDerivedType(tag: DW_TAG_member, name: "Q", scope: !24, file: !2, line: 4, baseType: !27, size: 6, flags: DIFlagBitField, extraData: i64 0)
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !24, file: !2, line: 5, baseType: !27, size: 4, offset: 6, flags: DIFlagBitField, extraData: i64 0)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "Z", scope: !24, file: !2, line: 6, baseType: !27, size: 22, offset: 10, flags: DIFlagBitField, extraData: i64 0)
!30 = !{!31, !32}
!31 = !DILocalVariable(name: "P", arg: 1, scope: !20, file: !2, line: 9, type: !23)
!32 = !DILocalVariable(name: "A", arg: 2, scope: !20, file: !2, line: 9, type: !27)
!33 = !{!34, !34, i64 0}
!34 = !{!"p1 _ZTS1X", !35, i64 0}
!35 = !{!"any pointer", !18, i64 0}
!36 = !DILocation(line: 9, column: 21, scope: !20)
!37 = !{!17, !17, i64 0}
!38 = !DILocation(line: 9, column: 28, scope: !20)
!39 = !DILocation(line: 10, column: 11, scope: !20)
!40 = !DILocation(line: 10, column: 4, scope: !20)
!41 = !DILocation(line: 10, column: 9, scope: !20)
!42 = !DILocation(line: 10, column: 9, scope: !20, atomGroup: 1, atomRank: 2)
!43 = !DILocation(line: 10, column: 9, scope: !20, atomGroup: 1, atomRank: 1)
!44 = !DILocation(line: 11, column: 1, scope: !20, atomGroup: 2, atomRank: 1)
!45 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 15, type: !46, scopeLine: 15, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !48, keyInstructions: true)
!46 = !DISubroutineType(types: !47)
!47 = !{!27}
!48 = !{!49, !53}
!49 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !45, file: !2, line: 16, size: 32, elements: !50)
!50 = !{!51, !52}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !49, file: !2, line: 17, baseType: !27, size: 32)
!52 = !DIDerivedType(tag: DW_TAG_member, name: "Z", scope: !49, file: !2, line: 18, baseType: !24, size: 32)
!53 = !DILocalVariable(name: "U", scope: !45, file: !2, line: 19, type: !49)
!54 = !DILocation(line: 16, column: 3, scope: !45)
!55 = !DILocation(line: 19, column: 5, scope: !45)
!56 = !DILocation(line: 20, column: 7, scope: !45, atomGroup: 1, atomRank: 1)
!57 = !{!18, !18, i64 0}
!58 = !DILocation(line: 21, column: 3, scope: !45)
!59 = !DILocation(line: 22, column: 20, scope: !45)
!60 = !DILocation(line: 22, column: 3, scope: !45)
!61 = !DILocation(line: 24, column: 1, scope: !45)
!62 = !DILocation(line: 23, column: 3, scope: !45, atomGroup: 3, atomRank: 1)
!63 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 13, type: !64, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!64 = !DISubroutineType(types: !65)
!65 = !{!27, !66, null}
!66 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !67, size: 64)
!67 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
