# Skipped while importing llvm/test/Transforms/GVN (llvmorg-23.1.5)

206 of 231 files imported. Regenerate with `./harness/run import-llvm Transforms/GVN`.

- `2008-12-09-SelfRemove.ll`: target triple i386-apple-darwin9.5
- `2008-12-12-RLE-Crash.ll`: target triple i386-apple-darwin7
- `2008-12-14-rle-reanalyze.ll`: target triple i386-apple-darwin7
- `2009-01-22-SortInvalidation.ll`: target triple i386-apple-darwin7
- `2009-03-10-PREOnVoid.ll`: target triple i386-pc-linux-gnu
- `2009-07-13-MemDepSortFail.ll`: target triple i386-pc-linux-gnu
- `no-phi-translate.ll`: uses non-x86 target intrinsic @llvm.dx.
- `no-pre-load-for-token-like.ll`: uses non-x86 target intrinsic @llvm.dx.
- `basic-stats.ll`: REQUIRES asserts
- `big-endian.ll`: target triple powerpc64-unknown-linux-gnu
- `calls-nonlocal.ll`: target triple i386-apple-darwin9
- `calls-readonly.ll`: target triple i386-apple-darwin7
- `funclet.ll`: target triple i686-pc-windows-msvc
- `no-sink-dxgetbasepointer.ll`: uses non-x86 target intrinsic @llvm.dx.
- `no-sink-dxgetpointer.ll`: uses non-x86 target intrinsic @llvm.dx.
- `no-sink-spvcounterhandle.ll`: uses non-x86 target intrinsic @llvm.spv.
- `no-sink-spvgetpointer.ll`: uses non-x86 target intrinsic @llvm.spv.
- `nonescaping-malloc.ll`: REQUIRES asserts
- `opt-remark-assert-constant-uselistorder.ll` RUN `FileCheck %s < %t.yaml`: not an opt invocation
- `opt-remarks-multiple-users.ll` RUN `opt < %s -passes=gvn -o /dev/null  -pass-remarks-output=%t -S`: writes to a file
- `opt-remarks-multiple-users.ll` RUN `cat %t | FileCheck %s`: not an opt invocation
- `opt-remarks-non-dominating.ll` RUN `opt < %s -passes=gvn -o /dev/null  -pass-remarks-output=%t -S`: writes to a file
- `opt-remarks-non-dominating.ll` RUN `cat %t | FileCheck %s`: not an opt invocation
- `opt-remarks.ll` RUN `cat %t | FileCheck -check-prefix=YAML %s`: not an opt invocation
- `opt-remarks.ll` RUN `cat %t | FileCheck -check-prefix=YAML %s`: not an opt invocation
- `pr25440.ll`: target triple thumbv7--linux-gnueabi
- `preserve-analysis.ll` RUN `opt < %s -debug-pass-manager -passes='require<domtree>,loop(loop-simplifycfg),gvn,loop(indvars)' 2>&1 -S | FileCheck --check-prefix=NEW-PM --check-prefix=IR %s`: diagnostic output flag -debug-pass-manager
- `preserve-memoryssa.ll`: REQUIRES asserts
- `rle-must-alias.ll`: target triple i386-apple-darwin7
- `rle-no-phi-translate.ll`: XFAIL in LLVM
