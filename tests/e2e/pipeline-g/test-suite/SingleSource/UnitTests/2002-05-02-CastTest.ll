; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [23 x i8] c"ubc0 = '%c'\09   [0x%x]\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [21 x i8] c"ubs0 = %u\09   [0x%x]\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [21 x i8] c"ubs1 = %u\09   [0x%x]\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [21 x i8] c"bs0  = %d\09   [0x%x]\0A\00", align 1, !dbg !14
@.str.4 = private unnamed_addr constant [21 x i8] c"bs1  = %d\09   [0x%x]\0A\00", align 1, !dbg !16
@.str.5 = private unnamed_addr constant [23 x i8] c"c1   = '%c'\09   [0x%x]\0A\00", align 1, !dbg !18
@.str.6 = private unnamed_addr constant [21 x i8] c"s1   = %d\09   [0x%x]\0A\00", align 1, !dbg !20
@.str.7 = private unnamed_addr constant [23 x i8] c"uc2  = '%c'\09   [0x%x]\0A\00", align 1, !dbg !22
@.str.8 = private unnamed_addr constant [21 x i8] c"us2  = %u\09   [0x%x]\0A\00", align 1, !dbg !24
@.str.9 = private unnamed_addr constant [23 x i8] c"ic3  = '%c'\09   [0x%x]\0A\00", align 1, !dbg !26
@.str.10 = private unnamed_addr constant [21 x i8] c"is3  = %d\09   [0x%x]\0A\00", align 1, !dbg !28
@.str.11 = private unnamed_addr constant [21 x i8] c"is4  = %d\09   [0x%x]\0A\00", align 1, !dbg !30
@.str.12 = private unnamed_addr constant [21 x i8] c"is5  = %d\09   [0x%x]\0A\00", align 1, !dbg !32
@.str.13 = private unnamed_addr constant [23 x i8] c"uic4 = '%c'\09   [0x%x]\0A\00", align 1, !dbg !34
@.str.14 = private unnamed_addr constant [19 x i8] c"uis4 = %u  [0x%x]\0A\00", align 1, !dbg !36

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !65 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i8, align 1
  %7 = alloca i16, align 2
  %8 = alloca i8, align 1
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i8, align 1
  %12 = alloca i8, align 1
  %13 = alloca i8, align 1
  %14 = alloca i16, align 2
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca i32, align 4
  %20 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !87
    #dbg_declare(ptr %4, !69, !DIExpression(), !88)
  store ptr %1, ptr %5, align 8, !tbaa !89
    #dbg_declare(ptr %5, !70, !DIExpression(), !93)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !94
    #dbg_declare(ptr %6, !71, !DIExpression(), !95)
  %21 = load i32, ptr %4, align 4, !dbg !96, !tbaa !87
  %22 = icmp sge i32 %21, 2, !dbg !97
  br i1 %22, label %23, label %28, !dbg !98

23:                                               ; preds = %2
  %24 = load ptr, ptr %5, align 8, !dbg !99, !tbaa !89
  %25 = getelementptr inbounds ptr, ptr %24, i64 1, !dbg !99
  %26 = load ptr, ptr %25, align 8, !dbg !99, !tbaa !100
  %27 = call i32 @atoi(ptr noundef %26) #6, !dbg !102
  br label %29, !dbg !103

28:                                               ; preds = %2
  br label %29, !dbg !103

29:                                               ; preds = %28, %23
  %30 = phi i32 [ %27, %23 ], [ 100, %28 ], !dbg !104
  %31 = trunc i32 %30 to i8, !dbg !105
  store i8 %31, ptr %6, align 1, !dbg !106, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !108
    #dbg_declare(ptr %7, !72, !DIExpression(), !109)
  %32 = load i32, ptr %4, align 4, !dbg !110, !tbaa !87
  %33 = icmp sge i32 %32, 3, !dbg !111
  br i1 %33, label %34, label %39, !dbg !112

34:                                               ; preds = %29
  %35 = load ptr, ptr %5, align 8, !dbg !113, !tbaa !89
  %36 = getelementptr inbounds ptr, ptr %35, i64 2, !dbg !113
  %37 = load ptr, ptr %36, align 8, !dbg !113, !tbaa !100
  %38 = call i32 @atoi(ptr noundef %37) #6, !dbg !114
  br label %40, !dbg !115

39:                                               ; preds = %29
  br label %40, !dbg !115

40:                                               ; preds = %39, %34
  %41 = phi i32 [ %38, %34 ], [ -769, %39 ], !dbg !116
  %42 = trunc i32 %41 to i16, !dbg !117
  store i16 %42, ptr %7, align 2, !dbg !118, !tbaa !119
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !121
    #dbg_declare(ptr %8, !74, !DIExpression(), !122)
  %43 = load i8, ptr %6, align 1, !dbg !123, !tbaa !107
  store i8 %43, ptr %8, align 1, !dbg !124, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !125
    #dbg_declare(ptr %9, !75, !DIExpression(), !126)
  %44 = load i16, ptr %7, align 2, !dbg !127, !tbaa !119
  %45 = trunc i16 %44 to i8, !dbg !128
  store i8 %45, ptr %9, align 1, !dbg !129, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !130
    #dbg_declare(ptr %10, !76, !DIExpression(), !131)
  %46 = load i8, ptr %9, align 1, !dbg !132, !tbaa !107
  %47 = zext i8 %46 to i32, !dbg !132
  %48 = add nsw i32 %47, 1, !dbg !133
  %49 = trunc i32 %48 to i8, !dbg !134
  store i8 %49, ptr %10, align 1, !dbg !135, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !136
    #dbg_declare(ptr %11, !77, !DIExpression(), !137)
  %50 = load i8, ptr %9, align 1, !dbg !138, !tbaa !107
  store i8 %50, ptr %11, align 1, !dbg !139, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !140
    #dbg_declare(ptr %12, !78, !DIExpression(), !141)
  %51 = load i8, ptr %9, align 1, !dbg !142, !tbaa !107
  %52 = zext i8 %51 to i32, !dbg !142
  %53 = add i32 %52, 1, !dbg !143
  %54 = trunc i32 %53 to i8, !dbg !144
  store i8 %54, ptr %12, align 1, !dbg !145, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !146
    #dbg_declare(ptr %13, !79, !DIExpression(), !147)
  %55 = load i8, ptr %6, align 1, !dbg !148, !tbaa !107
  store i8 %55, ptr %13, align 1, !dbg !149, !tbaa !107
  call void @llvm.lifetime.start.p0(ptr %14) #5, !dbg !150
    #dbg_declare(ptr %14, !80, !DIExpression(), !151)
  %56 = load i16, ptr %7, align 2, !dbg !152, !tbaa !119
  store i16 %56, ptr %14, align 2, !dbg !153, !tbaa !119
  call void @llvm.lifetime.start.p0(ptr %15) #5, !dbg !154
    #dbg_declare(ptr %15, !81, !DIExpression(), !155)
  %57 = load i8, ptr %6, align 1, !dbg !156, !tbaa !107
  %58 = sext i8 %57 to i32, !dbg !157
  store i32 %58, ptr %15, align 4, !dbg !158, !tbaa !87
  call void @llvm.lifetime.start.p0(ptr %16) #5, !dbg !159
    #dbg_declare(ptr %16, !82, !DIExpression(), !160)
  %59 = load i16, ptr %7, align 2, !dbg !161, !tbaa !119
  %60 = sext i16 %59 to i32, !dbg !162
  store i32 %60, ptr %16, align 4, !dbg !163, !tbaa !87
  call void @llvm.lifetime.start.p0(ptr %17) #5, !dbg !164
    #dbg_declare(ptr %17, !83, !DIExpression(), !165)
  %61 = load i8, ptr %9, align 1, !dbg !166, !tbaa !107
  %62 = zext i8 %61 to i32, !dbg !167
  %63 = add nsw i32 %62, 1, !dbg !168
  store i32 %63, ptr %17, align 4, !dbg !169, !tbaa !87
  call void @llvm.lifetime.start.p0(ptr %18) #5, !dbg !170
    #dbg_declare(ptr %18, !84, !DIExpression(), !171)
  %64 = load i8, ptr %11, align 1, !dbg !172, !tbaa !107
  %65 = sext i8 %64 to i32, !dbg !173
  %66 = add nsw i32 %65, 1, !dbg !174
  store i32 %66, ptr %18, align 4, !dbg !175, !tbaa !87
  call void @llvm.lifetime.start.p0(ptr %19) #5, !dbg !176
    #dbg_declare(ptr %19, !85, !DIExpression(), !177)
  %67 = load i8, ptr %6, align 1, !dbg !178, !tbaa !107
  %68 = sext i8 %67 to i32, !dbg !179
  store i32 %68, ptr %19, align 4, !dbg !180, !tbaa !87
  call void @llvm.lifetime.start.p0(ptr %20) #5, !dbg !181
    #dbg_declare(ptr %20, !86, !DIExpression(), !182)
  %69 = load i16, ptr %7, align 2, !dbg !183, !tbaa !119
  %70 = sext i16 %69 to i32, !dbg !184
  store i32 %70, ptr %20, align 4, !dbg !185, !tbaa !87
  %71 = load i8, ptr %8, align 1, !dbg !186, !tbaa !107
  %72 = zext i8 %71 to i32, !dbg !186
  %73 = load i8, ptr %8, align 1, !dbg !187, !tbaa !107
  %74 = zext i8 %73 to i32, !dbg !187
  %75 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %72, i32 noundef %74), !dbg !188
  %76 = load i8, ptr %9, align 1, !dbg !189, !tbaa !107
  %77 = zext i8 %76 to i32, !dbg !189
  %78 = load i8, ptr %9, align 1, !dbg !190, !tbaa !107
  %79 = zext i8 %78 to i32, !dbg !190
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %77, i32 noundef %79), !dbg !191
  %81 = load i8, ptr %10, align 1, !dbg !192, !tbaa !107
  %82 = zext i8 %81 to i32, !dbg !192
  %83 = load i8, ptr %10, align 1, !dbg !193, !tbaa !107
  %84 = zext i8 %83 to i32, !dbg !193
  %85 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %82, i32 noundef %84), !dbg !194
  %86 = load i8, ptr %11, align 1, !dbg !195, !tbaa !107
  %87 = sext i8 %86 to i32, !dbg !195
  %88 = load i8, ptr %11, align 1, !dbg !196, !tbaa !107
  %89 = sext i8 %88 to i32, !dbg !196
  %90 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %87, i32 noundef %89), !dbg !197
  %91 = load i8, ptr %12, align 1, !dbg !198, !tbaa !107
  %92 = sext i8 %91 to i32, !dbg !198
  %93 = load i8, ptr %12, align 1, !dbg !199, !tbaa !107
  %94 = sext i8 %93 to i32, !dbg !199
  %95 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %92, i32 noundef %94), !dbg !200
  %96 = load i8, ptr %6, align 1, !dbg !201, !tbaa !107
  %97 = sext i8 %96 to i32, !dbg !201
  %98 = load i8, ptr %6, align 1, !dbg !202, !tbaa !107
  %99 = sext i8 %98 to i32, !dbg !202
  %100 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %97, i32 noundef %99), !dbg !203
  %101 = load i16, ptr %7, align 2, !dbg !204, !tbaa !119
  %102 = sext i16 %101 to i32, !dbg !204
  %103 = load i16, ptr %7, align 2, !dbg !205, !tbaa !119
  %104 = sext i16 %103 to i32, !dbg !205
  %105 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %102, i32 noundef %104), !dbg !206
  %106 = load i8, ptr %13, align 1, !dbg !207, !tbaa !107
  %107 = zext i8 %106 to i32, !dbg !207
  %108 = load i8, ptr %13, align 1, !dbg !208, !tbaa !107
  %109 = zext i8 %108 to i32, !dbg !208
  %110 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %107, i32 noundef %109), !dbg !209
  %111 = load i16, ptr %14, align 2, !dbg !210, !tbaa !119
  %112 = zext i16 %111 to i32, !dbg !210
  %113 = load i16, ptr %14, align 2, !dbg !211, !tbaa !119
  %114 = zext i16 %113 to i32, !dbg !211
  %115 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %112, i32 noundef %114), !dbg !212
  %116 = load i32, ptr %15, align 4, !dbg !213, !tbaa !87
  %117 = load i32, ptr %15, align 4, !dbg !214, !tbaa !87
  %118 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %116, i32 noundef %117), !dbg !215
  %119 = load i32, ptr %16, align 4, !dbg !216, !tbaa !87
  %120 = load i32, ptr %16, align 4, !dbg !217, !tbaa !87
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %119, i32 noundef %120), !dbg !218
  %122 = load i32, ptr %17, align 4, !dbg !219, !tbaa !87
  %123 = load i32, ptr %17, align 4, !dbg !220, !tbaa !87
  %124 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i32 noundef %122, i32 noundef %123), !dbg !221
  %125 = load i32, ptr %18, align 4, !dbg !222, !tbaa !87
  %126 = load i32, ptr %18, align 4, !dbg !223, !tbaa !87
  %127 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %125, i32 noundef %126), !dbg !224
  %128 = load i32, ptr %19, align 4, !dbg !225, !tbaa !87
  %129 = load i32, ptr %19, align 4, !dbg !226, !tbaa !87
  %130 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %128, i32 noundef %129), !dbg !227
  %131 = load i32, ptr %20, align 4, !dbg !228, !tbaa !87
  %132 = load i32, ptr %20, align 4, !dbg !229, !tbaa !87
  %133 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, i32 noundef %131, i32 noundef %132), !dbg !230
  call void @llvm.lifetime.end.p0(ptr %20) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %19) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %18) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %17) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %16) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %15) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %14) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !231
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !231
  ret i32 0, !dbg !232
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !233 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !100
    #dbg_declare(ptr %2, !240, !DIExpression(), !241)
  %3 = load ptr, ptr %2, align 8, !dbg !242, !tbaa !100
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #5, !dbg !243
  %5 = trunc i64 %4 to i32, !dbg !244
  ret i32 %5, !dbg !245
}

declare !dbg !246 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !251 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!41}
!llvm.module.flags = !{!54, !55, !56, !57, !58}
!llvm.ident = !{!59}
!llvm.errno.tbaa = !{!60}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 34, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-05-02-CastTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "4dc58350d922358c9e858bdf8d799e18")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 23)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 35, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 21)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 36, type: !9, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 37, type: !9, isLocal: true, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !2, line: 38, type: !9, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !3, isLocal: true, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !2, line: 40, type: !9, isLocal: true, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 41, type: !3, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 42, type: !9, isLocal: true, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !2, line: 43, type: !3, isLocal: true, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !2, line: 44, type: !9, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(scope: null, file: !2, line: 45, type: !9, isLocal: true, isDefinition: true)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(scope: null, file: !2, line: 46, type: !9, isLocal: true, isDefinition: true)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 47, type: !3, isLocal: true, isDefinition: true)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !2, line: 48, type: !38, isLocal: true, isDefinition: true)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !39)
!39 = !{!40}
!40 = !DISubrange(count: 19)
!41 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !42, globals: !53, splitDebugInlining: false, nameTableKind: None)
!42 = !{!43, !44, !45, !47, !48, !49, !50, !52}
!43 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!44 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint8", file: !2, line: 7, baseType: !43)
!45 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8", file: !2, line: 8, baseType: !46)
!46 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!47 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!48 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!49 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !51, size: 64)
!51 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!52 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!53 = !{!0, !7, !12, !14, !16, !18, !20, !22, !24, !26, !28, !30, !32, !34, !36}
!54 = !{i32 7, !"Dwarf Version", i32 5}
!55 = !{i32 2, !"Debug Info Version", i32 3}
!56 = !{i32 8, !"PIC Level", i32 2}
!57 = !{i32 7, !"PIE Level", i32 2}
!58 = !{i32 7, !"uwtable", i32 2}
!59 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!60 = !{!61, !62, i64 0}
!61 = !{!"__libc_errno", !62, i64 0}
!62 = !{!"int", !63, i64 0}
!63 = !{!"omnipotent char", !64, i64 0}
!64 = !{!"Simple C/C++ TBAA"}
!65 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !66, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !41, retainedNodes: !68, keyInstructions: true)
!66 = !DISubroutineType(types: !67)
!67 = !{!48, !48, !50}
!68 = !{!69, !70, !71, !72, !74, !75, !76, !77, !78, !79, !80, !81, !82, !83, !84, !85, !86}
!69 = !DILocalVariable(name: "argc", arg: 1, scope: !65, file: !2, line: 11, type: !48)
!70 = !DILocalVariable(name: "argv", arg: 2, scope: !65, file: !2, line: 11, type: !50)
!71 = !DILocalVariable(name: "c1", scope: !65, file: !2, line: 13, type: !4)
!72 = !DILocalVariable(name: "s1", scope: !65, file: !2, line: 14, type: !73)
!73 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!74 = !DILocalVariable(name: "ubc0", scope: !65, file: !2, line: 16, type: !43)
!75 = !DILocalVariable(name: "ubs0", scope: !65, file: !2, line: 17, type: !44)
!76 = !DILocalVariable(name: "ubs1", scope: !65, file: !2, line: 18, type: !44)
!77 = !DILocalVariable(name: "bs0", scope: !65, file: !2, line: 20, type: !45)
!78 = !DILocalVariable(name: "bs1", scope: !65, file: !2, line: 21, type: !45)
!79 = !DILocalVariable(name: "uc2", scope: !65, file: !2, line: 23, type: !43)
!80 = !DILocalVariable(name: "us2", scope: !65, file: !2, line: 24, type: !47)
!81 = !DILocalVariable(name: "ic3", scope: !65, file: !2, line: 26, type: !48)
!82 = !DILocalVariable(name: "is3", scope: !65, file: !2, line: 27, type: !48)
!83 = !DILocalVariable(name: "is4", scope: !65, file: !2, line: 28, type: !48)
!84 = !DILocalVariable(name: "is5", scope: !65, file: !2, line: 29, type: !48)
!85 = !DILocalVariable(name: "uic4", scope: !65, file: !2, line: 31, type: !49)
!86 = !DILocalVariable(name: "uis4", scope: !65, file: !2, line: 32, type: !49)
!87 = !{!62, !62, i64 0}
!88 = !DILocation(line: 11, column: 10, scope: !65)
!89 = !{!90, !90, i64 0}
!90 = !{!"p2 omnipotent char", !91, i64 0}
!91 = !{!"any p2 pointer", !92, i64 0}
!92 = !{!"any pointer", !63, i64 0}
!93 = !DILocation(line: 11, column: 23, scope: !65)
!94 = !DILocation(line: 13, column: 3, scope: !65)
!95 = !DILocation(line: 13, column: 9, scope: !65)
!96 = !DILocation(line: 13, column: 15, scope: !65)
!97 = !DILocation(line: 13, column: 20, scope: !65, atomGroup: 2, atomRank: 2)
!98 = !DILocation(line: 13, column: 14, scope: !65, atomGroup: 2, atomRank: 1)
!99 = !DILocation(line: 13, column: 32, scope: !65)
!100 = !{!101, !101, i64 0}
!101 = !{!"p1 omnipotent char", !92, i64 0}
!102 = !DILocation(line: 13, column: 27, scope: !65)
!103 = !DILocation(line: 13, column: 14, scope: !65)
!104 = !DILocation(line: 13, column: 14, scope: !65, atomGroup: 1, atomRank: 3)
!105 = !DILocation(line: 13, column: 14, scope: !65, atomGroup: 1, atomRank: 2)
!106 = !DILocation(line: 13, column: 9, scope: !65, atomGroup: 1, atomRank: 1)
!107 = !{!63, !63, i64 0}
!108 = !DILocation(line: 14, column: 3, scope: !65)
!109 = !DILocation(line: 14, column: 9, scope: !65)
!110 = !DILocation(line: 14, column: 15, scope: !65)
!111 = !DILocation(line: 14, column: 20, scope: !65, atomGroup: 4, atomRank: 2)
!112 = !DILocation(line: 14, column: 14, scope: !65, atomGroup: 4, atomRank: 1)
!113 = !DILocation(line: 14, column: 32, scope: !65)
!114 = !DILocation(line: 14, column: 27, scope: !65)
!115 = !DILocation(line: 14, column: 14, scope: !65)
!116 = !DILocation(line: 14, column: 14, scope: !65, atomGroup: 3, atomRank: 3)
!117 = !DILocation(line: 14, column: 14, scope: !65, atomGroup: 3, atomRank: 2)
!118 = !DILocation(line: 14, column: 9, scope: !65, atomGroup: 3, atomRank: 1)
!119 = !{!120, !120, i64 0}
!120 = !{!"short", !63, i64 0}
!121 = !DILocation(line: 16, column: 3, scope: !65)
!122 = !DILocation(line: 16, column: 17, scope: !65)
!123 = !DILocation(line: 16, column: 40, scope: !65, atomGroup: 5, atomRank: 2)
!124 = !DILocation(line: 16, column: 17, scope: !65, atomGroup: 5, atomRank: 1)
!125 = !DILocation(line: 17, column: 3, scope: !65)
!126 = !DILocation(line: 17, column: 10, scope: !65)
!127 = !DILocation(line: 17, column: 25, scope: !65, atomGroup: 6, atomRank: 3)
!128 = !DILocation(line: 17, column: 17, scope: !65, atomGroup: 6, atomRank: 2)
!129 = !DILocation(line: 17, column: 10, scope: !65, atomGroup: 6, atomRank: 1)
!130 = !DILocation(line: 18, column: 3, scope: !65)
!131 = !DILocation(line: 18, column: 10, scope: !65)
!132 = !DILocation(line: 18, column: 17, scope: !65)
!133 = !DILocation(line: 18, column: 21, scope: !65, atomGroup: 7, atomRank: 3)
!134 = !DILocation(line: 18, column: 17, scope: !65, atomGroup: 7, atomRank: 2)
!135 = !DILocation(line: 18, column: 10, scope: !65, atomGroup: 7, atomRank: 1)
!136 = !DILocation(line: 20, column: 3, scope: !65)
!137 = !DILocation(line: 20, column: 10, scope: !65)
!138 = !DILocation(line: 20, column: 24, scope: !65, atomGroup: 8, atomRank: 2)
!139 = !DILocation(line: 20, column: 10, scope: !65, atomGroup: 8, atomRank: 1)
!140 = !DILocation(line: 21, column: 3, scope: !65)
!141 = !DILocation(line: 21, column: 10, scope: !65)
!142 = !DILocation(line: 21, column: 25, scope: !65)
!143 = !DILocation(line: 21, column: 30, scope: !65, atomGroup: 9, atomRank: 3)
!144 = !DILocation(line: 21, column: 17, scope: !65, atomGroup: 9, atomRank: 2)
!145 = !DILocation(line: 21, column: 10, scope: !65, atomGroup: 9, atomRank: 1)
!146 = !DILocation(line: 23, column: 3, scope: !65)
!147 = !DILocation(line: 23, column: 18, scope: !65)
!148 = !DILocation(line: 23, column: 40, scope: !65, atomGroup: 10, atomRank: 2)
!149 = !DILocation(line: 23, column: 18, scope: !65, atomGroup: 10, atomRank: 1)
!150 = !DILocation(line: 24, column: 3, scope: !65)
!151 = !DILocation(line: 24, column: 18, scope: !65)
!152 = !DILocation(line: 24, column: 41, scope: !65, atomGroup: 11, atomRank: 2)
!153 = !DILocation(line: 24, column: 18, scope: !65, atomGroup: 11, atomRank: 1)
!154 = !DILocation(line: 26, column: 3, scope: !65)
!155 = !DILocation(line: 26, column: 7, scope: !65)
!156 = !DILocation(line: 26, column: 19, scope: !65, atomGroup: 12, atomRank: 3)
!157 = !DILocation(line: 26, column: 13, scope: !65, atomGroup: 12, atomRank: 2)
!158 = !DILocation(line: 26, column: 7, scope: !65, atomGroup: 12, atomRank: 1)
!159 = !DILocation(line: 27, column: 3, scope: !65)
!160 = !DILocation(line: 27, column: 7, scope: !65)
!161 = !DILocation(line: 27, column: 19, scope: !65, atomGroup: 13, atomRank: 3)
!162 = !DILocation(line: 27, column: 13, scope: !65, atomGroup: 13, atomRank: 2)
!163 = !DILocation(line: 27, column: 7, scope: !65, atomGroup: 13, atomRank: 1)
!164 = !DILocation(line: 28, column: 3, scope: !65)
!165 = !DILocation(line: 28, column: 7, scope: !65)
!166 = !DILocation(line: 28, column: 20, scope: !65)
!167 = !DILocation(line: 28, column: 14, scope: !65)
!168 = !DILocation(line: 28, column: 26, scope: !65, atomGroup: 14, atomRank: 2)
!169 = !DILocation(line: 28, column: 7, scope: !65, atomGroup: 14, atomRank: 1)
!170 = !DILocation(line: 29, column: 3, scope: !65)
!171 = !DILocation(line: 29, column: 7, scope: !65)
!172 = !DILocation(line: 29, column: 21, scope: !65)
!173 = !DILocation(line: 29, column: 14, scope: !65)
!174 = !DILocation(line: 29, column: 26, scope: !65, atomGroup: 15, atomRank: 2)
!175 = !DILocation(line: 29, column: 7, scope: !65, atomGroup: 15, atomRank: 1)
!176 = !DILocation(line: 31, column: 3, scope: !65)
!177 = !DILocation(line: 31, column: 16, scope: !65)
!178 = !DILocation(line: 31, column: 38, scope: !65, atomGroup: 16, atomRank: 3)
!179 = !DILocation(line: 31, column: 23, scope: !65, atomGroup: 16, atomRank: 2)
!180 = !DILocation(line: 31, column: 16, scope: !65, atomGroup: 16, atomRank: 1)
!181 = !DILocation(line: 32, column: 3, scope: !65)
!182 = !DILocation(line: 32, column: 16, scope: !65)
!183 = !DILocation(line: 32, column: 38, scope: !65, atomGroup: 17, atomRank: 3)
!184 = !DILocation(line: 32, column: 23, scope: !65, atomGroup: 17, atomRank: 2)
!185 = !DILocation(line: 32, column: 16, scope: !65, atomGroup: 17, atomRank: 1)
!186 = !DILocation(line: 34, column: 38, scope: !65)
!187 = !DILocation(line: 34, column: 44, scope: !65)
!188 = !DILocation(line: 34, column: 3, scope: !65)
!189 = !DILocation(line: 35, column: 38, scope: !65)
!190 = !DILocation(line: 35, column: 44, scope: !65)
!191 = !DILocation(line: 35, column: 3, scope: !65)
!192 = !DILocation(line: 36, column: 38, scope: !65)
!193 = !DILocation(line: 36, column: 44, scope: !65)
!194 = !DILocation(line: 36, column: 3, scope: !65)
!195 = !DILocation(line: 37, column: 38, scope: !65)
!196 = !DILocation(line: 37, column: 44, scope: !65)
!197 = !DILocation(line: 37, column: 3, scope: !65)
!198 = !DILocation(line: 38, column: 38, scope: !65)
!199 = !DILocation(line: 38, column: 44, scope: !65)
!200 = !DILocation(line: 38, column: 3, scope: !65)
!201 = !DILocation(line: 39, column: 38, scope: !65)
!202 = !DILocation(line: 39, column: 44, scope: !65)
!203 = !DILocation(line: 39, column: 3, scope: !65)
!204 = !DILocation(line: 40, column: 38, scope: !65)
!205 = !DILocation(line: 40, column: 44, scope: !65)
!206 = !DILocation(line: 40, column: 3, scope: !65)
!207 = !DILocation(line: 41, column: 38, scope: !65)
!208 = !DILocation(line: 41, column: 44, scope: !65)
!209 = !DILocation(line: 41, column: 3, scope: !65)
!210 = !DILocation(line: 42, column: 38, scope: !65)
!211 = !DILocation(line: 42, column: 44, scope: !65)
!212 = !DILocation(line: 42, column: 3, scope: !65)
!213 = !DILocation(line: 43, column: 38, scope: !65)
!214 = !DILocation(line: 43, column: 44, scope: !65)
!215 = !DILocation(line: 43, column: 3, scope: !65)
!216 = !DILocation(line: 44, column: 38, scope: !65)
!217 = !DILocation(line: 44, column: 44, scope: !65)
!218 = !DILocation(line: 44, column: 3, scope: !65)
!219 = !DILocation(line: 45, column: 38, scope: !65)
!220 = !DILocation(line: 45, column: 44, scope: !65)
!221 = !DILocation(line: 45, column: 3, scope: !65)
!222 = !DILocation(line: 46, column: 38, scope: !65)
!223 = !DILocation(line: 46, column: 44, scope: !65)
!224 = !DILocation(line: 46, column: 3, scope: !65)
!225 = !DILocation(line: 47, column: 38, scope: !65)
!226 = !DILocation(line: 47, column: 44, scope: !65)
!227 = !DILocation(line: 47, column: 3, scope: !65)
!228 = !DILocation(line: 48, column: 35, scope: !65)
!229 = !DILocation(line: 48, column: 41, scope: !65)
!230 = !DILocation(line: 48, column: 3, scope: !65)
!231 = !DILocation(line: 51, column: 1, scope: !65)
!232 = !DILocation(line: 50, column: 3, scope: !65, atomGroup: 19, atomRank: 1)
!233 = distinct !DISubprogram(name: "atoi", scope: !234, file: !234, line: 485, type: !235, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !41, retainedNodes: !239, keyInstructions: true)
!234 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!235 = !DISubroutineType(types: !236)
!236 = !{!48, !237}
!237 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !238, size: 64)
!238 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!239 = !{!240}
!240 = !DILocalVariable(name: "__nptr", arg: 1, scope: !233, file: !234, line: 485, type: !237)
!241 = !DILocation(line: 485, column: 26, scope: !233)
!242 = !DILocation(line: 487, column: 24, scope: !233)
!243 = !DILocation(line: 487, column: 16, scope: !233, atomGroup: 1, atomRank: 3)
!244 = !DILocation(line: 487, column: 10, scope: !233, atomGroup: 1, atomRank: 2)
!245 = !DILocation(line: 487, column: 3, scope: !233, atomGroup: 1, atomRank: 1)
!246 = !DISubprogram(name: "printf", scope: !247, file: !247, line: 370, type: !248, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!247 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!248 = !DISubroutineType(types: !249)
!249 = !{!48, !250, null}
!250 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !237)
!251 = !DISubprogram(name: "strtol", scope: !234, file: !234, line: 181, type: !252, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!252 = !DISubroutineType(types: !253)
!253 = !{!254, !250, !255, !48}
!254 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!255 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !50)
