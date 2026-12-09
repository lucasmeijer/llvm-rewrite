; isImpliedCondition between an assumed `icmp eq/ne X, C1` and a queried `icmp eq/ne X, C2` with equal and
; different constants, i2 (the narrowest width of jai's scalar fast path), i1 (the constant-range path) and samesign
; compares (not on the fast path either).
; @opt: -passes=instsimplify
; @opt: -passes=instcombine
; @opt: -passes='default<O2>'
declare void @llvm.assume(i1)
declare void @use(i1)

define void @eq_ne(i32 %x) {
  %a = icmp eq i32 %x, 7
  call void @llvm.assume(i1 %a)
  %c1 = icmp eq i32 %x, 7
  call void @use(i1 %c1)
  %c2 = icmp ne i32 %x, 7
  call void @use(i1 %c2)
  %c3 = icmp eq i32 %x, 8
  call void @use(i1 %c3)
  %c4 = icmp ne i32 %x, 8
  call void @use(i1 %c4)
  ret void
}

define void @ne_ne(i32 %x) {
  %a = icmp ne i32 %x, 7
  call void @llvm.assume(i1 %a)
  %c1 = icmp eq i32 %x, 7
  call void @use(i1 %c1)
  %c2 = icmp ne i32 %x, 7
  call void @use(i1 %c2)
  %c3 = icmp eq i32 %x, 8
  call void @use(i1 %c3)
  %c4 = icmp ne i32 %x, 8
  call void @use(i1 %c4)
  ret void
}

define void @ne_i2(i2 %x) {
  %a = icmp ne i2 %x, 1
  call void @llvm.assume(i1 %a)
  %c1 = icmp eq i2 %x, 1
  call void @use(i1 %c1)
  %c2 = icmp ne i2 %x, -2
  call void @use(i1 %c2)
  %c3 = icmp eq i2 %x, 0
  call void @use(i1 %c3)
  ret void
}

define void @ne_i1(i1 %x) {
  %a = icmp ne i1 %x, true
  call void @llvm.assume(i1 %a)
  %c1 = icmp eq i1 %x, false
  call void @use(i1 %c1)
  %c2 = icmp ne i1 %x, false
  call void @use(i1 %c2)
  ret void
}

define void @samesign(i32 %x, i32 %y) {
  %a = icmp samesign ult i32 %x, 7
  call void @llvm.assume(i1 %a)
  %c1 = icmp samesign ne i32 %x, 9
  call void @use(i1 %c1)
  %c2 = icmp ne i32 %x, 9
  call void @use(i1 %c2)
  ret void
}

define void @many(i64 %x) {
  %a1 = icmp ne i64 %x, 100
  call void @llvm.assume(i1 %a1)
  %a2 = icmp ne i64 %x, 101
  call void @llvm.assume(i1 %a2)
  %a3 = icmp eq i64 %x, 105
  call void @llvm.assume(i1 %a3)
  %c1 = icmp ne i64 %x, 101
  call void @use(i1 %c1)
  %c2 = icmp eq i64 %x, 104
  call void @use(i1 %c2)
  %c3 = icmp ne i64 %x, 105
  call void @use(i1 %c3)
  ret void
}
