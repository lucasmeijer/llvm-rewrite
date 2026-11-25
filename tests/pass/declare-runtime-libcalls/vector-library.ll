; declare-runtime-libcalls with -vector-library on x86-64: the RuntimeLibcallsInfo constructor makes the SLEEF /
; ArmPL / AMDLIBM sets available on any triple (RuntimeLibcalls.cpp), getFunctionTy gives the SLEEF and ArmPL
; functions fixed and scalable vector types and mask arguments, ArmPL's fixed-width ones get aarch64_vector_pcs.
; @opt: -passes=declare-runtime-libcalls -mtriple=x86_64-unknown-linux-gnu -vector-library=sleefgnuabi
; @opt: -passes=declare-runtime-libcalls -mtriple=x86_64-unknown-linux-gnu -vector-library=ArmPL
; @opt: -passes=declare-runtime-libcalls -mtriple=x86_64-unknown-linux-gnu -vector-library=AMDLIBM
; @opt: -passes=declare-runtime-libcalls -mtriple=i686-unknown-linux-gnu -vector-library=SVML

define void @f() {
  ret void
}
