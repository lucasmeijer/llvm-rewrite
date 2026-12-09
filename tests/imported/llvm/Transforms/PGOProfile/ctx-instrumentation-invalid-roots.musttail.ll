; @origin: llvm/test/Transforms/PGOProfile/ctx-instrumentation-invalid-roots.ll (split-file part musttail.ll) (llvmorg-23.1.5)
; @error: -passes=ctx-instr-gen,ctx-instr-lower -profile-context-root=the_func
declare void @foo()

define void @the_func() {
  musttail call void @foo()
  ret void
}
