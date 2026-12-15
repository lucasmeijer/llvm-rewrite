; @source: tests/function/src/abi/varargs_int.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/varargs_int.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/varargs_int.c'
source_filename = "tests/function/src/abi/varargs_int.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: nounwind uwtable
define dso_local i64 @vsum_l(i32 noundef %0, ...) #0 !dbg !13 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !38
    #dbg_declare(ptr %2, !19, !DIExpression(), !39)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !40
    #dbg_declare(ptr %3, !20, !DIExpression(), !41)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !42
  call void @llvm.va_start.p0(ptr %6), !dbg !42
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !43
    #dbg_declare(ptr %4, !35, !DIExpression(), !44)
  store i64 0, ptr %4, align 8, !dbg !45, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !48
    #dbg_declare(ptr %5, !36, !DIExpression(), !49)
  store i32 0, ptr %5, align 4, !dbg !50, !tbaa !38
  br label %7, !dbg !48

7:                                                ; preds = %32, %1
  %8 = load i32, ptr %5, align 4, !dbg !51, !tbaa !38
  %9 = load i32, ptr %2, align 4, !dbg !53, !tbaa !38
  %10 = icmp slt i32 %8, %9, !dbg !54
  br i1 %10, label %12, label %11, !dbg !55

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !56
  br label %35

12:                                               ; preds = %7
  %13 = load i64, ptr %4, align 8, !dbg !57, !tbaa !46
  %14 = mul nsw i64 %13, 3, !dbg !58
  %15 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !59
  %16 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %15, i32 0, i32 0, !dbg !59
  %17 = load i32, ptr %16, align 16, !dbg !59
  %18 = icmp ule i32 %17, 40, !dbg !59
  br i1 %18, label %19, label %24, !dbg !59

19:                                               ; preds = %12
  %20 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %15, i32 0, i32 3, !dbg !59
  %21 = load ptr, ptr %20, align 16, !dbg !59
  %22 = getelementptr i8, ptr %21, i32 %17, !dbg !59
  %23 = add i32 %17, 8, !dbg !59
  store i32 %23, ptr %16, align 16, !dbg !59
  br label %28, !dbg !59

24:                                               ; preds = %12
  %25 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %15, i32 0, i32 2, !dbg !59
  %26 = load ptr, ptr %25, align 8, !dbg !59
  %27 = getelementptr i8, ptr %26, i32 8, !dbg !59
  store ptr %27, ptr %25, align 8, !dbg !59
  br label %28, !dbg !59

28:                                               ; preds = %24, %19
  %29 = phi ptr [ %22, %19 ], [ %26, %24 ], !dbg !59
  %30 = load i64, ptr %29, align 8, !dbg !59, !tbaa !46
  %31 = add nsw i64 %14, %30, !dbg !60
  store i64 %31, ptr %4, align 8, !dbg !61, !tbaa !46
  br label %32, !dbg !62

32:                                               ; preds = %28
  %33 = load i32, ptr %5, align 4, !dbg !63, !tbaa !38
  %34 = add nsw i32 %33, 1, !dbg !64
  store i32 %34, ptr %5, align 4, !dbg !65, !tbaa !38
  br label %7, !dbg !56, !llvm.loop !66

35:                                               ; preds = %11
  %36 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !70
  call void @llvm.va_end.p0(ptr %36), !dbg !70
  %37 = load i64, ptr %4, align 8, !dbg !71, !tbaa !46
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !72
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !72
  ret i64 %37, !dbg !73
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
define dso_local i64 @vmix(ptr noundef %0, ...) #0 !dbg !74 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !95
    #dbg_declare(ptr %2, !81, !DIExpression(), !98)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !99
    #dbg_declare(ptr %3, !82, !DIExpression(), !100)
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !101
  call void @llvm.va_start.p0(ptr %7), !dbg !101
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !102
    #dbg_declare(ptr %4, !83, !DIExpression(), !103)
  store i64 0, ptr %4, align 8, !dbg !104, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !105
    #dbg_declare(ptr %5, !84, !DIExpression(), !106)
  %8 = load ptr, ptr %2, align 8, !dbg !107, !tbaa !95
  store ptr %8, ptr %5, align 8, !dbg !108, !tbaa !95
  br label %9, !dbg !105

9:                                                ; preds = %158, %1
  %10 = load ptr, ptr %5, align 8, !dbg !109, !tbaa !95
  %11 = load i8, ptr %10, align 1, !dbg !110, !tbaa !111
  %12 = icmp ne i8 %11, 0, !dbg !112
  br i1 %12, label %14, label %13, !dbg !113

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !114
  br label %161

14:                                               ; preds = %9
  %15 = load ptr, ptr %5, align 8, !dbg !115, !tbaa !95
  %16 = load i8, ptr %15, align 1, !dbg !116, !tbaa !111
  %17 = sext i8 %16 to i32, !dbg !116
  %18 = icmp eq i32 %17, 105, !dbg !117
  br i1 %18, label %19, label %40, !dbg !118

19:                                               ; preds = %14
  %20 = load i64, ptr %4, align 8, !dbg !119, !tbaa !46
  %21 = mul nsw i64 %20, 5, !dbg !120
  %22 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !121
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 0, !dbg !121
  %24 = load i32, ptr %23, align 16, !dbg !121
  %25 = icmp ule i32 %24, 40, !dbg !121
  br i1 %25, label %26, label %31, !dbg !121

26:                                               ; preds = %19
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 3, !dbg !121
  %28 = load ptr, ptr %27, align 16, !dbg !121
  %29 = getelementptr i8, ptr %28, i32 %24, !dbg !121
  %30 = add i32 %24, 8, !dbg !121
  store i32 %30, ptr %23, align 16, !dbg !121
  br label %35, !dbg !121

31:                                               ; preds = %19
  %32 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 2, !dbg !121
  %33 = load ptr, ptr %32, align 8, !dbg !121
  %34 = getelementptr i8, ptr %33, i32 8, !dbg !121
  store ptr %34, ptr %32, align 8, !dbg !121
  br label %35, !dbg !121

35:                                               ; preds = %31, %26
  %36 = phi ptr [ %29, %26 ], [ %33, %31 ], !dbg !121
  %37 = load i32, ptr %36, align 4, !dbg !121, !tbaa !38
  %38 = sext i32 %37 to i64, !dbg !121
  %39 = add nsw i64 %21, %38, !dbg !122
  store i64 %39, ptr %4, align 8, !dbg !123, !tbaa !46
  br label %157, !dbg !124

40:                                               ; preds = %14
  %41 = load ptr, ptr %5, align 8, !dbg !125, !tbaa !95
  %42 = load i8, ptr %41, align 1, !dbg !126, !tbaa !111
  %43 = sext i8 %42 to i32, !dbg !126
  %44 = icmp eq i32 %43, 117, !dbg !127
  br i1 %44, label %45, label %66, !dbg !128

45:                                               ; preds = %40
  %46 = load i64, ptr %4, align 8, !dbg !129, !tbaa !46
  %47 = mul nsw i64 %46, 5, !dbg !130
  %48 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !131
  %49 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %48, i32 0, i32 0, !dbg !131
  %50 = load i32, ptr %49, align 16, !dbg !131
  %51 = icmp ule i32 %50, 40, !dbg !131
  br i1 %51, label %52, label %57, !dbg !131

52:                                               ; preds = %45
  %53 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %48, i32 0, i32 3, !dbg !131
  %54 = load ptr, ptr %53, align 16, !dbg !131
  %55 = getelementptr i8, ptr %54, i32 %50, !dbg !131
  %56 = add i32 %50, 8, !dbg !131
  store i32 %56, ptr %49, align 16, !dbg !131
  br label %61, !dbg !131

57:                                               ; preds = %45
  %58 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %48, i32 0, i32 2, !dbg !131
  %59 = load ptr, ptr %58, align 8, !dbg !131
  %60 = getelementptr i8, ptr %59, i32 8, !dbg !131
  store ptr %60, ptr %58, align 8, !dbg !131
  br label %61, !dbg !131

61:                                               ; preds = %57, %52
  %62 = phi ptr [ %55, %52 ], [ %59, %57 ], !dbg !131
  %63 = load i32, ptr %62, align 4, !dbg !131, !tbaa !38
  %64 = zext i32 %63 to i64, !dbg !131
  %65 = add nsw i64 %47, %64, !dbg !132
  store i64 %65, ptr %4, align 8, !dbg !133, !tbaa !46
  br label %156, !dbg !134

66:                                               ; preds = %40
  %67 = load ptr, ptr %5, align 8, !dbg !135, !tbaa !95
  %68 = load i8, ptr %67, align 1, !dbg !136, !tbaa !111
  %69 = sext i8 %68 to i32, !dbg !136
  %70 = icmp eq i32 %69, 108, !dbg !137
  br i1 %70, label %71, label %91, !dbg !138

71:                                               ; preds = %66
  %72 = load i64, ptr %4, align 8, !dbg !139, !tbaa !46
  %73 = mul nsw i64 %72, 5, !dbg !140
  %74 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !141
  %75 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %74, i32 0, i32 0, !dbg !141
  %76 = load i32, ptr %75, align 16, !dbg !141
  %77 = icmp ule i32 %76, 40, !dbg !141
  br i1 %77, label %78, label %83, !dbg !141

78:                                               ; preds = %71
  %79 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %74, i32 0, i32 3, !dbg !141
  %80 = load ptr, ptr %79, align 16, !dbg !141
  %81 = getelementptr i8, ptr %80, i32 %76, !dbg !141
  %82 = add i32 %76, 8, !dbg !141
  store i32 %82, ptr %75, align 16, !dbg !141
  br label %87, !dbg !141

83:                                               ; preds = %71
  %84 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %74, i32 0, i32 2, !dbg !141
  %85 = load ptr, ptr %84, align 8, !dbg !141
  %86 = getelementptr i8, ptr %85, i32 8, !dbg !141
  store ptr %86, ptr %84, align 8, !dbg !141
  br label %87, !dbg !141

87:                                               ; preds = %83, %78
  %88 = phi ptr [ %81, %78 ], [ %85, %83 ], !dbg !141
  %89 = load i64, ptr %88, align 8, !dbg !141, !tbaa !46
  %90 = add nsw i64 %73, %89, !dbg !142
  store i64 %90, ptr %4, align 8, !dbg !143, !tbaa !46
  br label %155, !dbg !144

91:                                               ; preds = %66
  %92 = load ptr, ptr %5, align 8, !dbg !145, !tbaa !95
  %93 = load i8, ptr %92, align 1, !dbg !146, !tbaa !111
  %94 = sext i8 %93 to i32, !dbg !146
  %95 = icmp eq i32 %94, 112, !dbg !147
  br i1 %95, label %96, label %118, !dbg !148

96:                                               ; preds = %91
  %97 = load i64, ptr %4, align 8, !dbg !149, !tbaa !46
  %98 = mul nsw i64 %97, 5, !dbg !150
  %99 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !151
  %100 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %99, i32 0, i32 0, !dbg !151
  %101 = load i32, ptr %100, align 16, !dbg !151
  %102 = icmp ule i32 %101, 40, !dbg !151
  br i1 %102, label %103, label %108, !dbg !151

103:                                              ; preds = %96
  %104 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %99, i32 0, i32 3, !dbg !151
  %105 = load ptr, ptr %104, align 16, !dbg !151
  %106 = getelementptr i8, ptr %105, i32 %101, !dbg !151
  %107 = add i32 %101, 8, !dbg !151
  store i32 %107, ptr %100, align 16, !dbg !151
  br label %112, !dbg !151

108:                                              ; preds = %96
  %109 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %99, i32 0, i32 2, !dbg !151
  %110 = load ptr, ptr %109, align 8, !dbg !151
  %111 = getelementptr i8, ptr %110, i32 8, !dbg !151
  store ptr %111, ptr %109, align 8, !dbg !151
  br label %112, !dbg !151

112:                                              ; preds = %108, %103
  %113 = phi ptr [ %106, %103 ], [ %110, %108 ], !dbg !151
  %114 = load ptr, ptr %113, align 8, !dbg !151, !tbaa !152
  %115 = load i32, ptr %114, align 4, !dbg !154, !tbaa !38
  %116 = sext i32 %115 to i64, !dbg !154
  %117 = add nsw i64 %98, %116, !dbg !155
  store i64 %117, ptr %4, align 8, !dbg !156, !tbaa !46
  br label %154, !dbg !157

118:                                              ; preds = %91
  %119 = load ptr, ptr %5, align 8, !dbg !158, !tbaa !95
  %120 = load i8, ptr %119, align 1, !dbg !159, !tbaa !111
  %121 = sext i8 %120 to i32, !dbg !159
  %122 = icmp eq i32 %121, 115, !dbg !160
  br i1 %122, label %123, label %153, !dbg !161

123:                                              ; preds = %118
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !162
    #dbg_declare(ptr %6, !86, !DIExpression(), !163)
  %124 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !164
  %125 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %124, i32 0, i32 0, !dbg !164
  %126 = load i32, ptr %125, align 16, !dbg !164
  %127 = icmp ule i32 %126, 40, !dbg !164
  br i1 %127, label %128, label %133, !dbg !164

128:                                              ; preds = %123
  %129 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %124, i32 0, i32 3, !dbg !164
  %130 = load ptr, ptr %129, align 16, !dbg !164
  %131 = getelementptr i8, ptr %130, i32 %126, !dbg !164
  %132 = add i32 %126, 8, !dbg !164
  store i32 %132, ptr %125, align 16, !dbg !164
  br label %137, !dbg !164

133:                                              ; preds = %123
  %134 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %124, i32 0, i32 2, !dbg !164
  %135 = load ptr, ptr %134, align 8, !dbg !164
  %136 = getelementptr i8, ptr %135, i32 8, !dbg !164
  store ptr %136, ptr %134, align 8, !dbg !164
  br label %137, !dbg !164

137:                                              ; preds = %133, %128
  %138 = phi ptr [ %131, %128 ], [ %135, %133 ], !dbg !164
  %139 = load ptr, ptr %138, align 8, !dbg !165, !tbaa !95
  store ptr %139, ptr %6, align 8, !dbg !166, !tbaa !95
  br label %140, !dbg !167

140:                                              ; preds = %144, %137
  %141 = load ptr, ptr %6, align 8, !dbg !168, !tbaa !95
  %142 = load i8, ptr %141, align 1, !dbg !169, !tbaa !111
  %143 = icmp ne i8 %142, 0, !dbg !170
  br i1 %143, label %144, label %152, !dbg !171

144:                                              ; preds = %140
  %145 = load i64, ptr %4, align 8, !dbg !172, !tbaa !46
  %146 = mul nsw i64 %145, 5, !dbg !173
  %147 = load ptr, ptr %6, align 8, !dbg !174, !tbaa !95
  %148 = getelementptr inbounds nuw i8, ptr %147, i32 1, !dbg !175
  store ptr %148, ptr %6, align 8, !dbg !176, !tbaa !95
  %149 = load i8, ptr %147, align 1, !dbg !177, !tbaa !111
  %150 = sext i8 %149 to i64, !dbg !177
  %151 = add nsw i64 %146, %150, !dbg !178
  store i64 %151, ptr %4, align 8, !dbg !179, !tbaa !46
  br label %140, !dbg !167, !llvm.loop !180

152:                                              ; preds = %140
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !181
  br label %153, !dbg !182

153:                                              ; preds = %152, %118
  br label %154

154:                                              ; preds = %153, %112
  br label %155

155:                                              ; preds = %154, %87
  br label %156

156:                                              ; preds = %155, %61
  br label %157

157:                                              ; preds = %156, %35
  br label %158, !dbg !183

158:                                              ; preds = %157
  %159 = load ptr, ptr %5, align 8, !dbg !184, !tbaa !95
  %160 = getelementptr inbounds nuw i8, ptr %159, i32 1, !dbg !185
  store ptr %160, ptr %5, align 8, !dbg !186, !tbaa !95
  br label %9, !dbg !114, !llvm.loop !187

161:                                              ; preds = %13
  %162 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !190
  call void @llvm.va_end.p0(ptr %162), !dbg !190
  %163 = load i64, ptr %4, align 8, !dbg !191, !tbaa !46
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !192
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !192
  ret i64 %163, !dbg !193
}

; Function Attrs: nounwind uwtable
define dso_local i64 @vtwice(i32 noundef %0, ...) #0 !dbg !194 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !38
    #dbg_declare(ptr %2, !196, !DIExpression(), !205)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !206
    #dbg_declare(ptr %3, !197, !DIExpression(), !207)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !206
    #dbg_declare(ptr %4, !198, !DIExpression(), !208)
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !209
  call void @llvm.va_start.p0(ptr %9), !dbg !209
  %10 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !210
  %11 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !210
  call void @llvm.va_copy.p0(ptr %10, ptr %11), !dbg !210
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !211
    #dbg_declare(ptr %5, !199, !DIExpression(), !212)
  store i64 0, ptr %5, align 8, !dbg !213, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !211
    #dbg_declare(ptr %6, !200, !DIExpression(), !214)
  store i64 0, ptr %6, align 8, !dbg !215, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !216
    #dbg_declare(ptr %7, !201, !DIExpression(), !217)
  store i32 0, ptr %7, align 4, !dbg !218, !tbaa !38
  br label %12, !dbg !216

12:                                               ; preds = %36, %1
  %13 = load i32, ptr %7, align 4, !dbg !219, !tbaa !38
  %14 = load i32, ptr %2, align 4, !dbg !221, !tbaa !38
  %15 = icmp slt i32 %13, %14, !dbg !222
  br i1 %15, label %17, label %16, !dbg !223

16:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !224
  br label %39

17:                                               ; preds = %12
  %18 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !225
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %18, i32 0, i32 0, !dbg !225
  %20 = load i32, ptr %19, align 16, !dbg !225
  %21 = icmp ule i32 %20, 40, !dbg !225
  br i1 %21, label %22, label %27, !dbg !225

22:                                               ; preds = %17
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %18, i32 0, i32 3, !dbg !225
  %24 = load ptr, ptr %23, align 16, !dbg !225
  %25 = getelementptr i8, ptr %24, i32 %20, !dbg !225
  %26 = add i32 %20, 8, !dbg !225
  store i32 %26, ptr %19, align 16, !dbg !225
  br label %31, !dbg !225

27:                                               ; preds = %17
  %28 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %18, i32 0, i32 2, !dbg !225
  %29 = load ptr, ptr %28, align 8, !dbg !225
  %30 = getelementptr i8, ptr %29, i32 8, !dbg !225
  store ptr %30, ptr %28, align 8, !dbg !225
  br label %31, !dbg !225

31:                                               ; preds = %27, %22
  %32 = phi ptr [ %25, %22 ], [ %29, %27 ], !dbg !225
  %33 = load i64, ptr %32, align 8, !dbg !225, !tbaa !46
  %34 = load i64, ptr %5, align 8, !dbg !226, !tbaa !46
  %35 = add nsw i64 %34, %33, !dbg !227
  store i64 %35, ptr %5, align 8, !dbg !228, !tbaa !46
  br label %36, !dbg !229

36:                                               ; preds = %31
  %37 = load i32, ptr %7, align 4, !dbg !230, !tbaa !38
  %38 = add nsw i32 %37, 1, !dbg !231
  store i32 %38, ptr %7, align 4, !dbg !232, !tbaa !38
  br label %12, !dbg !224, !llvm.loop !233

39:                                               ; preds = %16
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !236
    #dbg_declare(ptr %8, !203, !DIExpression(), !237)
  store i32 0, ptr %8, align 4, !dbg !238, !tbaa !38
  br label %40, !dbg !236

40:                                               ; preds = %65, %39
  %41 = load i32, ptr %8, align 4, !dbg !239, !tbaa !38
  %42 = load i32, ptr %2, align 4, !dbg !241, !tbaa !38
  %43 = icmp slt i32 %41, %42, !dbg !242
  br i1 %43, label %45, label %44, !dbg !243

44:                                               ; preds = %40
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !244
  br label %68

45:                                               ; preds = %40
  %46 = load i64, ptr %6, align 8, !dbg !245, !tbaa !46
  %47 = mul nsw i64 %46, 2, !dbg !246
  %48 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !247
  %49 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %48, i32 0, i32 0, !dbg !247
  %50 = load i32, ptr %49, align 16, !dbg !247
  %51 = icmp ule i32 %50, 40, !dbg !247
  br i1 %51, label %52, label %57, !dbg !247

52:                                               ; preds = %45
  %53 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %48, i32 0, i32 3, !dbg !247
  %54 = load ptr, ptr %53, align 16, !dbg !247
  %55 = getelementptr i8, ptr %54, i32 %50, !dbg !247
  %56 = add i32 %50, 8, !dbg !247
  store i32 %56, ptr %49, align 16, !dbg !247
  br label %61, !dbg !247

57:                                               ; preds = %45
  %58 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %48, i32 0, i32 2, !dbg !247
  %59 = load ptr, ptr %58, align 8, !dbg !247
  %60 = getelementptr i8, ptr %59, i32 8, !dbg !247
  store ptr %60, ptr %58, align 8, !dbg !247
  br label %61, !dbg !247

61:                                               ; preds = %57, %52
  %62 = phi ptr [ %55, %52 ], [ %59, %57 ], !dbg !247
  %63 = load i64, ptr %62, align 8, !dbg !247, !tbaa !46
  %64 = add nsw i64 %47, %63, !dbg !248
  store i64 %64, ptr %6, align 8, !dbg !249, !tbaa !46
  br label %65, !dbg !250

65:                                               ; preds = %61
  %66 = load i32, ptr %8, align 4, !dbg !251, !tbaa !38
  %67 = add nsw i32 %66, 1, !dbg !252
  store i32 %67, ptr %8, align 4, !dbg !253, !tbaa !38
  br label %40, !dbg !244, !llvm.loop !254

68:                                               ; preds = %44
  %69 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !257
  call void @llvm.va_end.p0(ptr %69), !dbg !257
  %70 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !258
  call void @llvm.va_end.p0(ptr %70), !dbg !258
  %71 = load i64, ptr %5, align 8, !dbg !259, !tbaa !46
  %72 = mul nsw i64 %71, 1000, !dbg !260
  %73 = load i64, ptr %6, align 8, !dbg !261, !tbaa !46
  %74 = add nsw i64 %72, %73, !dbg !262
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !263
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !263
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !263
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !263
  ret i64 %74, !dbg !264
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #2

; Function Attrs: nounwind uwtable
define dso_local i64 @vforward(i32 noundef %0, ...) #0 !dbg !265 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  store i32 %0, ptr %2, align 4, !tbaa !38
    #dbg_declare(ptr %2, !267, !DIExpression(), !270)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !271
    #dbg_declare(ptr %3, !268, !DIExpression(), !272)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !273
  call void @llvm.va_start.p0(ptr %5), !dbg !273
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !274
    #dbg_declare(ptr %4, !269, !DIExpression(), !275)
  %6 = load i32, ptr %2, align 4, !dbg !276, !tbaa !38
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !277
  %8 = call i64 @vinner(i32 noundef %6, ptr noundef %7), !dbg !278
  store i64 %8, ptr %4, align 8, !dbg !279, !tbaa !46
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !280
  call void @llvm.va_end.p0(ptr %9), !dbg !280
  %10 = load i64, ptr %4, align 8, !dbg !281, !tbaa !46
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !282
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !282
  ret i64 %10, !dbg !283
}

; Function Attrs: nounwind uwtable
define internal i64 @vinner(i32 noundef %0, ptr noundef %1) #0 !dbg !284 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !38
    #dbg_declare(ptr %3, !289, !DIExpression(), !294)
  store ptr %1, ptr %4, align 8, !tbaa !295
    #dbg_declare(ptr %4, !290, !DIExpression(), !297)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !298
    #dbg_declare(ptr %5, !291, !DIExpression(), !299)
  store i64 0, ptr %5, align 8, !dbg !300, !tbaa !46
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !301
    #dbg_declare(ptr %6, !292, !DIExpression(), !302)
  store i32 0, ptr %6, align 4, !dbg !303, !tbaa !38
  br label %7, !dbg !301

7:                                                ; preds = %34, %2
  %8 = load i32, ptr %6, align 4, !dbg !304, !tbaa !38
  %9 = load i32, ptr %3, align 4, !dbg !306, !tbaa !38
  %10 = icmp slt i32 %8, %9, !dbg !307
  br i1 %10, label %12, label %11, !dbg !308

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !309
  br label %37

12:                                               ; preds = %7
  %13 = load ptr, ptr %4, align 8, !dbg !310, !tbaa !295
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 0, !dbg !311
  %15 = load i32, ptr %14, align 8, !dbg !311
  %16 = icmp ule i32 %15, 40, !dbg !311
  br i1 %16, label %17, label %22, !dbg !311

17:                                               ; preds = %12
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 3, !dbg !311
  %19 = load ptr, ptr %18, align 8, !dbg !311
  %20 = getelementptr i8, ptr %19, i32 %15, !dbg !311
  %21 = add i32 %15, 8, !dbg !311
  store i32 %21, ptr %14, align 8, !dbg !311
  br label %26, !dbg !311

22:                                               ; preds = %12
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %13, i32 0, i32 2, !dbg !311
  %24 = load ptr, ptr %23, align 8, !dbg !311
  %25 = getelementptr i8, ptr %24, i32 8, !dbg !311
  store ptr %25, ptr %23, align 8, !dbg !311
  br label %26, !dbg !311

26:                                               ; preds = %22, %17
  %27 = phi ptr [ %20, %17 ], [ %24, %22 ], !dbg !311
  %28 = load i64, ptr %27, align 8, !dbg !311, !tbaa !46
  %29 = load i32, ptr %6, align 4, !dbg !312, !tbaa !38
  %30 = zext i32 %29 to i64, !dbg !313
  %31 = shl i64 %28, %30, !dbg !313
  %32 = load i64, ptr %5, align 8, !dbg !314, !tbaa !46
  %33 = xor i64 %32, %31, !dbg !315
  store i64 %33, ptr %5, align 8, !dbg !316, !tbaa !46
  br label %34, !dbg !317

34:                                               ; preds = %26
  %35 = load i32, ptr %6, align 4, !dbg !318, !tbaa !38
  %36 = add nsw i32 %35, 1, !dbg !319
  store i32 %36, ptr %6, align 4, !dbg !320, !tbaa !38
  br label %7, !dbg !309, !llvm.loop !321

37:                                               ; preds = %11
  %38 = load i64, ptr %5, align 8, !dbg !324, !tbaa !46
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !325
  ret i64 %38, !dbg !326
}

; Function Attrs: nounwind uwtable
define dso_local i64 @call_driver(ptr noundef %0) #0 !dbg !327 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !333
    #dbg_declare(ptr %2, !332, !DIExpression(), !334)
  %3 = load ptr, ptr %2, align 8, !dbg !335, !tbaa !333
  %4 = call i64 (i32, ...) %3(i32 noundef 3, i64 noundef 1, i64 noundef 2, i64 noundef 3), !dbg !335
  %5 = load ptr, ptr %2, align 8, !dbg !336, !tbaa !333
  %6 = call i64 (i32, ...) %5(i32 noundef 9, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef 8, i64 noundef 9), !dbg !336
  %7 = add nsw i64 %4, %6, !dbg !337
  ret i64 %7, !dbg !338
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/varargs_int.c", directory: ".", checksumkind: CSK_MD5, checksum: "b47af935e21ae8e3414ad1385dfe714f")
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
!13 = distinct !DISubprogram(name: "vsum_l", scope: !1, file: !1, line: 3, type: !14, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !18, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16, !17, null}
!16 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!18 = !{!19, !20, !35, !36}
!19 = !DILocalVariable(name: "n", arg: 1, scope: !13, file: !1, line: 3, type: !17)
!20 = !DILocalVariable(name: "ap", scope: !13, file: !1, line: 3, type: !21)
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
!35 = !DILocalVariable(name: "s", scope: !13, file: !1, line: 3, type: !16)
!36 = !DILocalVariable(name: "i", scope: !37, file: !1, line: 3, type: !17)
!37 = distinct !DILexicalBlock(scope: !13, file: !1, line: 3, column: 68)
!38 = !{!10, !10, i64 0}
!39 = !DILocation(line: 3, column: 17, scope: !13)
!40 = !DILocation(line: 3, column: 27, scope: !13)
!41 = !DILocation(line: 3, column: 35, scope: !13)
!42 = !DILocation(line: 3, column: 39, scope: !13)
!43 = !DILocation(line: 3, column: 56, scope: !13)
!44 = !DILocation(line: 3, column: 61, scope: !13)
!45 = !DILocation(line: 3, column: 61, scope: !13, atomGroup: 1, atomRank: 1)
!46 = !{!47, !47, i64 0}
!47 = !{!"long", !11, i64 0}
!48 = !DILocation(line: 3, column: 73, scope: !37)
!49 = !DILocation(line: 3, column: 77, scope: !37)
!50 = !DILocation(line: 3, column: 77, scope: !37, atomGroup: 2, atomRank: 1)
!51 = !DILocation(line: 3, column: 84, scope: !52)
!52 = distinct !DILexicalBlock(scope: !37, file: !1, line: 3, column: 68)
!53 = !DILocation(line: 3, column: 88, scope: !52)
!54 = !DILocation(line: 3, column: 86, scope: !52, atomGroup: 3, atomRank: 1)
!55 = !DILocation(line: 3, column: 68, scope: !37, atomGroup: 4, atomRank: 1)
!56 = !DILocation(line: 3, column: 68, scope: !52)
!57 = !DILocation(line: 3, column: 100, scope: !52)
!58 = !DILocation(line: 3, column: 102, scope: !52)
!59 = !DILocation(line: 3, column: 108, scope: !52)
!60 = !DILocation(line: 3, column: 106, scope: !52, atomGroup: 5, atomRank: 2)
!61 = !DILocation(line: 3, column: 98, scope: !52, atomGroup: 5, atomRank: 1)
!62 = !DILocation(line: 3, column: 96, scope: !52, atomGroup: 7, atomRank: 1)
!63 = !DILocation(line: 3, column: 92, scope: !52)
!64 = !DILocation(line: 3, column: 92, scope: !52, atomGroup: 6, atomRank: 2)
!65 = !DILocation(line: 3, column: 92, scope: !52, atomGroup: 6, atomRank: 1)
!66 = distinct !{!66, !67, !68, !69}
!67 = !DILocation(line: 3, column: 68, scope: !37)
!68 = !DILocation(line: 3, column: 108, scope: !37)
!69 = !{!"llvm.loop.mustprogress"}
!70 = !DILocation(line: 3, column: 126, scope: !13)
!71 = !DILocation(line: 3, column: 145, scope: !13, atomGroup: 9, atomRank: 2)
!72 = !DILocation(line: 3, column: 148, scope: !13)
!73 = !DILocation(line: 3, column: 138, scope: !13, atomGroup: 9, atomRank: 1)
!74 = distinct !DISubprogram(name: "vmix", scope: !1, file: !1, line: 4, type: !75, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !80, keyInstructions: true)
!75 = !DISubroutineType(types: !76)
!76 = !{!16, !77, null}
!77 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !78, size: 64)
!78 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !79)
!79 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!80 = !{!81, !82, !83, !84, !86}
!81 = !DILocalVariable(name: "fmt", arg: 1, scope: !74, file: !1, line: 4, type: !77)
!82 = !DILocalVariable(name: "ap", scope: !74, file: !1, line: 5, type: !21)
!83 = !DILocalVariable(name: "s", scope: !74, file: !1, line: 5, type: !16)
!84 = !DILocalVariable(name: "p", scope: !85, file: !1, line: 6, type: !77)
!85 = distinct !DILexicalBlock(scope: !74, file: !1, line: 6, column: 3)
!86 = !DILocalVariable(name: "q", scope: !87, file: !1, line: 11, type: !77)
!87 = distinct !DILexicalBlock(scope: !88, file: !1, line: 11, column: 25)
!88 = distinct !DILexicalBlock(scope: !89, file: !1, line: 11, column: 14)
!89 = distinct !DILexicalBlock(scope: !90, file: !1, line: 10, column: 14)
!90 = distinct !DILexicalBlock(scope: !91, file: !1, line: 9, column: 14)
!91 = distinct !DILexicalBlock(scope: !92, file: !1, line: 8, column: 14)
!92 = distinct !DILexicalBlock(scope: !93, file: !1, line: 7, column: 9)
!93 = distinct !DILexicalBlock(scope: !94, file: !1, line: 6, column: 38)
!94 = distinct !DILexicalBlock(scope: !85, file: !1, line: 6, column: 3)
!95 = !{!96, !96, i64 0}
!96 = !{!"p1 omnipotent char", !97, i64 0}
!97 = !{!"any pointer", !11, i64 0}
!98 = !DILocation(line: 4, column: 23, scope: !74)
!99 = !DILocation(line: 5, column: 3, scope: !74)
!100 = !DILocation(line: 5, column: 11, scope: !74)
!101 = !DILocation(line: 5, column: 15, scope: !74)
!102 = !DILocation(line: 5, column: 34, scope: !74)
!103 = !DILocation(line: 5, column: 39, scope: !74)
!104 = !DILocation(line: 5, column: 39, scope: !74, atomGroup: 1, atomRank: 1)
!105 = !DILocation(line: 6, column: 8, scope: !85)
!106 = !DILocation(line: 6, column: 20, scope: !85)
!107 = !DILocation(line: 6, column: 24, scope: !85, atomGroup: 2, atomRank: 2)
!108 = !DILocation(line: 6, column: 20, scope: !85, atomGroup: 2, atomRank: 1)
!109 = !DILocation(line: 6, column: 30, scope: !94)
!110 = !DILocation(line: 6, column: 29, scope: !94)
!111 = !{!11, !11, i64 0}
!112 = !DILocation(line: 6, column: 3, scope: !85, atomGroup: 3, atomRank: 1)
!113 = !DILocation(line: 6, column: 3, scope: !85, atomGroup: 4, atomRank: 1)
!114 = !DILocation(line: 6, column: 3, scope: !94)
!115 = !DILocation(line: 7, column: 10, scope: !92)
!116 = !DILocation(line: 7, column: 9, scope: !92)
!117 = !DILocation(line: 7, column: 12, scope: !92, atomGroup: 5, atomRank: 2)
!118 = !DILocation(line: 7, column: 12, scope: !92, atomGroup: 5, atomRank: 1)
!119 = !DILocation(line: 7, column: 24, scope: !92)
!120 = !DILocation(line: 7, column: 26, scope: !92)
!121 = !DILocation(line: 7, column: 32, scope: !92)
!122 = !DILocation(line: 7, column: 30, scope: !92, atomGroup: 6, atomRank: 2)
!123 = !DILocation(line: 7, column: 22, scope: !92, atomGroup: 6, atomRank: 1)
!124 = !DILocation(line: 7, column: 20, scope: !92)
!125 = !DILocation(line: 8, column: 15, scope: !91)
!126 = !DILocation(line: 8, column: 14, scope: !91)
!127 = !DILocation(line: 8, column: 17, scope: !91, atomGroup: 7, atomRank: 2)
!128 = !DILocation(line: 8, column: 17, scope: !91, atomGroup: 7, atomRank: 1)
!129 = !DILocation(line: 8, column: 29, scope: !91)
!130 = !DILocation(line: 8, column: 31, scope: !91)
!131 = !DILocation(line: 8, column: 37, scope: !91)
!132 = !DILocation(line: 8, column: 35, scope: !91, atomGroup: 8, atomRank: 2)
!133 = !DILocation(line: 8, column: 27, scope: !91, atomGroup: 8, atomRank: 1)
!134 = !DILocation(line: 8, column: 25, scope: !91)
!135 = !DILocation(line: 9, column: 15, scope: !90)
!136 = !DILocation(line: 9, column: 14, scope: !90)
!137 = !DILocation(line: 9, column: 17, scope: !90, atomGroup: 9, atomRank: 2)
!138 = !DILocation(line: 9, column: 17, scope: !90, atomGroup: 9, atomRank: 1)
!139 = !DILocation(line: 9, column: 29, scope: !90)
!140 = !DILocation(line: 9, column: 31, scope: !90)
!141 = !DILocation(line: 9, column: 37, scope: !90)
!142 = !DILocation(line: 9, column: 35, scope: !90, atomGroup: 10, atomRank: 2)
!143 = !DILocation(line: 9, column: 27, scope: !90, atomGroup: 10, atomRank: 1)
!144 = !DILocation(line: 9, column: 25, scope: !90)
!145 = !DILocation(line: 10, column: 15, scope: !89)
!146 = !DILocation(line: 10, column: 14, scope: !89)
!147 = !DILocation(line: 10, column: 17, scope: !89, atomGroup: 11, atomRank: 2)
!148 = !DILocation(line: 10, column: 17, scope: !89, atomGroup: 11, atomRank: 1)
!149 = !DILocation(line: 10, column: 29, scope: !89)
!150 = !DILocation(line: 10, column: 31, scope: !89)
!151 = !DILocation(line: 10, column: 38, scope: !89)
!152 = !{!153, !153, i64 0}
!153 = !{!"p1 int", !97, i64 0}
!154 = !DILocation(line: 10, column: 37, scope: !89)
!155 = !DILocation(line: 10, column: 35, scope: !89, atomGroup: 12, atomRank: 2)
!156 = !DILocation(line: 10, column: 27, scope: !89, atomGroup: 12, atomRank: 1)
!157 = !DILocation(line: 10, column: 25, scope: !89)
!158 = !DILocation(line: 11, column: 15, scope: !88)
!159 = !DILocation(line: 11, column: 14, scope: !88)
!160 = !DILocation(line: 11, column: 17, scope: !88, atomGroup: 13, atomRank: 2)
!161 = !DILocation(line: 11, column: 17, scope: !88, atomGroup: 13, atomRank: 1)
!162 = !DILocation(line: 11, column: 27, scope: !87)
!163 = !DILocation(line: 11, column: 39, scope: !87)
!164 = !DILocation(line: 11, column: 43, scope: !87)
!165 = !DILocation(line: 11, column: 43, scope: !87, atomGroup: 14, atomRank: 2)
!166 = !DILocation(line: 11, column: 39, scope: !87, atomGroup: 14, atomRank: 1)
!167 = !DILocation(line: 11, column: 69, scope: !87)
!168 = !DILocation(line: 11, column: 77, scope: !87)
!169 = !DILocation(line: 11, column: 76, scope: !87)
!170 = !DILocation(line: 11, column: 69, scope: !87, atomGroup: 15, atomRank: 1)
!171 = !DILocation(line: 11, column: 69, scope: !87, atomGroup: 16, atomRank: 1)
!172 = !DILocation(line: 11, column: 84, scope: !87)
!173 = !DILocation(line: 11, column: 86, scope: !87)
!174 = !DILocation(line: 11, column: 94, scope: !87)
!175 = !DILocation(line: 11, column: 94, scope: !87, atomGroup: 18, atomRank: 2)
!176 = !DILocation(line: 11, column: 94, scope: !87, atomGroup: 18, atomRank: 1)
!177 = !DILocation(line: 11, column: 92, scope: !87)
!178 = !DILocation(line: 11, column: 90, scope: !87, atomGroup: 17, atomRank: 2)
!179 = !DILocation(line: 11, column: 82, scope: !87, atomGroup: 17, atomRank: 1)
!180 = distinct !{!180, !167, !174, !69}
!181 = !DILocation(line: 11, column: 98, scope: !88)
!182 = !DILocation(line: 11, column: 98, scope: !87)
!183 = !DILocation(line: 12, column: 3, scope: !93, atomGroup: 20, atomRank: 1)
!184 = !DILocation(line: 6, column: 34, scope: !94)
!185 = !DILocation(line: 6, column: 34, scope: !94, atomGroup: 19, atomRank: 2)
!186 = !DILocation(line: 6, column: 34, scope: !94, atomGroup: 19, atomRank: 1)
!187 = distinct !{!187, !188, !189, !69}
!188 = !DILocation(line: 6, column: 3, scope: !85)
!189 = !DILocation(line: 12, column: 3, scope: !85)
!190 = !DILocation(line: 13, column: 3, scope: !74)
!191 = !DILocation(line: 13, column: 22, scope: !74, atomGroup: 22, atomRank: 2)
!192 = !DILocation(line: 14, column: 1, scope: !74)
!193 = !DILocation(line: 13, column: 15, scope: !74, atomGroup: 22, atomRank: 1)
!194 = distinct !DISubprogram(name: "vtwice", scope: !1, file: !1, line: 16, type: !14, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !195, keyInstructions: true)
!195 = !{!196, !197, !198, !199, !200, !201, !203}
!196 = !DILocalVariable(name: "n", arg: 1, scope: !194, file: !1, line: 16, type: !17)
!197 = !DILocalVariable(name: "ap", scope: !194, file: !1, line: 17, type: !21)
!198 = !DILocalVariable(name: "aq", scope: !194, file: !1, line: 17, type: !21)
!199 = !DILocalVariable(name: "a", scope: !194, file: !1, line: 18, type: !16)
!200 = !DILocalVariable(name: "b", scope: !194, file: !1, line: 18, type: !16)
!201 = !DILocalVariable(name: "i", scope: !202, file: !1, line: 19, type: !17)
!202 = distinct !DILexicalBlock(scope: !194, file: !1, line: 19, column: 3)
!203 = !DILocalVariable(name: "i", scope: !204, file: !1, line: 20, type: !17)
!204 = distinct !DILexicalBlock(scope: !194, file: !1, line: 20, column: 3)
!205 = !DILocation(line: 16, column: 17, scope: !194)
!206 = !DILocation(line: 17, column: 3, scope: !194)
!207 = !DILocation(line: 17, column: 11, scope: !194)
!208 = !DILocation(line: 17, column: 15, scope: !194)
!209 = !DILocation(line: 17, column: 19, scope: !194)
!210 = !DILocation(line: 17, column: 36, scope: !194)
!211 = !DILocation(line: 18, column: 3, scope: !194)
!212 = !DILocation(line: 18, column: 8, scope: !194)
!213 = !DILocation(line: 18, column: 8, scope: !194, atomGroup: 1, atomRank: 1)
!214 = !DILocation(line: 18, column: 15, scope: !194)
!215 = !DILocation(line: 18, column: 15, scope: !194, atomGroup: 2, atomRank: 1)
!216 = !DILocation(line: 19, column: 8, scope: !202)
!217 = !DILocation(line: 19, column: 12, scope: !202)
!218 = !DILocation(line: 19, column: 12, scope: !202, atomGroup: 3, atomRank: 1)
!219 = !DILocation(line: 19, column: 19, scope: !220)
!220 = distinct !DILexicalBlock(scope: !202, file: !1, line: 19, column: 3)
!221 = !DILocation(line: 19, column: 23, scope: !220)
!222 = !DILocation(line: 19, column: 21, scope: !220, atomGroup: 4, atomRank: 1)
!223 = !DILocation(line: 19, column: 3, scope: !202, atomGroup: 5, atomRank: 1)
!224 = !DILocation(line: 19, column: 3, scope: !220)
!225 = !DILocation(line: 19, column: 36, scope: !220)
!226 = !DILocation(line: 19, column: 33, scope: !220)
!227 = !DILocation(line: 19, column: 33, scope: !220, atomGroup: 6, atomRank: 2)
!228 = !DILocation(line: 19, column: 33, scope: !220, atomGroup: 6, atomRank: 1)
!229 = !DILocation(line: 19, column: 31, scope: !220, atomGroup: 8, atomRank: 1)
!230 = !DILocation(line: 19, column: 27, scope: !220)
!231 = !DILocation(line: 19, column: 27, scope: !220, atomGroup: 7, atomRank: 2)
!232 = !DILocation(line: 19, column: 27, scope: !220, atomGroup: 7, atomRank: 1)
!233 = distinct !{!233, !234, !235, !69}
!234 = !DILocation(line: 19, column: 3, scope: !202)
!235 = !DILocation(line: 19, column: 36, scope: !202)
!236 = !DILocation(line: 20, column: 8, scope: !204)
!237 = !DILocation(line: 20, column: 12, scope: !204)
!238 = !DILocation(line: 20, column: 12, scope: !204, atomGroup: 9, atomRank: 1)
!239 = !DILocation(line: 20, column: 19, scope: !240)
!240 = distinct !DILexicalBlock(scope: !204, file: !1, line: 20, column: 3)
!241 = !DILocation(line: 20, column: 23, scope: !240)
!242 = !DILocation(line: 20, column: 21, scope: !240, atomGroup: 10, atomRank: 1)
!243 = !DILocation(line: 20, column: 3, scope: !204, atomGroup: 11, atomRank: 1)
!244 = !DILocation(line: 20, column: 3, scope: !240)
!245 = !DILocation(line: 20, column: 35, scope: !240)
!246 = !DILocation(line: 20, column: 37, scope: !240)
!247 = !DILocation(line: 20, column: 43, scope: !240)
!248 = !DILocation(line: 20, column: 41, scope: !240, atomGroup: 12, atomRank: 2)
!249 = !DILocation(line: 20, column: 33, scope: !240, atomGroup: 12, atomRank: 1)
!250 = !DILocation(line: 20, column: 31, scope: !240, atomGroup: 14, atomRank: 1)
!251 = !DILocation(line: 20, column: 27, scope: !240)
!252 = !DILocation(line: 20, column: 27, scope: !240, atomGroup: 13, atomRank: 2)
!253 = !DILocation(line: 20, column: 27, scope: !240, atomGroup: 13, atomRank: 1)
!254 = distinct !{!254, !255, !256, !69}
!255 = !DILocation(line: 20, column: 3, scope: !204)
!256 = !DILocation(line: 20, column: 43, scope: !204)
!257 = !DILocation(line: 21, column: 3, scope: !194)
!258 = !DILocation(line: 21, column: 15, scope: !194)
!259 = !DILocation(line: 21, column: 34, scope: !194)
!260 = !DILocation(line: 21, column: 36, scope: !194)
!261 = !DILocation(line: 21, column: 45, scope: !194)
!262 = !DILocation(line: 21, column: 43, scope: !194, atomGroup: 16, atomRank: 2)
!263 = !DILocation(line: 22, column: 1, scope: !194)
!264 = !DILocation(line: 21, column: 27, scope: !194, atomGroup: 16, atomRank: 1)
!265 = distinct !DISubprogram(name: "vforward", scope: !1, file: !1, line: 25, type: !14, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !266, keyInstructions: true)
!266 = !{!267, !268, !269}
!267 = !DILocalVariable(name: "n", arg: 1, scope: !265, file: !1, line: 25, type: !17)
!268 = !DILocalVariable(name: "ap", scope: !265, file: !1, line: 25, type: !21)
!269 = !DILocalVariable(name: "r", scope: !265, file: !1, line: 25, type: !16)
!270 = !DILocation(line: 25, column: 19, scope: !265)
!271 = !DILocation(line: 25, column: 29, scope: !265)
!272 = !DILocation(line: 25, column: 37, scope: !265)
!273 = !DILocation(line: 25, column: 41, scope: !265)
!274 = !DILocation(line: 25, column: 58, scope: !265)
!275 = !DILocation(line: 25, column: 63, scope: !265)
!276 = !DILocation(line: 25, column: 74, scope: !265)
!277 = !DILocation(line: 25, column: 77, scope: !265)
!278 = !DILocation(line: 25, column: 67, scope: !265, atomGroup: 1, atomRank: 2)
!279 = !DILocation(line: 25, column: 63, scope: !265, atomGroup: 1, atomRank: 1)
!280 = !DILocation(line: 25, column: 82, scope: !265)
!281 = !DILocation(line: 25, column: 101, scope: !265, atomGroup: 3, atomRank: 2)
!282 = !DILocation(line: 25, column: 104, scope: !265)
!283 = !DILocation(line: 25, column: 94, scope: !265, atomGroup: 3, atomRank: 1)
!284 = distinct !DISubprogram(name: "vinner", scope: !1, file: !1, line: 24, type: !285, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !288, keyInstructions: true)
!285 = !DISubroutineType(types: !286)
!286 = !{!16, !17, !287}
!287 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!288 = !{!289, !290, !291, !292}
!289 = !DILocalVariable(name: "n", arg: 1, scope: !284, file: !1, line: 24, type: !17)
!290 = !DILocalVariable(name: "ap", arg: 2, scope: !284, file: !1, line: 24, type: !287)
!291 = !DILocalVariable(name: "s", scope: !284, file: !1, line: 24, type: !16)
!292 = !DILocalVariable(name: "i", scope: !293, file: !1, line: 24, type: !17)
!293 = distinct !DILexicalBlock(scope: !284, file: !1, line: 24, column: 53)
!294 = !DILocation(line: 24, column: 24, scope: !284)
!295 = !{!296, !296, i64 0}
!296 = !{!"p1 _ZTS13__va_list_tag", !97, i64 0}
!297 = !DILocation(line: 24, column: 35, scope: !284)
!298 = !DILocation(line: 24, column: 41, scope: !284)
!299 = !DILocation(line: 24, column: 46, scope: !284)
!300 = !DILocation(line: 24, column: 46, scope: !284, atomGroup: 1, atomRank: 1)
!301 = !DILocation(line: 24, column: 58, scope: !293)
!302 = !DILocation(line: 24, column: 62, scope: !293)
!303 = !DILocation(line: 24, column: 62, scope: !293, atomGroup: 2, atomRank: 1)
!304 = !DILocation(line: 24, column: 69, scope: !305)
!305 = distinct !DILexicalBlock(scope: !293, file: !1, line: 24, column: 53)
!306 = !DILocation(line: 24, column: 73, scope: !305)
!307 = !DILocation(line: 24, column: 71, scope: !305, atomGroup: 3, atomRank: 1)
!308 = !DILocation(line: 24, column: 53, scope: !293, atomGroup: 4, atomRank: 1)
!309 = !DILocation(line: 24, column: 53, scope: !305)
!310 = !DILocation(line: 24, column: 93, scope: !305)
!311 = !DILocation(line: 24, column: 86, scope: !305)
!312 = !DILocation(line: 24, column: 106, scope: !305)
!313 = !DILocation(line: 24, column: 103, scope: !305)
!314 = !DILocation(line: 24, column: 83, scope: !305)
!315 = !DILocation(line: 24, column: 83, scope: !305, atomGroup: 5, atomRank: 2)
!316 = !DILocation(line: 24, column: 83, scope: !305, atomGroup: 5, atomRank: 1)
!317 = !DILocation(line: 24, column: 81, scope: !305, atomGroup: 7, atomRank: 1)
!318 = !DILocation(line: 24, column: 77, scope: !305)
!319 = !DILocation(line: 24, column: 77, scope: !305, atomGroup: 6, atomRank: 2)
!320 = !DILocation(line: 24, column: 77, scope: !305, atomGroup: 6, atomRank: 1)
!321 = distinct !{!321, !322, !323, !69}
!322 = !DILocation(line: 24, column: 53, scope: !293)
!323 = !DILocation(line: 24, column: 106, scope: !293)
!324 = !DILocation(line: 24, column: 116, scope: !284, atomGroup: 9, atomRank: 2)
!325 = !DILocation(line: 24, column: 119, scope: !284)
!326 = !DILocation(line: 24, column: 109, scope: !284, atomGroup: 9, atomRank: 1)
!327 = distinct !DISubprogram(name: "call_driver", scope: !1, file: !1, line: 27, type: !328, scopeLine: 27, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !331, keyInstructions: true)
!328 = !DISubroutineType(types: !329)
!329 = !{!16, !330}
!330 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!331 = !{!332}
!332 = !DILocalVariable(name: "f", arg: 1, scope: !327, file: !1, line: 27, type: !330)
!333 = !{!97, !97, i64 0}
!334 = !DILocation(line: 27, column: 25, scope: !327)
!335 = !DILocation(line: 27, column: 48, scope: !327)
!336 = !DILocation(line: 27, column: 67, scope: !327)
!337 = !DILocation(line: 27, column: 65, scope: !327, atomGroup: 1, atomRank: 2)
!338 = !DILocation(line: 27, column: 41, scope: !327, atomGroup: 1, atomRank: 1)
