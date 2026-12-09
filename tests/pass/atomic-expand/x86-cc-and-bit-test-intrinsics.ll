; X86 AtomicExpand: atomicrmw whose result only feeds a compare becomes llvm.x86.atomic.<op>.cc
; (getCmpArithCC / emitCmpArithAtomicRMWIntrinsic), and or/and/xor whose result is masked with the bit it changes
; becomes llvm.x86.atomic.bt{s,r,c}[.rm] (FindSingleBitChange / shouldExpandLogicAtomicRMWInIR /
; emitBitTestAtomicRMWIntrinsic); the near misses become cmpxchg loops. A C++ reference count release
; (`if (rc.fetch_sub(1) == 1)`) reaches the first.
; @opt: -passes='require<libcall-lowering-info>,atomic-expand'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i1 @sub_eq(ptr %p) {
  %o = atomicrmw sub ptr %p, i32 1 acq_rel, align 4
  %c = icmp eq i32 %o, 1
  ret i1 %c
}
define i1 @sub_ne_swapped(ptr %p, i64 %v) {
  %o = atomicrmw sub ptr %p, i64 %v seq_cst, align 8, !pcsections !0
  %c = icmp ne i64 %v, %o
  ret i1 %c
}
define i1 @sub_sign(ptr %p, i32 %v) {
  %o = atomicrmw sub ptr %p, i32 %v monotonic, align 4
  %n = sub i32 %o, %v
  %c = icmp slt i32 %n, 0
  ret i1 %c
}
define i1 @add_neg_eq(ptr %p, i32 %v) {
  %neg = sub i32 0, %v
  %o = atomicrmw add ptr %p, i32 %v seq_cst, align 4
  %c = icmp eq i32 %o, %neg
  ret i1 %c
}
define i1 @add_const_eq(ptr %p) {
  %o = atomicrmw add ptr %p, i32 -1 seq_cst, align 4
  %c = icmp eq i32 %o, 1
  ret i1 %c
}
define i1 @add_sgt(ptr %p, i16 %v) {
  %o = atomicrmw add ptr %p, i16 %v seq_cst, align 2
  %n = add i16 %v, %o
  %c = icmp sgt i16 %n, -1
  ret i1 %c
}
define i1 @or_eq0(ptr %p, i32 %v) {
  %o = atomicrmw or ptr %p, i32 %v seq_cst, align 4
  %n = or i32 %o, %v
  %c = icmp eq i32 %n, 0
  ret i1 %c
}
define i1 @and_slt(ptr %p, i64 %v) {
  %o = atomicrmw and ptr %p, i64 %v seq_cst, align 8
  %n = and i64 %v, %o
  %c = icmp slt i64 %n, 0
  ret i1 %c
}
define i1 @and_neg_pow2_ult(ptr %p) {
  %o = atomicrmw and ptr %p, i32 -16 seq_cst, align 4
  %c = icmp ult i32 %o, 16
  ret i1 %c
}
define i1 @and_neg_pow2_ugt(ptr %p) {
  %o = atomicrmw and ptr %p, i32 -16 seq_cst, align 4
  %c = icmp ugt i32 %o, 15
  ret i1 %c
}
define i1 @xor_eq(ptr %p, i32 %v) {
  %o = atomicrmw xor ptr %p, i32 %v seq_cst, align 4
  %c = icmp eq i32 %v, %o
  ret i1 %c
}
define i32 @bts_const(ptr %p) {
  %o = atomicrmw or ptr %p, i32 8 seq_cst, align 4
  %a = and i32 %o, 8
  ret i32 %a
}
define i64 @btr_const(ptr %p) {
  %o = atomicrmw and ptr %p, i64 -9 seq_cst, align 8, !pcsections !0
  %a = and i64 8, %o
  ret i64 %a
}
define i32 @btc_const_mismatch(ptr %p) {
  %o = atomicrmw xor ptr %p, i32 8 seq_cst, align 4
  %a = and i32 %o, 4
  ret i32 %a
}
define i1 @bts_shift_cmp0(ptr %p, i32 %b) {
  %m = shl i32 1, %b
  %o = atomicrmw or ptr %p, i32 %m seq_cst, align 4
  %a = and i32 %o, %m
  %c = icmp ne i32 %a, 0
  ret i1 %c
}
define i32 @bts_shift_value(ptr %p, i32 %b) {
  %bm = and i32 %b, 31
  %m = shl i32 1, %bm
  %o = atomicrmw xor ptr %p, i32 %m seq_cst, align 4
  %a = and i32 %o, %m
  ret i32 %a
}
define i64 @btr_shift(ptr %p, i64 %b) {
  %m = shl i64 1, %b
  %nm = xor i64 %m, -1
  %o = atomicrmw and ptr %p, i64 %nm seq_cst, align 8
  %a = and i64 %o, %m
  %c = icmp eq i64 %a, 0
  %z = zext i1 %c to i64
  %s = add i64 %a, %z
  ret i64 %s
}
define i32 @btr_shift_wrong_test(ptr %p, i32 %b) {
  %m = shl i32 1, %b
  %nm = sub i32 -1, %m
  %o = atomicrmw and ptr %p, i32 %nm seq_cst, align 4
  %a = and i32 %o, %nm
  ret i32 %a
}
define i8 @bts_i8_loop(ptr %p) {
  %o = atomicrmw or ptr %p, i8 4 seq_cst, align 1
  %a = and i8 %o, 4
  ret i8 %a
}
define i32 @or_two_uses(ptr %p) {
  %o = atomicrmw or ptr %p, i32 4 seq_cst, align 4
  %a = and i32 %o, 4
  %b = add i32 %o, %a
  ret i32 %b
}
define i32 @xor_sign(ptr %p) {
  %o = atomicrmw xor ptr %p, i32 -2147483648 seq_cst, align 4
  ret i32 %o
}
define i1 @bts_other_block(ptr %p, i1 %f) {
  %o = atomicrmw or ptr %p, i32 16 seq_cst, align 4
  br i1 %f, label %t, label %e
t:
  %a = and i32 %o, 16
  %c = icmp ne i32 %a, 0
  ret i1 %c
e:
  ret i1 false
}

!0 = !{!"sec"}
