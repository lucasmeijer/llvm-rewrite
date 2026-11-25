; @source: tests/function/src/abi/varargs_callee.c
; @llc: -O0
; @driver: tests/function/src/abi/varargs_callee.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/varargs_callee.c'
source_filename = "tests/function/src/abi/varargs_callee.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: noinline nounwind uwtable
define dso_local double @vsum(ptr noundef %0, ...) #0 !dbg !11 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca double, align 8
  %5 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !18, !DIExpression(), !19)
    #dbg_declare(ptr %3, !20, !DIExpression(), !35)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !36
  call void @llvm.va_start.p0(ptr %6), !dbg !36
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
  store double 0.000000e+00, ptr %4, align 8, !dbg !38
    #dbg_declare(ptr %5, !39, !DIExpression(), !41)
  %7 = load ptr, ptr %2, align 8, !dbg !42
  store ptr %7, ptr %5, align 8, !dbg !41
  br label %8, !dbg !43

8:                                                ; preds = %97, %1
  %9 = load ptr, ptr %5, align 8, !dbg !44
  %10 = load i8, ptr %9, align 1, !dbg !46
  %11 = icmp ne i8 %10, 0, !dbg !47
  br i1 %11, label %12, label %100, !dbg !47

12:                                               ; preds = %8
  %13 = load ptr, ptr %5, align 8, !dbg !48
  %14 = load i8, ptr %13, align 1, !dbg !50
  %15 = sext i8 %14 to i32, !dbg !50
  switch i32 %15, label %96 [
    i32 105, label %16
    i32 108, label %36
    i32 100, label %56
    i32 112, label %75
  ], !dbg !51

16:                                               ; preds = %12
  %17 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !52
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 0, !dbg !52
  %19 = load i32, ptr %18, align 16, !dbg !52
  %20 = icmp ule i32 %19, 40, !dbg !52
  br i1 %20, label %21, label %26, !dbg !52

21:                                               ; preds = %16
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 3, !dbg !52
  %23 = load ptr, ptr %22, align 16, !dbg !52
  %24 = getelementptr i8, ptr %23, i32 %19, !dbg !52
  %25 = add i32 %19, 8, !dbg !52
  store i32 %25, ptr %18, align 16, !dbg !52
  br label %30, !dbg !52

26:                                               ; preds = %16
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 2, !dbg !52
  %28 = load ptr, ptr %27, align 8, !dbg !52
  %29 = getelementptr i8, ptr %28, i32 8, !dbg !52
  store ptr %29, ptr %27, align 8, !dbg !52
  br label %30, !dbg !52

30:                                               ; preds = %26, %21
  %31 = phi ptr [ %24, %21 ], [ %28, %26 ], !dbg !52
  %32 = load i32, ptr %31, align 4, !dbg !52
  %33 = sitofp i32 %32 to double, !dbg !52
  %34 = load double, ptr %4, align 8, !dbg !54
  %35 = fadd double %34, %33, !dbg !54
  store double %35, ptr %4, align 8, !dbg !54
  br label %96, !dbg !55

36:                                               ; preds = %12
  %37 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !56
  %38 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %37, i32 0, i32 0, !dbg !56
  %39 = load i32, ptr %38, align 16, !dbg !56
  %40 = icmp ule i32 %39, 40, !dbg !56
  br i1 %40, label %41, label %46, !dbg !56

41:                                               ; preds = %36
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %37, i32 0, i32 3, !dbg !56
  %43 = load ptr, ptr %42, align 16, !dbg !56
  %44 = getelementptr i8, ptr %43, i32 %39, !dbg !56
  %45 = add i32 %39, 8, !dbg !56
  store i32 %45, ptr %38, align 16, !dbg !56
  br label %50, !dbg !56

46:                                               ; preds = %36
  %47 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %37, i32 0, i32 2, !dbg !56
  %48 = load ptr, ptr %47, align 8, !dbg !56
  %49 = getelementptr i8, ptr %48, i32 8, !dbg !56
  store ptr %49, ptr %47, align 8, !dbg !56
  br label %50, !dbg !56

50:                                               ; preds = %46, %41
  %51 = phi ptr [ %44, %41 ], [ %48, %46 ], !dbg !56
  %52 = load i64, ptr %51, align 8, !dbg !56
  %53 = sitofp i64 %52 to double, !dbg !57
  %54 = load double, ptr %4, align 8, !dbg !58
  %55 = fadd double %54, %53, !dbg !58
  store double %55, ptr %4, align 8, !dbg !58
  br label %96, !dbg !59

56:                                               ; preds = %12
  %57 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !60
  %58 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 1, !dbg !60
  %59 = load i32, ptr %58, align 4, !dbg !60
  %60 = icmp ule i32 %59, 160, !dbg !60
  br i1 %60, label %61, label %66, !dbg !60

61:                                               ; preds = %56
  %62 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 3, !dbg !60
  %63 = load ptr, ptr %62, align 16, !dbg !60
  %64 = getelementptr i8, ptr %63, i32 %59, !dbg !60
  %65 = add i32 %59, 16, !dbg !60
  store i32 %65, ptr %58, align 4, !dbg !60
  br label %70, !dbg !60

66:                                               ; preds = %56
  %67 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 2, !dbg !60
  %68 = load ptr, ptr %67, align 8, !dbg !60
  %69 = getelementptr i8, ptr %68, i32 8, !dbg !60
  store ptr %69, ptr %67, align 8, !dbg !60
  br label %70, !dbg !60

70:                                               ; preds = %66, %61
  %71 = phi ptr [ %64, %61 ], [ %68, %66 ], !dbg !60
  %72 = load double, ptr %71, align 8, !dbg !60
  %73 = load double, ptr %4, align 8, !dbg !61
  %74 = fadd double %73, %72, !dbg !61
  store double %74, ptr %4, align 8, !dbg !61
  br label %96, !dbg !62

75:                                               ; preds = %12
  %76 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !63
  %77 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %76, i32 0, i32 0, !dbg !63
  %78 = load i32, ptr %77, align 16, !dbg !63
  %79 = icmp ule i32 %78, 40, !dbg !63
  br i1 %79, label %80, label %85, !dbg !63

80:                                               ; preds = %75
  %81 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %76, i32 0, i32 3, !dbg !63
  %82 = load ptr, ptr %81, align 16, !dbg !63
  %83 = getelementptr i8, ptr %82, i32 %78, !dbg !63
  %84 = add i32 %78, 8, !dbg !63
  store i32 %84, ptr %77, align 16, !dbg !63
  br label %89, !dbg !63

85:                                               ; preds = %75
  %86 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %76, i32 0, i32 2, !dbg !63
  %87 = load ptr, ptr %86, align 8, !dbg !63
  %88 = getelementptr i8, ptr %87, i32 8, !dbg !63
  store ptr %88, ptr %86, align 8, !dbg !63
  br label %89, !dbg !63

89:                                               ; preds = %85, %80
  %90 = phi ptr [ %83, %80 ], [ %87, %85 ], !dbg !63
  %91 = load ptr, ptr %90, align 8, !dbg !63
  %92 = load i32, ptr %91, align 4, !dbg !64
  %93 = sitofp i32 %92 to double, !dbg !64
  %94 = load double, ptr %4, align 8, !dbg !65
  %95 = fadd double %94, %93, !dbg !65
  store double %95, ptr %4, align 8, !dbg !65
  br label %96, !dbg !66

96:                                               ; preds = %12, %89, %70, %50, %30
  br label %97, !dbg !67

97:                                               ; preds = %96
  %98 = load ptr, ptr %5, align 8, !dbg !68
  %99 = getelementptr inbounds nuw i8, ptr %98, i32 1, !dbg !68
  store ptr %99, ptr %5, align 8, !dbg !68
  br label %8, !dbg !69, !llvm.loop !70

100:                                              ; preds = %8
  %101 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !73
  call void @llvm.va_end.p0(ptr %101), !dbg !73
  %102 = load double, ptr %4, align 8, !dbg !74
  ret double %102, !dbg !75
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #1

; Function Attrs: noinline nounwind uwtable
define dso_local double @vforward(i32 noundef %0, ...) #0 !dbg !76 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca double, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !80, !DIExpression(), !81)
    #dbg_declare(ptr %3, !82, !DIExpression(), !83)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !84
  call void @llvm.va_start.p0(ptr %5), !dbg !84
    #dbg_declare(ptr %4, !85, !DIExpression(), !86)
  %6 = load i32, ptr %2, align 4, !dbg !87
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !88
  %8 = call double @vinner(i32 noundef %6, ptr noundef %7), !dbg !89
  store double %8, ptr %4, align 8, !dbg !86
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !90
  call void @llvm.va_end.p0(ptr %9), !dbg !90
  %10 = load double, ptr %4, align 8, !dbg !91
  ret double %10, !dbg !92
}

; Function Attrs: noinline nounwind uwtable
define internal double @vinner(i32 noundef %0, ptr noundef %1) #0 !dbg !93 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !97, !DIExpression(), !98)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !99, !DIExpression(), !100)
    #dbg_declare(ptr %5, !101, !DIExpression(), !102)
  store double 0.000000e+00, ptr %5, align 8, !dbg !102
    #dbg_declare(ptr %6, !103, !DIExpression(), !105)
  store i32 0, ptr %6, align 4, !dbg !105
  br label %7, !dbg !106

7:                                                ; preds = %33, %2
  %8 = load i32, ptr %6, align 4, !dbg !107
  %9 = load i32, ptr %3, align 4, !dbg !109
  %10 = icmp slt i32 %8, %9, !dbg !110
  br i1 %10, label %11, label %36, !dbg !111

11:                                               ; preds = %7
  %12 = load ptr, ptr %4, align 8, !dbg !112
  %13 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 1, !dbg !113
  %14 = load i32, ptr %13, align 4, !dbg !113
  %15 = icmp ule i32 %14, 160, !dbg !113
  br i1 %15, label %16, label %21, !dbg !113

16:                                               ; preds = %11
  %17 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 3, !dbg !113
  %18 = load ptr, ptr %17, align 8, !dbg !113
  %19 = getelementptr i8, ptr %18, i32 %14, !dbg !113
  %20 = add i32 %14, 16, !dbg !113
  store i32 %20, ptr %13, align 4, !dbg !113
  br label %25, !dbg !113

21:                                               ; preds = %11
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 2, !dbg !113
  %23 = load ptr, ptr %22, align 8, !dbg !113
  %24 = getelementptr i8, ptr %23, i32 8, !dbg !113
  store ptr %24, ptr %22, align 8, !dbg !113
  br label %25, !dbg !113

25:                                               ; preds = %21, %16
  %26 = phi ptr [ %19, %16 ], [ %23, %21 ], !dbg !113
  %27 = load double, ptr %26, align 8, !dbg !113
  %28 = load i32, ptr %6, align 4, !dbg !114
  %29 = add nsw i32 %28, 1, !dbg !115
  %30 = sitofp i32 %29 to double, !dbg !116
  %31 = load double, ptr %5, align 8, !dbg !117
  %32 = call double @llvm.fmuladd.f64(double %27, double %30, double %31), !dbg !117
  store double %32, ptr %5, align 8, !dbg !117
  br label %33, !dbg !118

33:                                               ; preds = %25
  %34 = load i32, ptr %6, align 4, !dbg !119
  %35 = add nsw i32 %34, 1, !dbg !119
  store i32 %35, ptr %6, align 4, !dbg !119
  br label %7, !dbg !120, !llvm.loop !121

36:                                               ; preds = %7
  %37 = load double, ptr %5, align 8, !dbg !123
  ret double %37, !dbg !124
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!4, !5, !6, !7, !8, !9}
!llvm.ident = !{!10}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/varargs_callee.c", directory: ".", checksumkind: CSK_MD5, checksum: "8080f14719a8f43f4fb7b99c1a045fb1")
!2 = !{!3}
!3 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!4 = !{i32 7, !"Dwarf Version", i32 5}
!5 = !{i32 2, !"Debug Info Version", i32 3}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"PIE Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{i32 7, !"frame-pointer", i32 2}
!10 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!11 = distinct !DISubprogram(name: "vsum", scope: !1, file: !1, line: 2, type: !12, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!12 = !DISubroutineType(types: !13)
!13 = !{!3, !14, null}
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !15, size: 64)
!15 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !16)
!16 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!17 = !{}
!18 = !DILocalVariable(name: "fmt", arg: 1, scope: !11, file: !1, line: 2, type: !14)
!19 = !DILocation(line: 2, column: 25, scope: !11)
!20 = !DILocalVariable(name: "ap", scope: !11, file: !1, line: 3, type: !21)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !22, line: 12, baseType: !23)
!22 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!23 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !1, baseType: !24)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 192, elements: !33)
!25 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !26)
!26 = !{!27, !29, !30, !32}
!27 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !25, file: !1, line: 3, baseType: !28, size: 32)
!28 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !25, file: !1, line: 3, baseType: !28, size: 32, offset: 32)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !25, file: !1, line: 3, baseType: !31, size: 64, offset: 64)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !25, file: !1, line: 3, baseType: !31, size: 64, offset: 128)
!33 = !{!34}
!34 = !DISubrange(count: 1)
!35 = !DILocation(line: 3, column: 11, scope: !11)
!36 = !DILocation(line: 4, column: 3, scope: !11)
!37 = !DILocalVariable(name: "s", scope: !11, file: !1, line: 5, type: !3)
!38 = !DILocation(line: 5, column: 10, scope: !11)
!39 = !DILocalVariable(name: "p", scope: !40, file: !1, line: 6, type: !14)
!40 = distinct !DILexicalBlock(scope: !11, file: !1, line: 6, column: 3)
!41 = !DILocation(line: 6, column: 20, scope: !40)
!42 = !DILocation(line: 6, column: 24, scope: !40)
!43 = !DILocation(line: 6, column: 8, scope: !40)
!44 = !DILocation(line: 6, column: 30, scope: !45)
!45 = distinct !DILexicalBlock(scope: !40, file: !1, line: 6, column: 3)
!46 = !DILocation(line: 6, column: 29, scope: !45)
!47 = !DILocation(line: 6, column: 3, scope: !40)
!48 = !DILocation(line: 7, column: 14, scope: !49)
!49 = distinct !DILexicalBlock(scope: !45, file: !1, line: 6, column: 38)
!50 = !DILocation(line: 7, column: 13, scope: !49)
!51 = !DILocation(line: 7, column: 5, scope: !49)
!52 = !DILocation(line: 8, column: 20, scope: !53)
!53 = distinct !DILexicalBlock(scope: !49, file: !1, line: 7, column: 17)
!54 = !DILocation(line: 8, column: 17, scope: !53)
!55 = !DILocation(line: 8, column: 37, scope: !53)
!56 = !DILocation(line: 9, column: 28, scope: !53)
!57 = !DILocation(line: 9, column: 20, scope: !53)
!58 = !DILocation(line: 9, column: 17, scope: !53)
!59 = !DILocation(line: 9, column: 46, scope: !53)
!60 = !DILocation(line: 10, column: 20, scope: !53)
!61 = !DILocation(line: 10, column: 17, scope: !53)
!62 = !DILocation(line: 10, column: 40, scope: !53)
!63 = !DILocation(line: 11, column: 21, scope: !53)
!64 = !DILocation(line: 11, column: 20, scope: !53)
!65 = !DILocation(line: 11, column: 17, scope: !53)
!66 = !DILocation(line: 11, column: 40, scope: !53)
!67 = !DILocation(line: 13, column: 3, scope: !49)
!68 = !DILocation(line: 6, column: 34, scope: !45)
!69 = !DILocation(line: 6, column: 3, scope: !45)
!70 = distinct !{!70, !47, !71, !72}
!71 = !DILocation(line: 13, column: 3, scope: !40)
!72 = !{!"llvm.loop.mustprogress"}
!73 = !DILocation(line: 14, column: 3, scope: !11)
!74 = !DILocation(line: 15, column: 10, scope: !11)
!75 = !DILocation(line: 15, column: 3, scope: !11)
!76 = distinct !DISubprogram(name: "vforward", scope: !1, file: !1, line: 18, type: !77, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !17)
!77 = !DISubroutineType(types: !78)
!78 = !{!3, !79, null}
!79 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!80 = !DILocalVariable(name: "n", arg: 1, scope: !76, file: !1, line: 18, type: !79)
!81 = !DILocation(line: 18, column: 21, scope: !76)
!82 = !DILocalVariable(name: "ap", scope: !76, file: !1, line: 18, type: !21)
!83 = !DILocation(line: 18, column: 39, scope: !76)
!84 = !DILocation(line: 18, column: 43, scope: !76)
!85 = !DILocalVariable(name: "r", scope: !76, file: !1, line: 18, type: !3)
!86 = !DILocation(line: 18, column: 67, scope: !76)
!87 = !DILocation(line: 18, column: 78, scope: !76)
!88 = !DILocation(line: 18, column: 81, scope: !76)
!89 = !DILocation(line: 18, column: 71, scope: !76)
!90 = !DILocation(line: 18, column: 86, scope: !76)
!91 = !DILocation(line: 18, column: 105, scope: !76)
!92 = !DILocation(line: 18, column: 98, scope: !76)
!93 = distinct !DISubprogram(name: "vinner", scope: !1, file: !1, line: 17, type: !94, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !0, retainedNodes: !17)
!94 = !DISubroutineType(types: !95)
!95 = !{!3, !79, !96}
!96 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!97 = !DILocalVariable(name: "n", arg: 1, scope: !93, file: !1, line: 17, type: !79)
!98 = !DILocation(line: 17, column: 26, scope: !93)
!99 = !DILocalVariable(name: "ap", arg: 2, scope: !93, file: !1, line: 17, type: !96)
!100 = !DILocation(line: 17, column: 37, scope: !93)
!101 = !DILocalVariable(name: "s", scope: !93, file: !1, line: 17, type: !3)
!102 = !DILocation(line: 17, column: 50, scope: !93)
!103 = !DILocalVariable(name: "i", scope: !104, file: !1, line: 17, type: !79)
!104 = distinct !DILexicalBlock(scope: !93, file: !1, line: 17, column: 57)
!105 = !DILocation(line: 17, column: 66, scope: !104)
!106 = !DILocation(line: 17, column: 62, scope: !104)
!107 = !DILocation(line: 17, column: 73, scope: !108)
!108 = distinct !DILexicalBlock(scope: !104, file: !1, line: 17, column: 57)
!109 = !DILocation(line: 17, column: 77, scope: !108)
!110 = !DILocation(line: 17, column: 75, scope: !108)
!111 = !DILocation(line: 17, column: 57, scope: !104)
!112 = !DILocation(line: 17, column: 97, scope: !108)
!113 = !DILocation(line: 17, column: 90, scope: !108)
!114 = !DILocation(line: 17, column: 112, scope: !108)
!115 = !DILocation(line: 17, column: 114, scope: !108)
!116 = !DILocation(line: 17, column: 111, scope: !108)
!117 = !DILocation(line: 17, column: 87, scope: !108)
!118 = !DILocation(line: 17, column: 85, scope: !108)
!119 = !DILocation(line: 17, column: 81, scope: !108)
!120 = !DILocation(line: 17, column: 57, scope: !108)
!121 = distinct !{!121, !111, !122, !72}
!122 = !DILocation(line: 17, column: 117, scope: !104)
!123 = !DILocation(line: 17, column: 127, scope: !93)
!124 = !DILocation(line: 17, column: 120, scope: !93)
