; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [15 x i8] c"Hello, world!\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"Goodbye, world!\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @hello() #0 !dbg !25 {
  %1 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !28
  ret void, !dbg !29
}

declare !dbg !30 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @goodbye() #0 !dbg !38 {
  %1 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !39
  ret void, !dbg !40
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !41 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !53
    #dbg_declare(ptr %4, !47, !DIExpression(), !54)
  store ptr %1, ptr %5, align 8, !tbaa !55
    #dbg_declare(ptr %5, !48, !DIExpression(), !59)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !60
    #dbg_declare(ptr %6, !49, !DIExpression(), !61)
  %7 = load i32, ptr %4, align 4, !dbg !62, !tbaa !53
  %8 = icmp sgt i32 %7, 1, !dbg !63
  %9 = zext i1 %8 to i64, !dbg !64
  %10 = select i1 %8, ptr @hello, ptr @goodbye, !dbg !65
  store ptr %10, ptr %6, align 8, !dbg !66, !tbaa !67
  %11 = load ptr, ptr %6, align 8, !dbg !68, !tbaa !67
  call void (...) %11(), !dbg !68
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !69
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

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-29-SimpleIndirectCall.c", directory: ".", checksumkind: CSK_MD5, checksum: "6a9dc5398a652b3544865914461a9515")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 15)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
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
!25 = distinct !DISubprogram(name: "hello", scope: !2, file: !2, line: 5, type: !26, scopeLine: 5, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{null}
!28 = !DILocation(line: 6, column: 3, scope: !25)
!29 = !DILocation(line: 7, column: 1, scope: !25, atomGroup: 1, atomRank: 1)
!30 = !DISubprogram(name: "printf", scope: !31, file: !31, line: 370, type: !32, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!31 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!32 = !DISubroutineType(types: !33)
!33 = !{!34, !35, null}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !36)
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !37, size: 64)
!37 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!38 = distinct !DISubprogram(name: "goodbye", scope: !2, file: !2, line: 9, type: !26, scopeLine: 9, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!39 = !DILocation(line: 10, column: 3, scope: !38)
!40 = !DILocation(line: 11, column: 1, scope: !38, atomGroup: 1, atomRank: 1)
!41 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !42, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !46, keyInstructions: true)
!42 = !DISubroutineType(types: !43)
!43 = !{!34, !34, !44}
!44 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !45, size: 64)
!45 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!46 = !{!47, !48, !49}
!47 = !DILocalVariable(name: "argc", arg: 1, scope: !41, file: !2, line: 13, type: !34)
!48 = !DILocalVariable(name: "argv", arg: 2, scope: !41, file: !2, line: 13, type: !44)
!49 = !DILocalVariable(name: "f", scope: !41, file: !2, line: 14, type: !50)
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !51, size: 64)
!51 = !DISubroutineType(types: !52)
!52 = !{null, null}
!53 = !{!22, !22, i64 0}
!54 = !DILocation(line: 13, column: 14, scope: !41)
!55 = !{!56, !56, i64 0}
!56 = !{!"p2 omnipotent char", !57, i64 0}
!57 = !{!"any p2 pointer", !58, i64 0}
!58 = !{!"any pointer", !23, i64 0}
!59 = !DILocation(line: 13, column: 27, scope: !41)
!60 = !DILocation(line: 14, column: 3, scope: !41)
!61 = !DILocation(line: 14, column: 10, scope: !41)
!62 = !DILocation(line: 14, column: 18, scope: !41)
!63 = !DILocation(line: 14, column: 23, scope: !41)
!64 = !DILocation(line: 14, column: 17, scope: !41)
!65 = !DILocation(line: 14, column: 17, scope: !41, atomGroup: 1, atomRank: 2)
!66 = !DILocation(line: 14, column: 10, scope: !41, atomGroup: 1, atomRank: 1)
!67 = !{!58, !58, i64 0}
!68 = !DILocation(line: 15, column: 3, scope: !41)
!69 = !DILocation(line: 17, column: 1, scope: !41)
!70 = !DILocation(line: 16, column: 3, scope: !41, atomGroup: 3, atomRank: 1)
