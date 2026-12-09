; SROA speculates a load of `select %c, %alloca, %other` (and of a phi of pointers) only when the other pointer is
; safe to load unconditionally: isSafeToLoadUnconditionally / isDereferenceableAndAlignedPointer (Loads.cpp), here
; with call results (dereferenceable, align, allocsize, returned), !dereferenceable / !align / !nonnull loads,
; dereferenceable_or_null arguments, and assume bundles. C++ reaches it with std::max / std::min on a local and a
; reference returned by a call. jai used to fail loudly on all but the simplest of these.
; @opt: -passes=sroa
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare noundef nonnull align 4 dereferenceable(4) ptr @ref()
declare ptr @plain()
declare noalias ptr @alloc(i64) allocsize(0)
declare ptr @ret_arg(ptr returned)
declare void @llvm.assume(i1)

define i32 @call_ref(i1 %c, i32 %x) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = call ptr @ref()
  %s = select i1 %c, ptr %a, ptr %r
  %v = load i32, ptr %s, align 4
  ret i32 %v
}

define i32 @call_plain(i1 %c, i32 %x) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = call ptr @plain()
  %s = select i1 %c, ptr %a, ptr %r
  %v = load i32, ptr %s, align 4
  ret i32 %v
}

define i32 @call_ret_attrs(i1 %c, i32 %x) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = call nonnull align 4 dereferenceable(8) ptr @plain()
  %s = select i1 %c, ptr %r, ptr %a
  %v = load i32, ptr %s, align 4
  ret i32 %v
}

define i32 @allocsize_call(i1 %c, i32 %x) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = call ptr @alloc(i64 16)
  %s = select i1 %c, ptr %a, ptr %r
  %v = load i32, ptr %s, align 1
  ret i32 %v
}

define i32 @returned_arg(i1 %c, i32 %x, ptr align 4 dereferenceable(4) %d) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = call ptr @ret_arg(ptr %d)
  %s = select i1 %c, ptr %a, ptr %r
  %v = load i32, ptr %s, align 4
  ret i32 %v
}

define i32 @deref_md(i1 %c, i32 %x, ptr %pp) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = load ptr, ptr %pp, align 8, !dereferenceable !0, !align !1, !nonnull !2
  %s = select i1 %c, ptr %a, ptr %r
  %v = load i32, ptr %s, align 4
  ret i32 %v
}

define i32 @deref_md_maybe_null(i1 %c, i32 %x, ptr %pp) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = load ptr, ptr %pp, align 8, !dereferenceable_or_null !0
  %s = select i1 %c, ptr %a, ptr %r
  %v = load i32, ptr %s, align 1
  ret i32 %v
}

define i32 @deref_or_null_arg(i1 %c, i32 %x, ptr align 4 dereferenceable_or_null(4) %d, ptr nonnull align 4 dereferenceable_or_null(4) %e) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %s = select i1 %c, ptr %a, ptr %d
  %v = load i32, ptr %s, align 4
  %s2 = select i1 %c, ptr %a, ptr %e
  %w = load i32, ptr %s2, align 4
  %r = add i32 %v, %w
  ret i32 %r
}

define i32 @assume_bundle(i1 %c, i32 %x, ptr %p) {
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  call void @llvm.assume(i1 true) [ "dereferenceable"(ptr %p, i64 4), "align"(ptr %p, i64 4) ]
  %s = select i1 %c, ptr %a, ptr %p
  %v = load i32, ptr %s, align 4
  ret i32 %v
}

define i32 @phi_of_call_ref(i1 %c, i32 %x) {
entry:
  %a = alloca i32, align 4
  store i32 %x, ptr %a, align 4
  %r = call ptr @ref()
  br i1 %c, label %then, label %join
then:
  br label %join
join:
  %p = phi ptr [ %a, %then ], [ %r, %entry ]
  %v = load i32, ptr %p, align 4
  ret i32 %v
}

!0 = !{i64 4}
!1 = !{i64 4}
!2 = !{}
