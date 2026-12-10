; EliminateAvailableExternally with -avail-extern-to-local (convertToLocalCopy): functions with a call user become
; internal `<name>.__uniq.<module id>` copies for the calls, other uses go to a new declaration under the old name;
; without a call user the body is dropped. IR from
; llvm/test/Transforms/EliminateAvailableExternally/transform-to-local.ll (llvmorg-23.1.5), RUN/CHECK lines dropped.
; @opt: -passes=elim-avail-extern -avail-extern-to-local
; @opt: -passes=elim-avail-extern -avail-extern-to-local -avail-extern-gv-in-addrspace-to-local=0

@fp = global ptr @g
@pair = global { ptr, ptr } { ptr @f, ptr getelementptr (i8, ptr @f, i64 1) }

declare void @call_out(ptr %fct)

define available_externally void @h(i32 %x) {
  ret void
}

define void @uses_h() {
  call void @call_out(ptr @h)
  call void @h(i32 1)
  ret void
}

define available_externally hidden void @f() {
  ret void
}

define available_externally hidden void @g() {
  ret void
}

define void @hello(ptr %g) !guid !0 {
  call void @f()
  %f = load ptr, ptr @f
  call void @call_out(ptr %f)
  ret void
}

!0 = !{i64 1234}
