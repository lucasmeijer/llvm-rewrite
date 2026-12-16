; @source: tests/e2e/src/misc/inline_asm.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/misc/inline_asm.c'
source_filename = "tests/e2e/src/misc/inline_asm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [20 x i8] c"%d %d %ld %d %d %d\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #3
  %3 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 0) #3, !srcloc !9
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %3, i32 0) #3, !srcloc !11
  %4 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 3) #3, !srcloc !9
  %5 = add nsw i32 %4, %3
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %5, i32 1) #3, !srcloc !11
  %6 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 6) #3, !srcloc !9
  %7 = add nsw i32 %6, %5
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %7, i32 2) #3, !srcloc !11
  %8 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 9) #3, !srcloc !9
  %9 = add nsw i32 %8, %7
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %9, i32 3) #3, !srcloc !11
  %10 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 12) #3, !srcloc !9
  %11 = add nsw i32 %10, %9
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %11, i32 4) #3, !srcloc !11
  %12 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 15) #3, !srcloc !9
  %13 = add nsw i32 %12, %11
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %13, i32 5) #3, !srcloc !11
  %14 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 18) #3, !srcloc !9
  %15 = add nsw i32 %14, %13
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %15, i32 6) #3, !srcloc !11
  %16 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 21) #3, !srcloc !9
  %17 = add nsw i32 %16, %15
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %17, i32 7) #3, !srcloc !11
  %18 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 24) #3, !srcloc !9
  %19 = add nsw i32 %18, %17
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %19, i32 8) #3, !srcloc !11
  %20 = tail call i32 asm sideeffect "", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 range(i32 -2147483648, 28) 27) #3, !srcloc !9
  %21 = add nsw i32 %20, %19
  tail call void asm sideeffect "", "~{memory},~{dirflag},~{fpsr},~{flags}"() #3, !srcloc !10
  tail call void asm sideeffect "", "imr,imr,~{dirflag},~{fpsr},~{flags}"(i32 %21, i32 9) #3, !srcloc !11
  call void asm "movl $1, $0", "=*m,r,~{dirflag},~{fpsr},~{flags}"(ptr nonnull elementtype(i32) %2, i32 %21) #3, !srcloc !12
  %22 = load i32, ptr %2, align 4, !tbaa !13
  %23 = call i64 asm "addq $1, $0", "=r,r,0,~{dirflag},~{fpsr},~{flags}"(i64 2, i64 40000000000) #4, !srcloc !14
  %24 = call i32 asm "subl $$7, $0", "=r,0,~{dirflag},~{fpsr},~{flags}"(i32 10) #4, !srcloc !15
  call void @llvm.lifetime.start.p0(ptr nonnull %1)
  store i32 7, ptr %1, align 4, !tbaa !13
  %25 = call i32 asm "imull $1, $0", "=r,*m,0,~{dirflag},~{fpsr},~{flags}"(ptr nonnull elementtype(i32) %1, i32 6) #5, !srcloc !16
  call void @llvm.lifetime.end.p0(ptr nonnull %1)
  %26 = call i32 asm "shll $1, $0", "=r,i,0,~{dirflag},~{fpsr},~{flags}"(i32 3, i32 5) #4, !srcloc !17
  %27 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %21, i32 noundef %22, i64 noundef %23, i32 noundef %24, i32 noundef %25, i32 noundef %26)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #3
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }
attributes #4 = { nounwind memory(none) }
attributes #5 = { nounwind memory(read) }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{i64 260}
!10 = !{i64 934}
!11 = !{i64 973}
!12 = !{i64 592}
!13 = !{!6, !6, i64 0}
!14 = !{i64 333}
!15 = !{i64 416}
!16 = !{i64 497}
!17 = !{i64 664}
