; @source: tests/e2e/src/structs/struct_basic.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/struct_basic.c'
source_filename = "tests/e2e/src/structs/struct_basic.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.point = type { i32, i32 }
%struct.rect = type { %struct.point, %struct.point, i8 }

@__const.main.r = private unnamed_addr constant { %struct.point, %struct.point, i8, [3 x i8] } { %struct.point { i32 1, i32 2 }, %struct.point { i32 11, i32 7 }, i8 114, [3 x i8] zeroinitializer }, align 4
@.str = private unnamed_addr constant [14 x i8] c"%d %d %c %zu\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.rect, align 4
  %3 = alloca %struct.rect, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !31)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.r, i64 20, i1 false), !dbg !31
    #dbg_declare(ptr %3, !32, !DIExpression(), !33)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %2, i64 20, i1 false), !dbg !34
  %4 = getelementptr inbounds nuw %struct.rect, ptr %3, i32 0, i32 1, !dbg !35
  %5 = getelementptr inbounds nuw %struct.point, ptr %4, i32 0, i32 0, !dbg !36
  %6 = load i32, ptr %5, align 4, !dbg !37
  %7 = add nsw i32 %6, 5, !dbg !37
  store i32 %7, ptr %5, align 4, !dbg !37
  %8 = call i32 @area(ptr noundef %2), !dbg !38
  %9 = call i32 @area(ptr noundef %3), !dbg !39
  %10 = getelementptr inbounds nuw %struct.rect, ptr %3, i32 0, i32 2, !dbg !40
  %11 = load i8, ptr %10, align 4, !dbg !40
  %12 = sext i8 %11 to i32, !dbg !41
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %9, i32 noundef %12, i64 noundef 20), !dbg !42
  ret i32 0, !dbg !43
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @area(ptr noundef %0) #0 !dbg !44 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !49, !DIExpression(), !50)
  %3 = load ptr, ptr %2, align 8, !dbg !51
  %4 = getelementptr inbounds nuw %struct.rect, ptr %3, i32 0, i32 1, !dbg !52
  %5 = getelementptr inbounds nuw %struct.point, ptr %4, i32 0, i32 0, !dbg !53
  %6 = load i32, ptr %5, align 4, !dbg !53
  %7 = load ptr, ptr %2, align 8, !dbg !54
  %8 = getelementptr inbounds nuw %struct.rect, ptr %7, i32 0, i32 0, !dbg !55
  %9 = getelementptr inbounds nuw %struct.point, ptr %8, i32 0, i32 0, !dbg !56
  %10 = load i32, ptr %9, align 4, !dbg !56
  %11 = sub nsw i32 %6, %10, !dbg !57
  %12 = load ptr, ptr %2, align 8, !dbg !58
  %13 = getelementptr inbounds nuw %struct.rect, ptr %12, i32 0, i32 1, !dbg !59
  %14 = getelementptr inbounds nuw %struct.point, ptr %13, i32 0, i32 1, !dbg !60
  %15 = load i32, ptr %14, align 4, !dbg !60
  %16 = load ptr, ptr %2, align 8, !dbg !61
  %17 = getelementptr inbounds nuw %struct.rect, ptr %16, i32 0, i32 0, !dbg !62
  %18 = getelementptr inbounds nuw %struct.point, ptr %17, i32 0, i32 1, !dbg !63
  %19 = load i32, ptr %18, align 4, !dbg !63
  %20 = sub nsw i32 %15, %19, !dbg !64
  %21 = mul nsw i32 %11, %20, !dbg !65
  ret i32 %21, !dbg !66
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/struct_basic.c", directory: ".", checksumkind: CSK_MD5, checksum: "93830bfee4546fe128a7a92ef9c74bbb")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "r", scope: !16, file: !2, line: 6, type: !22)
!22 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "rect", file: !2, line: 3, size: 160, elements: !23)
!23 = !{!24, !29, !30}
!24 = !DIDerivedType(tag: DW_TAG_member, name: "tl", scope: !22, file: !2, line: 3, baseType: !25, size: 64)
!25 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "point", file: !2, line: 2, size: 64, elements: !26)
!26 = !{!27, !28}
!27 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !25, file: !2, line: 2, baseType: !19, size: 32)
!28 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !25, file: !2, line: 2, baseType: !19, size: 32, offset: 32)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "br", scope: !22, file: !2, line: 3, baseType: !25, size: 64, offset: 64)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "tag", scope: !22, file: !2, line: 3, baseType: !4, size: 8, offset: 128)
!31 = !DILocation(line: 6, column: 15, scope: !16)
!32 = !DILocalVariable(name: "copy", scope: !16, file: !2, line: 7, type: !22)
!33 = !DILocation(line: 7, column: 15, scope: !16)
!34 = !DILocation(line: 7, column: 22, scope: !16)
!35 = !DILocation(line: 8, column: 8, scope: !16)
!36 = !DILocation(line: 8, column: 11, scope: !16)
!37 = !DILocation(line: 8, column: 13, scope: !16)
!38 = !DILocation(line: 9, column: 28, scope: !16)
!39 = !DILocation(line: 9, column: 38, scope: !16)
!40 = !DILocation(line: 9, column: 56, scope: !16)
!41 = !DILocation(line: 9, column: 51, scope: !16)
!42 = !DILocation(line: 9, column: 3, scope: !16)
!43 = !DILocation(line: 10, column: 3, scope: !16)
!44 = distinct !DISubprogram(name: "area", scope: !2, file: !2, line: 4, type: !45, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!45 = !DISubroutineType(types: !46)
!46 = !{!19, !47}
!47 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !48, size: 64)
!48 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !22)
!49 = !DILocalVariable(name: "r", arg: 1, scope: !44, file: !2, line: 4, type: !47)
!50 = !DILocation(line: 4, column: 36, scope: !44)
!51 = !DILocation(line: 4, column: 49, scope: !44)
!52 = !DILocation(line: 4, column: 52, scope: !44)
!53 = !DILocation(line: 4, column: 55, scope: !44)
!54 = !DILocation(line: 4, column: 59, scope: !44)
!55 = !DILocation(line: 4, column: 62, scope: !44)
!56 = !DILocation(line: 4, column: 65, scope: !44)
!57 = !DILocation(line: 4, column: 57, scope: !44)
!58 = !DILocation(line: 4, column: 71, scope: !44)
!59 = !DILocation(line: 4, column: 74, scope: !44)
!60 = !DILocation(line: 4, column: 77, scope: !44)
!61 = !DILocation(line: 4, column: 81, scope: !44)
!62 = !DILocation(line: 4, column: 84, scope: !44)
!63 = !DILocation(line: 4, column: 87, scope: !44)
!64 = !DILocation(line: 4, column: 79, scope: !44)
!65 = !DILocation(line: 4, column: 68, scope: !44)
!66 = !DILocation(line: 4, column: 41, scope: !44)
