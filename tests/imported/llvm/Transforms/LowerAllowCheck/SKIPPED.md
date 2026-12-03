# Skipped while importing llvm/test/Transforms/LowerAllowCheck (llvmorg-23.1.5)

3 of 4 files imported. Regenerate with `./harness/run import-llvm Transforms/LowerAllowCheck`.

- `lower-builtin-allow-check-pipeline.ll` RUN `opt < %s -passes='require<profile-summary>,function(lower-allow-check<cutoffs[7]=0;cutoffs[8]=1>)' -S -o - -print-pipeline-passes | FileCheck %s`: diagnostic output flag -print-pipeline-passes
