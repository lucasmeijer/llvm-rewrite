; -enable-knowledge-retention in the default pipelines: assume-simplify after early-cse, and the knowledge of the
; instructions EarlyCSE, GVN, DSE and the inliner delete is kept in assume operand bundles (salvageKnowledge).
; @opt: -passes='default<O2>' -enable-knowledge-retention
; @opt: -passes='lto<O2>' -enable-knowledge-retention
; @opt: -passes=gvn -enable-knowledge-retention
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare void @use(i32)
declare void @clobber(ptr) memory(argmem: read) nounwind willreturn

define internal i32 @load_twice(ptr %p) {
  %a = load i32, ptr %p, align 4
  %b = load i32, ptr %p, align 4
  %s = add i32 %a, %b
  ret i32 %s
}

define i32 @f(ptr nonnull dereferenceable(16) %p, i1 %c) {
entry:
  %x = load i32, ptr %p, align 8
  br i1 %c, label %then, label %else

then:
  call void @clobber(ptr %p)
  %y = load i32, ptr %p, align 4
  call void @use(i32 %y)
  br label %join

else:
  %q = getelementptr inbounds i8, ptr %p, i64 8
  store i32 1, ptr %q, align 8
  store i32 2, ptr %q, align 8
  br label %join

join:
  %z = load i32, ptr %p, align 4
  %r = call i32 @load_twice(ptr %p)
  %t = add i32 %z, %r
  %u = add i32 %t, %x
  ret i32 %u
}
