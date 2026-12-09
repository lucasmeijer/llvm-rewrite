; uitofp takes fast-math flags and nneg together; both LLParser and AsmWriter put the fast-math flags first
; (found by scripts/fuzz cvec: -ffast-math C through -O3 produces `uitofp reassoc nsz nneg`).
define float @f(i32 %x) {
  %a = uitofp reassoc nsz nneg i32 %x to float
  %b = uitofp fast nneg i32 %x to float
  %c = uitofp nnan i32 %x to float
  %d = uitofp nneg i32 %x to float
  %s = fadd float %a, %b
  %t = fadd float %c, %d
  %u = fadd float %s, %t
  ret float %u
}

define <4 x double> @g(<4 x i16> %x) {
  %r = uitofp ninf arcp contract afn nneg <4 x i16> %x to <4 x double>
  ret <4 x double> %r
}
