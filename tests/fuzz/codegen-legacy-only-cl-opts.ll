; cl::opts that change nothing under opt's new pass manager: -lower-interleaved-accesses (read by the legacy
; InterleavedAccess pass only) and -bbsections-guided-section-prefix (CodeGenPrepare reads it only with a cached
; basic-block-sections profile reader, which opt doesn't have). Both used to be unsupported options.
; @opt: -passes=interleaved-access -mtriple=x86_64-pc-linux -mattr=+avx -lower-interleaved-accesses=false
; @opt: -passes=interleaved-access -mtriple=x86_64-pc-linux -mattr=+avx2 -lower-interleaved-accesses=true
; @opt: -passes='require<profile-summary>,function(codegenprepare)' -mtriple=x86_64-- -bbsections-guided-section-prefix=false

define <4 x double> @load_factor2(ptr %ptr) {
  %wide.vec = load <8 x double>, ptr %ptr, align 16
  %strided.v0 = shufflevector <8 x double> %wide.vec, <8 x double> poison, <4 x i32> <i32 0, i32 2, i32 4, i32 6>
  %strided.v1 = shufflevector <8 x double> %wide.vec, <8 x double> poison, <4 x i32> <i32 1, i32 3, i32 5, i32 7>
  %add = fadd <4 x double> %strided.v0, %strided.v1
  ret <4 x double> %add
}

define i32 @sink(ptr %p, i1 %c) {
entry:
  %a = getelementptr inbounds i8, ptr %p, i64 40
  br i1 %c, label %t, label %e
t:
  %v = load i32, ptr %a, align 4
  ret i32 %v
e:
  ret i32 0
}
