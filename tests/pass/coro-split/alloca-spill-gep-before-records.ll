; @opt: -passes='cgscc(coro-split)'
; insertSpills creates the frame GEPs for allocas at SetInsertPoint(AllocaSpillBlock, AllocaSpillBlock->begin()):
; the head bit puts them before the #dbg_declare records left at the front of AllocaSpillBB (jai inserted after
; them). From a C++20 coroutine program with -g (/root/jai_loud_audit2) under default<O2>.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%"struct.generator<long>::promise_type.118.140.160.175.185.195.235.250.286.328.332.334.350.362.364.370.376" = type { i64, %"class.std::__exception_ptr::exception_ptr.117.139.159.174.184.194.234.249.285.327.331.333.349.361.363.369.375" }
%"class.std::__exception_ptr::exception_ptr.117.139.159.174.184.194.234.249.285.327.331.333.349.361.363.369.375" = type { ptr }

; Function Attrs: presplitcoroutine
define void @_Z3fibi() #0 {
  %1 = alloca %"struct.generator<long>::promise_type.118.140.160.175.185.195.235.250.286.328.332.334.350.362.364.370.376", align 8
  %2 = call token @llvm.coro.id(i32 0, ptr %1, ptr null, ptr null)
  %3 = call i1 @llvm.coro.alloc(token %2)
  %4 = call ptr @llvm.coro.begin(token %2, ptr null)
    #dbg_declare(ptr poison, !4, !DIExpression(), !9)
  call void @llvm.lifetime.start.p0(ptr %1), !dbg !10
  %5 = call token @llvm.coro.save(ptr null)
  call void @llvm.coro.await.suspend.void(ptr null, ptr %1, ptr @_Z3fibi.__await_suspend_wrapper__init)
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare token @llvm.coro.id(i32, ptr readnone, ptr readonly captures(none), ptr) #1

; Function Attrs: nounwind
declare i1 @llvm.coro.alloc(token) #2

; Function Attrs: nounwind
declare ptr @llvm.coro.begin(token, ptr writeonly) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; Function Attrs: nomerge nounwind
declare token @llvm.coro.save(ptr) #4

declare void @_Z3fibi.__await_suspend_wrapper__init(ptr, ptr)

declare void @llvm.coro.await.suspend.void(ptr, ptr, ptr)

attributes #0 = { presplitcoroutine }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #2 = { nounwind }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nomerge nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}

!0 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus_14, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, globals: !2, imports: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "/tmp/jai_loud_audit2/corosrc/gen_fib_array.cpp", directory: "/work-wt/jai_loud_audit2", checksumkind: CSK_MD5, checksum: "78b8f2a50d1e43fd2af1ca10cdcead8a")
!2 = !{}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !DILocalVariable(name: "n", arg: 1, scope: !5, file: !6, line: 2, type: !8)
!5 = distinct !DISubprogram(name: "fib", linkageName: "_Z3fibi", scope: !6, file: !6, line: 2, type: !7, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !2)
!6 = !DIFile(filename: "/tmp/jai_loud_audit2/corosrc/gen_fib_array.cpp", directory: "", checksumkind: CSK_MD5, checksum: "78b8f2a50d1e43fd2af1ca10cdcead8a")
!7 = distinct !DISubroutineType(types: !2)
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !DILocation(line: 0, scope: !5)
!10 = !DILocation(line: 2, column: 17, scope: !5)
