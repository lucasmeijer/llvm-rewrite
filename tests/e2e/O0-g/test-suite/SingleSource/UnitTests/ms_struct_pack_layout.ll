; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.one = type { i32, i8, i16, i8 }
%struct.two = type { i32, i8, i32, i8 }
%struct.three = type { i16, i16, i8 }
%struct.four = type { i16, [2 x i8], i8, [3 x i8] }
%struct.five = type { i8, i8, i8 }
%struct.six = type { i8, [3 x i8], i8, i8, [2 x i8] }
%struct.seven = type { i8, i8, i8 }
%struct.eight = type { i16, i8 }
%union.nine = type { i64 }
%struct.ten = type { i64, i8 }

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !9 {
  %1 = alloca i32, align 4
  %2 = alloca [16 x i8], align 16
  %3 = alloca %struct.one, align 4
  %4 = alloca %struct.two, align 4
  %5 = alloca %struct.three, align 2
  %6 = alloca %struct.four, align 4
  %7 = alloca %struct.five, align 1
  %8 = alloca %struct.six, align 4
  %9 = alloca %struct.seven, align 1
  %10 = alloca %struct.eight, align 2
  %11 = alloca %union.nine, align 1
  %12 = alloca %struct.ten, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i64, align 8
  %22 = alloca i64, align 8
  %23 = alloca i8, align 1
  %24 = alloca i8, align 1
  %25 = alloca i8, align 1
  %26 = alloca i8, align 1
  %27 = alloca i8, align 1
  %28 = alloca i8, align 1
  %29 = alloca i8, align 1
  %30 = alloca i8, align 1
  %31 = alloca i8, align 1
  %32 = alloca i8, align 1
  %33 = alloca i8, align 1
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !14, !DIExpression(), !19)
    #dbg_declare(ptr %3, !20, !DIExpression(), !29)
    #dbg_declare(ptr %4, !30, !DIExpression(), !38)
    #dbg_declare(ptr %5, !39, !DIExpression(), !47)
    #dbg_declare(ptr %6, !48, !DIExpression(), !54)
    #dbg_declare(ptr %7, !55, !DIExpression(), !61)
    #dbg_declare(ptr %8, !62, !DIExpression(), !68)
    #dbg_declare(ptr %9, !69, !DIExpression(), !75)
    #dbg_declare(ptr %10, !76, !DIExpression(), !81)
    #dbg_declare(ptr %11, !82, !DIExpression(), !88)
    #dbg_declare(ptr %12, !89, !DIExpression(), !95)
    #dbg_declare(ptr %13, !96, !DIExpression(), !100)
  store i64 12, ptr %13, align 8, !dbg !100
    #dbg_declare(ptr %14, !101, !DIExpression(), !102)
  store i64 16, ptr %14, align 8, !dbg !102
    #dbg_declare(ptr %15, !103, !DIExpression(), !104)
  store i64 6, ptr %15, align 8, !dbg !104
    #dbg_declare(ptr %16, !105, !DIExpression(), !106)
  store i64 8, ptr %16, align 8, !dbg !106
    #dbg_declare(ptr %17, !107, !DIExpression(), !108)
  store i64 3, ptr %17, align 8, !dbg !108
    #dbg_declare(ptr %18, !109, !DIExpression(), !110)
  store i64 8, ptr %18, align 8, !dbg !110
    #dbg_declare(ptr %19, !111, !DIExpression(), !112)
  store i64 3, ptr %19, align 8, !dbg !112
    #dbg_declare(ptr %20, !113, !DIExpression(), !114)
  store i64 4, ptr %20, align 8, !dbg !114
    #dbg_declare(ptr %21, !115, !DIExpression(), !116)
  store i64 8, ptr %21, align 8, !dbg !116
    #dbg_declare(ptr %22, !117, !DIExpression(), !118)
  store i64 16, ptr %22, align 8, !dbg !118
    #dbg_declare(ptr %23, !119, !DIExpression(), !120)
  store i8 8, ptr %23, align 1, !dbg !120
    #dbg_declare(ptr %24, !121, !DIExpression(), !122)
  store i8 12, ptr %24, align 1, !dbg !122
    #dbg_declare(ptr %25, !123, !DIExpression(), !124)
  store i8 4, ptr %25, align 1, !dbg !124
    #dbg_declare(ptr %26, !125, !DIExpression(), !126)
  store i8 4, ptr %26, align 1, !dbg !126
    #dbg_declare(ptr %27, !127, !DIExpression(), !128)
  store i8 2, ptr %27, align 1, !dbg !128
    #dbg_declare(ptr %28, !129, !DIExpression(), !130)
  store i8 5, ptr %28, align 1, !dbg !130
    #dbg_declare(ptr %29, !131, !DIExpression(), !132)
  store i8 2, ptr %29, align 1, !dbg !132
    #dbg_declare(ptr %30, !133, !DIExpression(), !134)
  store i8 2, ptr %30, align 1, !dbg !134
    #dbg_declare(ptr %31, !135, !DIExpression(), !136)
  store i8 0, ptr %31, align 1, !dbg !136
    #dbg_declare(ptr %32, !137, !DIExpression(), !138)
  store i8 8, ptr %32, align 1, !dbg !138
    #dbg_declare(ptr %33, !139, !DIExpression(), !140)
  store i8 0, ptr %33, align 1, !dbg !141
  br label %34, !dbg !143

34:                                               ; preds = %43, %0
  %35 = load i8, ptr %33, align 1, !dbg !144
  %36 = zext i8 %35 to i32, !dbg !144
  %37 = icmp slt i32 %36, 16, !dbg !146
  br i1 %37, label %38, label %46, !dbg !147

38:                                               ; preds = %34
  %39 = load i8, ptr %33, align 1, !dbg !148
  %40 = load i8, ptr %33, align 1, !dbg !149
  %41 = zext i8 %40 to i64, !dbg !150
  %42 = getelementptr inbounds nuw [16 x i8], ptr %2, i64 0, i64 %41, !dbg !150
  store i8 %39, ptr %42, align 1, !dbg !151
  br label %43, !dbg !150

43:                                               ; preds = %38
  %44 = load i8, ptr %33, align 1, !dbg !152
  %45 = add i8 %44, 1, !dbg !152
  store i8 %45, ptr %33, align 1, !dbg !152
  br label %34, !dbg !153, !llvm.loop !154

46:                                               ; preds = %34
  %47 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !157
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 16 %47, i64 12, i1 false), !dbg !157
  %48 = getelementptr inbounds nuw %struct.one, ptr %3, i32 0, i32 3, !dbg !159
  %49 = load i8, ptr %48, align 4, !dbg !159
  %50 = sext i8 %49 to i32, !dbg !159
  %51 = load i8, ptr %23, align 1, !dbg !159
  %52 = zext i8 %51 to i32, !dbg !159
  %53 = icmp ne i32 %50, %52, !dbg !159
  br i1 %53, label %54, label %55, !dbg !159

54:                                               ; preds = %46
  call void @abort() #3, !dbg !159
  unreachable, !dbg !159

55:                                               ; preds = %46
  %56 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !161
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 16 %56, i64 16, i1 false), !dbg !161
  %57 = getelementptr inbounds nuw %struct.two, ptr %4, i32 0, i32 3, !dbg !163
  %58 = load i8, ptr %57, align 4, !dbg !163
  %59 = sext i8 %58 to i32, !dbg !163
  %60 = load i8, ptr %24, align 1, !dbg !163
  %61 = zext i8 %60 to i32, !dbg !163
  %62 = icmp ne i32 %59, %61, !dbg !163
  br i1 %62, label %63, label %64, !dbg !163

63:                                               ; preds = %55
  call void @abort() #3, !dbg !163
  unreachable, !dbg !163

64:                                               ; preds = %55
  %65 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !165
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %5, ptr align 16 %65, i64 6, i1 false), !dbg !165
  %66 = getelementptr inbounds nuw %struct.three, ptr %5, i32 0, i32 2, !dbg !167
  %67 = load i8, ptr %66, align 2, !dbg !167
  %68 = and i8 %67, 127, !dbg !167
  %69 = zext i8 %68 to i32, !dbg !167
  %70 = load i8, ptr %25, align 1, !dbg !167
  %71 = zext i8 %70 to i32, !dbg !167
  %72 = icmp ne i32 %69, %71, !dbg !167
  br i1 %72, label %73, label %74, !dbg !167

73:                                               ; preds = %64
  call void @abort() #3, !dbg !167
  unreachable, !dbg !167

74:                                               ; preds = %64
  %75 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !169
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 16 %75, i64 8, i1 false), !dbg !169
  %76 = getelementptr inbounds nuw %struct.four, ptr %6, i32 0, i32 2, !dbg !171
  %77 = load i8, ptr %76, align 4, !dbg !171
  %78 = and i8 %77, 127, !dbg !171
  %79 = zext i8 %78 to i32, !dbg !171
  %80 = load i8, ptr %26, align 1, !dbg !171
  %81 = zext i8 %80 to i32, !dbg !171
  %82 = icmp ne i32 %79, %81, !dbg !171
  br i1 %82, label %83, label %84, !dbg !171

83:                                               ; preds = %74
  call void @abort() #3, !dbg !171
  unreachable, !dbg !171

84:                                               ; preds = %74
  %85 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !173
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %7, ptr align 16 %85, i64 3, i1 false), !dbg !173
  %86 = getelementptr inbounds nuw %struct.five, ptr %7, i32 0, i32 2, !dbg !175
  %87 = load i8, ptr %86, align 1, !dbg !175
  %88 = sext i8 %87 to i32, !dbg !175
  %89 = load i8, ptr %27, align 1, !dbg !175
  %90 = sext i8 %89 to i32, !dbg !175
  %91 = icmp ne i32 %88, %90, !dbg !175
  br i1 %91, label %92, label %93, !dbg !175

92:                                               ; preds = %84
  call void @abort() #3, !dbg !175
  unreachable, !dbg !175

93:                                               ; preds = %84
  %94 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !177
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %8, ptr align 16 %94, i64 8, i1 false), !dbg !177
  %95 = getelementptr inbounds nuw %struct.six, ptr %8, i32 0, i32 3, !dbg !179
  %96 = load i8, ptr %95, align 1, !dbg !179
  %97 = sext i8 %96 to i32, !dbg !179
  %98 = load i8, ptr %28, align 1, !dbg !179
  %99 = sext i8 %98 to i32, !dbg !179
  %100 = icmp ne i32 %97, %99, !dbg !179
  br i1 %100, label %101, label %102, !dbg !179

101:                                              ; preds = %93
  call void @abort() #3, !dbg !179
  unreachable, !dbg !179

102:                                              ; preds = %93
  %103 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !181
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %9, ptr align 16 %103, i64 3, i1 false), !dbg !181
  %104 = getelementptr inbounds nuw %struct.seven, ptr %9, i32 0, i32 2, !dbg !183
  %105 = load i8, ptr %104, align 1, !dbg !183
  %106 = sext i8 %105 to i32, !dbg !183
  %107 = load i8, ptr %29, align 1, !dbg !183
  %108 = sext i8 %107 to i32, !dbg !183
  %109 = icmp ne i32 %106, %108, !dbg !183
  br i1 %109, label %110, label %111, !dbg !183

110:                                              ; preds = %102
  call void @abort() #3, !dbg !183
  unreachable, !dbg !183

111:                                              ; preds = %102
  %112 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !185
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %10, ptr align 16 %112, i64 4, i1 false), !dbg !185
  %113 = getelementptr inbounds nuw %struct.eight, ptr %10, i32 0, i32 1, !dbg !187
  %114 = load i8, ptr %113, align 2, !dbg !187
  %115 = sext i8 %114 to i32, !dbg !187
  %116 = load i8, ptr %30, align 1, !dbg !187
  %117 = sext i8 %116 to i32, !dbg !187
  %118 = icmp ne i32 %115, %117, !dbg !187
  br i1 %118, label %119, label %120, !dbg !187

119:                                              ; preds = %111
  call void @abort() #3, !dbg !187
  unreachable, !dbg !187

120:                                              ; preds = %111
  %121 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !189
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %11, ptr align 16 %121, i64 8, i1 false), !dbg !189
  %122 = load i8, ptr %11, align 1, !dbg !191
  %123 = sext i8 %122 to i32, !dbg !191
  %124 = load i8, ptr %31, align 1, !dbg !191
  %125 = sext i8 %124 to i32, !dbg !191
  %126 = icmp ne i32 %123, %125, !dbg !191
  br i1 %126, label %127, label %128, !dbg !191

127:                                              ; preds = %120
  call void @abort() #3, !dbg !191
  unreachable, !dbg !191

128:                                              ; preds = %120
  %129 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !193
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %12, ptr align 16 %129, i64 16, i1 false), !dbg !193
  %130 = getelementptr inbounds nuw %struct.ten, ptr %12, i32 0, i32 1, !dbg !195
  %131 = load i8, ptr %130, align 8, !dbg !195
  %132 = sext i8 %131 to i32, !dbg !195
  %133 = load i8, ptr %32, align 1, !dbg !195
  %134 = sext i8 %133 to i32, !dbg !195
  %135 = icmp ne i32 %132, %134, !dbg !195
  br i1 %135, label %136, label %137, !dbg !195

136:                                              ; preds = %128
  call void @abort() #3, !dbg !195
  unreachable, !dbg !195

137:                                              ; preds = %128
  %138 = load i64, ptr %13, align 8, !dbg !197
  %139 = icmp ne i64 12, %138, !dbg !197
  br i1 %139, label %140, label %141, !dbg !197

140:                                              ; preds = %137
  call void @abort() #3, !dbg !197
  unreachable, !dbg !197

141:                                              ; preds = %137
  %142 = load i64, ptr %14, align 8, !dbg !200
  %143 = icmp ne i64 16, %142, !dbg !200
  br i1 %143, label %144, label %145, !dbg !200

144:                                              ; preds = %141
  call void @abort() #3, !dbg !200
  unreachable, !dbg !200

145:                                              ; preds = %141
  %146 = load i64, ptr %15, align 8, !dbg !203
  %147 = icmp ne i64 6, %146, !dbg !203
  br i1 %147, label %148, label %149, !dbg !203

148:                                              ; preds = %145
  call void @abort() #3, !dbg !203
  unreachable, !dbg !203

149:                                              ; preds = %145
  %150 = load i64, ptr %16, align 8, !dbg !206
  %151 = icmp ne i64 8, %150, !dbg !206
  br i1 %151, label %152, label %153, !dbg !206

152:                                              ; preds = %149
  call void @abort() #3, !dbg !206
  unreachable, !dbg !206

153:                                              ; preds = %149
  %154 = load i64, ptr %17, align 8, !dbg !209
  %155 = icmp ne i64 3, %154, !dbg !209
  br i1 %155, label %156, label %157, !dbg !209

156:                                              ; preds = %153
  call void @abort() #3, !dbg !209
  unreachable, !dbg !209

157:                                              ; preds = %153
  %158 = load i64, ptr %18, align 8, !dbg !212
  %159 = icmp ne i64 8, %158, !dbg !212
  br i1 %159, label %160, label %161, !dbg !212

160:                                              ; preds = %157
  call void @abort() #3, !dbg !212
  unreachable, !dbg !212

161:                                              ; preds = %157
  %162 = load i64, ptr %19, align 8, !dbg !215
  %163 = icmp ne i64 3, %162, !dbg !215
  br i1 %163, label %164, label %165, !dbg !215

164:                                              ; preds = %161
  call void @abort() #3, !dbg !215
  unreachable, !dbg !215

165:                                              ; preds = %161
  %166 = load i64, ptr %20, align 8, !dbg !218
  %167 = icmp ne i64 4, %166, !dbg !218
  br i1 %167, label %168, label %169, !dbg !218

168:                                              ; preds = %165
  call void @abort() #3, !dbg !218
  unreachable, !dbg !218

169:                                              ; preds = %165
  %170 = load i64, ptr %21, align 8, !dbg !221
  %171 = icmp ne i64 8, %170, !dbg !221
  br i1 %171, label %172, label %173, !dbg !221

172:                                              ; preds = %169
  call void @abort() #3, !dbg !221
  unreachable, !dbg !221

173:                                              ; preds = %169
  %174 = load i64, ptr %22, align 8, !dbg !224
  %175 = icmp ne i64 16, %174, !dbg !224
  br i1 %175, label %176, label %177, !dbg !224

176:                                              ; preds = %173
  call void @abort() #3, !dbg !224
  unreachable, !dbg !224

177:                                              ; preds = %173
  ret i32 0, !dbg !227
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noreturn nounwind
declare void @abort() #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c", directory: ".", checksumkind: CSK_MD5, checksum: "81662abc2eaafc431f1e279499920686")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 129, type: !10, scopeLine: 129, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "filler", scope: !9, file: !1, line: 131, type: !15)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 128, elements: !17)
!16 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!17 = !{!18}
!18 = !DISubrange(count: 16)
!19 = !DILocation(line: 131, column: 17, scope: !9)
!20 = !DILocalVariable(name: "test_one", scope: !9, file: !1, line: 132, type: !21)
!21 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "one", file: !1, line: 10, size: 96, align: 32, elements: !22)
!22 = !{!23, !24, !25, !27}
!23 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !21, file: !1, line: 11, baseType: !12, size: 32)
!24 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !21, file: !1, line: 12, baseType: !16, size: 8, offset: 32)
!25 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !21, file: !1, line: 13, baseType: !26, size: 7, offset: 48, flags: DIFlagBitField, extraData: i64 48)
!26 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !21, file: !1, line: 14, baseType: !28, size: 8, offset: 64)
!28 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!29 = !DILocation(line: 132, column: 14, scope: !9)
!30 = !DILocalVariable(name: "test_two", scope: !9, file: !1, line: 133, type: !31)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "two", file: !1, line: 17, size: 128, align: 32, elements: !32)
!32 = !{!33, !34, !35, !37}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !31, file: !1, line: 18, baseType: !12, size: 32)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !31, file: !1, line: 19, baseType: !16, size: 8, offset: 32)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !31, file: !1, line: 20, baseType: !36, size: 7, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!36 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !31, file: !1, line: 21, baseType: !28, size: 8, offset: 96)
!38 = !DILocation(line: 133, column: 14, scope: !9)
!39 = !DILocalVariable(name: "test_three", scope: !9, file: !1, line: 134, type: !40)
!40 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "three", file: !1, line: 24, size: 48, align: 16, elements: !41)
!41 = !{!42, !44, !45, !46}
!42 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !40, file: !1, line: 25, baseType: !43, size: 16)
!43 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!44 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !40, file: !1, line: 26, baseType: !26, size: 3, offset: 16, flags: DIFlagBitField, extraData: i64 16)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !40, file: !1, line: 27, baseType: !26, size: 9, offset: 19, flags: DIFlagBitField, extraData: i64 16)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !40, file: !1, line: 28, baseType: !16, size: 7, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!47 = !DILocation(line: 134, column: 16, scope: !9)
!48 = !DILocalVariable(name: "test_four", scope: !9, file: !1, line: 135, type: !49)
!49 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "four", file: !1, line: 34, size: 64, align: 32, elements: !50)
!50 = !{!51, !52, !53}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !49, file: !1, line: 35, baseType: !26, size: 3, flags: DIFlagBitField, extraData: i64 0)
!52 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !49, file: !1, line: 36, baseType: !26, size: 9, offset: 3, flags: DIFlagBitField, extraData: i64 0)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !49, file: !1, line: 38, baseType: !16, size: 7, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!54 = !DILocation(line: 135, column: 15, scope: !9)
!55 = !DILocalVariable(name: "test_five", scope: !9, file: !1, line: 136, type: !56)
!56 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "five", file: !1, line: 41, size: 24, align: 8, elements: !57)
!57 = !{!58, !59, !60}
!58 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !56, file: !1, line: 42, baseType: !28, size: 8)
!59 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !56, file: !1, line: 44, baseType: !28, size: 8, offset: 8)
!60 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !56, file: !1, line: 45, baseType: !28, size: 8, offset: 16)
!61 = !DILocation(line: 136, column: 15, scope: !9)
!62 = !DILocalVariable(name: "test_six", scope: !9, file: !1, line: 137, type: !63)
!63 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "six", file: !1, line: 48, size: 64, align: 32, elements: !64)
!64 = !{!65, !66, !67}
!65 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !63, file: !1, line: 49, baseType: !28, size: 8, flags: DIFlagBitField, extraData: i64 0)
!66 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !63, file: !1, line: 52, baseType: !28, size: 8, offset: 32)
!67 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !63, file: !1, line: 53, baseType: !28, size: 8, offset: 40)
!68 = !DILocation(line: 137, column: 14, scope: !9)
!69 = !DILocalVariable(name: "test_seven", scope: !9, file: !1, line: 138, type: !70)
!70 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "seven", file: !1, line: 56, size: 24, align: 8, elements: !71)
!71 = !{!72, !73, !74}
!72 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !70, file: !1, line: 57, baseType: !28, size: 8, flags: DIFlagBitField, extraData: i64 0)
!73 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !70, file: !1, line: 60, baseType: !28, size: 8, offset: 8)
!74 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !70, file: !1, line: 61, baseType: !28, size: 8, offset: 16)
!75 = !DILocation(line: 138, column: 16, scope: !9)
!76 = !DILocalVariable(name: "test_eight", scope: !9, file: !1, line: 139, type: !77)
!77 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "eight", file: !1, line: 64, size: 32, align: 16, elements: !78)
!78 = !{!79, !80}
!79 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !77, file: !1, line: 65, baseType: !43, size: 3, flags: DIFlagBitField, extraData: i64 0)
!80 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !77, file: !1, line: 66, baseType: !28, size: 8, offset: 16)
!81 = !DILocation(line: 139, column: 16, scope: !9)
!82 = !DILocalVariable(name: "test_nine", scope: !9, file: !1, line: 140, type: !83)
!83 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "nine", file: !1, line: 71, size: 64, align: 8, elements: !84)
!84 = !{!85, !87}
!85 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !83, file: !1, line: 72, baseType: !86, size: 3, flags: DIFlagBitField, extraData: i64 0)
!86 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!87 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !83, file: !1, line: 73, baseType: !28, size: 8)
!88 = !DILocation(line: 140, column: 14, scope: !9)
!89 = !DILocalVariable(name: "test_ten", scope: !9, file: !1, line: 141, type: !90)
!90 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ten", file: !1, line: 76, size: 128, align: 64, elements: !91)
!91 = !{!92, !93, !94}
!92 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !90, file: !1, line: 77, baseType: !86, size: 3, flags: DIFlagBitField, extraData: i64 0)
!93 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !90, file: !1, line: 78, baseType: !86, size: 3, offset: 3, flags: DIFlagBitField, extraData: i64 0)
!94 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !90, file: !1, line: 79, baseType: !28, size: 8, offset: 64)
!95 = !DILocation(line: 141, column: 14, scope: !9)
!96 = !DILocalVariable(name: "exp_sizeof_one", scope: !9, file: !1, line: 143, type: !97)
!97 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !98, line: 18, baseType: !99)
!98 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!99 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!100 = !DILocation(line: 143, column: 10, scope: !9)
!101 = !DILocalVariable(name: "exp_sizeof_two", scope: !9, file: !1, line: 144, type: !97)
!102 = !DILocation(line: 144, column: 10, scope: !9)
!103 = !DILocalVariable(name: "exp_sizeof_three", scope: !9, file: !1, line: 145, type: !97)
!104 = !DILocation(line: 145, column: 10, scope: !9)
!105 = !DILocalVariable(name: "exp_sizeof_four", scope: !9, file: !1, line: 146, type: !97)
!106 = !DILocation(line: 146, column: 10, scope: !9)
!107 = !DILocalVariable(name: "exp_sizeof_five", scope: !9, file: !1, line: 147, type: !97)
!108 = !DILocation(line: 147, column: 10, scope: !9)
!109 = !DILocalVariable(name: "exp_sizeof_six", scope: !9, file: !1, line: 148, type: !97)
!110 = !DILocation(line: 148, column: 10, scope: !9)
!111 = !DILocalVariable(name: "exp_sizeof_seven", scope: !9, file: !1, line: 149, type: !97)
!112 = !DILocation(line: 149, column: 10, scope: !9)
!113 = !DILocalVariable(name: "exp_sizeof_eight", scope: !9, file: !1, line: 150, type: !97)
!114 = !DILocation(line: 150, column: 10, scope: !9)
!115 = !DILocalVariable(name: "exp_sizeof_nine", scope: !9, file: !1, line: 151, type: !97)
!116 = !DILocation(line: 151, column: 10, scope: !9)
!117 = !DILocalVariable(name: "exp_sizeof_ten", scope: !9, file: !1, line: 152, type: !97)
!118 = !DILocation(line: 152, column: 10, scope: !9)
!119 = !DILocalVariable(name: "exp_one_c", scope: !9, file: !1, line: 154, type: !16)
!120 = !DILocation(line: 154, column: 17, scope: !9)
!121 = !DILocalVariable(name: "exp_two_c", scope: !9, file: !1, line: 155, type: !16)
!122 = !DILocation(line: 155, column: 17, scope: !9)
!123 = !DILocalVariable(name: "exp_three_c", scope: !9, file: !1, line: 156, type: !16)
!124 = !DILocation(line: 156, column: 17, scope: !9)
!125 = !DILocalVariable(name: "exp_four_c", scope: !9, file: !1, line: 157, type: !16)
!126 = !DILocation(line: 157, column: 17, scope: !9)
!127 = !DILocalVariable(name: "exp_five_c", scope: !9, file: !1, line: 158, type: !28)
!128 = !DILocation(line: 158, column: 8, scope: !9)
!129 = !DILocalVariable(name: "exp_six_c", scope: !9, file: !1, line: 159, type: !28)
!130 = !DILocation(line: 159, column: 8, scope: !9)
!131 = !DILocalVariable(name: "exp_seven_c", scope: !9, file: !1, line: 160, type: !28)
!132 = !DILocation(line: 160, column: 8, scope: !9)
!133 = !DILocalVariable(name: "exp_eight_c", scope: !9, file: !1, line: 161, type: !28)
!134 = !DILocation(line: 161, column: 8, scope: !9)
!135 = !DILocalVariable(name: "exp_nine_c", scope: !9, file: !1, line: 162, type: !28)
!136 = !DILocation(line: 162, column: 8, scope: !9)
!137 = !DILocalVariable(name: "exp_ten_c", scope: !9, file: !1, line: 163, type: !28)
!138 = !DILocation(line: 163, column: 8, scope: !9)
!139 = !DILocalVariable(name: "i", scope: !9, file: !1, line: 165, type: !16)
!140 = !DILocation(line: 165, column: 17, scope: !9)
!141 = !DILocation(line: 166, column: 11, scope: !142)
!142 = distinct !DILexicalBlock(scope: !9, file: !1, line: 166, column: 3)
!143 = !DILocation(line: 166, column: 9, scope: !142)
!144 = !DILocation(line: 166, column: 16, scope: !145)
!145 = distinct !DILexicalBlock(scope: !142, file: !1, line: 166, column: 3)
!146 = !DILocation(line: 166, column: 18, scope: !145)
!147 = !DILocation(line: 166, column: 3, scope: !142)
!148 = !DILocation(line: 167, column: 17, scope: !145)
!149 = !DILocation(line: 167, column: 12, scope: !145)
!150 = !DILocation(line: 167, column: 5, scope: !145)
!151 = !DILocation(line: 167, column: 15, scope: !145)
!152 = !DILocation(line: 166, column: 25, scope: !145)
!153 = !DILocation(line: 166, column: 3, scope: !145)
!154 = distinct !{!154, !147, !155, !156}
!155 = !DILocation(line: 167, column: 17, scope: !142)
!156 = !{!"llvm.loop.mustprogress"}
!157 = !DILocation(line: 169, column: 3, scope: !158)
!158 = distinct !DILexicalBlock(scope: !9, file: !1, line: 169, column: 3)
!159 = !DILocation(line: 169, column: 3, scope: !160)
!160 = distinct !DILexicalBlock(scope: !158, file: !1, line: 169, column: 3)
!161 = !DILocation(line: 170, column: 3, scope: !162)
!162 = distinct !DILexicalBlock(scope: !9, file: !1, line: 170, column: 3)
!163 = !DILocation(line: 170, column: 3, scope: !164)
!164 = distinct !DILexicalBlock(scope: !162, file: !1, line: 170, column: 3)
!165 = !DILocation(line: 171, column: 3, scope: !166)
!166 = distinct !DILexicalBlock(scope: !9, file: !1, line: 171, column: 3)
!167 = !DILocation(line: 171, column: 3, scope: !168)
!168 = distinct !DILexicalBlock(scope: !166, file: !1, line: 171, column: 3)
!169 = !DILocation(line: 172, column: 3, scope: !170)
!170 = distinct !DILexicalBlock(scope: !9, file: !1, line: 172, column: 3)
!171 = !DILocation(line: 172, column: 3, scope: !172)
!172 = distinct !DILexicalBlock(scope: !170, file: !1, line: 172, column: 3)
!173 = !DILocation(line: 173, column: 3, scope: !174)
!174 = distinct !DILexicalBlock(scope: !9, file: !1, line: 173, column: 3)
!175 = !DILocation(line: 173, column: 3, scope: !176)
!176 = distinct !DILexicalBlock(scope: !174, file: !1, line: 173, column: 3)
!177 = !DILocation(line: 174, column: 3, scope: !178)
!178 = distinct !DILexicalBlock(scope: !9, file: !1, line: 174, column: 3)
!179 = !DILocation(line: 174, column: 3, scope: !180)
!180 = distinct !DILexicalBlock(scope: !178, file: !1, line: 174, column: 3)
!181 = !DILocation(line: 175, column: 3, scope: !182)
!182 = distinct !DILexicalBlock(scope: !9, file: !1, line: 175, column: 3)
!183 = !DILocation(line: 175, column: 3, scope: !184)
!184 = distinct !DILexicalBlock(scope: !182, file: !1, line: 175, column: 3)
!185 = !DILocation(line: 176, column: 3, scope: !186)
!186 = distinct !DILexicalBlock(scope: !9, file: !1, line: 176, column: 3)
!187 = !DILocation(line: 176, column: 3, scope: !188)
!188 = distinct !DILexicalBlock(scope: !186, file: !1, line: 176, column: 3)
!189 = !DILocation(line: 177, column: 3, scope: !190)
!190 = distinct !DILexicalBlock(scope: !9, file: !1, line: 177, column: 3)
!191 = !DILocation(line: 177, column: 3, scope: !192)
!192 = distinct !DILexicalBlock(scope: !190, file: !1, line: 177, column: 3)
!193 = !DILocation(line: 178, column: 3, scope: !194)
!194 = distinct !DILexicalBlock(scope: !9, file: !1, line: 178, column: 3)
!195 = !DILocation(line: 178, column: 3, scope: !196)
!196 = distinct !DILexicalBlock(scope: !194, file: !1, line: 178, column: 3)
!197 = !DILocation(line: 180, column: 3, scope: !198)
!198 = distinct !DILexicalBlock(scope: !199, file: !1, line: 180, column: 3)
!199 = distinct !DILexicalBlock(scope: !9, file: !1, line: 180, column: 3)
!200 = !DILocation(line: 181, column: 3, scope: !201)
!201 = distinct !DILexicalBlock(scope: !202, file: !1, line: 181, column: 3)
!202 = distinct !DILexicalBlock(scope: !9, file: !1, line: 181, column: 3)
!203 = !DILocation(line: 182, column: 3, scope: !204)
!204 = distinct !DILexicalBlock(scope: !205, file: !1, line: 182, column: 3)
!205 = distinct !DILexicalBlock(scope: !9, file: !1, line: 182, column: 3)
!206 = !DILocation(line: 183, column: 3, scope: !207)
!207 = distinct !DILexicalBlock(scope: !208, file: !1, line: 183, column: 3)
!208 = distinct !DILexicalBlock(scope: !9, file: !1, line: 183, column: 3)
!209 = !DILocation(line: 184, column: 3, scope: !210)
!210 = distinct !DILexicalBlock(scope: !211, file: !1, line: 184, column: 3)
!211 = distinct !DILexicalBlock(scope: !9, file: !1, line: 184, column: 3)
!212 = !DILocation(line: 185, column: 3, scope: !213)
!213 = distinct !DILexicalBlock(scope: !214, file: !1, line: 185, column: 3)
!214 = distinct !DILexicalBlock(scope: !9, file: !1, line: 185, column: 3)
!215 = !DILocation(line: 186, column: 3, scope: !216)
!216 = distinct !DILexicalBlock(scope: !217, file: !1, line: 186, column: 3)
!217 = distinct !DILexicalBlock(scope: !9, file: !1, line: 186, column: 3)
!218 = !DILocation(line: 187, column: 3, scope: !219)
!219 = distinct !DILexicalBlock(scope: !220, file: !1, line: 187, column: 3)
!220 = distinct !DILexicalBlock(scope: !9, file: !1, line: 187, column: 3)
!221 = !DILocation(line: 188, column: 3, scope: !222)
!222 = distinct !DILexicalBlock(scope: !223, file: !1, line: 188, column: 3)
!223 = distinct !DILexicalBlock(scope: !9, file: !1, line: 188, column: 3)
!224 = !DILocation(line: 189, column: 3, scope: !225)
!225 = distinct !DILexicalBlock(scope: !226, file: !1, line: 189, column: 3)
!226 = distinct !DILexicalBlock(scope: !9, file: !1, line: 189, column: 3)
!227 = !DILocation(line: 191, column: 3, scope: !9)
