; @origin: llvm/test/Transforms/PGOProfile/ctx-instrumentation-invalid-roots.ll (split-file part unreachable.ll) (llvmorg-23.1.5)
; @error: -passes=ctx-instr-gen,ctx-instr-lower -profile-context-root=the_func
define void @the_func() {
  unreachable
}
