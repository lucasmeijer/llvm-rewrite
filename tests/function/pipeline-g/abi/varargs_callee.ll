; @source: tests/function/src/abi/varargs_callee.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/varargs_callee.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/varargs_callee.c'
source_filename = "tests/function/src/abi/varargs_callee.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: nounwind uwtable
define dso_local double @vsum(ptr noundef %0, ...) #0 !dbg !15 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca double, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !41
    #dbg_declare(ptr %2, !22, !DIExpression(), !44)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !45
    #dbg_declare(ptr %3, !23, !DIExpression(), !46)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !47
  call void @llvm.va_start.p0(ptr %6), !dbg !47
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !48
    #dbg_declare(ptr %4, !38, !DIExpression(), !49)
  store double 0.000000e+00, ptr %4, align 8, !dbg !50, !tbaa !51
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !53
    #dbg_declare(ptr %5, !39, !DIExpression(), !54)
  %7 = load ptr, ptr %2, align 8, !dbg !55, !tbaa !41
  store ptr %7, ptr %5, align 8, !dbg !56, !tbaa !41
  br label %8, !dbg !53

8:                                                ; preds = %98, %1
  %9 = load ptr, ptr %5, align 8, !dbg !57, !tbaa !41
  %10 = load i8, ptr %9, align 1, !dbg !59, !tbaa !60
  %11 = icmp ne i8 %10, 0, !dbg !61
  br i1 %11, label %13, label %12, !dbg !62

12:                                               ; preds = %8
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !63
  br label %101

13:                                               ; preds = %8
  %14 = load ptr, ptr %5, align 8, !dbg !64, !tbaa !41
  %15 = load i8, ptr %14, align 1, !dbg !66, !tbaa !60
  %16 = sext i8 %15 to i32, !dbg !67
  switch i32 %16, label %97 [
    i32 105, label %17
    i32 108, label %37
    i32 100, label %57
    i32 112, label %76
  ], !dbg !68

17:                                               ; preds = %13
  %18 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !69
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %18, i32 0, i32 0, !dbg !69
  %20 = load i32, ptr %19, align 16, !dbg !69
  %21 = icmp ule i32 %20, 40, !dbg !69
  br i1 %21, label %22, label %27, !dbg !69

22:                                               ; preds = %17
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %18, i32 0, i32 3, !dbg !69
  %24 = load ptr, ptr %23, align 16, !dbg !69
  %25 = getelementptr i8, ptr %24, i32 %20, !dbg !69
  %26 = add i32 %20, 8, !dbg !69
  store i32 %26, ptr %19, align 16, !dbg !69
  br label %31, !dbg !69

27:                                               ; preds = %17
  %28 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %18, i32 0, i32 2, !dbg !69
  %29 = load ptr, ptr %28, align 8, !dbg !69
  %30 = getelementptr i8, ptr %29, i32 8, !dbg !69
  store ptr %30, ptr %28, align 8, !dbg !69
  br label %31, !dbg !69

31:                                               ; preds = %27, %22
  %32 = phi ptr [ %25, %22 ], [ %29, %27 ], !dbg !69
  %33 = load i32, ptr %32, align 4, !dbg !69, !tbaa !71
  %34 = sitofp i32 %33 to double, !dbg !69
  %35 = load double, ptr %4, align 8, !dbg !72, !tbaa !51
  %36 = fadd double %35, %34, !dbg !73
  store double %36, ptr %4, align 8, !dbg !74, !tbaa !51
  br label %97, !dbg !75

37:                                               ; preds = %13
  %38 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !76
  %39 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %38, i32 0, i32 0, !dbg !76
  %40 = load i32, ptr %39, align 16, !dbg !76
  %41 = icmp ule i32 %40, 40, !dbg !76
  br i1 %41, label %42, label %47, !dbg !76

42:                                               ; preds = %37
  %43 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %38, i32 0, i32 3, !dbg !76
  %44 = load ptr, ptr %43, align 16, !dbg !76
  %45 = getelementptr i8, ptr %44, i32 %40, !dbg !76
  %46 = add i32 %40, 8, !dbg !76
  store i32 %46, ptr %39, align 16, !dbg !76
  br label %51, !dbg !76

47:                                               ; preds = %37
  %48 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %38, i32 0, i32 2, !dbg !76
  %49 = load ptr, ptr %48, align 8, !dbg !76
  %50 = getelementptr i8, ptr %49, i32 8, !dbg !76
  store ptr %50, ptr %48, align 8, !dbg !76
  br label %51, !dbg !76

51:                                               ; preds = %47, %42
  %52 = phi ptr [ %45, %42 ], [ %49, %47 ], !dbg !76
  %53 = load i64, ptr %52, align 8, !dbg !76, !tbaa !77
  %54 = sitofp i64 %53 to double, !dbg !79
  %55 = load double, ptr %4, align 8, !dbg !80, !tbaa !51
  %56 = fadd double %55, %54, !dbg !81
  store double %56, ptr %4, align 8, !dbg !82, !tbaa !51
  br label %97, !dbg !83

57:                                               ; preds = %13
  %58 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !84
  %59 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %58, i32 0, i32 1, !dbg !84
  %60 = load i32, ptr %59, align 4, !dbg !84
  %61 = icmp ule i32 %60, 160, !dbg !84
  br i1 %61, label %62, label %67, !dbg !84

62:                                               ; preds = %57
  %63 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %58, i32 0, i32 3, !dbg !84
  %64 = load ptr, ptr %63, align 16, !dbg !84
  %65 = getelementptr i8, ptr %64, i32 %60, !dbg !84
  %66 = add i32 %60, 16, !dbg !84
  store i32 %66, ptr %59, align 4, !dbg !84
  br label %71, !dbg !84

67:                                               ; preds = %57
  %68 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %58, i32 0, i32 2, !dbg !84
  %69 = load ptr, ptr %68, align 8, !dbg !84
  %70 = getelementptr i8, ptr %69, i32 8, !dbg !84
  store ptr %70, ptr %68, align 8, !dbg !84
  br label %71, !dbg !84

71:                                               ; preds = %67, %62
  %72 = phi ptr [ %65, %62 ], [ %69, %67 ], !dbg !84
  %73 = load double, ptr %72, align 8, !dbg !84, !tbaa !51
  %74 = load double, ptr %4, align 8, !dbg !85, !tbaa !51
  %75 = fadd double %74, %73, !dbg !86
  store double %75, ptr %4, align 8, !dbg !87, !tbaa !51
  br label %97, !dbg !88

76:                                               ; preds = %13
  %77 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !89
  %78 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %77, i32 0, i32 0, !dbg !89
  %79 = load i32, ptr %78, align 16, !dbg !89
  %80 = icmp ule i32 %79, 40, !dbg !89
  br i1 %80, label %81, label %86, !dbg !89

81:                                               ; preds = %76
  %82 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %77, i32 0, i32 3, !dbg !89
  %83 = load ptr, ptr %82, align 16, !dbg !89
  %84 = getelementptr i8, ptr %83, i32 %79, !dbg !89
  %85 = add i32 %79, 8, !dbg !89
  store i32 %85, ptr %78, align 16, !dbg !89
  br label %90, !dbg !89

86:                                               ; preds = %76
  %87 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %77, i32 0, i32 2, !dbg !89
  %88 = load ptr, ptr %87, align 8, !dbg !89
  %89 = getelementptr i8, ptr %88, i32 8, !dbg !89
  store ptr %89, ptr %87, align 8, !dbg !89
  br label %90, !dbg !89

90:                                               ; preds = %86, %81
  %91 = phi ptr [ %84, %81 ], [ %88, %86 ], !dbg !89
  %92 = load ptr, ptr %91, align 8, !dbg !89, !tbaa !90
  %93 = load i32, ptr %92, align 4, !dbg !92, !tbaa !71
  %94 = sitofp i32 %93 to double, !dbg !92
  %95 = load double, ptr %4, align 8, !dbg !93, !tbaa !51
  %96 = fadd double %95, %94, !dbg !94
  store double %96, ptr %4, align 8, !dbg !95, !tbaa !51
  br label %97, !dbg !96

97:                                               ; preds = %13, %90, %71, %51, %31
  br label %98, !dbg !97

98:                                               ; preds = %97
  %99 = load ptr, ptr %5, align 8, !dbg !98, !tbaa !41
  %100 = getelementptr inbounds nuw i8, ptr %99, i32 1, !dbg !99
  store ptr %100, ptr %5, align 8, !dbg !100, !tbaa !41
  br label %8, !dbg !63, !llvm.loop !101

101:                                              ; preds = %12
  %102 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !105
  call void @llvm.va_end.p0(ptr %102), !dbg !105
  %103 = load double, ptr %4, align 8, !dbg !106, !tbaa !51
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !107
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !107
  ret double %103, !dbg !108
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

; Function Attrs: nounwind uwtable
define dso_local double @vforward(i32 noundef %0, ...) #0 !dbg !109 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca double, align 8
  store i32 %0, ptr %2, align 4, !tbaa !71
    #dbg_declare(ptr %2, !114, !DIExpression(), !117)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !118
    #dbg_declare(ptr %3, !115, !DIExpression(), !119)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !120
  call void @llvm.va_start.p0(ptr %5), !dbg !120
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !121
    #dbg_declare(ptr %4, !116, !DIExpression(), !122)
  %6 = load i32, ptr %2, align 4, !dbg !123, !tbaa !71
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !124
  %8 = call double @vinner(i32 noundef %6, ptr noundef %7), !dbg !125
  store double %8, ptr %4, align 8, !dbg !126, !tbaa !51
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !127
  call void @llvm.va_end.p0(ptr %9), !dbg !127
  %10 = load double, ptr %4, align 8, !dbg !128, !tbaa !51
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !129
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !129
  ret double %10, !dbg !130
}

; Function Attrs: nounwind uwtable
define internal double @vinner(i32 noundef %0, ptr noundef %1) #0 !dbg !131 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !71
    #dbg_declare(ptr %3, !136, !DIExpression(), !141)
  store ptr %1, ptr %4, align 8, !tbaa !142
    #dbg_declare(ptr %4, !137, !DIExpression(), !144)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !145
    #dbg_declare(ptr %5, !138, !DIExpression(), !146)
  store double 0.000000e+00, ptr %5, align 8, !dbg !147, !tbaa !51
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !148
    #dbg_declare(ptr %6, !139, !DIExpression(), !149)
  store i32 0, ptr %6, align 4, !dbg !150, !tbaa !71
  br label %7, !dbg !148

7:                                                ; preds = %34, %2
  %8 = load i32, ptr %6, align 4, !dbg !151, !tbaa !71
  %9 = load i32, ptr %3, align 4, !dbg !153, !tbaa !71
  %10 = icmp slt i32 %8, %9, !dbg !154
  br i1 %10, label %12, label %11, !dbg !155

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !156
  br label %37

12:                                               ; preds = %7
  %13 = load ptr, ptr %4, align 8, !dbg !157, !tbaa !142
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 1, !dbg !158
  %15 = load i32, ptr %14, align 4, !dbg !158
  %16 = icmp ule i32 %15, 160, !dbg !158
  br i1 %16, label %17, label %22, !dbg !158

17:                                               ; preds = %12
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 3, !dbg !158
  %19 = load ptr, ptr %18, align 8, !dbg !158
  %20 = getelementptr i8, ptr %19, i32 %15, !dbg !158
  %21 = add i32 %15, 16, !dbg !158
  store i32 %21, ptr %14, align 4, !dbg !158
  br label %26, !dbg !158

22:                                               ; preds = %12
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 2, !dbg !158
  %24 = load ptr, ptr %23, align 8, !dbg !158
  %25 = getelementptr i8, ptr %24, i32 8, !dbg !158
  store ptr %25, ptr %23, align 8, !dbg !158
  br label %26, !dbg !158

26:                                               ; preds = %22, %17
  %27 = phi ptr [ %20, %17 ], [ %24, %22 ], !dbg !158
  %28 = load double, ptr %27, align 8, !dbg !158, !tbaa !51
  %29 = load i32, ptr %6, align 4, !dbg !159, !tbaa !71
  %30 = add nsw i32 %29, 1, !dbg !160
  %31 = sitofp i32 %30 to double, !dbg !161
  %32 = load double, ptr %5, align 8, !dbg !162, !tbaa !51
  %33 = call double @llvm.fmuladd.f64(double %28, double %31, double %32), !dbg !163
  store double %33, ptr %5, align 8, !dbg !164, !tbaa !51
  br label %34, !dbg !165

34:                                               ; preds = %26
  %35 = load i32, ptr %6, align 4, !dbg !166, !tbaa !71
  %36 = add nsw i32 %35, 1, !dbg !167
  store i32 %36, ptr %6, align 4, !dbg !168, !tbaa !71
  br label %7, !dbg !156, !llvm.loop !169

37:                                               ; preds = %11
  %38 = load double, ptr %5, align 8, !dbg !172, !tbaa !51
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !173
  ret double %38, !dbg !174
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!llvm.errno.tbaa = !{!10}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/varargs_callee.c", directory: ".", checksumkind: CSK_MD5, checksum: "8080f14719a8f43f4fb7b99c1a045fb1")
!2 = !{!3}
!3 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!4 = !{i32 7, !"Dwarf Version", i32 5}
!5 = !{i32 2, !"Debug Info Version", i32 3}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"PIE Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!10 = !{!11, !12, i64 0}
!11 = !{!"__libc_errno", !12, i64 0}
!12 = !{!"int", !13, i64 0}
!13 = !{!"omnipotent char", !14, i64 0}
!14 = !{!"Simple C/C++ TBAA"}
!15 = distinct !DISubprogram(name: "vsum", scope: !1, file: !1, line: 2, type: !16, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !21, keyInstructions: true)
!16 = !DISubroutineType(types: !17)
!17 = !{!3, !18, null}
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!19 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !20)
!20 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!21 = !{!22, !23, !38, !39}
!22 = !DILocalVariable(name: "fmt", arg: 1, scope: !15, file: !1, line: 2, type: !18)
!23 = !DILocalVariable(name: "ap", scope: !15, file: !1, line: 3, type: !24)
!24 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !25, line: 12, baseType: !26)
!25 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!26 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !1, baseType: !27)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, size: 192, elements: !36)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !29)
!29 = !{!30, !32, !33, !35}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !28, file: !1, line: 3, baseType: !31, size: 32)
!31 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !28, file: !1, line: 3, baseType: !31, size: 32, offset: 32)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !28, file: !1, line: 3, baseType: !34, size: 64, offset: 64)
!34 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !28, file: !1, line: 3, baseType: !34, size: 64, offset: 128)
!36 = !{!37}
!37 = !DISubrange(count: 1)
!38 = !DILocalVariable(name: "s", scope: !15, file: !1, line: 5, type: !3)
!39 = !DILocalVariable(name: "p", scope: !40, file: !1, line: 6, type: !18)
!40 = distinct !DILexicalBlock(scope: !15, file: !1, line: 6, column: 3)
!41 = !{!42, !42, i64 0}
!42 = !{!"p1 omnipotent char", !43, i64 0}
!43 = !{!"any pointer", !13, i64 0}
!44 = !DILocation(line: 2, column: 25, scope: !15)
!45 = !DILocation(line: 3, column: 3, scope: !15)
!46 = !DILocation(line: 3, column: 11, scope: !15)
!47 = !DILocation(line: 4, column: 3, scope: !15)
!48 = !DILocation(line: 5, column: 3, scope: !15)
!49 = !DILocation(line: 5, column: 10, scope: !15)
!50 = !DILocation(line: 5, column: 10, scope: !15, atomGroup: 1, atomRank: 1)
!51 = !{!52, !52, i64 0}
!52 = !{!"double", !13, i64 0}
!53 = !DILocation(line: 6, column: 8, scope: !40)
!54 = !DILocation(line: 6, column: 20, scope: !40)
!55 = !DILocation(line: 6, column: 24, scope: !40, atomGroup: 2, atomRank: 2)
!56 = !DILocation(line: 6, column: 20, scope: !40, atomGroup: 2, atomRank: 1)
!57 = !DILocation(line: 6, column: 30, scope: !58)
!58 = distinct !DILexicalBlock(scope: !40, file: !1, line: 6, column: 3)
!59 = !DILocation(line: 6, column: 29, scope: !58)
!60 = !{!13, !13, i64 0}
!61 = !DILocation(line: 6, column: 3, scope: !40, atomGroup: 3, atomRank: 1)
!62 = !DILocation(line: 6, column: 3, scope: !40, atomGroup: 4, atomRank: 1)
!63 = !DILocation(line: 6, column: 3, scope: !58)
!64 = !DILocation(line: 7, column: 14, scope: !65)
!65 = distinct !DILexicalBlock(scope: !58, file: !1, line: 6, column: 38)
!66 = !DILocation(line: 7, column: 13, scope: !65, atomGroup: 5, atomRank: 3)
!67 = !DILocation(line: 7, column: 13, scope: !65, atomGroup: 5, atomRank: 2)
!68 = !DILocation(line: 7, column: 5, scope: !65, atomGroup: 5, atomRank: 1)
!69 = !DILocation(line: 8, column: 20, scope: !70)
!70 = distinct !DILexicalBlock(scope: !65, file: !1, line: 7, column: 17)
!71 = !{!12, !12, i64 0}
!72 = !DILocation(line: 8, column: 17, scope: !70)
!73 = !DILocation(line: 8, column: 17, scope: !70, atomGroup: 6, atomRank: 2)
!74 = !DILocation(line: 8, column: 17, scope: !70, atomGroup: 6, atomRank: 1)
!75 = !DILocation(line: 8, column: 37, scope: !70, atomGroup: 7, atomRank: 1)
!76 = !DILocation(line: 9, column: 28, scope: !70)
!77 = !{!78, !78, i64 0}
!78 = !{!"long", !13, i64 0}
!79 = !DILocation(line: 9, column: 20, scope: !70)
!80 = !DILocation(line: 9, column: 17, scope: !70)
!81 = !DILocation(line: 9, column: 17, scope: !70, atomGroup: 8, atomRank: 2)
!82 = !DILocation(line: 9, column: 17, scope: !70, atomGroup: 8, atomRank: 1)
!83 = !DILocation(line: 9, column: 46, scope: !70, atomGroup: 9, atomRank: 1)
!84 = !DILocation(line: 10, column: 20, scope: !70)
!85 = !DILocation(line: 10, column: 17, scope: !70)
!86 = !DILocation(line: 10, column: 17, scope: !70, atomGroup: 10, atomRank: 2)
!87 = !DILocation(line: 10, column: 17, scope: !70, atomGroup: 10, atomRank: 1)
!88 = !DILocation(line: 10, column: 40, scope: !70, atomGroup: 11, atomRank: 1)
!89 = !DILocation(line: 11, column: 21, scope: !70)
!90 = !{!91, !91, i64 0}
!91 = !{!"p1 int", !43, i64 0}
!92 = !DILocation(line: 11, column: 20, scope: !70)
!93 = !DILocation(line: 11, column: 17, scope: !70)
!94 = !DILocation(line: 11, column: 17, scope: !70, atomGroup: 12, atomRank: 2)
!95 = !DILocation(line: 11, column: 17, scope: !70, atomGroup: 12, atomRank: 1)
!96 = !DILocation(line: 11, column: 40, scope: !70, atomGroup: 13, atomRank: 1)
!97 = !DILocation(line: 13, column: 3, scope: !65, atomGroup: 15, atomRank: 1)
!98 = !DILocation(line: 6, column: 34, scope: !58)
!99 = !DILocation(line: 6, column: 34, scope: !58, atomGroup: 14, atomRank: 2)
!100 = !DILocation(line: 6, column: 34, scope: !58, atomGroup: 14, atomRank: 1)
!101 = distinct !{!101, !102, !103, !104}
!102 = !DILocation(line: 6, column: 3, scope: !40)
!103 = !DILocation(line: 13, column: 3, scope: !40)
!104 = !{!"llvm.loop.mustprogress"}
!105 = !DILocation(line: 14, column: 3, scope: !15)
!106 = !DILocation(line: 15, column: 10, scope: !15, atomGroup: 17, atomRank: 2)
!107 = !DILocation(line: 16, column: 1, scope: !15)
!108 = !DILocation(line: 15, column: 3, scope: !15, atomGroup: 17, atomRank: 1)
!109 = distinct !DISubprogram(name: "vforward", scope: !1, file: !1, line: 18, type: !110, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !113, keyInstructions: true)
!110 = !DISubroutineType(types: !111)
!111 = !{!3, !112, null}
!112 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!113 = !{!114, !115, !116}
!114 = !DILocalVariable(name: "n", arg: 1, scope: !109, file: !1, line: 18, type: !112)
!115 = !DILocalVariable(name: "ap", scope: !109, file: !1, line: 18, type: !24)
!116 = !DILocalVariable(name: "r", scope: !109, file: !1, line: 18, type: !3)
!117 = !DILocation(line: 18, column: 21, scope: !109)
!118 = !DILocation(line: 18, column: 31, scope: !109)
!119 = !DILocation(line: 18, column: 39, scope: !109)
!120 = !DILocation(line: 18, column: 43, scope: !109)
!121 = !DILocation(line: 18, column: 60, scope: !109)
!122 = !DILocation(line: 18, column: 67, scope: !109)
!123 = !DILocation(line: 18, column: 78, scope: !109)
!124 = !DILocation(line: 18, column: 81, scope: !109)
!125 = !DILocation(line: 18, column: 71, scope: !109, atomGroup: 1, atomRank: 2)
!126 = !DILocation(line: 18, column: 67, scope: !109, atomGroup: 1, atomRank: 1)
!127 = !DILocation(line: 18, column: 86, scope: !109)
!128 = !DILocation(line: 18, column: 105, scope: !109, atomGroup: 3, atomRank: 2)
!129 = !DILocation(line: 18, column: 108, scope: !109)
!130 = !DILocation(line: 18, column: 98, scope: !109, atomGroup: 3, atomRank: 1)
!131 = distinct !DISubprogram(name: "vinner", scope: !1, file: !1, line: 17, type: !132, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !135, keyInstructions: true)
!132 = !DISubroutineType(types: !133)
!133 = !{!3, !112, !134}
!134 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !28, size: 64)
!135 = !{!136, !137, !138, !139}
!136 = !DILocalVariable(name: "n", arg: 1, scope: !131, file: !1, line: 17, type: !112)
!137 = !DILocalVariable(name: "ap", arg: 2, scope: !131, file: !1, line: 17, type: !134)
!138 = !DILocalVariable(name: "s", scope: !131, file: !1, line: 17, type: !3)
!139 = !DILocalVariable(name: "i", scope: !140, file: !1, line: 17, type: !112)
!140 = distinct !DILexicalBlock(scope: !131, file: !1, line: 17, column: 57)
!141 = !DILocation(line: 17, column: 26, scope: !131)
!142 = !{!143, !143, i64 0}
!143 = !{!"p1 _ZTS13__va_list_tag", !43, i64 0}
!144 = !DILocation(line: 17, column: 37, scope: !131)
!145 = !DILocation(line: 17, column: 43, scope: !131)
!146 = !DILocation(line: 17, column: 50, scope: !131)
!147 = !DILocation(line: 17, column: 50, scope: !131, atomGroup: 1, atomRank: 1)
!148 = !DILocation(line: 17, column: 62, scope: !140)
!149 = !DILocation(line: 17, column: 66, scope: !140)
!150 = !DILocation(line: 17, column: 66, scope: !140, atomGroup: 2, atomRank: 1)
!151 = !DILocation(line: 17, column: 73, scope: !152)
!152 = distinct !DILexicalBlock(scope: !140, file: !1, line: 17, column: 57)
!153 = !DILocation(line: 17, column: 77, scope: !152)
!154 = !DILocation(line: 17, column: 75, scope: !152, atomGroup: 3, atomRank: 1)
!155 = !DILocation(line: 17, column: 57, scope: !140, atomGroup: 4, atomRank: 1)
!156 = !DILocation(line: 17, column: 57, scope: !152)
!157 = !DILocation(line: 17, column: 97, scope: !152)
!158 = !DILocation(line: 17, column: 90, scope: !152)
!159 = !DILocation(line: 17, column: 112, scope: !152)
!160 = !DILocation(line: 17, column: 114, scope: !152)
!161 = !DILocation(line: 17, column: 111, scope: !152)
!162 = !DILocation(line: 17, column: 87, scope: !152)
!163 = !DILocation(line: 17, column: 87, scope: !152, atomGroup: 5, atomRank: 2)
!164 = !DILocation(line: 17, column: 87, scope: !152, atomGroup: 5, atomRank: 1)
!165 = !DILocation(line: 17, column: 85, scope: !152, atomGroup: 7, atomRank: 1)
!166 = !DILocation(line: 17, column: 81, scope: !152)
!167 = !DILocation(line: 17, column: 81, scope: !152, atomGroup: 6, atomRank: 2)
!168 = !DILocation(line: 17, column: 81, scope: !152, atomGroup: 6, atomRank: 1)
!169 = distinct !{!169, !170, !171, !104}
!170 = !DILocation(line: 17, column: 57, scope: !140)
!171 = !DILocation(line: 17, column: 117, scope: !140)
!172 = !DILocation(line: 17, column: 127, scope: !131, atomGroup: 9, atomRank: 2)
!173 = !DILocation(line: 17, column: 130, scope: !131)
!174 = !DILocation(line: 17, column: 120, scope: !131, atomGroup: 9, atomRank: 1)
