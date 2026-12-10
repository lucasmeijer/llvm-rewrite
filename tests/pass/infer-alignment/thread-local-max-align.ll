; tryEnforceAlignment raises a global's alignment to the preferred alignment of an access, but a thread-local
; global's only up to the "MaxTLSAlign" module flag (Module::getMaxTLSAlignment, in bits; 0 or absent: no limit).
; InferAlignment and InstCombine (memcpy to an alloca) both go through it.
; @opt: -passes=infer-alignment
; @opt: -passes=instcombine

@tls_capped = internal thread_local global [4 x i64] zeroinitializer, align 1
@tls_free = internal thread_local global i64 0, align 2
@plain = internal global i64 0, align 1

define i64 @load_all() {
  %a = load <4 x i64>, ptr @tls_capped, align 1
  %e = extractelement <4 x i64> %a, i64 1
  %b = load i64, ptr @tls_free, align 1
  %c = load i64, ptr @plain, align 1
  %s = add i64 %e, %b
  %t = add i64 %s, %c
  ret i64 %t
}

!llvm.module.flags = !{!0}
!0 = !{i32 1, !"MaxTLSAlign", i32 64}
