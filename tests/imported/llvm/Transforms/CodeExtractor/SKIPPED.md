# Skipped while importing llvm/test/Transforms/CodeExtractor (llvmorg-23.1.5)

54 of 56 files imported. Regenerate with `./harness/run import-llvm Transforms/CodeExtractor`.

- `PartialInlineNoInline.ll` RUN `opt < %s -passes=partial-inliner -S -stats -pass-remarks=partial-inlining 2>&1 | FileCheck %s`: diagnostic output flag -stats
- `PartialInlineORECrash.ll`: target triple powerpc64le-unknown-linux-gnu
