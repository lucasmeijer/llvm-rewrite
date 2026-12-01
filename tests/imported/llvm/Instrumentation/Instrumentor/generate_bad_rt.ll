; @origin: llvm/test/Instrumentation/Instrumentor/generate_bad_rt.ll (llvmorg-23.1.5)
; @error: -passes=instrumentor -instrumentor-read-config-files=tests/imported/llvm/Instrumentation/Instrumentor/bad_rt_config.json
; RUN: not opt < %s -passes=instrumentor -instrumentor-read-config-files=%S/bad_rt_config.json 2>&1 | FileCheck %s --ignore-case

; CHECK: error: failed to open instrumentor stub runtime file for writing: {{.*}}
