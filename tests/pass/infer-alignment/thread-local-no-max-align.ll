; tryEnforceAlignment of a thread-local global without a "MaxTLSAlign" module flag: no limit.
; @opt: -passes=infer-alignment

@tls = internal thread_local global [4 x i64] zeroinitializer, align 1

define <4 x i64> @load_tls() {
  %a = load <4 x i64>, ptr @tls, align 1
  ret <4 x i64> %a
}
