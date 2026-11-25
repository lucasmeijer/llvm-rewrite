; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.data = type { [80 x i8], i32, i32 }

@.str = private unnamed_addr constant [4 x i8] c"%u\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !33 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.data, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !38
    #dbg_declare(ptr %2, !37, !DIExpression(), !39)
  %3 = getelementptr inbounds nuw %struct.data, ptr %2, i32 0, i32 2, !dbg !40
  store i32 0, ptr %3, align 4, !dbg !41, !tbaa !42
  call void @iter(ptr noundef @callback, ptr noundef %2), !dbg !44
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !45
  ret i32 0, !dbg !46
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @iter(ptr noundef %0, ptr noundef %1) #0 !dbg !47 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !57
    #dbg_declare(ptr %3, !55, !DIExpression(), !59)
  store ptr %1, ptr %4, align 8, !tbaa !57
    #dbg_declare(ptr %4, !56, !DIExpression(), !60)
  %5 = load ptr, ptr %3, align 8, !dbg !61, !tbaa !57
  %6 = load ptr, ptr %4, align 8, !dbg !62, !tbaa !57
  %7 = call i32 %5(ptr noundef %6), !dbg !61
  ret void, !dbg !63
}

; Function Attrs: nounwind uwtable
define internal i32 @callback(ptr noundef %0) #0 !dbg !64 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !57
    #dbg_declare(ptr %2, !66, !DIExpression(), !68)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !69
    #dbg_declare(ptr %3, !67, !DIExpression(), !70)
  %4 = load ptr, ptr %2, align 8, !dbg !71, !tbaa !57
  store ptr %4, ptr %3, align 8, !dbg !72, !tbaa !57
  %5 = load ptr, ptr %3, align 8, !dbg !73, !tbaa !57
  %6 = getelementptr inbounds nuw %struct.data, ptr %5, i32 0, i32 2, !dbg !74
  %7 = load i32, ptr %6, align 4, !dbg !74, !tbaa !42
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7), !dbg !75
  %9 = load ptr, ptr %3, align 8, !dbg !76, !tbaa !57
  %10 = getelementptr inbounds nuw %struct.data, ptr %9, i32 0, i32 2, !dbg !77
  %11 = load i32, ptr %10, align 4, !dbg !77, !tbaa !42
  %12 = icmp eq i32 %11, 0, !dbg !78
  %13 = zext i1 %12 to i32, !dbg !79
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !80
  ret i32 %13, !dbg !81
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !82 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!22, !23, !24, !25, !26}
!llvm.ident = !{!27}
!llvm.errno.tbaa = !{!28}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-10-29-ScalarReplBug.c", directory: ".", checksumkind: CSK_MD5, checksum: "ae75ff03ff1a2518323fc60cbdd060c9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !21, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9}
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "data", file: !2, line: 7, baseType: !11)
!11 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !2, line: 3, size: 704, elements: !12)
!12 = !{!13, !17, !19}
!13 = !DIDerivedType(tag: DW_TAG_member, name: "name", scope: !11, file: !2, line: 4, baseType: !14, size: 640)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 640, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 80)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !11, file: !2, line: 5, baseType: !18, size: 32, offset: 640)
!18 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "uval", scope: !11, file: !2, line: 6, baseType: !20, size: 32, offset: 672)
!20 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!21 = !{!0}
!22 = !{i32 7, !"Dwarf Version", i32 5}
!23 = !{i32 2, !"Debug Info Version", i32 3}
!24 = !{i32 8, !"PIC Level", i32 2}
!25 = !{i32 7, !"PIE Level", i32 2}
!26 = !{i32 7, !"uwtable", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = !{!29, !30, i64 0}
!29 = !{!"__libc_errno", !30, i64 0}
!30 = !{!"int", !31, i64 0}
!31 = !{!"omnipotent char", !32, i64 0}
!32 = !{!"Simple C/C++ TBAA"}
!33 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 25, type: !34, scopeLine: 26, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !36, keyInstructions: true)
!34 = !DISubroutineType(types: !35)
!35 = !{!18}
!36 = !{!37}
!37 = !DILocalVariable(name: "d", scope: !33, file: !2, line: 27, type: !10)
!38 = !DILocation(line: 27, column: 3, scope: !33)
!39 = !DILocation(line: 27, column: 8, scope: !33)
!40 = !DILocation(line: 29, column: 5, scope: !33)
!41 = !DILocation(line: 29, column: 10, scope: !33, atomGroup: 1, atomRank: 1)
!42 = !{!43, !30, i64 84}
!43 = !{!"", !31, i64 0, !30, i64 80, !30, i64 84}
!44 = !DILocation(line: 30, column: 3, scope: !33)
!45 = !DILocation(line: 32, column: 1, scope: !33)
!46 = !DILocation(line: 31, column: 3, scope: !33, atomGroup: 3, atomRank: 1)
!47 = distinct !DISubprogram(name: "iter", scope: !2, file: !2, line: 20, type: !48, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !54, keyInstructions: true)
!48 = !DISubroutineType(types: !49)
!49 = !{null, !50, !53}
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !51, size: 64)
!51 = !DISubroutineType(types: !52)
!52 = !{!18, !53}
!53 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!54 = !{!55, !56}
!55 = !DILocalVariable(name: "cb", arg: 1, scope: !47, file: !2, line: 20, type: !50)
!56 = !DILocalVariable(name: "d", arg: 2, scope: !47, file: !2, line: 20, type: !53)
!57 = !{!58, !58, i64 0}
!58 = !{!"any pointer", !31, i64 0}
!59 = !DILocation(line: 20, column: 24, scope: !47)
!60 = !DILocation(line: 20, column: 42, scope: !47)
!61 = !DILocation(line: 22, column: 3, scope: !47)
!62 = !DILocation(line: 22, column: 6, scope: !47)
!63 = !DILocation(line: 23, column: 1, scope: !47, atomGroup: 1, atomRank: 1)
!64 = distinct !DISubprogram(name: "callback", scope: !2, file: !2, line: 12, type: !51, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !65, keyInstructions: true)
!65 = !{!66, !67}
!66 = !DILocalVariable(name: "d", arg: 1, scope: !64, file: !2, line: 12, type: !53)
!67 = !DILocalVariable(name: "iter_data", scope: !64, file: !2, line: 14, type: !9)
!68 = !DILocation(line: 12, column: 27, scope: !64)
!69 = !DILocation(line: 14, column: 3, scope: !64)
!70 = !DILocation(line: 14, column: 9, scope: !64)
!71 = !DILocation(line: 14, column: 29, scope: !64, atomGroup: 1, atomRank: 2)
!72 = !DILocation(line: 14, column: 9, scope: !64, atomGroup: 1, atomRank: 1)
!73 = !DILocation(line: 16, column: 18, scope: !64)
!74 = !DILocation(line: 16, column: 29, scope: !64)
!75 = !DILocation(line: 16, column: 3, scope: !64)
!76 = !DILocation(line: 17, column: 10, scope: !64)
!77 = !DILocation(line: 17, column: 21, scope: !64)
!78 = !DILocation(line: 17, column: 26, scope: !64, atomGroup: 3, atomRank: 3)
!79 = !DILocation(line: 17, column: 26, scope: !64, atomGroup: 3, atomRank: 2)
!80 = !DILocation(line: 18, column: 1, scope: !64)
!81 = !DILocation(line: 17, column: 3, scope: !64, atomGroup: 3, atomRank: 1)
!82 = !DISubprogram(name: "printf", scope: !83, file: !83, line: 370, type: !84, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!83 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!84 = !DISubroutineType(types: !85)
!85 = !{!18, !86, null}
!86 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !87)
!87 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !88, size: 64)
!88 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
