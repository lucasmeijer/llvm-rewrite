; ReplaceWithVeclib with -vector-library=AMDLIBM: vector intrinsic calls become vector library calls (masked and
; unmasked variants, mismatched element counts, scalar operands), from
; llvm/test/CodeGen/Generic/replace-intrinsics-with-veclib.ll (llvmorg-23.1.5).
; @opt: -mtriple=x86_64-unknown-linux-gnu -vector-library=AMDLIBM -passes=replace-with-veclib
target triple = "x86_64-unknown-linux-gnu"

define <4 x double> @exp_v4(<4 x double> %in) {
  %call = call <4 x double> @llvm.exp.v4f64(<4 x double> %in)
  ret <4 x double> %call
}

declare <4 x double> @llvm.exp.v4f64(<4 x double>) #0

define <4 x float> @exp_f32(<4 x float> %in) {
  %call = call <4 x float> @llvm.exp.v4f32(<4 x float> %in)
  ret <4 x float> %call
}

declare <4 x float> @llvm.exp.v4f32(<4 x float>) #0

define double @exp_f64(double %in) {
  %call = call double @llvm.exp.f64(double %in)
  ret double %call
}

declare double @llvm.exp.f64(double) #0

define <4 x double> @powi_v4(<4 x double> %in){
  %call = call <4 x double> @llvm.powi.v4f64.i32(<4 x double> %in, i32 3)
  ret <4 x double> %call
}

declare <4 x double> @llvm.powi.v4f64.i32(<4 x double>, i32) #0

define <3 x double> @exp_v3(<3 x double> %in) {
  %call = call <3 x double> @llvm.exp.v3f64(<3 x double> %in)
  ret <3 x double> %call
}

declare <3 x double> @llvm.exp.v3f64(<3 x double>) #0

attributes #0 = {nounwind readnone}
