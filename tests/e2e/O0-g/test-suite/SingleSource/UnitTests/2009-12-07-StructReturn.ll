; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2009-12-07-StructReturn.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2009-12-07-StructReturn.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2009-12-07-StructReturn.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.barstruct = type { %struct.foostruct, float }
%struct.foostruct = type { [3 x float] }

@bar_ary = dso_local global [4 x %struct.barstruct] zeroinitializer, align 16, !dbg !0
@foobify.my_static_foo = internal global %struct.barstruct { %struct.foostruct { [3 x float] [float 4.200000e+01, float 4.200000e+01, float 4.200000e+01] }, float 4.200000e+01 }, align 4, !dbg !27
@.str = private unnamed_addr constant [51 x i8] c"error: store clobbered memory outside destination\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @spooky(i32 noundef %0) #0 !dbg !40 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !46, !DIExpression(), !47)
  %3 = load i32, ptr %2, align 4, !dbg !48
  %4 = sext i32 %3 to i64, !dbg !49
  %5 = getelementptr inbounds [4 x %struct.barstruct], ptr @bar_ary, i64 0, i64 %4, !dbg !49
  %6 = getelementptr inbounds nuw %struct.barstruct, ptr %5, i32 0, i32 1, !dbg !50
  store float 1.420000e+02, ptr %6, align 4, !dbg !51
  %7 = load i32, ptr %2, align 4, !dbg !52
  %8 = sext i32 %7 to i64, !dbg !53
  %9 = getelementptr inbounds [4 x %struct.barstruct], ptr @bar_ary, i64 0, i64 %8, !dbg !53
  %10 = getelementptr inbounds nuw %struct.barstruct, ptr %9, i32 0, i32 1, !dbg !54
  ret ptr %10, !dbg !55
}

; Function Attrs: noinline nounwind uwtable
define dso_local { <2 x float>, float } @foobify() #0 !dbg !29 {
  %1 = alloca %struct.foostruct, align 4
  %2 = alloca { <2 x float>, float }, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %1, ptr align 4 @foobify.my_static_foo, i64 12, i1 false), !dbg !56
  %3 = getelementptr inbounds nuw %struct.foostruct, ptr %1, i32 0, i32 0, !dbg !57
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %2, ptr align 4 %3, i64 12, i1 false), !dbg !57
  %4 = load { <2 x float>, float }, ptr %2, align 8, !dbg !57
  ret { <2 x float>, float } %4, !dbg !57
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #2 !dbg !58 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca %struct.foostruct, align 4
  %8 = alloca { <2 x float>, float }, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !63, !DIExpression(), !64)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !65, !DIExpression(), !66)
    #dbg_declare(ptr %6, !67, !DIExpression(), !68)
  %9 = call ptr @spooky(i32 noundef 0), !dbg !69
  store ptr %9, ptr %6, align 8, !dbg !68
  %10 = call { <2 x float>, float } @foobify(), !dbg !70
  %11 = getelementptr inbounds nuw %struct.foostruct, ptr %7, i32 0, i32 0, !dbg !70
  store { <2 x float>, float } %10, ptr %8, align 8, !dbg !70
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %11, ptr align 8 %8, i64 12, i1 false), !dbg !70
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 @bar_ary, ptr align 4 %7, i64 12, i1 false), !dbg !70
  %12 = load ptr, ptr %6, align 8, !dbg !71
  %13 = load float, ptr %12, align 4, !dbg !73
  %14 = fpext float %13 to double, !dbg !73
  %15 = fcmp une double %14, 1.420000e+02, !dbg !74
  br i1 %15, label %16, label %18, !dbg !74

16:                                               ; preds = %2
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !75
  call void @abort() #5, !dbg !77
  unreachable, !dbg !77

18:                                               ; preds = %2
  ret i32 0, !dbg !78
}

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: noreturn nounwind
declare void @abort() #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { noreturn nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!33, !34, !35, !36, !37, !38}
!llvm.ident = !{!39}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "bar_ary", scope: !2, file: !3, line: 13, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2009-12-07-StructReturn.c", directory: ".", checksumkind: CSK_MD5, checksum: "b189f189399a413b98bdb32138805d35")
!4 = !{!5, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 31, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 408, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 51)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 512, elements: !25)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "barstruct", file: !3, line: 12, baseType: !13)
!13 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 9, size: 128, elements: !14)
!14 = !{!15, !24}
!15 = !DIDerivedType(tag: DW_TAG_member, name: "foo", scope: !13, file: !3, line: 10, baseType: !16, size: 96)
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "foostruct", file: !3, line: 8, baseType: !17)
!17 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 6, size: 96, elements: !18)
!18 = !{!19}
!19 = !DIDerivedType(tag: DW_TAG_member, name: "ary", scope: !17, file: !3, line: 7, baseType: !20, size: 96)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !21, size: 96, elements: !22)
!21 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!22 = !{!23}
!23 = !DISubrange(count: 3)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "safe", scope: !13, file: !3, line: 11, baseType: !21, size: 32, offset: 96)
!25 = !{!26}
!26 = !DISubrange(count: 4)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(name: "my_static_foo", scope: !29, file: !3, line: 21, type: !12, isLocal: true, isDefinition: true)
!29 = distinct !DISubprogram(name: "foobify", scope: !3, file: !3, line: 20, type: !30, scopeLine: 20, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !32)
!30 = !DISubroutineType(types: !31)
!31 = !{!16}
!32 = !{!27}
!33 = !{i32 7, !"Dwarf Version", i32 5}
!34 = !{i32 2, !"Debug Info Version", i32 3}
!35 = !{i32 8, !"PIC Level", i32 2}
!36 = !{i32 7, !"PIE Level", i32 2}
!37 = !{i32 7, !"uwtable", i32 2}
!38 = !{i32 7, !"frame-pointer", i32 2}
!39 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!40 = distinct !DISubprogram(name: "spooky", scope: !3, file: !3, line: 15, type: !41, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !45)
!41 = !DISubroutineType(types: !42)
!42 = !{!43, !44}
!43 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!44 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!45 = !{}
!46 = !DILocalVariable(name: "i", arg: 1, scope: !40, file: !3, line: 15, type: !44)
!47 = !DILocation(line: 15, column: 14, scope: !40)
!48 = !DILocation(line: 16, column: 11, scope: !40)
!49 = !DILocation(line: 16, column: 3, scope: !40)
!50 = !DILocation(line: 16, column: 14, scope: !40)
!51 = !DILocation(line: 16, column: 19, scope: !40)
!52 = !DILocation(line: 17, column: 19, scope: !40)
!53 = !DILocation(line: 17, column: 11, scope: !40)
!54 = !DILocation(line: 17, column: 22, scope: !40)
!55 = !DILocation(line: 17, column: 3, scope: !40)
!56 = !DILocation(line: 22, column: 24, scope: !29)
!57 = !DILocation(line: 22, column: 3, scope: !29)
!58 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 25, type: !59, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !45)
!59 = !DISubroutineType(types: !60)
!60 = !{!44, !44, !61}
!61 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !62, size: 64)
!62 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!63 = !DILocalVariable(name: "argc", arg: 1, scope: !58, file: !3, line: 25, type: !44)
!64 = !DILocation(line: 25, column: 10, scope: !58)
!65 = !DILocalVariable(name: "argv", arg: 2, scope: !58, file: !3, line: 25, type: !61)
!66 = !DILocation(line: 25, column: 22, scope: !58)
!67 = !DILocalVariable(name: "pf", scope: !58, file: !3, line: 26, type: !43)
!68 = !DILocation(line: 26, column: 10, scope: !58)
!69 = !DILocation(line: 26, column: 15, scope: !58)
!70 = !DILocation(line: 29, column: 20, scope: !58)
!71 = !DILocation(line: 30, column: 8, scope: !72)
!72 = distinct !DILexicalBlock(scope: !58, file: !3, line: 30, column: 7)
!73 = !DILocation(line: 30, column: 7, scope: !72)
!74 = !DILocation(line: 30, column: 11, scope: !72)
!75 = !DILocation(line: 31, column: 5, scope: !76)
!76 = distinct !DILexicalBlock(scope: !72, file: !3, line: 30, column: 21)
!77 = !DILocation(line: 32, column: 5, scope: !76)
!78 = !DILocation(line: 34, column: 3, scope: !58)
