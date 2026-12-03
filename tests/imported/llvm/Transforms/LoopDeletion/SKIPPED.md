# Skipped while importing llvm/test/Transforms/LoopDeletion (llvmorg-23.1.5)

33 of 37 files imported. Regenerate with `./harness/run import-llvm Transforms/LoopDeletion`.

- `2008-05-06-Phi.ll`: target triple i386-apple-darwin9
- `basic-remark.ll` RUN `opt -passes=loop-deletion %s -o /dev/null --pass-remarks-output=%t --pass-remarks-filter=loop-delete`: writes to a file
- `basic-remark.ll` RUN `cat %t | FileCheck %s`: not an opt invocation
- `crashbc.ll` RUN `opt < %s -passes=loop-deletion -o /dev/null`: writes to a file
- `two-predecessors.ll`: target triple aarch64-unknown-linux-gnu
- `unreachable-loops.ll` RUN `cat %t | FileCheck %s --check-prefix=REMARKS`: not an opt invocation
