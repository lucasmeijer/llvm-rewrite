; declare-runtime-libcalls on functions that already exist with the libcall's type: mergeAttributes keeps the old
; attributes and lets the new ones win per position (fn, ret, each param), and the calling convention is always
; reset (x86_stdcallcc for the 32-bit MSVC division helpers, ccc elsewhere). A different type keeps the function as is.
; @opt: -passes=declare-runtime-libcalls -mtriple=i686-pc-windows-msvc
; @opt: -passes=declare-runtime-libcalls -mtriple=x86_64-unknown-linux-gnu

declare fastcc ptr @malloc(i64 range(i64 1, 100)) "foo"="bar" cold
declare ptr @calloc(i32, i32)
declare fastcc void @free(ptr nonnull)
declare void @__divdi3(...) nounwind
declare void @__udivdi3(...) "x"
define fastcc double @sqrt(double %x) noinline {
  ret double %x
}
declare x86_stdcallcc void @_Unwind_Resume(...)
