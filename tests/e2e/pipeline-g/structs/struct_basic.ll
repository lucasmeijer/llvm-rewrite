; @source: tests/e2e/src/structs/struct_basic.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/struct_basic.c'
source_filename = "tests/e2e/src/structs/struct_basic.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.point = type { i32, i32 }
%struct.rect = type { %struct.point, %struct.point, i8 }

@__const.main.r = private unnamed_addr constant { %struct.point, %struct.point, i8, [3 x i8] } { %struct.point { i32 1, i32 2 }, %struct.point { i32 11, i32 7 }, i8 114, [3 x i8] zeroinitializer }, align 4
@.str = private unnamed_addr constant [14 x i8] c"%d %d %c %zu\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.rect, align 4
  %3 = alloca %struct.rect, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !36
    #dbg_declare(ptr %2, !25, !DIExpression(), !37)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.r, i64 20, i1 false), !dbg !38
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !39
    #dbg_declare(ptr %3, !35, !DIExpression(), !40)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %2, i64 20, i1 false), !dbg !41, !tbaa.struct !42
  %4 = getelementptr inbounds nuw %struct.rect, ptr %3, i32 0, i32 1, !dbg !45
  %5 = getelementptr inbounds nuw %struct.point, ptr %4, i32 0, i32 0, !dbg !46
  %6 = load i32, ptr %5, align 4, !dbg !47, !tbaa !48
  %7 = add nsw i32 %6, 5, !dbg !51
  store i32 %7, ptr %5, align 4, !dbg !52, !tbaa !48
  %8 = call i32 @area(ptr noundef %2), !dbg !53
  %9 = call i32 @area(ptr noundef %3), !dbg !54
  %10 = getelementptr inbounds nuw %struct.rect, ptr %3, i32 0, i32 2, !dbg !55
  %11 = load i8, ptr %10, align 4, !dbg !55, !tbaa !56
  %12 = sext i8 %11 to i32, !dbg !57
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %9, i32 noundef %12, i64 noundef 20), !dbg !58
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !59
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !59
  ret i32 0, !dbg !60
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !61 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @area(ptr noundef %0) #0 !dbg !68 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !75
    #dbg_declare(ptr %2, !74, !DIExpression(), !78)
  %3 = load ptr, ptr %2, align 8, !dbg !79, !tbaa !75
  %4 = getelementptr inbounds nuw %struct.rect, ptr %3, i32 0, i32 1, !dbg !80
  %5 = getelementptr inbounds nuw %struct.point, ptr %4, i32 0, i32 0, !dbg !81
  %6 = load i32, ptr %5, align 4, !dbg !81, !tbaa !48
  %7 = load ptr, ptr %2, align 8, !dbg !82, !tbaa !75
  %8 = getelementptr inbounds nuw %struct.rect, ptr %7, i32 0, i32 0, !dbg !83
  %9 = getelementptr inbounds nuw %struct.point, ptr %8, i32 0, i32 0, !dbg !84
  %10 = load i32, ptr %9, align 4, !dbg !84, !tbaa !85
  %11 = sub nsw i32 %6, %10, !dbg !86
  %12 = load ptr, ptr %2, align 8, !dbg !87, !tbaa !75
  %13 = getelementptr inbounds nuw %struct.rect, ptr %12, i32 0, i32 1, !dbg !88
  %14 = getelementptr inbounds nuw %struct.point, ptr %13, i32 0, i32 1, !dbg !89
  %15 = load i32, ptr %14, align 4, !dbg !89, !tbaa !90
  %16 = load ptr, ptr %2, align 8, !dbg !91, !tbaa !75
  %17 = getelementptr inbounds nuw %struct.rect, ptr %16, i32 0, i32 0, !dbg !92
  %18 = getelementptr inbounds nuw %struct.point, ptr %17, i32 0, i32 1, !dbg !93
  %19 = load i32, ptr %18, align 4, !dbg !93, !tbaa !94
  %20 = sub nsw i32 %15, %19, !dbg !95
  %21 = mul nsw i32 %11, %20, !dbg !96
  ret i32 %21, !dbg !97
}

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
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/struct_basic.c", directory: ".", checksumkind: CSK_MD5, checksum: "93830bfee4546fe128a7a92ef9c74bbb")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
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
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !24, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{!25, !35}
!25 = !DILocalVariable(name: "r", scope: !20, file: !2, line: 6, type: !26)
!26 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "rect", file: !2, line: 3, size: 160, elements: !27)
!27 = !{!28, !33, !34}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "tl", scope: !26, file: !2, line: 3, baseType: !29, size: 64)
!29 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "point", file: !2, line: 2, size: 64, elements: !30)
!30 = !{!31, !32}
!31 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !29, file: !2, line: 2, baseType: !23, size: 32)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !29, file: !2, line: 2, baseType: !23, size: 32, offset: 32)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "br", scope: !26, file: !2, line: 3, baseType: !29, size: 64, offset: 64)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "tag", scope: !26, file: !2, line: 3, baseType: !4, size: 8, offset: 128)
!35 = !DILocalVariable(name: "copy", scope: !20, file: !2, line: 7, type: !26)
!36 = !DILocation(line: 6, column: 3, scope: !20)
!37 = !DILocation(line: 6, column: 15, scope: !20)
!38 = !DILocation(line: 6, column: 15, scope: !20, atomGroup: 1, atomRank: 1)
!39 = !DILocation(line: 7, column: 3, scope: !20)
!40 = !DILocation(line: 7, column: 15, scope: !20)
!41 = !DILocation(line: 7, column: 22, scope: !20, atomGroup: 2, atomRank: 1)
!42 = !{i64 0, i64 4, !43, i64 4, i64 4, !43, i64 8, i64 4, !43, i64 12, i64 4, !43, i64 16, i64 1, !44}
!43 = !{!17, !17, i64 0}
!44 = !{!18, !18, i64 0}
!45 = !DILocation(line: 8, column: 8, scope: !20)
!46 = !DILocation(line: 8, column: 11, scope: !20)
!47 = !DILocation(line: 8, column: 13, scope: !20)
!48 = !{!49, !17, i64 8}
!49 = !{!"rect", !50, i64 0, !50, i64 8, !18, i64 16}
!50 = !{!"point", !17, i64 0, !17, i64 4}
!51 = !DILocation(line: 8, column: 13, scope: !20, atomGroup: 3, atomRank: 2)
!52 = !DILocation(line: 8, column: 13, scope: !20, atomGroup: 3, atomRank: 1)
!53 = !DILocation(line: 9, column: 28, scope: !20)
!54 = !DILocation(line: 9, column: 38, scope: !20)
!55 = !DILocation(line: 9, column: 56, scope: !20)
!56 = !{!49, !18, i64 16}
!57 = !DILocation(line: 9, column: 51, scope: !20)
!58 = !DILocation(line: 9, column: 3, scope: !20)
!59 = !DILocation(line: 11, column: 1, scope: !20)
!60 = !DILocation(line: 10, column: 3, scope: !20, atomGroup: 5, atomRank: 1)
!61 = !DISubprogram(name: "printf", scope: !62, file: !62, line: 370, type: !63, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!62 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!63 = !DISubroutineType(types: !64)
!64 = !{!23, !65, null}
!65 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !66)
!66 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !67, size: 64)
!67 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!68 = distinct !DISubprogram(name: "area", scope: !2, file: !2, line: 4, type: !69, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !73, keyInstructions: true)
!69 = !DISubroutineType(types: !70)
!70 = !{!23, !71}
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !72, size: 64)
!72 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !26)
!73 = !{!74}
!74 = !DILocalVariable(name: "r", arg: 1, scope: !68, file: !2, line: 4, type: !71)
!75 = !{!76, !76, i64 0}
!76 = !{!"p1 _ZTS4rect", !77, i64 0}
!77 = !{!"any pointer", !18, i64 0}
!78 = !DILocation(line: 4, column: 36, scope: !68)
!79 = !DILocation(line: 4, column: 49, scope: !68)
!80 = !DILocation(line: 4, column: 52, scope: !68)
!81 = !DILocation(line: 4, column: 55, scope: !68)
!82 = !DILocation(line: 4, column: 59, scope: !68)
!83 = !DILocation(line: 4, column: 62, scope: !68)
!84 = !DILocation(line: 4, column: 65, scope: !68)
!85 = !{!49, !17, i64 0}
!86 = !DILocation(line: 4, column: 57, scope: !68)
!87 = !DILocation(line: 4, column: 71, scope: !68)
!88 = !DILocation(line: 4, column: 74, scope: !68)
!89 = !DILocation(line: 4, column: 77, scope: !68)
!90 = !{!49, !17, i64 12}
!91 = !DILocation(line: 4, column: 81, scope: !68)
!92 = !DILocation(line: 4, column: 84, scope: !68)
!93 = !DILocation(line: 4, column: 87, scope: !68)
!94 = !{!49, !17, i64 4}
!95 = !DILocation(line: 4, column: 79, scope: !68)
!96 = !DILocation(line: 4, column: 68, scope: !68, atomGroup: 1, atomRank: 2)
!97 = !DILocation(line: 4, column: 41, scope: !68, atomGroup: 1, atomRank: 1)
