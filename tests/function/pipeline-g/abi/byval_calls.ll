; @source: tests/function/src/abi/byval_calls.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/byval_calls.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/byval_calls.c'
source_filename = "tests/function/src/abi/byval_calls.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.pair = type { i64, i64 }
%struct.big = type { i64, i64, i64, i32 }
%struct.mid = type { [5 x i32] }

@__const.call_pair.q = private unnamed_addr constant %struct.pair { i64 7, i64 8 }, align 8
@__const.call_many.g = private unnamed_addr constant { i64, i64, i64, i32, [4 x i8] } { i64 1, i64 2, i64 3, i32 4, [4 x i8] zeroinitializer }, align 8

; Function Attrs: nounwind uwtable
define dso_local i64 @call_big(i64 noundef %0) #0 !dbg !13 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.big, align 8
  %4 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !28
    #dbg_declare(ptr %2, !18, !DIExpression(), !30)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !31
    #dbg_declare(ptr %3, !19, !DIExpression(), !32)
  %5 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !33
  %6 = load i64, ptr %2, align 8, !dbg !34, !tbaa !28
  store i64 %6, ptr %5, align 8, !dbg !35, !tbaa !36
  %7 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 1, !dbg !33
  %8 = load i64, ptr %2, align 8, !dbg !38, !tbaa !28
  %9 = add nsw i64 %8, 1, !dbg !39
  store i64 %9, ptr %7, align 8, !dbg !35, !tbaa !40
  %10 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 2, !dbg !33
  %11 = load i64, ptr %2, align 8, !dbg !41, !tbaa !28
  %12 = add nsw i64 %11, 2, !dbg !42
  store i64 %12, ptr %10, align 8, !dbg !35, !tbaa !43
  %13 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 3, !dbg !33
  store i32 3, ptr %13, align 8, !dbg !35, !tbaa !44
  %14 = getelementptr i8, ptr %3, i64 28, !dbg !33
  call void @llvm.memset.p0.i64(ptr align 4 %14, i8 0, i64 4, i1 false), !dbg !33
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !45
    #dbg_declare(ptr %4, !27, !DIExpression(), !46)
  %15 = call i64 @take_big(ptr noundef byval(%struct.big) align 8 %3), !dbg !47
  store i64 %15, ptr %4, align 8, !dbg !48, !tbaa !28
  %16 = getelementptr inbounds nuw %struct.big, ptr %3, i32 0, i32 0, !dbg !49
  store i64 100, ptr %16, align 8, !dbg !50, !tbaa !36
  %17 = load i64, ptr %4, align 8, !dbg !51, !tbaa !28
  %18 = call i64 @take_big(ptr noundef byval(%struct.big) align 8 %3), !dbg !52
  %19 = add nsw i64 %17, %18, !dbg !53
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !54
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !54
  ret i64 %19, !dbg !55
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

declare !dbg !56 i64 @take_big(ptr noundef byval(%struct.big) align 8) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i64 @call_mid(i32 noundef %0) #0 !dbg !59 {
  %2 = alloca i32, align 4
  %3 = alloca %struct.mid, align 8
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !73
    #dbg_declare(ptr %2, !63, !DIExpression(), !74)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !75
    #dbg_declare(ptr %3, !64, !DIExpression(), !76)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !77
    #dbg_declare(ptr %4, !71, !DIExpression(), !78)
  store i32 0, ptr %4, align 4, !dbg !79, !tbaa !73
  br label %5, !dbg !77

5:                                                ; preds = %17, %1
  %6 = load i32, ptr %4, align 4, !dbg !80, !tbaa !73
  %7 = icmp slt i32 %6, 5, !dbg !82
  br i1 %7, label %9, label %8, !dbg !83

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !84
  br label %20

9:                                                ; preds = %5
  %10 = load i32, ptr %2, align 4, !dbg !85, !tbaa !73
  %11 = load i32, ptr %4, align 4, !dbg !86, !tbaa !73
  %12 = mul nsw i32 %10, %11, !dbg !87
  %13 = getelementptr inbounds nuw %struct.mid, ptr %3, i32 0, i32 0, !dbg !88
  %14 = load i32, ptr %4, align 4, !dbg !89, !tbaa !73
  %15 = sext i32 %14 to i64, !dbg !90
  %16 = getelementptr inbounds [5 x i32], ptr %13, i64 0, i64 %15, !dbg !90
  store i32 %12, ptr %16, align 4, !dbg !91, !tbaa !73
  br label %17, !dbg !92

17:                                               ; preds = %9
  %18 = load i32, ptr %4, align 4, !dbg !93, !tbaa !73
  %19 = add nsw i32 %18, 1, !dbg !94
  store i32 %19, ptr %4, align 4, !dbg !95, !tbaa !73
  br label %5, !dbg !84, !llvm.loop !96

20:                                               ; preds = %8
  %21 = call i64 @take_mid(i32 noundef 2, ptr noundef byval(%struct.mid) align 8 %3, i64 noundef 9), !dbg !100
  %22 = call i64 @take_mid(i32 noundef 4, ptr noundef byval(%struct.mid) align 8 %3, i64 noundef -1), !dbg !101
  %23 = add nsw i64 %21, %22, !dbg !102
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !103
  ret i64 %23, !dbg !104
}

declare !dbg !105 i64 @take_mid(i32 noundef, ptr noundef byval(%struct.mid) align 8, i64 noundef) #3

; Function Attrs: nounwind uwtable
define dso_local i64 @call_pair(i64 noundef %0) #0 !dbg !108 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.pair, align 8
  %4 = alloca %struct.pair, align 8
  store i64 %0, ptr %2, align 8, !tbaa !28
    #dbg_declare(ptr %2, !110, !DIExpression(), !117)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !118
    #dbg_declare(ptr %3, !111, !DIExpression(), !119)
  %5 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 0, !dbg !120
  %6 = load i64, ptr %2, align 8, !dbg !121, !tbaa !28
  store i64 %6, ptr %5, align 8, !dbg !122, !tbaa !123
  %7 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 1, !dbg !120
  %8 = load i64, ptr %2, align 8, !dbg !125, !tbaa !28
  %9 = sub nsw i64 0, %8, !dbg !126
  store i64 %9, ptr %7, align 8, !dbg !122, !tbaa !127
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !118
    #dbg_declare(ptr %4, !116, !DIExpression(), !128)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.call_pair.q, i64 16, i1 false), !dbg !129
  %10 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0, !dbg !130
  %11 = load i64, ptr %10, align 8, !dbg !130
  %12 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1, !dbg !130
  %13 = load i64, ptr %12, align 8, !dbg !130
  %14 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0, !dbg !130
  %15 = load i64, ptr %14, align 8, !dbg !130
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1, !dbg !130
  %17 = load i64, ptr %16, align 8, !dbg !130
  %18 = call i64 @take_pair(i64 %11, i64 %13, i64 %15, i64 %17), !dbg !130
  %19 = mul nsw i64 %18, 10, !dbg !131
  %20 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0, !dbg !132
  %21 = load i64, ptr %20, align 8, !dbg !132
  %22 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1, !dbg !132
  %23 = load i64, ptr %22, align 8, !dbg !132
  %24 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0, !dbg !132
  %25 = load i64, ptr %24, align 8, !dbg !132
  %26 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1, !dbg !132
  %27 = load i64, ptr %26, align 8, !dbg !132
  %28 = call i64 @take_pair(i64 %21, i64 %23, i64 %25, i64 %27), !dbg !132
  %29 = add nsw i64 %19, %28, !dbg !133
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !134
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !134
  ret i64 %29, !dbg !135
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !136 i64 @take_pair(i64, i64, i64, i64) #3

; Function Attrs: nounwind uwtable
define dso_local i64 @call_many(i64 noundef %0) #0 !dbg !139 {
  %2 = alloca i64, align 8
  %3 = alloca %struct.pair, align 8
  %4 = alloca %struct.big, align 8
  store i64 %0, ptr %2, align 8, !tbaa !28
    #dbg_declare(ptr %2, !141, !DIExpression(), !144)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !145
    #dbg_declare(ptr %3, !142, !DIExpression(), !146)
  %5 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 0, !dbg !147
  %6 = load i64, ptr %2, align 8, !dbg !148, !tbaa !28
  store i64 %6, ptr %5, align 8, !dbg !149, !tbaa !123
  %7 = getelementptr inbounds nuw %struct.pair, ptr %3, i32 0, i32 1, !dbg !147
  store i64 2, ptr %7, align 8, !dbg !149, !tbaa !127
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !150
    #dbg_declare(ptr %4, !143, !DIExpression(), !151)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.call_many.g, i64 32, i1 false), !dbg !152
  %8 = call i64 @take_many(i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, ptr noundef byval(%struct.pair) align 8 %3, ptr noundef byval(%struct.big) align 8 %4), !dbg !153
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !154
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !154
  ret i64 %8, !dbg !155
}

declare !dbg !156 i64 @take_many(i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, i64 noundef, ptr noundef byval(%struct.pair) align 8, ptr noundef byval(%struct.big) align 8) #3

; Function Attrs: nounwind uwtable
define dso_local i64 @recv_big(ptr noundef byval(%struct.big) align 8 %0) #0 !dbg !159 {
    #dbg_declare(ptr %0, !161, !DIExpression(), !162)
  %2 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1, !dbg !163
  %3 = load i64, ptr %2, align 8, !dbg !164, !tbaa !40
  %4 = add nsw i64 %3, 1, !dbg !165
  store i64 %4, ptr %2, align 8, !dbg !166, !tbaa !40
  %5 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !167
  %6 = load i64, ptr %5, align 8, !dbg !167, !tbaa !36
  %7 = mul nsw i64 %6, 1000, !dbg !168
  %8 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 1, !dbg !169
  %9 = load i64, ptr %8, align 8, !dbg !169, !tbaa !40
  %10 = mul nsw i64 %9, 100, !dbg !170
  %11 = add nsw i64 %7, %10, !dbg !171
  %12 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 2, !dbg !172
  %13 = load i64, ptr %12, align 8, !dbg !172, !tbaa !43
  %14 = mul nsw i64 %13, 10, !dbg !173
  %15 = add nsw i64 %11, %14, !dbg !174
  %16 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 3, !dbg !175
  %17 = load i32, ptr %16, align 8, !dbg !175, !tbaa !44
  %18 = sext i32 %17 to i64, !dbg !176
  %19 = add nsw i64 %15, %18, !dbg !177
  ret i64 %19, !dbg !178
}

; Function Attrs: nounwind uwtable
define dso_local i64 @recv_after_regs(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, ptr noundef byval(%struct.pair) align 8 %6, ptr noundef byval(%struct.big) align 8 %7) #0 !dbg !179 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  store i64 %0, ptr %9, align 8, !tbaa !28
    #dbg_declare(ptr %9, !181, !DIExpression(), !189)
  store i64 %1, ptr %10, align 8, !tbaa !28
    #dbg_declare(ptr %10, !182, !DIExpression(), !190)
  store i64 %2, ptr %11, align 8, !tbaa !28
    #dbg_declare(ptr %11, !183, !DIExpression(), !191)
  store i64 %3, ptr %12, align 8, !tbaa !28
    #dbg_declare(ptr %12, !184, !DIExpression(), !192)
  store i64 %4, ptr %13, align 8, !tbaa !28
    #dbg_declare(ptr %13, !185, !DIExpression(), !193)
  store i64 %5, ptr %14, align 8, !tbaa !28
    #dbg_declare(ptr %14, !186, !DIExpression(), !194)
    #dbg_declare(ptr %6, !187, !DIExpression(), !195)
    #dbg_declare(ptr %7, !188, !DIExpression(), !196)
  %15 = load i64, ptr %9, align 8, !dbg !197, !tbaa !28
  %16 = load i64, ptr %10, align 8, !dbg !198, !tbaa !28
  %17 = add nsw i64 %15, %16, !dbg !199
  %18 = load i64, ptr %11, align 8, !dbg !200, !tbaa !28
  %19 = add nsw i64 %17, %18, !dbg !201
  %20 = load i64, ptr %12, align 8, !dbg !202, !tbaa !28
  %21 = add nsw i64 %19, %20, !dbg !203
  %22 = load i64, ptr %13, align 8, !dbg !204, !tbaa !28
  %23 = add nsw i64 %21, %22, !dbg !205
  %24 = load i64, ptr %14, align 8, !dbg !206, !tbaa !28
  %25 = add nsw i64 %23, %24, !dbg !207
  %26 = getelementptr inbounds nuw %struct.pair, ptr %6, i32 0, i32 0, !dbg !208
  %27 = load i64, ptr %26, align 8, !dbg !208, !tbaa !123
  %28 = mul nsw i64 %27, 3, !dbg !209
  %29 = add nsw i64 %25, %28, !dbg !210
  %30 = getelementptr inbounds nuw %struct.pair, ptr %6, i32 0, i32 1, !dbg !211
  %31 = load i64, ptr %30, align 8, !dbg !211, !tbaa !127
  %32 = mul nsw i64 %31, 5, !dbg !212
  %33 = add nsw i64 %29, %32, !dbg !213
  %34 = getelementptr inbounds nuw %struct.big, ptr %7, i32 0, i32 0, !dbg !214
  %35 = load i64, ptr %34, align 8, !dbg !214, !tbaa !36
  %36 = mul nsw i64 %35, 7, !dbg !215
  %37 = add nsw i64 %33, %36, !dbg !216
  %38 = getelementptr inbounds nuw %struct.big, ptr %7, i32 0, i32 3, !dbg !217
  %39 = load i32, ptr %38, align 8, !dbg !217, !tbaa !44
  %40 = mul nsw i32 %39, 11, !dbg !218
  %41 = sext i32 %40 to i64, !dbg !219
  %42 = add nsw i64 %37, %41, !dbg !220
  ret i64 %42, !dbg !221
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/byval_calls.c", directory: ".", checksumkind: CSK_MD5, checksum: "b50a0198f0a7db504e2c7ab7c43c246e")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "call_big", scope: !1, file: !1, line: 9, type: !14, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !16}
!16 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!17 = !{!18, !19, !27}
!18 = !DILocalVariable(name: "x", arg: 1, scope: !13, file: !1, line: 9, type: !16)
!19 = !DILocalVariable(name: "s", scope: !13, file: !1, line: 9, type: !20)
!20 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "big", file: !1, line: 2, size: 256, elements: !21)
!21 = !{!22, !23, !24, !25}
!22 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !20, file: !1, line: 2, baseType: !16, size: 64)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !20, file: !1, line: 2, baseType: !16, size: 64, offset: 64)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !20, file: !1, line: 2, baseType: !16, size: 64, offset: 128)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !20, file: !1, line: 2, baseType: !26, size: 32, offset: 192)
!26 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!27 = !DILocalVariable(name: "r", scope: !13, file: !1, line: 9, type: !16)
!28 = !{!29, !29, i64 0}
!29 = !{!"long", !11, i64 0}
!30 = !DILocation(line: 9, column: 20, scope: !13)
!31 = !DILocation(line: 9, column: 25, scope: !13)
!32 = !DILocation(line: 9, column: 36, scope: !13)
!33 = !DILocation(line: 9, column: 40, scope: !13)
!34 = !DILocation(line: 9, column: 41, scope: !13, atomGroup: 1, atomRank: 2)
!35 = !DILocation(line: 9, column: 40, scope: !13, atomGroup: 1, atomRank: 1)
!36 = !{!37, !29, i64 0}
!37 = !{!"big", !29, i64 0, !29, i64 8, !29, i64 16, !10, i64 24}
!38 = !DILocation(line: 9, column: 44, scope: !13)
!39 = !DILocation(line: 9, column: 46, scope: !13, atomGroup: 1, atomRank: 2)
!40 = !{!37, !29, i64 8}
!41 = !DILocation(line: 9, column: 51, scope: !13)
!42 = !DILocation(line: 9, column: 53, scope: !13, atomGroup: 1, atomRank: 2)
!43 = !{!37, !29, i64 16}
!44 = !{!37, !10, i64 24}
!45 = !DILocation(line: 9, column: 62, scope: !13)
!46 = !DILocation(line: 9, column: 67, scope: !13)
!47 = !DILocation(line: 9, column: 71, scope: !13, atomGroup: 2, atomRank: 2)
!48 = !DILocation(line: 9, column: 67, scope: !13, atomGroup: 2, atomRank: 1)
!49 = !DILocation(line: 9, column: 86, scope: !13)
!50 = !DILocation(line: 9, column: 88, scope: !13, atomGroup: 3, atomRank: 1)
!51 = !DILocation(line: 9, column: 102, scope: !13)
!52 = !DILocation(line: 9, column: 106, scope: !13)
!53 = !DILocation(line: 9, column: 104, scope: !13, atomGroup: 5, atomRank: 2)
!54 = !DILocation(line: 9, column: 119, scope: !13)
!55 = !DILocation(line: 9, column: 95, scope: !13, atomGroup: 5, atomRank: 1)
!56 = !DISubprogram(name: "take_big", scope: !1, file: !1, line: 5, type: !57, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!57 = !DISubroutineType(types: !58)
!58 = !{!16, !20}
!59 = distinct !DISubprogram(name: "call_mid", scope: !1, file: !1, line: 10, type: !60, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !62, keyInstructions: true)
!60 = !DISubroutineType(types: !61)
!61 = !{!16, !26}
!62 = !{!63, !64, !71}
!63 = !DILocalVariable(name: "x", arg: 1, scope: !59, file: !1, line: 10, type: !26)
!64 = !DILocalVariable(name: "m", scope: !59, file: !1, line: 10, type: !65)
!65 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "mid", file: !1, line: 3, size: 160, elements: !66)
!66 = !{!67}
!67 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !65, file: !1, line: 3, baseType: !68, size: 160)
!68 = !DICompositeType(tag: DW_TAG_array_type, baseType: !26, size: 160, elements: !69)
!69 = !{!70}
!70 = !DISubrange(count: 5)
!71 = !DILocalVariable(name: "i", scope: !72, file: !1, line: 10, type: !26)
!72 = distinct !DILexicalBlock(scope: !59, file: !1, line: 10, column: 38)
!73 = !{!10, !10, i64 0}
!74 = !DILocation(line: 10, column: 19, scope: !59)
!75 = !DILocation(line: 10, column: 24, scope: !59)
!76 = !DILocation(line: 10, column: 35, scope: !59)
!77 = !DILocation(line: 10, column: 43, scope: !72)
!78 = !DILocation(line: 10, column: 47, scope: !72)
!79 = !DILocation(line: 10, column: 47, scope: !72, atomGroup: 1, atomRank: 1)
!80 = !DILocation(line: 10, column: 54, scope: !81)
!81 = distinct !DILexicalBlock(scope: !72, file: !1, line: 10, column: 38)
!82 = !DILocation(line: 10, column: 56, scope: !81, atomGroup: 2, atomRank: 1)
!83 = !DILocation(line: 10, column: 38, scope: !72, atomGroup: 3, atomRank: 1)
!84 = !DILocation(line: 10, column: 38, scope: !81)
!85 = !DILocation(line: 10, column: 75, scope: !81)
!86 = !DILocation(line: 10, column: 79, scope: !81)
!87 = !DILocation(line: 10, column: 77, scope: !81, atomGroup: 4, atomRank: 2)
!88 = !DILocation(line: 10, column: 68, scope: !81)
!89 = !DILocation(line: 10, column: 70, scope: !81)
!90 = !DILocation(line: 10, column: 66, scope: !81)
!91 = !DILocation(line: 10, column: 73, scope: !81, atomGroup: 4, atomRank: 1)
!92 = !DILocation(line: 10, column: 66, scope: !81, atomGroup: 6, atomRank: 1)
!93 = !DILocation(line: 10, column: 62, scope: !81)
!94 = !DILocation(line: 10, column: 62, scope: !81, atomGroup: 5, atomRank: 2)
!95 = !DILocation(line: 10, column: 62, scope: !81, atomGroup: 5, atomRank: 1)
!96 = distinct !{!96, !97, !98, !99}
!97 = !DILocation(line: 10, column: 38, scope: !72)
!98 = !DILocation(line: 10, column: 79, scope: !72)
!99 = !{!"llvm.loop.mustprogress"}
!100 = !DILocation(line: 10, column: 89, scope: !59)
!101 = !DILocation(line: 10, column: 109, scope: !59)
!102 = !DILocation(line: 10, column: 107, scope: !59, atomGroup: 8, atomRank: 2)
!103 = !DILocation(line: 10, column: 129, scope: !59)
!104 = !DILocation(line: 10, column: 82, scope: !59, atomGroup: 8, atomRank: 1)
!105 = !DISubprogram(name: "take_mid", scope: !1, file: !1, line: 6, type: !106, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!106 = !DISubroutineType(types: !107)
!107 = !{!16, !26, !65, !16}
!108 = distinct !DISubprogram(name: "call_pair", scope: !1, file: !1, line: 11, type: !14, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !109, keyInstructions: true)
!109 = !{!110, !111, !116}
!110 = !DILocalVariable(name: "x", arg: 1, scope: !108, file: !1, line: 11, type: !16)
!111 = !DILocalVariable(name: "p", scope: !108, file: !1, line: 11, type: !112)
!112 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "pair", file: !1, line: 4, size: 128, elements: !113)
!113 = !{!114, !115}
!114 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !112, file: !1, line: 4, baseType: !16, size: 64)
!115 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !112, file: !1, line: 4, baseType: !16, size: 64, offset: 64)
!116 = !DILocalVariable(name: "q", scope: !108, file: !1, line: 11, type: !112)
!117 = !DILocation(line: 11, column: 21, scope: !108)
!118 = !DILocation(line: 11, column: 26, scope: !108)
!119 = !DILocation(line: 11, column: 38, scope: !108)
!120 = !DILocation(line: 11, column: 42, scope: !108)
!121 = !DILocation(line: 11, column: 43, scope: !108, atomGroup: 1, atomRank: 2)
!122 = !DILocation(line: 11, column: 42, scope: !108, atomGroup: 1, atomRank: 1)
!123 = !{!124, !29, i64 0}
!124 = !{!"pair", !29, i64 0, !29, i64 8}
!125 = !DILocation(line: 11, column: 47, scope: !108)
!126 = !DILocation(line: 11, column: 46, scope: !108, atomGroup: 1, atomRank: 2)
!127 = !{!124, !29, i64 8}
!128 = !DILocation(line: 11, column: 51, scope: !108)
!129 = !DILocation(line: 11, column: 51, scope: !108, atomGroup: 2, atomRank: 1)
!130 = !DILocation(line: 11, column: 70, scope: !108)
!131 = !DILocation(line: 11, column: 86, scope: !108)
!132 = !DILocation(line: 11, column: 93, scope: !108)
!133 = !DILocation(line: 11, column: 91, scope: !108, atomGroup: 4, atomRank: 2)
!134 = !DILocation(line: 11, column: 110, scope: !108)
!135 = !DILocation(line: 11, column: 63, scope: !108, atomGroup: 4, atomRank: 1)
!136 = !DISubprogram(name: "take_pair", scope: !1, file: !1, line: 7, type: !137, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!137 = !DISubroutineType(types: !138)
!138 = !{!16, !112, !112}
!139 = distinct !DISubprogram(name: "call_many", scope: !1, file: !1, line: 12, type: !14, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !140, keyInstructions: true)
!140 = !{!141, !142, !143}
!141 = !DILocalVariable(name: "x", arg: 1, scope: !139, file: !1, line: 12, type: !16)
!142 = !DILocalVariable(name: "p", scope: !139, file: !1, line: 12, type: !112)
!143 = !DILocalVariable(name: "g", scope: !139, file: !1, line: 12, type: !20)
!144 = !DILocation(line: 12, column: 21, scope: !139)
!145 = !DILocation(line: 12, column: 26, scope: !139)
!146 = !DILocation(line: 12, column: 38, scope: !139)
!147 = !DILocation(line: 12, column: 42, scope: !139)
!148 = !DILocation(line: 12, column: 43, scope: !139, atomGroup: 1, atomRank: 2)
!149 = !DILocation(line: 12, column: 42, scope: !139, atomGroup: 1, atomRank: 1)
!150 = !DILocation(line: 12, column: 50, scope: !139)
!151 = !DILocation(line: 12, column: 61, scope: !139)
!152 = !DILocation(line: 12, column: 61, scope: !139, atomGroup: 2, atomRank: 1)
!153 = !DILocation(line: 12, column: 86, scope: !139, atomGroup: 4, atomRank: 2)
!154 = !DILocation(line: 12, column: 121, scope: !139)
!155 = !DILocation(line: 12, column: 79, scope: !139, atomGroup: 4, atomRank: 1)
!156 = !DISubprogram(name: "take_many", scope: !1, file: !1, line: 8, type: !157, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!157 = !DISubroutineType(types: !158)
!158 = !{!16, !16, !16, !16, !16, !16, !16, !112, !20}
!159 = distinct !DISubprogram(name: "recv_big", scope: !1, file: !1, line: 14, type: !57, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !160, keyInstructions: true)
!160 = !{!161}
!161 = !DILocalVariable(name: "s", arg: 1, scope: !159, file: !1, line: 14, type: !20)
!162 = !DILocation(line: 14, column: 26, scope: !159)
!163 = !DILocation(line: 14, column: 33, scope: !159)
!164 = !DILocation(line: 14, column: 35, scope: !159)
!165 = !DILocation(line: 14, column: 35, scope: !159, atomGroup: 1, atomRank: 2)
!166 = !DILocation(line: 14, column: 35, scope: !159, atomGroup: 1, atomRank: 1)
!167 = !DILocation(line: 14, column: 50, scope: !159)
!168 = !DILocation(line: 14, column: 52, scope: !159)
!169 = !DILocation(line: 14, column: 63, scope: !159)
!170 = !DILocation(line: 14, column: 65, scope: !159)
!171 = !DILocation(line: 14, column: 59, scope: !159)
!172 = !DILocation(line: 14, column: 75, scope: !159)
!173 = !DILocation(line: 14, column: 77, scope: !159)
!174 = !DILocation(line: 14, column: 71, scope: !159)
!175 = !DILocation(line: 14, column: 86, scope: !159)
!176 = !DILocation(line: 14, column: 84, scope: !159)
!177 = !DILocation(line: 14, column: 82, scope: !159, atomGroup: 2, atomRank: 2)
!178 = !DILocation(line: 14, column: 41, scope: !159, atomGroup: 2, atomRank: 1)
!179 = distinct !DISubprogram(name: "recv_after_regs", scope: !1, file: !1, line: 15, type: !157, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !180, keyInstructions: true)
!180 = !{!181, !182, !183, !184, !185, !186, !187, !188}
!181 = !DILocalVariable(name: "a", arg: 1, scope: !179, file: !1, line: 15, type: !16)
!182 = !DILocalVariable(name: "b", arg: 2, scope: !179, file: !1, line: 15, type: !16)
!183 = !DILocalVariable(name: "c", arg: 3, scope: !179, file: !1, line: 15, type: !16)
!184 = !DILocalVariable(name: "d", arg: 4, scope: !179, file: !1, line: 15, type: !16)
!185 = !DILocalVariable(name: "e", arg: 5, scope: !179, file: !1, line: 15, type: !16)
!186 = !DILocalVariable(name: "f", arg: 6, scope: !179, file: !1, line: 15, type: !16)
!187 = !DILocalVariable(name: "p", arg: 7, scope: !179, file: !1, line: 15, type: !112)
!188 = !DILocalVariable(name: "g", arg: 8, scope: !179, file: !1, line: 15, type: !20)
!189 = !DILocation(line: 15, column: 27, scope: !179)
!190 = !DILocation(line: 15, column: 35, scope: !179)
!191 = !DILocation(line: 15, column: 43, scope: !179)
!192 = !DILocation(line: 15, column: 51, scope: !179)
!193 = !DILocation(line: 15, column: 59, scope: !179)
!194 = !DILocation(line: 15, column: 67, scope: !179)
!195 = !DILocation(line: 15, column: 82, scope: !179)
!196 = !DILocation(line: 15, column: 96, scope: !179)
!197 = !DILocation(line: 16, column: 10, scope: !179)
!198 = !DILocation(line: 16, column: 14, scope: !179)
!199 = !DILocation(line: 16, column: 12, scope: !179)
!200 = !DILocation(line: 16, column: 18, scope: !179)
!201 = !DILocation(line: 16, column: 16, scope: !179)
!202 = !DILocation(line: 16, column: 22, scope: !179)
!203 = !DILocation(line: 16, column: 20, scope: !179)
!204 = !DILocation(line: 16, column: 26, scope: !179)
!205 = !DILocation(line: 16, column: 24, scope: !179)
!206 = !DILocation(line: 16, column: 30, scope: !179)
!207 = !DILocation(line: 16, column: 28, scope: !179)
!208 = !DILocation(line: 16, column: 36, scope: !179)
!209 = !DILocation(line: 16, column: 38, scope: !179)
!210 = !DILocation(line: 16, column: 32, scope: !179)
!211 = !DILocation(line: 16, column: 46, scope: !179)
!212 = !DILocation(line: 16, column: 48, scope: !179)
!213 = !DILocation(line: 16, column: 42, scope: !179)
!214 = !DILocation(line: 16, column: 56, scope: !179)
!215 = !DILocation(line: 16, column: 58, scope: !179)
!216 = !DILocation(line: 16, column: 52, scope: !179)
!217 = !DILocation(line: 16, column: 66, scope: !179)
!218 = !DILocation(line: 16, column: 68, scope: !179)
!219 = !DILocation(line: 16, column: 64, scope: !179)
!220 = !DILocation(line: 16, column: 62, scope: !179, atomGroup: 1, atomRank: 2)
!221 = !DILocation(line: 16, column: 3, scope: !179, atomGroup: 1, atomRank: 1)
