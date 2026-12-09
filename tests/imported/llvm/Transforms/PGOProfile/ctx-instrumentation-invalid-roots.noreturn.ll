; @origin: llvm/test/Transforms/PGOProfile/ctx-instrumentation-invalid-roots.ll (split-file part noreturn.ll) (llvmorg-23.1.5)
; @error: -passes=ctx-instr-gen,ctx-instr-lower -profile-context-root=the_func
define void @the_func() noreturn {
  unreachable
}

; CHECK: error: [ctxprof] The function the_func was indicated as context root
