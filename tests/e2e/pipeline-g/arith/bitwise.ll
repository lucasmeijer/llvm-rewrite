; @source: tests/e2e/src/arith/bitwise.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/bitwise.c'
source_filename = "tests/e2e/src/arith/bitwise.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%08x %08x %08x %08x\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"%016llx %016llx\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !41
    #dbg_declare(ptr %2, !35, !DIExpression(), !42)
  store i32 -252664411, ptr %2, align 4, !dbg !43, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !41
    #dbg_declare(ptr %3, !37, !DIExpression(), !45)
  store i32 267391540, ptr %3, align 4, !dbg !46, !tbaa !44
  %6 = load i32, ptr %2, align 4, !dbg !47, !tbaa !44
  %7 = load i32, ptr %3, align 4, !dbg !48, !tbaa !44
  %8 = and i32 %6, %7, !dbg !49
  %9 = load i32, ptr %2, align 4, !dbg !50, !tbaa !44
  %10 = load i32, ptr %3, align 4, !dbg !51, !tbaa !44
  %11 = or i32 %9, %10, !dbg !52
  %12 = load i32, ptr %2, align 4, !dbg !53, !tbaa !44
  %13 = load i32, ptr %3, align 4, !dbg !54, !tbaa !44
  %14 = xor i32 %12, %13, !dbg !55
  %15 = load i32, ptr %2, align 4, !dbg !56, !tbaa !44
  %16 = xor i32 %15, -1, !dbg !57
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %11, i32 noundef %14, i32 noundef %16), !dbg !58
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !59
    #dbg_declare(ptr %4, !38, !DIExpression(), !60)
  store i64 1311768467463790320, ptr %4, align 8, !dbg !61, !tbaa !62
  %18 = load i64, ptr %4, align 8, !dbg !64, !tbaa !62
  %19 = and i64 %18, -256, !dbg !65
  %20 = load i64, ptr %4, align 8, !dbg !66, !tbaa !62
  %21 = load i64, ptr %4, align 8, !dbg !67, !tbaa !62
  %22 = lshr i64 %21, 17, !dbg !68
  %23 = xor i64 %20, %22, !dbg !69
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %19, i64 noundef %23), !dbg !70
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !71
    #dbg_declare(ptr %5, !40, !DIExpression(), !72)
  store i32 -1, ptr %5, align 4, !dbg !73, !tbaa !44
  %25 = load i32, ptr %5, align 4, !dbg !74, !tbaa !44
  %26 = and i32 %25, 127, !dbg !75
  %27 = load i32, ptr %5, align 4, !dbg !76, !tbaa !44
  %28 = xor i32 %27, 85, !dbg !77
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %26, i32 noundef %28), !dbg !78
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !79
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !79
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !79
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !79
  ret i32 0, !dbg !80
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !81 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/bitwise.c", directory: ".", checksumkind: CSK_MD5, checksum: "6d8cdd36e62a3e340479add6804d9b16")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 21)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !31, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!33}
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !{!35, !37, !38, !40}
!35 = !DILocalVariable(name: "a", scope: !30, file: !2, line: 3, type: !36)
!36 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!37 = !DILocalVariable(name: "b", scope: !30, file: !2, line: 3, type: !36)
!38 = !DILocalVariable(name: "x", scope: !30, file: !2, line: 5, type: !39)
!39 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!40 = !DILocalVariable(name: "n", scope: !30, file: !2, line: 7, type: !33)
!41 = !DILocation(line: 3, column: 3, scope: !30)
!42 = !DILocation(line: 3, column: 12, scope: !30)
!43 = !DILocation(line: 3, column: 12, scope: !30, atomGroup: 1, atomRank: 1)
!44 = !{!27, !27, i64 0}
!45 = !DILocation(line: 3, column: 29, scope: !30)
!46 = !DILocation(line: 3, column: 29, scope: !30, atomGroup: 2, atomRank: 1)
!47 = !DILocation(line: 4, column: 35, scope: !30)
!48 = !DILocation(line: 4, column: 39, scope: !30)
!49 = !DILocation(line: 4, column: 37, scope: !30)
!50 = !DILocation(line: 4, column: 42, scope: !30)
!51 = !DILocation(line: 4, column: 46, scope: !30)
!52 = !DILocation(line: 4, column: 44, scope: !30)
!53 = !DILocation(line: 4, column: 49, scope: !30)
!54 = !DILocation(line: 4, column: 53, scope: !30)
!55 = !DILocation(line: 4, column: 51, scope: !30)
!56 = !DILocation(line: 4, column: 57, scope: !30)
!57 = !DILocation(line: 4, column: 56, scope: !30)
!58 = !DILocation(line: 4, column: 3, scope: !30)
!59 = !DILocation(line: 5, column: 3, scope: !30)
!60 = !DILocation(line: 5, column: 22, scope: !30)
!61 = !DILocation(line: 5, column: 22, scope: !30, atomGroup: 3, atomRank: 1)
!62 = !{!63, !63, i64 0}
!63 = !{!"long long", !28, i64 0}
!64 = !DILocation(line: 6, column: 31, scope: !30)
!65 = !DILocation(line: 6, column: 33, scope: !30)
!66 = !DILocation(line: 6, column: 45, scope: !30)
!67 = !DILocation(line: 6, column: 50, scope: !30)
!68 = !DILocation(line: 6, column: 52, scope: !30)
!69 = !DILocation(line: 6, column: 47, scope: !30)
!70 = !DILocation(line: 6, column: 3, scope: !30)
!71 = !DILocation(line: 7, column: 3, scope: !30)
!72 = !DILocation(line: 7, column: 7, scope: !30)
!73 = !DILocation(line: 7, column: 7, scope: !30, atomGroup: 4, atomRank: 1)
!74 = !DILocation(line: 8, column: 21, scope: !30)
!75 = !DILocation(line: 8, column: 23, scope: !30)
!76 = !DILocation(line: 8, column: 31, scope: !30)
!77 = !DILocation(line: 8, column: 33, scope: !30)
!78 = !DILocation(line: 8, column: 3, scope: !30)
!79 = !DILocation(line: 10, column: 1, scope: !30)
!80 = !DILocation(line: 9, column: 3, scope: !30, atomGroup: 6, atomRank: 1)
!81 = !DISubprogram(name: "printf", scope: !82, file: !82, line: 370, type: !83, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!82 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!83 = !DISubroutineType(types: !84)
!84 = !{!33, !85, null}
!85 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !86)
!86 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !87, size: 64)
!87 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
