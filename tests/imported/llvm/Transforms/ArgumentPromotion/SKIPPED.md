# Skipped while importing llvm/test/Transforms/ArgumentPromotion (llvmorg-23.1.5)

58 of 60 files imported. Regenerate with `./harness/run import-llvm Transforms/ArgumentPromotion`.

- `2008-02-01-ReturnAttrs.ll` RUN `cat %t | FileCheck -check-prefix=REMARK %s`: not an opt invocation
- `argpromotion.ll`: in a BPF target directory
- `thiscall.ll`: target triple i386-pc-windows-msvc19.11.0
- `pr27568.ll` RUN `opt -S -passes=debugify -o /dev/null < %s`: writes to a file
