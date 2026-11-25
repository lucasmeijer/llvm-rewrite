; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.rtx_def = type { i8, [3 x i8] }

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local void @i2(ptr noundef %0) #0 !dbg !20 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !31
    #dbg_declare(ptr %2, !30, !DIExpression(), !34)
  %3 = load ptr, ptr %2, align 8, !dbg !35, !tbaa !31
  %4 = load i8, ptr %3, align 4, !dbg !36
  %5 = and i8 %4, -2, !dbg !36
  %6 = or i8 %5, 0, !dbg !37
  store i8 %6, ptr %3, align 4, !dbg !38
  ret void, !dbg !39
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !40 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.rtx_def, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !46
    #dbg_declare(ptr %2, !45, !DIExpression(), !47)
  %3 = load i8, ptr %2, align 4, !dbg !48
  %4 = and i8 %3, -3, !dbg !48
  %5 = or i8 %4, 2, !dbg !49
  store i8 %5, ptr %2, align 4, !dbg !50
  call void @i2(ptr noundef %2), !dbg !51
  %6 = load i8, ptr %2, align 4, !dbg !52
  %7 = and i8 %6, 1, !dbg !52
  %8 = zext i8 %7 to i32, !dbg !52
  %9 = load i8, ptr %2, align 4, !dbg !53
  %10 = lshr i8 %9, 1, !dbg !53
  %11 = and i8 %10, 1, !dbg !53
  %12 = zext i8 %11 to i32, !dbg !53
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %12), !dbg !54
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !55
  ret i32 0, !dbg !56
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !57 i32 @printf(ptr noundef, ...) #2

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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-09-18-BitFieldTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "b02e2998888488a9ddbc998106355fa0")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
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
!20 = distinct !DISubprogram(name: "i2", scope: !2, file: !2, line: 8, type: !21, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !29, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{null, !23}
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !24, size: 64)
!24 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "rtx_def", file: !2, line: 3, size: 32, elements: !25)
!25 = !{!26, !28}
!26 = !DIDerivedType(tag: DW_TAG_member, name: "jump", scope: !24, file: !2, line: 4, baseType: !27, size: 1, flags: DIFlagBitField, extraData: i64 0)
!27 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!28 = !DIDerivedType(tag: DW_TAG_member, name: "call", scope: !24, file: !2, line: 5, baseType: !27, size: 1, offset: 1, flags: DIFlagBitField, extraData: i64 0)
!29 = !{!30}
!30 = !DILocalVariable(name: "d", arg: 1, scope: !20, file: !2, line: 8, type: !23)
!31 = !{!32, !32, i64 0}
!32 = !{!"p1 _ZTS7rtx_def", !33, i64 0}
!33 = !{!"any pointer", !18, i64 0}
!34 = !DILocation(line: 8, column: 25, scope: !20)
!35 = !DILocation(line: 9, column: 3, scope: !20)
!36 = !DILocation(line: 9, column: 11, scope: !20)
!37 = !DILocation(line: 9, column: 11, scope: !20, atomGroup: 1, atomRank: 2)
!38 = !DILocation(line: 9, column: 11, scope: !20, atomGroup: 1, atomRank: 1)
!39 = !DILocation(line: 10, column: 1, scope: !20, atomGroup: 2, atomRank: 1)
!40 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 12, type: !41, scopeLine: 12, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !44, keyInstructions: true)
!41 = !DISubroutineType(types: !42)
!42 = !{!43}
!43 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!44 = !{!45}
!45 = !DILocalVariable(name: "D", scope: !40, file: !2, line: 13, type: !24)
!46 = !DILocation(line: 13, column: 3, scope: !40)
!47 = !DILocation(line: 13, column: 18, scope: !40)
!48 = !DILocation(line: 14, column: 10, scope: !40)
!49 = !DILocation(line: 14, column: 10, scope: !40, atomGroup: 1, atomRank: 2)
!50 = !DILocation(line: 14, column: 10, scope: !40, atomGroup: 1, atomRank: 1)
!51 = !DILocation(line: 15, column: 3, scope: !40)
!52 = !DILocation(line: 16, column: 23, scope: !40)
!53 = !DILocation(line: 16, column: 31, scope: !40)
!54 = !DILocation(line: 16, column: 3, scope: !40)
!55 = !DILocation(line: 18, column: 1, scope: !40)
!56 = !DILocation(line: 17, column: 3, scope: !40, atomGroup: 3, atomRank: 1)
!57 = !DISubprogram(name: "printf", scope: !58, file: !58, line: 370, type: !59, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!58 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!59 = !DISubroutineType(types: !60)
!60 = !{!43, !61, null}
!61 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !62)
!62 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !63, size: 64)
!63 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
