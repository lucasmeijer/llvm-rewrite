; @source: tests/function/src/abi/byval_calls.c
; @llc: -O0
; @driver: tests/function/src/abi/byval_calls.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/byval_calls.c'
source_filename = "tests/function/src/abi/byval_calls.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.pair = type { i64, i64 }
%struct.big = type { i64, i64, i64, i32 }
%struct.mid = type { [5 x i32] }

@__const.call_pair.q = private unnamed_addr constant %struct.pair { i64 7, i64 8 }, align 8
@__const.call_many.g = private unnamed_addr constant { i64, i64, i64, i32, [4 x i8] } { i64 1, i64 2, i64 3, i32 4, [4 x i8] zeroinitializer }, align 8

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @call_big(i64 noundef %0) #0 !dbg !9 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.big, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !14, !DIExpression(), !15)
    #dbg_declare(ptr %3, !16, !DIExpression(), !24)
  %5 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !25
  %6 = load i64, ptr %2, align 8, !dbg !26
  store i64 %6, ptr %5, align 8, !dbg !25
  %7 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 1, !dbg !25
  %8 = load i64, ptr %2, align 8, !dbg !27
  %9 = add nsw i64 %8, 1, !dbg !28
  store i64 %9, ptr %7, align 8, !dbg !25
  %10 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 2, !dbg !25
  %11 = load i64, ptr %2, align 8, !dbg !29
  %12 = add nsw i64 %11, 2, !dbg !30
  store i64 %12, ptr %10, align 8, !dbg !25
  %13 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 3, !dbg !25
  store i32 3, ptr %13, align 8, !dbg !25
  %14 = getelementptr i8, ptr %3, i64 28, !dbg !25
  call void @llvm.memset.p0.i64(ptr align 4 %14, i8 0, i64 4, i1 false), !dbg !25
    #dbg_declare(ptr %4, !31, !DIExpression(), !32)
  %15 = call i64 @take_big(ptr noundef byval(%struct.big) align 8 %3), !dbg !33
  store i64 %15, ptr %4, align 8, !dbg !32
  %16 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !34
  store i64 100, ptr %16, align 8, !dbg !35
  %17 = load i64, ptr %4, align 8, !dbg !36
  %18 = call i64 @take_big(ptr noundef byval(%struct.big) align 8 %3), !dbg !37
  %19 = add nsw i64 %17, %18, !dbg !38
  ret i64 %19, !dbg !39
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

declare i64 @take_big(ptr noundef byval(%struct.big) align 8) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @call_mid(i32 noundef %0) #0 !dbg !40 {
  %2 = alloca i32, align 4
  %3 = alloca %struct.mid, align 8
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !43, !DIExpression(), !44)
    #dbg_declare(ptr %3, !45, !DIExpression(), !52)
    #dbg_declare(ptr %4, !53, !DIExpression(), !55)
  store i32 0, ptr %4, align 4, !dbg !55
  br label %5, !dbg !56

5:                                                ; preds = %16, %1
  %6 = load i32, ptr %4, align 4, !dbg !57
  %7 = icmp slt i32 %6, 5, !dbg !59
  br i1 %7, label %8, label %19, !dbg !60

8:                                                ; preds = %5
  %9 = load i32, ptr %2, align 4, !dbg !61
  %10 = load i32, ptr %4, align 4, !dbg !62
  %11 = mul nsw i32 %9, %10, !dbg !63
  %12 = getelementptr inbounds nuw %struct.mid, ptr %3, i32 0, i32 0, !dbg !64
  %13 = load i32, ptr %4, align 4, !dbg !65
  %14 = sext i32 %13 to i64, !dbg !66
  %15 = getelementptr inbounds [5 x i32], ptr %12, i64 0, i64 %14, !dbg !66
  store i32 %11, ptr %15, align 4, !dbg !67
  br label %16, !dbg !66

16:                                               ; preds = %8
  %17 = load i32, ptr %4, align 4, !dbg !68
  %18 = add nsw i32 %17, 1, !dbg !68
  store i32 %18, ptr %4, align 4, !dbg !68
  br label %5, !dbg !69, !llvm.loop !70

19:                                               ; preds = %5
  %20 = call i64 @take_mid(i32 noundef 2, ptr noundef byval(%struct.mid) align 8 %3, i64 noundef 9), !dbg !73
  %21 = call i64 @take_mid(i32 noundef 4, ptr noundef byval(%struct.mid) align 8 %3, i64 noundef -1), !dbg !74
  %22 = add nsw i64 %20, %21, !dbg !75
  ret i64 %22, !dbg !76
}

declare i64 @take_mid(i32 noundef, ptr noundef byval(%struct.mid) align 8, i64 noundef) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @call_pair(i64 noundef %0) #0 !dbg !77 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.pair, align 8
  %4 = alloca %struct.pair, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !78, !DIExpression(), !79)
    #dbg_declare(ptr %3, !80, !DIExpression(), !85)
  %5 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 0, !dbg !86
  %6 = load i64, ptr %2, align 8, !dbg !87
  store i64 %6, ptr %5, align 8, !dbg !86
  %7 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 1, !dbg !86
  %8 = load i64, ptr %2, align 8, !dbg !88
  %9 = sub nsw i64 0, %8, !dbg !89
  store i64 %9, ptr %7, align 8, !dbg !86
    #dbg_declare(ptr %4, !90, !DIExpression(), !91)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.call_pair.q, i64 16, i1 false), !dbg !91
  %10 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0, !dbg !92
  %11 = load i64, ptr %10, align 8, !dbg !92
  %12 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1, !dbg !92
  %13 = load i64, ptr %12, align 8, !dbg !92
  %14 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0, !dbg !92
  %15 = load i64, ptr %14, align 8, !dbg !92
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1, !dbg !92
  %17 = load i64, ptr %16, align 8, !dbg !92
  %18 = call i64 @take_pair(i64 %11, i64 %13, i64 %15, i64 %17), !dbg !92
  %19 = mul nsw i64 %18, 10, !dbg !93
  %20 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0, !dbg !94
  %21 = load i64, ptr %20, align 8, !dbg !94
  %22 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1, !dbg !94
  %23 = load i64, ptr %22, align 8, !dbg !94
  %24 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0, !dbg !94
  %25 = load i64, ptr %24, align 8, !dbg !94
  %26 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1, !dbg !94
  %27 = load i64, ptr %26, align 8, !dbg !94
  %28 = call i64 @take_pair(i64 %21, i64 %23, i64 %25, i64 %27), !dbg !94
  %29 = add nsw i64 %19, %28, !dbg !95
  ret i64 %29, !dbg !96
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

declare i64 @take_pair(i64, i64, i64, i64) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @call_many(i64 noundef %0) #0 !dbg !97 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.pair, align 8
  %4 = alloca %struct.big, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !98, !DIExpression(), !99)
    #dbg_declare(ptr %3, !100, !DIExpression(), !101)
  %5 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 0, !dbg !102
  %6 = load i64, ptr %2, align 8, !dbg !103
  store i64 %6, ptr %5, align 8, !dbg !102
  %7 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 1, !dbg !102
  store i64 2, ptr %7, align 8, !dbg !102
    #dbg_declare(ptr %4, !104, !DIExpression(), !105)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.call_many.g, i64 32, i1 false), !dbg !105
  %8 = call i64 @take_many(i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, ptr noundef byval(%struct.pair) align 8 %3, ptr noundef byval(%struct.big) align 8 %4), !dbg !106
  ret i64 %8, !dbg !107
}

declare i64 @take_many(i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, ptr noundef byval(%struct.pair) align 8, ptr noundef byval(%struct.big) align 8) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @recv_big(ptr noundef byval(%struct.big) align 8 %0) #0 !dbg !108 {
    #dbg_declare(ptr %0, !111, !DIExpression(), !112)
  %2 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1, !dbg !113
  %3 = load i64, ptr %2, align 8, !dbg !114
  %4 = add nsw i64 %3, 1, !dbg !114
  store i64 %4, ptr %2, align 8, !dbg !114
  %5 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !115
  %6 = load i64, ptr %5, align 8, !dbg !115
  %7 = mul nsw i64 %6, 1000, !dbg !116
  %8 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1, !dbg !117
  %9 = load i64, ptr %8, align 8, !dbg !117
  %10 = mul nsw i64 %9, 100, !dbg !118
  %11 = add nsw i64 %7, %10, !dbg !119
  %12 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 2, !dbg !120
  %13 = load i64, ptr %12, align 8, !dbg !120
  %14 = mul nsw i64 %13, 10, !dbg !121
  %15 = add nsw i64 %11, %14, !dbg !122
  %16 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 3, !dbg !123
  %17 = load i32, ptr %16, align 8, !dbg !123
  %18 = sext i32 %17 to i64, !dbg !124
  %19 = add nsw i64 %15, %18, !dbg !125
  ret i64 %19, !dbg !126
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @recv_after_regs(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, ptr noundef byval(%struct.pair) align 8 %6, ptr noundef byval(%struct.big) align 8 %7) #0 !dbg !127 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  store i64 %0, ptr %9, align 8
    #dbg_declare(ptr %9, !130, !DIExpression(), !131)
  store i64 %1, ptr %10, align 8
    #dbg_declare(ptr %10, !132, !DIExpression(), !133)
  store i64 %2, ptr %11, align 8
    #dbg_declare(ptr %11, !134, !DIExpression(), !135)
  store i64 %3, ptr %12, align 8
    #dbg_declare(ptr %12, !136, !DIExpression(), !137)
  store i64 %4, ptr %13, align 8
    #dbg_declare(ptr %13, !138, !DIExpression(), !139)
  store i64 %5, ptr %14, align 8
    #dbg_declare(ptr %14, !140, !DIExpression(), !141)
    #dbg_declare(ptr %6, !142, !DIExpression(), !143)
    #dbg_declare(ptr %7, !144, !DIExpression(), !145)
  %15 = load i64, ptr %9, align 8, !dbg !146
  %16 = load i64, ptr %10, align 8, !dbg !147
  %17 = add nsw i64 %15, %16, !dbg !148
  %18 = load i64, ptr %11, align 8, !dbg !149
  %19 = add nsw i64 %17, %18, !dbg !150
  %20 = load i64, ptr %12, align 8, !dbg !151
  %21 = add nsw i64 %19, %20, !dbg !152
  %22 = load i64, ptr %13, align 8, !dbg !153
  %23 = add nsw i64 %21, %22, !dbg !154
  %24 = load i64, ptr %14, align 8, !dbg !155
  %25 = add nsw i64 %23, %24, !dbg !156
  %26 = getelementptr inbounds nuw %struct.pair, ptr %6, i32 0, i32 0, !dbg !157
  %27 = load i64, ptr %26, align 8, !dbg !157
  %28 = mul nsw i64 %27, 3, !dbg !158
  %29 = add nsw i64 %25, %28, !dbg !159
  %30 = getelementptr inbounds nuw %struct.pair, ptr %6, i32 0, i32 1, !dbg !160
  %31 = load i64, ptr %30, align 8, !dbg !160
  %32 = mul nsw i64 %31, 5, !dbg !161
  %33 = add nsw i64 %29, %32, !dbg !162
  %34 = getelementptr inbounds nuw %struct.big, ptr %7, i32 0, i32 0, !dbg !163
  %35 = load i64, ptr %34, align 8, !dbg !163
  %36 = mul nsw i64 %35, 7, !dbg !164
  %37 = add nsw i64 %33, %36, !dbg !165
  %38 = getelementptr inbounds nuw %struct.big, ptr %7, i32 0, i32 3, !dbg !166
  %39 = load i32, ptr %38, align 8, !dbg !166
  %40 = mul nsw i32 %39, 11, !dbg !167
  %41 = sext i32 %40 to i64, !dbg !168
  %42 = add nsw i64 %37, %41, !dbg !169
  ret i64 %42, !dbg !170
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/byval_calls.c", directory: ".", checksumkind: CSK_MD5, checksum: "b50a0198f0a7db504e2c7ab7c43c246e")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "call_big", scope: !1, file: !1, line: 9, type: !10, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !12}
!12 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "x", arg: 1, scope: !9, file: !1, line: 9, type: !12)
!15 = !DILocation(line: 9, column: 20, scope: !9)
!16 = !DILocalVariable(name: "s", scope: !9, file: !1, line: 9, type: !17)
!17 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "big", file: !1, line: 2, size: 256, elements: !18)
!18 = !{!19, !20, !21, !22}
!19 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !17, file: !1, line: 2, baseType: !12, size: 64)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !17, file: !1, line: 2, baseType: !12, size: 64, offset: 64)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !17, file: !1, line: 2, baseType: !12, size: 64, offset: 128)
!22 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !17, file: !1, line: 2, baseType: !23, size: 32, offset: 192)
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DILocation(line: 9, column: 36, scope: !9)
!25 = !DILocation(line: 9, column: 40, scope: !9)
!26 = !DILocation(line: 9, column: 41, scope: !9)
!27 = !DILocation(line: 9, column: 44, scope: !9)
!28 = !DILocation(line: 9, column: 46, scope: !9)
!29 = !DILocation(line: 9, column: 51, scope: !9)
!30 = !DILocation(line: 9, column: 53, scope: !9)
!31 = !DILocalVariable(name: "r", scope: !9, file: !1, line: 9, type: !12)
!32 = !DILocation(line: 9, column: 67, scope: !9)
!33 = !DILocation(line: 9, column: 71, scope: !9)
!34 = !DILocation(line: 9, column: 86, scope: !9)
!35 = !DILocation(line: 9, column: 88, scope: !9)
!36 = !DILocation(line: 9, column: 102, scope: !9)
!37 = !DILocation(line: 9, column: 106, scope: !9)
!38 = !DILocation(line: 9, column: 104, scope: !9)
!39 = !DILocation(line: 9, column: 95, scope: !9)
!40 = distinct !DISubprogram(name: "call_mid", scope: !1, file: !1, line: 10, type: !41, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!41 = !DISubroutineType(types: !42)
!42 = !{!12, !23}
!43 = !DILocalVariable(name: "x", arg: 1, scope: !40, file: !1, line: 10, type: !23)
!44 = !DILocation(line: 10, column: 19, scope: !40)
!45 = !DILocalVariable(name: "m", scope: !40, file: !1, line: 10, type: !46)
!46 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "mid", file: !1, line: 3, size: 160, elements: !47)
!47 = !{!48}
!48 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !46, file: !1, line: 3, baseType: !49, size: 160)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 160, elements: !50)
!50 = !{!51}
!51 = !DISubrange(count: 5)
!52 = !DILocation(line: 10, column: 35, scope: !40)
!53 = !DILocalVariable(name: "i", scope: !54, file: !1, line: 10, type: !23)
!54 = distinct !DILexicalBlock(scope: !40, file: !1, line: 10, column: 38)
!55 = !DILocation(line: 10, column: 47, scope: !54)
!56 = !DILocation(line: 10, column: 43, scope: !54)
!57 = !DILocation(line: 10, column: 54, scope: !58)
!58 = distinct !DILexicalBlock(scope: !54, file: !1, line: 10, column: 38)
!59 = !DILocation(line: 10, column: 56, scope: !58)
!60 = !DILocation(line: 10, column: 38, scope: !54)
!61 = !DILocation(line: 10, column: 75, scope: !58)
!62 = !DILocation(line: 10, column: 79, scope: !58)
!63 = !DILocation(line: 10, column: 77, scope: !58)
!64 = !DILocation(line: 10, column: 68, scope: !58)
!65 = !DILocation(line: 10, column: 70, scope: !58)
!66 = !DILocation(line: 10, column: 66, scope: !58)
!67 = !DILocation(line: 10, column: 73, scope: !58)
!68 = !DILocation(line: 10, column: 62, scope: !58)
!69 = !DILocation(line: 10, column: 38, scope: !58)
!70 = distinct !{!70, !60, !71, !72}
!71 = !DILocation(line: 10, column: 79, scope: !54)
!72 = !{!"llvm.loop.mustprogress"}
!73 = !DILocation(line: 10, column: 89, scope: !40)
!74 = !DILocation(line: 10, column: 109, scope: !40)
!75 = !DILocation(line: 10, column: 107, scope: !40)
!76 = !DILocation(line: 10, column: 82, scope: !40)
!77 = distinct !DISubprogram(name: "call_pair", scope: !1, file: !1, line: 11, type: !10, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!78 = !DILocalVariable(name: "x", arg: 1, scope: !77, file: !1, line: 11, type: !12)
!79 = !DILocation(line: 11, column: 21, scope: !77)
!80 = !DILocalVariable(name: "p", scope: !77, file: !1, line: 11, type: !81)
!81 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "pair", file: !1, line: 4, size: 128, elements: !82)
!82 = !{!83, !84}
!83 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !81, file: !1, line: 4, baseType: !12, size: 64)
!84 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !81, file: !1, line: 4, baseType: !12, size: 64, offset: 64)
!85 = !DILocation(line: 11, column: 38, scope: !77)
!86 = !DILocation(line: 11, column: 42, scope: !77)
!87 = !DILocation(line: 11, column: 43, scope: !77)
!88 = !DILocation(line: 11, column: 47, scope: !77)
!89 = !DILocation(line: 11, column: 46, scope: !77)
!90 = !DILocalVariable(name: "q", scope: !77, file: !1, line: 11, type: !81)
!91 = !DILocation(line: 11, column: 51, scope: !77)
!92 = !DILocation(line: 11, column: 70, scope: !77)
!93 = !DILocation(line: 11, column: 86, scope: !77)
!94 = !DILocation(line: 11, column: 93, scope: !77)
!95 = !DILocation(line: 11, column: 91, scope: !77)
!96 = !DILocation(line: 11, column: 63, scope: !77)
!97 = distinct !DISubprogram(name: "call_many", scope: !1, file: !1, line: 12, type: !10, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!98 = !DILocalVariable(name: "x", arg: 1, scope: !97, file: !1, line: 12, type: !12)
!99 = !DILocation(line: 12, column: 21, scope: !97)
!100 = !DILocalVariable(name: "p", scope: !97, file: !1, line: 12, type: !81)
!101 = !DILocation(line: 12, column: 38, scope: !97)
!102 = !DILocation(line: 12, column: 42, scope: !97)
!103 = !DILocation(line: 12, column: 43, scope: !97)
!104 = !DILocalVariable(name: "g", scope: !97, file: !1, line: 12, type: !17)
!105 = !DILocation(line: 12, column: 61, scope: !97)
!106 = !DILocation(line: 12, column: 86, scope: !97)
!107 = !DILocation(line: 12, column: 79, scope: !97)
!108 = distinct !DISubprogram(name: "recv_big", scope: !1, file: !1, line: 14, type: !109, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!109 = !DISubroutineType(types: !110)
!110 = !{!12, !17}
!111 = !DILocalVariable(name: "s", arg: 1, scope: !108, file: !1, line: 14, type: !17)
!112 = !DILocation(line: 14, column: 26, scope: !108)
!113 = !DILocation(line: 14, column: 33, scope: !108)
!114 = !DILocation(line: 14, column: 35, scope: !108)
!115 = !DILocation(line: 14, column: 50, scope: !108)
!116 = !DILocation(line: 14, column: 52, scope: !108)
!117 = !DILocation(line: 14, column: 63, scope: !108)
!118 = !DILocation(line: 14, column: 65, scope: !108)
!119 = !DILocation(line: 14, column: 59, scope: !108)
!120 = !DILocation(line: 14, column: 75, scope: !108)
!121 = !DILocation(line: 14, column: 77, scope: !108)
!122 = !DILocation(line: 14, column: 71, scope: !108)
!123 = !DILocation(line: 14, column: 86, scope: !108)
!124 = !DILocation(line: 14, column: 84, scope: !108)
!125 = !DILocation(line: 14, column: 82, scope: !108)
!126 = !DILocation(line: 14, column: 41, scope: !108)
!127 = distinct !DISubprogram(name: "recv_after_regs", scope: !1, file: !1, line: 15, type: !128, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!128 = !DISubroutineType(types: !129)
!129 = !{!12, !12, !12, !12, !12, !12, !12, !81, !17}
!130 = !DILocalVariable(name: "a", arg: 1, scope: !127, file: !1, line: 15, type: !12)
!131 = !DILocation(line: 15, column: 27, scope: !127)
!132 = !DILocalVariable(name: "b", arg: 2, scope: !127, file: !1, line: 15, type: !12)
!133 = !DILocation(line: 15, column: 35, scope: !127)
!134 = !DILocalVariable(name: "c", arg: 3, scope: !127, file: !1, line: 15, type: !12)
!135 = !DILocation(line: 15, column: 43, scope: !127)
!136 = !DILocalVariable(name: "d", arg: 4, scope: !127, file: !1, line: 15, type: !12)
!137 = !DILocation(line: 15, column: 51, scope: !127)
!138 = !DILocalVariable(name: "e", arg: 5, scope: !127, file: !1, line: 15, type: !12)
!139 = !DILocation(line: 15, column: 59, scope: !127)
!140 = !DILocalVariable(name: "f", arg: 6, scope: !127, file: !1, line: 15, type: !12)
!141 = !DILocation(line: 15, column: 67, scope: !127)
!142 = !DILocalVariable(name: "p", arg: 7, scope: !127, file: !1, line: 15, type: !81)
!143 = !DILocation(line: 15, column: 82, scope: !127)
!144 = !DILocalVariable(name: "g", arg: 8, scope: !127, file: !1, line: 15, type: !17)
!145 = !DILocation(line: 15, column: 96, scope: !127)
!146 = !DILocation(line: 16, column: 10, scope: !127)
!147 = !DILocation(line: 16, column: 14, scope: !127)
!148 = !DILocation(line: 16, column: 12, scope: !127)
!149 = !DILocation(line: 16, column: 18, scope: !127)
!150 = !DILocation(line: 16, column: 16, scope: !127)
!151 = !DILocation(line: 16, column: 22, scope: !127)
!152 = !DILocation(line: 16, column: 20, scope: !127)
!153 = !DILocation(line: 16, column: 26, scope: !127)
!154 = !DILocation(line: 16, column: 24, scope: !127)
!155 = !DILocation(line: 16, column: 30, scope: !127)
!156 = !DILocation(line: 16, column: 28, scope: !127)
!157 = !DILocation(line: 16, column: 36, scope: !127)
!158 = !DILocation(line: 16, column: 38, scope: !127)
!159 = !DILocation(line: 16, column: 32, scope: !127)
!160 = !DILocation(line: 16, column: 46, scope: !127)
!161 = !DILocation(line: 16, column: 48, scope: !127)
!162 = !DILocation(line: 16, column: 42, scope: !127)
!163 = !DILocation(line: 16, column: 56, scope: !127)
!164 = !DILocation(line: 16, column: 58, scope: !127)
!165 = !DILocation(line: 16, column: 52, scope: !127)
!166 = !DILocation(line: 16, column: 66, scope: !127)
!167 = !DILocation(line: 16, column: 68, scope: !127)
!168 = !DILocation(line: 16, column: 64, scope: !127)
!169 = !DILocation(line: 16, column: 62, scope: !127)
!170 = !DILocation(line: 16, column: 3, scope: !127)
