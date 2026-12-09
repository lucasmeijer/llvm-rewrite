; @opt: -passes=inline
; PruningFunctionCloner::CloneBlock folds each cloned instruction with ConstantFoldInstruction(NewInst, DL),
; without a TargetLibraryInfo: the inlined call sinf(0) stays a call (only intrinsics fold there).
; Reduced from llvm-test-suite Bullet BenchmarkDemo.cpp under default<O2> (scripts/fuzz/testsuite.py).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define float @_ZN7RagDollC2EP15btDynamicsWorldRK9btVector3f() {
  %1 = call float @_ZN11btMatrix3x311setEulerZYXEfff()
  ret float %1
}

; Function Attrs: willreturn
declare float @sinf(float) #0

define float @_ZN11btMatrix3x311setEulerZYXEfff() {
  %1 = tail call float @sinf(float 0.000000e+00)
  ret float %1
}

attributes #0 = { willreturn }
