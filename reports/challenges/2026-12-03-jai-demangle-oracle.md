# The demangler task named llvm-cxxfilt as the oracle, but the LLVM install has no llvm-cxxfilt or llvm-undname

- **Date / implementation / unit:** 2026-12-03 / jai / lib/Demangle port (Microsoft, Rust, D, Itanium float literals)
- **What happened:** the task said to compare the port with `/opt/llvm-23.1.5/bin/llvm-cxxfilt`. That binary is not
  installed (nor `llvm-undname`), and even if it were, llvm-cxxfilt only calls nonMicrosoftDemangle: it never
  demangles `?`-names, which were most of the work. The earlier route (reading demangled names back out of
  `opt -passes=instrumentor` string constants) works but is slow and indirect for 100k fuzzed names.
- **Time or effort lost:** ~5 minutes; no going in circles, but a less careful run could have compared against the
  wrong function (llvm-cxxfilt's behaviour is not llvm::demangle's).
- **What would have helped:** a note in docs/testing.md or knowledge/ on which LLVM tools exist in /opt and how to get
  an oracle for library code that no installed tool exposes.
- **What you did instead:** compiled LLVM's own lib/Demangle/*.cpp from /opt/llvm-project-23.1.5 with a 5-line
  driver around `llvm::demangle` (an empty `llvm/Config/llvm-config.h` stub is enough). Recipe in
  knowledge/llvm/utility-and-analysis-misc.md ("Oracle"). This is a good standard way for any self-contained LLVM
  library (Demangle, parts of Support) that opt does not expose directly.
