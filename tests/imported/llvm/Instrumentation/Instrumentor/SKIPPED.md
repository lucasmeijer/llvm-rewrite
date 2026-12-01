# Skipped while importing llvm/test/Instrumentation/Instrumentor (llvmorg-23.1.5)

26 of 26 files imported. Regenerate with `./harness/run import-llvm Instrumentation/Instrumentor`.

- `generate_rt.ll` RUN `rm -rf %t && mkdir -p %t && cd %t`: not an opt invocation
- `generate_rt.ll` RUN `diff -b default_rt.c %S/default_rt.c`: not an opt invocation
- `generate_rt.ll` RUN `diff -b default_rt.h %S/default_rt.h`: not an opt invocation
- `write_config.ll` RUN `diff -b %t.json %S/default_config.json`: not an opt invocation
