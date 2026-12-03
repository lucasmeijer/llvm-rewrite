# Skipped while importing llvm/test/Transforms/LoopTransformWarning (llvmorg-23.1.5)

7 of 7 files imported. Regenerate with `./harness/run import-llvm Transforms/LoopTransformWarning`.

- `distribution-remarks-missed.ll` RUN `cat %t.yaml | FileCheck -check-prefix=YAML %s`: not an opt invocation
- `unrollandjam-remarks-missed.ll` RUN `cat %t.yaml | FileCheck -check-prefix=YAML %s`: not an opt invocation
- `unrolling-remarks-missed.ll` RUN `cat %t.yaml | FileCheck -check-prefix=YAML %s`: not an opt invocation
- `vectorization-remarks-missed.ll` RUN `cat %t.yaml | FileCheck -check-prefix=YAML %s`: not an opt invocation
- `vectorizer-loop-kind-unroll-warning.ll` RUN `opt < %s -passes='loop-vectorize,loop-unroll,transform-warning' -force-vector-width=4 -force-vector-interleave=1 -enable-epilogue-vectorization -epilogue-vectorization-force-VF=4 -disable-output -pass-remarks-output=%t.yaml 2>&1`: writes a %t file but is not an IR (@opt) line
- `vectorizer-loop-kind-unroll-warning.ll` RUN `FileCheck --input-file=%t.yaml %s --check-prefix=YAML`: not an opt invocation
