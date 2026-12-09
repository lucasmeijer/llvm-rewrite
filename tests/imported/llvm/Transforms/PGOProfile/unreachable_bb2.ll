; @origin: llvm/test/Transforms/PGOProfile/unreachable_bb2.ll (split-file part a.ll) (llvmorg-23.1.5)
; @opt: -passes=pgo-instr-use -pgo-test-profile-file=tests/imported/llvm/Transforms/PGOProfile/Inputs/unreachable_bb2.a.profdata

declare ptr @bar()

; CHECK: define ptr @foo
; Ensure the profile hash matches. If it doesn't we emit the "instr_prof_hash_mismatch" metadata.
; CHECK-NOT: instr_prof_hash_mismatch
define ptr @foo() {
entry:
  ret ptr null

2:
  ret ptr null
}

