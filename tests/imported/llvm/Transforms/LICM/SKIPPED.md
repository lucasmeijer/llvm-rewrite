# Skipped while importing llvm/test/Transforms/LICM (llvmorg-23.1.5)

138 of 157 files imported. Regenerate with `./harness/run import-llvm Transforms/LICM`.

- `2007-05-22-VolatileSink.ll`: target triple i686-apple-darwin8
- `2008-05-20-AliasSetVAArg.ll`: target triple i686-pc-linux-gnu
- `extract-element.ll`: in a AArch64 target directory
- `sme-fp8-hoist.ll`: in a AArch64 target directory
- `speculative-intrinsic-hoisting.ll`: in a AArch64 target directory
- `sve-load-hoist.ll`: in a AArch64 target directory
- `bitcast.ll`: in a AMDGPU target directory
- `buffer-rsrc-ptrs.ll`: in a AMDGPU target directory
- `funclet.ll`: target triple i386-pc-windows-msvc18.0.0
- `guards.ll`: REQUIRES asserts
- `hoist-invariant-load.ll`: REQUIRES asserts
- `hoist-mustexec.ll`: REQUIRES asserts
- `hoist-readonly-memory-def.ll` RUN `opt -S -passes="function(print<memoryssa>),cgscc(function-attrs),function(loop-mssa(licm))" < %s 2>/dev/null | FileCheck %s`: redirects or chains commands
- `lnicm.ll`: XFAIL in LLVM
- `pr26843.ll`: target triple i686-pc-windows-msvc18.0.0
- `pr27262.ll`: target triple i686-pc-windows-msvc18.0.0
- `pr38513.ll`: REQUIRES asserts
- `pr40317.ll`: target triple s390x-ibm-linux
- `sink-foldable.ll`: REQUIRES aarch64-registered-target
