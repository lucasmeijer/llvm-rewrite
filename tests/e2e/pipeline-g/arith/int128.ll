; @source: tests/e2e/src/arith/int128.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/int128.c'
source_filename = "tests/e2e/src/arith/int128.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"%llu %llu\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"%lld %lld\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !9

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !32 {
  %1 = alloca i32, align 4
  %2 = alloca i128, align 16
  %3 = alloca i128, align 16
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !41
    #dbg_declare(ptr %2, !37, !DIExpression(), !42)
  store i128 1234567890123456789000, ptr %2, align 16, !dbg !43, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !46
    #dbg_declare(ptr %3, !38, !DIExpression(), !47)
  store i128 79228162495817593515539431425, ptr %3, align 16, !dbg !48, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !49
    #dbg_declare(ptr %4, !39, !DIExpression(), !50)
  %6 = load i128, ptr %2, align 16, !dbg !51, !tbaa !44
  %7 = sdiv i128 %6, 77, !dbg !52
  store i128 %7, ptr %4, align 16, !dbg !53, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !49
    #dbg_declare(ptr %5, !40, !DIExpression(), !54)
  %8 = load i128, ptr %2, align 16, !dbg !55, !tbaa !44
  %9 = srem i128 %8, 77, !dbg !56
  store i128 %9, ptr %5, align 16, !dbg !57, !tbaa !44
  %10 = load i128, ptr %2, align 16, !dbg !58, !tbaa !44
  %11 = ashr i128 %10, 64, !dbg !59
  %12 = trunc i128 %11 to i64, !dbg !60
  %13 = load i128, ptr %2, align 16, !dbg !61, !tbaa !44
  %14 = trunc i128 %13 to i64, !dbg !62
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %12, i64 noundef %14), !dbg !63
  %16 = load i128, ptr %3, align 16, !dbg !64, !tbaa !44
  %17 = lshr i128 %16, 64, !dbg !65
  %18 = trunc i128 %17 to i64, !dbg !66
  %19 = load i128, ptr %3, align 16, !dbg !67, !tbaa !44
  %20 = trunc i128 %19 to i64, !dbg !68
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %18, i64 noundef %20), !dbg !69
  %22 = load i128, ptr %4, align 16, !dbg !70, !tbaa !44
  %23 = trunc i128 %22 to i64, !dbg !71
  %24 = load i128, ptr %5, align 16, !dbg !72, !tbaa !44
  %25 = trunc i128 %24 to i64, !dbg !73
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %23, i64 noundef %25), !dbg !74
  %27 = load i128, ptr %2, align 16, !dbg !75, !tbaa !44
  %28 = load i128, ptr %3, align 16, !dbg !76, !tbaa !44
  %29 = icmp sgt i128 %27, %28, !dbg !77
  %30 = zext i1 %29 to i32, !dbg !77
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %30), !dbg !78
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

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!21, !22, !23, !24, !25}
!llvm.ident = !{!26}
!llvm.errno.tbaa = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/int128.c", directory: ".", checksumkind: CSK_MD5, checksum: "0dcff6fabb76cde3bd71ef180fdb5c2e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !12)
!12 = !{!13}
!13 = !DISubrange(count: 4)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !15, globals: !20, splitDebugInlining: false, nameTableKind: None)
!15 = !{!16, !17, !18, !19}
!16 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!18 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!19 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!20 = !{!0, !7, !9}
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!27 = !{!28, !29, i64 0}
!28 = !{!"__libc_errno", !29, i64 0}
!29 = !{!"int", !30, i64 0}
!30 = !{!"omnipotent char", !31, i64 0}
!31 = !{!"Simple C/C++ TBAA"}
!32 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !33, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !36, keyInstructions: true)
!33 = !DISubroutineType(types: !34)
!34 = !{!35}
!35 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!36 = !{!37, !38, !39, !40}
!37 = !DILocalVariable(name: "a", scope: !32, file: !2, line: 3, type: !16)
!38 = !DILocalVariable(name: "b", scope: !32, file: !2, line: 4, type: !17)
!39 = !DILocalVariable(name: "q", scope: !32, file: !2, line: 5, type: !16)
!40 = !DILocalVariable(name: "r", scope: !32, file: !2, line: 5, type: !16)
!41 = !DILocation(line: 3, column: 3, scope: !32)
!42 = !DILocation(line: 3, column: 12, scope: !32)
!43 = !DILocation(line: 3, column: 12, scope: !32, atomGroup: 1, atomRank: 1)
!44 = !{!45, !45, i64 0}
!45 = !{!"__int128", !30, i64 0}
!46 = !DILocation(line: 4, column: 3, scope: !32)
!47 = !DILocation(line: 4, column: 21, scope: !32)
!48 = !DILocation(line: 4, column: 21, scope: !32, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 5, column: 3, scope: !32)
!50 = !DILocation(line: 5, column: 12, scope: !32)
!51 = !DILocation(line: 5, column: 16, scope: !32)
!52 = !DILocation(line: 5, column: 18, scope: !32, atomGroup: 3, atomRank: 2)
!53 = !DILocation(line: 5, column: 12, scope: !32, atomGroup: 3, atomRank: 1)
!54 = !DILocation(line: 5, column: 24, scope: !32)
!55 = !DILocation(line: 5, column: 28, scope: !32)
!56 = !DILocation(line: 5, column: 30, scope: !32, atomGroup: 4, atomRank: 2)
!57 = !DILocation(line: 5, column: 24, scope: !32, atomGroup: 4, atomRank: 1)
!58 = !DILocation(line: 6, column: 46, scope: !32)
!59 = !DILocation(line: 6, column: 48, scope: !32)
!60 = !DILocation(line: 6, column: 25, scope: !32)
!61 = !DILocation(line: 6, column: 76, scope: !32)
!62 = !DILocation(line: 6, column: 56, scope: !32)
!63 = !DILocation(line: 6, column: 3, scope: !32)
!64 = !DILocation(line: 7, column: 46, scope: !32)
!65 = !DILocation(line: 7, column: 48, scope: !32)
!66 = !DILocation(line: 7, column: 25, scope: !32)
!67 = !DILocation(line: 7, column: 76, scope: !32)
!68 = !DILocation(line: 7, column: 56, scope: !32)
!69 = !DILocation(line: 7, column: 3, scope: !32)
!70 = !DILocation(line: 8, column: 36, scope: !32)
!71 = !DILocation(line: 8, column: 25, scope: !32)
!72 = !DILocation(line: 8, column: 50, scope: !32)
!73 = !DILocation(line: 8, column: 39, scope: !32)
!74 = !DILocation(line: 8, column: 3, scope: !32)
!75 = !DILocation(line: 9, column: 18, scope: !32)
!76 = !DILocation(line: 9, column: 32, scope: !32)
!77 = !DILocation(line: 9, column: 20, scope: !32)
!78 = !DILocation(line: 9, column: 3, scope: !32)
!79 = !DILocation(line: 11, column: 1, scope: !32)
!80 = !DILocation(line: 10, column: 3, scope: !32, atomGroup: 6, atomRank: 1)
!81 = !DISubprogram(name: "printf", scope: !82, file: !82, line: 370, type: !83, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!82 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!83 = !DISubroutineType(types: !84)
!84 = !{!35, !85, null}
!85 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !86)
!86 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !87, size: 64)
!87 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
