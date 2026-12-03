; -opt-bisect-limit prints a pass by its class's first name in PassRegistry.def (addClassToPassName keeps the
; first): pgo-instr-gen is PGOInstrumentationGen = ctx-instr-gen, inliner-wrapper is ModuleInlinerWrapperPass =
; inliner-ml-advisor-release, openmp-opt-postlink is OpenMPOptPass = openmp-opt.
; @analysis: -passes='pgo-instr-gen,inliner-wrapper,openmp-opt-postlink' -opt-bisect-limit=100
define i32 @f(i32 %x) {
  %c = icmp sgt i32 %x, 0
  br i1 %c, label %a, label %b
a:
  ret i32 1
b:
  ret i32 0
}
